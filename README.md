Made by Tasia AI with programing connector module GPT 6.3 Astra - Reasoning: Medium. Human Verified by: [@martysl](https://github.com/martysl)

# AVerMedia GL310 for OBS Studio on Linux

Use an AVerMedia LGP Lite (GL310 / C835, USB `07ca:c835`) as a Linux
camera and stereo microphone. One USB stream feeds both **GL310 HDMI**
(YUYV video) and **GL310_Audio** (48 kHz stereo). The launcher uses FFmpeg,
PipeWire's PulseAudio server and v4l2loopback. No recording is saved by the bridge.

![OBS Studio 33.0.3 in Studio Mode showing GL310 gameplay in the preview and program panes, with GL310_Bus selected for audio](docs/images/gl310-obs-studio.png)

## Downloads · v1.1.0 · Ubuntu amd64

**First install:** download the driver archive and **one** Linux installer,
plus their checksums. Save all four files in the same folder.

| Download | When to use it | Verify |
|---|---|---|
| [GL310 driver 3.2802.64.40](https://github.com/tasia-ai/gl310-obs/releases/download/v1.1.0/GL310-driver-3.2802.64.40.zip) | Firmware for either installer. Leave this ZIP intact. | [SHA-256](https://github.com/tasia-ai/gl310-obs/releases/download/v1.1.0/GL310-driver-3.2802.64.40.zip.sha256) |
| [Linux installer ZIP](https://github.com/tasia-ai/gl310-obs/releases/download/v1.1.0/gl310-obs_1.1.0_amd64.zip) | Bash installer with the Debian package included | [SHA-256](https://github.com/tasia-ai/gl310-obs/releases/download/v1.1.0/gl310-obs_1.1.0_amd64.zip.sha256) |
| [Debian package](https://github.com/tasia-ai/gl310-obs/releases/download/v1.1.0/gl310-obs_1.1.0_amd64.deb) | Direct installation with APT | [SHA-256](https://github.com/tasia-ai/gl310-obs/releases/download/v1.1.0/SHA256SUMS) |

Install OBS Studio separately. Use an Ubuntu desktop with systemd, PipeWire
and `7z` for firmware extraction. The importer reads the vendor archive
without running the Windows executable. The proprietary AVerMedia driver
has its own license and is distributed separately from the GPL bridge.

### Option A: Bash installer

Open a terminal in the download folder as your regular desktop user:

```bash
sha256sum -c GL310-driver-3.2802.64.40.zip.sha256 &&
sha256sum -c gl310-obs_1.1.0_amd64.zip.sha256 &&
unzip gl310-obs_1.1.0_amd64.zip &&
bash gl310-obs_1.1.0_amd64/install.sh GL310-driver-3.2802.64.40.zip
```

### Option B: Debian package

```bash
sha256sum -c GL310-driver-3.2802.64.40.zip.sha256 &&
sha256sum -c SHA256SUMS &&
sudo apt install "linux-headers-$(uname -r)" ./gl310-obs_1.1.0_amd64.deb &&
gl310-obs --import-firmware GL310-driver-3.2802.64.40.zip
```

**Reboot after either installation.** The package reserves `/dev/video9` for
OBS Virtual Camera and `/dev/video10` for GL310 HDMI, prevents automatic
loading of the competing `lgplite` module and grants the active desktop user
USB access to the GL310. Check for conflicting `/etc` overrides. Secure Boot
may require DKMS signing key enrollment.

Already have firmware? The bridge also recognizes `/lib/firmware/avermedia/`.
The importer accepts a supported installer, ZIP or directory containing
`qpaudfwusb.bin` and `qpvidfwusb.bin`. It verifies both hashes before copying
the files to `$XDG_DATA_HOME/lgplite` (normally `~/.local/share/lgplite`).

## OBS setup

1. Connect the GL310 and a progressive HDMI source. Start with 720p60 and
   stereo PCM at 48 kHz.
2. Launch **OBS Studio with GL310** from the app menu. This separate shortcut
   prefers the OBS Flatpak, then native `obs`. It starts the bridge and stops
   it on exit. Alternatively run `gl310-obs` in a terminal and keep it open.
3. Add **Video Capture Device (V4L2)** → **GL310 HDMI**, YUYV, 1280×720,
   60 fps. Add **Audio Input Capture (PulseAudio)** → **GL310_Audio** once.
4. Check sync with a short recording. Restart capture if the HDMI mode changes.

The virtual camera stays listed without a signal. For a 12-second test pattern
and stereo tone, close the bridge and run `gl310-obs --test`. For diagnostics:

```sh
lsusb -d 07ca:c835
dkms status
v4l2-ctl --list-devices
pactl list short sources
journalctl --user -u gl310-obs.service -n 30
```

For USB errors `-110` or `-71`, unplug USB and HDMI for 15 seconds, reconnect
USB directly, then HDMI. Close other capture programs if the device is busy.
For silent audio check the source is playing stereo PCM. To uninstall, close
OBS, run `sudo apt purge gl310-obs` and reboot. User firmware is retained.

## Build from source

Use Bash, Python 3, dpkg, coreutils, findutils and Info-ZIP. Firmware is
unnecessary for building. For byte-identical v1.1.0 downloads use
[the original ZIP build commit](https://github.com/tasia-ai/gl310-obs/tree/d853068a285848f011e3a91eb6551a0cdf77ca33).
Newer builds include the updated documentation.

```sh
python3 -B -m unittest discover -s tests
bash build.sh
bash build-zip.sh
```

Outputs are in `dist/`. The build pins the recorder checksum. The userspace
driver, import tool, tests and [protocol](docs/PROTOCOL.md) and
[upstream validation](docs/VALIDATION.md) notes come from
[AlexXanderGrib/lgp-lite-linux-driver at 4a8513e](https://github.com/AlexXanderGrib/lgp-lite-linux-driver/tree/4a8513eec5636dc152458cd843b12879ae498983).
See [v4l2loopback](https://github.com/umlaeute/v4l2loopback),
[PipeWire](https://docs.pipewire.org/page_man_pipewire-pulse-modules_7.html)
and [FFmpeg devices](https://ffmpeg.org/ffmpeg-devices.html).

The underlying setup was tested on Ubuntu 26.04, kernel 7.0 OEM, with 720p60
and stereo audio through the OBS Flatpak. Some frames dropped in testing.
Fresh-install behavior, native OBS and long-session sync remain unverified.
Experimental, GPL-2.0-only, without warranty. Unaffiliated with AVerMedia.
