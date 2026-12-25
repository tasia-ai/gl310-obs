#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
export SOURCE_DATE_EPOCH=1798156800 LC_ALL=C
umask 022
sha256sum -c <<'HASHES'
a6b160ae7970492e0685971c975d865a47cb49a597a60a415b86ff93b7d603eb  userspace/lgplite.py
HASHES
bash -n gl310-obs
bash -n obs-with-gl310
sh -n tools/get-firmware.sh
root=$(mktemp -d)
trap 'rm -rf -- "$root"' EXIT
chmod 755 "$root"
put() { install -D -m "${3:-644}" "$1" "$root/$2"; }
put control DEBIAN/control
put gl310-obs usr/bin/gl310-obs 755
put gl310-obs.desktop usr/share/applications/gl310-obs.desktop
put userspace/lgplite.py usr/lib/gl310-obs/lgplite.py
put tools/get-firmware.sh usr/lib/gl310-obs/get-firmware.sh
put obs-with-gl310 usr/bin/obs-with-gl310 755
put obs-with-gl310.desktop usr/share/applications/obs-with-gl310.desktop
put gl310-obs.service usr/lib/systemd/user/gl310-obs.service
put config/modprobe.conf usr/lib/modprobe.d/gl310-obs.conf
put config/gl310-obs.conf usr/lib/modules-load.d/gl310-obs.conf
put config/70-gl310-obs.rules usr/lib/udev/rules.d/70-gl310-obs.rules
put README.md usr/share/doc/gl310-obs/README.md
put LICENSE usr/share/doc/gl310-obs/COPYING
put copyright usr/share/doc/gl310-obs/copyright
(cd "$root" && find usr -type f -print0 | sort -z | xargs -0 md5sum > DEBIAN/md5sums)
mkdir -p dist
dpkg-deb --root-owner-group --build "$root" dist
(cd dist && sha256sum gl310-obs_1.1.0_amd64.deb > SHA256SUMS)
