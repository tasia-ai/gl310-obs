# Bash installer for GL310 for OBS

Download [the installer ZIP](https://github.com/tasia-ai/gl310-obs/releases/download/v1.1.0/gl310-obs_1.1.0_amd64.zip)
and [its checksum](https://github.com/tasia-ai/gl310-obs/releases/download/v1.1.0/gl310-obs_1.1.0_amd64.zip.sha256).
Use the named release asset, not GitHub's automatic source archive.

On Ubuntu amd64, open a terminal in the download folder:

```bash
sha256sum -c gl310-obs_1.1.0_amd64.zip.sha256
unzip gl310-obs_1.1.0_amd64.zip
cd gl310-obs_1.1.0_amd64
bash install.sh --dry-run
bash install.sh
```

Run as your desktop user. The installer verifies the bundled Debian package,
then asks for sudo to install it and matching kernel headers. APT may need
network access. Review the proposed changes before confirming. The package
configures video9 and video10 and blacklists the video-only lgplite module.

When prompted, enter the full path to your own Windows GL310 driver package
or an extracted firmware directory. Press Enter to skip if already configured.
You can also pass a path directly: `bash install.sh "/path/to/driver.exe"`.
Proprietary firmware and OBS Studio are not included. Install OBS separately,
reboot, then open **OBS Studio with GL310**. See README.md for source settings.

To reproduce the ZIP from this repository, run `bash build.sh` followed by
`bash build-zip.sh` with Info-ZIP installed. The installer pins the original
v1.1.0 Debian package SHA-256. Review and update it when releasing a new build.
