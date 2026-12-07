#!/usr/bin/env bash
# Lists what a branch did to protected files and to tests since a fixed point.
# The output is evidence for the Adversarial reviewer, not a verdict.
#
#   diff-integrity.sh <fixed-point>
#
# Protected files are the paths under "## Protected paths" in
# docs/agents/verification.md, plus that file. Only a test-author commit
# ("test(<id>): freeze acceptance tests" or "test(<id>): amend frozen tests")
# may change or delete one. Anyone may add a new file under a protected path.
set -euo pipefail

fixed_point="${1:?usage: diff-integrity.sh <fixed-point>}"
base="$(git merge-base "$fixed_point" HEAD)"
doc="docs/agents/verification.md"
author=(--grep='^test(.*): freeze acceptance tests' --grep='^test(.*): amend frozen tests')

protected_paths() {
  # Every version of the list counts, so deleting an entry does not unprotect it.
  for ref in "$base" HEAD $(git log --format=%H "${author[@]}" "$base..HEAD"); do
    { git show "$ref:$doc" 2>/dev/null || true; } |
      sed -n '/^## Protected paths/,/^## /p' |
      sed -n 's/^- `\{0,1\}\([^`< ][^` ]*\).*/\1/p'
  done | sort -u
}

specs=("$doc")
while IFS= read -r path; do
  specs+=(":(glob)$path")
done < <(protected_paths)

echo "== Test-author commits in $fixed_point..HEAD"
commits="$(git log --format='%h %s' "${author[@]}" "$base..HEAD")"
echo "${commits:-none}"

echo
echo "== Protected files changed outside a test-author commit"
found=0
while IFS= read -r file; do
  [ -n "$file" ] || continue
  ref="$(git log -1 --format=%H "${author[@]}" "$base..HEAD" -- "$file")"
  ref="${ref:-$base}"
  git cat-file -e "$ref:$file" 2>/dev/null || continue
  if ! git diff --quiet "$ref" HEAD -- "$file"; then
    found=1
    if git cat-file -e "HEAD:$file" 2>/dev/null; then
      echo "modified: $file (since $(git rev-parse --short "$ref"))"
    else
      echo "deleted: $file (since $(git rev-parse --short "$ref"))"
    fi
  fi
done < <(git log -m --format= --name-only "$base..HEAD" -- "${specs[@]}" | sort -u)
[ "$found" = 1 ] || echo "none"

if [ -n "$commits" ] && [ -z "$(git log -1 --format=%h "${author[@]}" "$base..HEAD" -- "$doc")" ]; then
  echo "warning: no test-author commit recorded its paths in $doc"
fi

word='(^|[^[:alnum:]_])'
skip="#\\[ignore|\\.skip\\(|\\.todo\\(|\\.only\\(|${word}(xit|xdescribe)\\(|pytest\\.mark\\.(skip|xfail)|${word}t\\.Skip|@Ignore|@Disabled"
decl="#\\[([a-z_]+::)?test|^[[:space:]]*(it|test|describe)\\(|${word}def test_|${word}func Test|@Test"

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
