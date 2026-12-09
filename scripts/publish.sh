#!/usr/bin/env bash
set -euo pipefail

ref=${1:?supply the release candidate branch}
[[ "$ref" =~ ^release-candidates/(v[0-9]+\.[0-9]+\.[0-9]+)-[0-9]+-[0-9]+$ ]]
tag=${BASH_REMATCH[1]}
version=${tag#v}
dmg="Mission-Control-$version-macos-arm64.dmg"
repo=tylergannon/homebrew-mission-control
cask=Casks/mission-control.rb
current=$(sed -n 's/^  version "\(.*\)"/\1/p' "$cask")
[[ "$current" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]
latest=$(printf '%s\n' "$current" "$version" | sort -V | tail -1)
(cd candidate && sha256sum "$dmg" | diff - "$dmg.sha256")

grep -Fxq "  version \"$version\"" candidate/mission-control.rb
candidate_sum=$(cut -d' ' -f1 "candidate/$dmg.sha256")
grep -Fxq "  sha256 \"$candidate_sum\"" candidate/mission-control.rb

# A retry after GitHub accepted an asset must use those same bytes in the cask.
if ! release=$(gh release view "$tag" -R "$repo" --json isDraft,assets 2>/dev/null); then
    gh release create "$tag" -R "$repo" --target main --draft --title "Mission Control $version" --notes "Signed and notarized Mission Control for Apple silicon."
    release=$(gh release view "$tag" -R "$repo" --json isDraft,assets)
fi
has_asset() { jq -e --arg name "$1" 'any(.assets[]; .name == $name)' <<< "$release" >/dev/null; }
if has_asset "$dmg"; then
    gh release download "$tag" -R "$repo" -p "$dmg" -D candidate --clobber
else
    gh release upload "$tag" -R "$repo" "candidate/$dmg"
fi
(cd candidate && sha256sum "$dmg" > "$dmg.sha256")
if has_asset "$dmg.sha256"; then
    gh release download "$tag" -R "$repo" -p "$dmg.sha256" -O - | diff - "candidate/$dmg.sha256"
else
    gh release upload "$tag" -R "$repo" "candidate/$dmg.sha256"
fi
if jq -e .isDraft <<< "$release" >/dev/null; then
    mark_latest=false
    if [[ "$latest" == "$version" ]]; then mark_latest=true; fi
    gh release edit "$tag" -R "$repo" --draft=false --latest="$mark_latest"
fi
if [[ "$latest" == "$version" ]]; then
    checksum=$(cut -d' ' -f1 "candidate/$dmg.sha256")
    sed "s/^  sha256 .*/  sha256 \"$checksum\"/" candidate/mission-control.rb > "$cask"
    grep -Fxq "  sha256 \"$checksum\"" "$cask"
    if ! git diff --quiet -- "$cask"; then
        git add -- "$cask"
        git -c user.name=github-actions -c user.email=github-actions@github.com commit -m "Ship Mission Control $version through Homebrew"
        git push origin HEAD:main
    fi
fi
