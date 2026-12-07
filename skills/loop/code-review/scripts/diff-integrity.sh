#!/usr/bin/env bash
# Lists what a branch did to protected files and to tests since a fixed point.
# The output is evidence for the Adversarial reviewer, not a verdict.
#
#   diff-integrity.sh <fixed-point>
#
# Protected files are the paths under "## Protected paths" in
# docs/agents/verification.md, plus that file. Only a test-author commit, one
# whose subject is "test(<id>): freeze acceptance tests" or
# "test(<id>): amend frozen tests", may change or delete one. Anyone may add a
# file under a protected path, and a file nobody froze stays its author's.
set -euo pipefail

fixed_point="${1:?usage: diff-integrity.sh <fixed-point>}"
base="$(git merge-base "$fixed_point" HEAD)"
doc="docs/agents/verification.md"
author_subject='^test\(.*\): (freeze acceptance|amend frozen) tests'

# Split the range by subject only: a marker in a commit body does not count.
authors=() others=()
declare -A subject=()
while IFS=$'\t' read -r sha text; do
  [ -n "$sha" ] || continue
  subject[$sha]="$text"
  if [[ "$text" =~ $author_subject ]]; then authors+=("$sha"); else others+=("$sha"); fi
done < <(git log --format='%H%x09%s' "$base..HEAD")

# Every version of the list counts, so deleting an entry does not unprotect it.
specs=("$doc")
while IFS= read -r path; do
  specs+=(":(glob)$path")
done < <(
  for ref in "$base" HEAD ${authors[@]+"${authors[@]}"}; do
    { git show "$ref:$doc" 2>/dev/null || true; } |
      sed -n '/^## Protected paths/,/^## /p' |
      sed -n 's/^- `\{0,1\}\([^`< ][^` ]*\).*/\1/p'
  done | sort -u
)

declare -A frozen=()
for sha in ${authors[@]+"${authors[@]}"}; do
  while IFS= read -r file; do
    frozen[$file]=1
  done < <(git diff-tree --no-commit-id --name-only -r "$sha")
done

echo "== Test-author commits in $fixed_point..HEAD"
for sha in ${authors[@]+"${authors[@]}"}; do
  echo "$(git rev-parse --short "$sha") ${subject[$sha]}"
done
[ "${#authors[@]}" -gt 0 ] || echo "none"

echo
echo "== Protected files changed outside a test-author commit"
found=0
for sha in ${others[@]+"${others[@]}"}; do
  # -c: for a merge, only what the merge itself changed against every parent.
  while IFS=$'\t' read -r status file; do
    [ -n "$file" ] || continue
    [[ "$status" =~ ^A+$ ]] && continue
    [ -n "${frozen[$file]:-}" ] || git cat-file -e "$base:$file" 2>/dev/null || continue
    found=1
    [[ "$status" == *D* ]] && verb=deleted || verb=modified
    echo "$verb: $file (in $(git rev-parse --short "$sha") ${subject[$sha]})"
  done < <(git diff-tree -c --no-commit-id --name-status -r "$sha" -- "${specs[@]}")
done
[ "$found" = 1 ] || echo "none"

if [ "${#authors[@]}" -gt 0 ] && [ -z "${frozen[$doc]:-}" ]; then
  echo "warning: no test-author commit recorded its paths in $doc"
fi

word='(^|[^[:alnum:]_])'
call='[[:space:]]*\('
skip="#\\[ignore|\\.(skip|todo|only)${call}|${word}(xit|xdescribe)${call}|pytest\\.mark\\.(skip|xfail)|${word}t\\.Skip|@Ignore|@Disabled"
decl="#\\[([a-z_]+::)?test|^[[:space:]]*(it|test|describe)${call}|${word}def test_|${word}func Test|@Test"

scan() { # $1 = + or -, $2 = pattern
  git diff -U0 "$base" HEAD | sign="$1" pat="$2" awk '
    /^\+\+\+ / || /^--- / { if ($2 != "/dev/null") file = substr($2, 3); next }
    substr($0, 1, 1) == ENVIRON["sign"] && substr($0, 2) ~ ENVIRON["pat"] { print file ": " substr($0, 2); hit = 1 }
    END { if (!hit) print "none" }'
}

echo
echo "== Skip or focus markers added"
scan + "$skip"

echo
echo "== Test declarations removed (a moved test also shows here)"
scan - "$decl"
