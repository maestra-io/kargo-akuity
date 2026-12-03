#!/usr/bin/env bash
# Step of the upstream rebase in MAESTRA.md. Run it after re-applying our commits onto a new
# upstream tag (also mid-rebase, on a modify/delete conflict): it git-rms the upstream files in
# .github/fork-dropped-files and fails on a workflow upstream added that is neither on the
# previous fork branch nor in that list, because such a file would land enabled.
# usage: .github/fork-sync-check.sh <previous fork branch> [new upstream workflow we keep...]
prev=${1:?usage: $0 <previous fork branch, e.g. origin/maestra/v1.12.5> [kept workflow...]}
shift
cd "$(git rev-parse --show-toplevel)" || exit 1
git rev-parse -q --verify "$prev^{commit}" >/dev/null || { echo "unknown ref: $prev" >&2; exit 1; }
dropped=$(grep -v -e '^#' -e '^$' .github/fork-dropped-files) || exit 1
for f in $dropped; do
  git rm -q --ignore-unmatch -- "$f" || exit 1
done
new=$(comm -23 <(git ls-files .github/workflows | sort -u) \
  <({ git ls-tree -r --name-only "$prev" -- .github/workflows; echo "$dropped"; printf '%s\n' "$@"; } | sort -u))
if [ -n "$new" ]; then
  echo "upstream added these workflows; list them in .github/fork-dropped-files or pass them as kept:" >&2
  echo "$new" >&2
  exit 1
fi
echo "fork-sync-check: dropped files removed, no unreviewed upstream workflow"
