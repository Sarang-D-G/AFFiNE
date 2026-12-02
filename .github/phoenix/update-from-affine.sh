#!/usr/bin/env bash
# Bring Phoenix's AFFiNE fork up to an AFFiNE stable release, keeping the fork's own layer.
#
# Result is always exactly: AFFiNE release files + the fork's layer below.
# Upstream changes can therefore never conflict with our work; the only risk is
# AFFiNE renaming something our styles hook onto, which the checks below report.
#
# Usage: update-from-affine.sh [TAG]     (default: newest stable vX.Y.Z tag)
# Run from the repo root, on the branch to update. Leaves one merge commit; pushes nothing.
# Writes a plain-language report to $REPORT (default: phoenix-update-report.md).

set -euo pipefail

UPSTREAM=https://github.com/toeverything/AFFiNE
REPORT=${REPORT:-phoenix-update-report.md}
THEME_INDEX=packages/frontend/component/src/theme/index.ts
ANCHOR="import './theme.css';"
IMPORT_LINE="import './craft/index.css';"
LAYER=(
  packages/frontend/component/src/theme/craft
  .github/phoenix
  .github/workflows/phoenix-update.yml
)

tag=${1:-$(git ls-remote --tags "$UPSTREAM" 'v*' | awk '{print $2}' |
  sed -n 's#^refs/tags/\(v[0-9]*\.[0-9]*\.[0-9]*\)$#\1#p' | sort -V | tail -1)}
[ -n "$tag" ] || { echo "No stable AFFiNE tag found" >&2; exit 1; }

VERSION_FILE=.github/phoenix/AFFINE_VERSION
if [ "$(cat "$VERSION_FILE" 2>/dev/null)" = "$tag" ]; then
  echo "Already on $tag"; echo "up_to_date=true" >> "${GITHUB_OUTPUT:-/dev/null}"; exit 0
fi

git fetch --quiet --depth 1 "$UPSTREAM" "refs/tags/$tag:refs/tags/$tag"
ours=$(git rev-parse HEAD)

# Record the merge, then set every file to the release's version...
git merge --quiet --no-ff --no-commit -s ours --allow-unrelated-histories "refs/tags/$tag"
git read-tree -u --reset "refs/tags/$tag"
# ...and put our layer back on top.
for p in "${LAYER[@]}"; do
  if git cat-file -e "$ours:$p" 2>/dev/null; then git checkout "$ours" -- "$p"; fi
done

problems=()
if ! grep -qxF "$ANCHOR" "$THEME_INDEX"; then
  problems+=("AFFiNE changed \`$THEME_INDEX\`: the line \`$ANCHOR\` is gone, so the Craft look could not be switched on. Needs a person to pick the new place for \`$IMPORT_LINE\`.")
elif ! grep -qxF "$IMPORT_LINE" "$THEME_INDEX"; then
  sed -i "s#^$ANCHOR\$#$ANCHOR\n// Craft-style look layer (fork-only). Keep last so it overrides the theme.\n$IMPORT_LINE#" "$THEME_INDEX"
fi

# Every hook our styles use must still exist in AFFiNE's code, or that style silently stops working.
hooks=(
  affine-embed-linked-doc-block affine-embed-linked-doc-content affine-embed-linked-doc-content-title-text
  affine-embed-linked-doc-banner affine-embed-synced-doc-container affine-bookmark-card
  affine-attachment-card affine-paragraph-block-container affine-callout affine-code-block-container
  affine-divider-block-container doc-title-container doc-icon-container 'app-sidebar'
)
for h in "${hooks[@]}"; do
  grep -rqF --include='*.ts' --include='*.tsx' -- "$h" blocksuite packages/frontend ||
    problems+=("AFFiNE no longer uses \`$h\`; the Craft styles for it will stop applying.")
done
echo "$tag" > "$VERSION_FILE"
git add -A
git commit --quiet -m "chore: update to AFFiNE $tag, keeping the Craft-style layer"

{
  echo "## Update to AFFiNE $tag"
  echo
  echo "Every file now matches AFFiNE's $tag release, with the Craft-style layer kept on top."
  echo
  if [ ${#problems[@]} -eq 0 ]; then
    echo "**Checks: all passed.** The Craft look is switched on and every style still has something to attach to."
  else
    echo "**Checks: ${#problems[@]} need attention before merging:**"
    for p in "${problems[@]}"; do echo "- $p"; done
  fi
} > "$REPORT"
echo "tag=$tag" >> "${GITHUB_OUTPUT:-/dev/null}"
echo "problems=${#problems[@]}" >> "${GITHUB_OUTPUT:-/dev/null}"
cat "$REPORT"
