# GL310 for OBS · Bash installer

On Ubuntu amd64, install OBS Studio separately. Download the following files
into one folder:

- [Linux installer ZIP](https://github.com/tasia-ai/gl310-obs/releases/download/v1.1.0/gl310-obs_1.1.0_amd64.zip) and [its checksum](https://github.com/tasia-ai/gl310-obs/releases/download/v1.1.0/gl310-obs_1.1.0_amd64.zip.sha256)
- [AVerMedia driver ZIP](https://github.com/tasia-ai/gl310-obs/releases/download/v1.1.0/GL310-driver-3.2802.64.40.zip) and [its checksum](https://github.com/tasia-ai/gl310-obs/releases/download/v1.1.0/GL310-driver-3.2802.64.40.zip.sha256)

Open a terminal in that folder. Verify both archives and extract only the
Linux installer. The driver ZIP stays intact.

```bash
sha256sum -c GL310-driver-3.2802.64.40.zip.sha256 &&
sha256sum -c gl310-obs_1.1.0_amd64.zip.sha256 &&
unzip gl310-obs_1.1.0_amd64.zip
```

After both checks pass, preview APT changes with `bash gl310-obs_1.1.0_amd64/install.sh --dry-run`.
To install, run as your desktop user:

```bash
bash gl310-obs_1.1.0_amd64/install.sh GL310-driver-3.2802.64.40.zip
```

The script asks for sudo only for APT. It installs the bundled `.deb` and
matching kernel headers. APT may need network access. The package reserves
video9 and video10 and blacklists the video-only `lgplite` module.
Firmware extraction requires `7z`. The importer checks both firmware files
without running the Windows installer.

**Reboot**, then launch **OBS Studio with GL310**. In OBS, add **GL310 HDMI**
as a V4L2 source and **GL310_Audio** as a PulseAudio input.
See the [README](https://github.com/tasia-ai/gl310-obs#obs-setup) for settings
and troubleshooting.
