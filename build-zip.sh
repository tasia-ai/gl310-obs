#!/bin/bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
export LC_ALL=C TZ=UTC
name=gl310-obs_1.1.0_amd64
out=$PWD/dist
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
mkdir "$tmp/$name"
bash -n install.sh
install -m755 install.sh "$tmp/$name/"
install -m644 "$out/$name.deb" "$out/SHA256SUMS" INSTALL.md README.md LICENSE "$tmp/$name/"
cd "$tmp"
(cd "$name" && sha256sum -c SHA256SUMS)
# The Debian package includes README.md, so documentation edits change its hash.
digest=$(sha256sum "$name/$name.deb" | cut -d' ' -f1)
sed -i -E "s/^echo \"[a-f0-9]{64}  /echo \"$digest  /" "$name/install.sh"
grep -Fq "echo \"$digest  " "$name/install.sh"
touch -d @1798156800 "$name"/*
zip -Xq "$name.zip" "$name"/*
sha256sum "$name.zip" > "$name.zip.sha256"
mv "$name.zip" "$name.zip.sha256" "$out/"
