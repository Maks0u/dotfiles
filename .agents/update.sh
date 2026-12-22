#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

cd "$(dirname "$0")"

VERSION="$(curl -fsSL -H 'Accept: application/vnd.github+json' \
    'https://api.github.com/repos/mattpocock/skills/releases/latest' |
    jq -r '.tag_name')"

printf '\n%s\n\n' "Installing Matt Pocock skills ${VERSION}"

FILENAME="${VERSION}.tar.gz"
trap "rm ${FILENAME}" EXIT
curl --location --progress-bar -O "https://github.com/mattpocock/skills/archive/refs/tags/${FILENAME}"

rm -dr "skills"
mkdir -p "skills"
tar -xzf "${FILENAME}" -C "skills" "skills-${VERSION#v}/skills/engineering" "skills-${VERSION#v}/skills/productivity" --strip-components=3
