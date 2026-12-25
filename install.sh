#!/bin/bash
set -euo pipefail

usage() {
    echo "Usage: bash install.sh [--dry-run] [PATH_TO_GL310_DRIVER]"
    echo "Supply an AVerMedia installer, ZIP, or extracted firmware directory."
}
dry=false
if [[ ${1:-} == --dry-run ]]; then dry=true; shift; fi
if [[ ${1:-} == --help ]]; then usage; exit 0; fi
if (( $# > 1 )) || [[ ${1:-} == -* ]]; then usage >&2; exit 2; fi
if (( EUID == 0 )) && ! $dry; then
    echo "Run as your desktop user. The installer uses sudo only for APT." >&2
    exit 1
fi
source_path=${1:-}
if [[ -n $source_path ]]; then
    source_path=$(realpath -e -- "$source_path")
    [[ -r $source_path ]] || { echo "Cannot read firmware source." >&2; exit 1; }
fi
cd -- "$(dirname -- "$0")"
deb=gl310-obs_1.1.0_amd64.deb
[[ $(dpkg --print-architecture) == amd64 ]] || { echo "Requires Ubuntu amd64." >&2; exit 1; }
echo "7171d21314b8830fd32f3e923204e2597c74c8c8d4c0b080f6f5a4a8876bc10f  $deb" | sha256sum -c -
packages=("linux-headers-$(uname -r)" "./$deb")
echo "Reserves /dev/video9 and /dev/video10 and disables automatic loading of lgplite."
if $dry; then
    exec apt-get -s install "${packages[@]}"
fi
sudo apt-get install "${packages[@]}"
if [[ -z $source_path && -t 0 ]]; then
    read -r -p "Optional firmware source (absolute path, Enter to skip): " source_path || source_path=
fi
if [[ -n $source_path ]]; then
    /usr/bin/gl310-obs --import-firmware "$source_path"
else
    echo 'If firmware is missing, run: gl310-obs --import-firmware "/path/to/driver.exe"'
fi
echo "Reboot, then launch OBS Studio with GL310. Install OBS separately if needed."
