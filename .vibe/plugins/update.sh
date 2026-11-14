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

mkdir -p "mattpocock-engineering/skills" "mattpocock-productivity/skills"
tar -xzf "${FILENAME}" -C "mattpocock-engineering/skills" "skills-${VERSION#v}/skills/engineering" --strip-components=3
tar -xzf "${FILENAME}" -C "mattpocock-productivity/skills" "skills-${VERSION#v}/skills/productivity" --strip-components=3
