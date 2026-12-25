# GL310 for OBS

Use an AVerMedia LGP Lite (GL310 / C835, USB `07ca:c835`) as a Linux
camera and stereo microphone. One USB stream feeds both **GL310 HDMI**
(YUYV video) and **GL310_Audio** (48 kHz stereo). The launcher uses FFmpeg,
PipeWire's PulseAudio server and v4l2loopback. No recording is saved by the bridge.

## Install on Ubuntu amd64

Download the `.deb` and `SHA256SUMS` from [Releases](https://github.com/tasia-ai/gl310-obs/releases/latest).
Run in the download directory:

```sh
sha256sum -c SHA256SUMS
sudo apt install "linux-headers-$(uname -r)" ./gl310-obs_1.1.0_amd64.deb
```

Install OBS Studio separately. The package targets a systemd desktop with
PipeWire. Check existing loopback settings first: it reserves `/dev/video9`
for OBS Virtual Camera and `/dev/video10` for GL310 HDMI, blacklists the
competing `lgplite` webcam module and grants the active local user USB access
to the GL310. Local `/etc` overrides take precedence. Secure Boot may require
DKMS signing key enrollment. Reboot after installation.

### Import your own firmware

No vendor firmware or Windows software is distributed. As your normal desktop
user, supply a GL310 driver package you already have:

```sh
gl310-obs --import-firmware "/path/to/GL310-driver.exe"
```

You can also supply a directory containing `qpaudfwusb.bin` and `qpvidfwusb.bin`,
or a supported ZIP. Installer extraction needs `7z`. The importer checks both
SHA-256 hashes before copying to `$XDG_DATA_HOME/lgplite` (normally
`~/.local/share/lgplite`). Driver 3.2802.64.40 was used for testing.
Existing `/lib/firmware/avermedia/` files are also recognized. Before upgrading
from a private build, keep your own copy of the original firmware.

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

Use Bash, Python 3, dpkg, coreutils and findutils. Firmware is unnecessary.

```sh
python3 -B -m unittest discover -s tests
bash build.sh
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
