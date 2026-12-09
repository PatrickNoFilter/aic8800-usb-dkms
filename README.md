# AIC8800 USB WiFi/Bluetooth driver for OU Linux / Debian

DKMS drivers for the AIC8800 (aicsemi, `a69c:8800` -> `a69c:8801`) USB
WiFi/Bluetooth dongle, tested on OU Linux (Debian 13) with kernel 6.12.118.
Two driver variants are packaged:

- **goecho (SDK 6.4.3.0)** — recommended. 2.4 GHz and 5 GHz station mode and
  Bluetooth all work on the AIC8800 U03 revision. Source in `goecho/`, from
  [goecho/aic8800_linux_drvier](https://github.com/goecho/aic8800_linux_drvier)
  with two small patches for Debian 6.12.118's backported cfg80211 `link_id`
  API.
- **radxa (SDK 5.0)** — the original packaging from
  [radxa-pkg/aic8800](https://github.com/radxa-pkg/aic8800) (repo root).
  Brings the dongle up and 2.4 GHz works, but 5 GHz station-mode association
  fails in firmware on U03 (`SM_CONNECT_IND status_code:1`); 5 GHz AP mode
  works. Kept for reference/rollback.

## Install (release .debs)

goecho (recommended):

```
sudo apt install ./aic8800-goecho-firmware_*_all.deb ./aic8800-goecho-dkms_*_all.deb
```

DKMS builds `aic_load_fw` and `aic8800_fdrv` for your kernel and rebuilds them
on kernel updates. Firmware goes to `/lib/firmware/aic8800/`; the firmware
package also installs the USB-autosuspend udev rule below.

radxa SDK 5.0:

```
sudo apt install ./aic8800-firmware_*_all.deb ./aic8800-usb-dkms_*_all.deb
```

DKMS builds the modules (`aic_load_fw_usb`, `aic8800_fdrv_usb`, `aic_btusb_usb`)
for your kernel and rebuilds them on kernel updates. Firmware is installed to
`/lib/firmware/aic8800_fw/USB/`.

Recommended: disable USB autosuspend for the dongle (it is flaky with power
management). Install the included udev rule:

```
sudo cp packaging/99-aic8800-no-autosuspend.rules /etc/udev/rules.d/
sudo udevadm control --reload-rules
```

## Build from source

radxa SDK 5.0 (repo root):

```
sudo apt install debhelper devscripts dh-exec dkms quilt fakeroot dpkg-dev build-essential
dpkg-buildpackage -us -uc -b -d
```

goecho SDK 6.4.3.0:

```
sudo apt install debhelper dh-sequence-dkms dkms build-essential
cd goecho && dpkg-buildpackage -us -uc -A
```

## Known quirks

- **Chip wedge:** after a failed/interrupted firmware upload the chip can stop
  answering USB setup packets (descriptor reads time out, `-110`/`-71`).
  Software resets do not revive it; unplug the dongle for ~5 seconds and
  replug it.
- **5 GHz with the radxa driver:** on the U03 revision the SDK 5.0 firmware
  rejects 5 GHz station association (status 1) on every channel, while 5 GHz
  AP mode works. Use the goecho driver for 5 GHz station mode. If association
  succeeds but the 4-way handshake times out (reason 15, AP retransmits EAPOL
  message 1), check the stored PSK first — a wrong password looks exactly
  like that.
- **MAC address:** on some units the driver cannot read the MAC from efuse
  (`no mac address in efuse!`) and generates one, which may change between
  replugs. Pin it with a systemd `.link` file or NetworkManager
  `cloned-mac-address` if your router filters by MAC.
- The two patches `fix-usb-firmware-path.patch` and
  `fix-Lower-the-debugging-log-level.patch` were refreshed in this repo
  because the vendor sources use CRLF line endings and the original hunks
  did not apply.

## Troubleshooting: Wi-Fi missing after a kernel update

Symptom: the dongle is still on the USB bus (`lsusb` shows
`a69c:8800 aicsemi AIC Wlan`) but there is no `wlan0` interface and
NetworkManager shows no Wi-Fi device.

Cause: the kernel was updated and DKMS could not rebuild the AIC8800 module
because the kernel headers for the new kernel were not installed.

Quick fix:

```
./fix-aic8800.sh
```

Or run the steps manually:

```
sudo apt install linux-headers-$(uname -r)
sudo dkms autoinstall -k $(uname -r)
sudo modprobe aic8800_fdrv        # or aic8800_fdrv_usb for the radxa SDK 5.0 build
sudo rfkill unblock wifi
nmcli radio wifi on
```

Check the result:

```
dkms status                      # aic8800 ... installed for the running kernel
ip -brief link                   # wlan0 should appear
nmcli device status
```

If `dkms status` has no entry for the running kernel, the module was not
rebuilt - check that `linux-headers-$(uname -r)` is installed.

To prevent this on future kernel updates, install the headers meta package:

```
sudo apt install linux-headers-amd64
```

If `wlan0` exists but is stuck `DOWN` with `Operation not possible due to
RF-kill`, the radio is soft-blocked: `sudo rfkill unblock wifi` (check with
`rfkill list`).

## Credits

Driver: aicsemi AIC8800 SDK 5.0. Packaging and kernel-compat patches:
[radxa-pkg/aic8800](https://github.com/radxa-pkg/aic8800). This repo adds
OU Linux testing, the CRLF patch refreshes, and the autosuspend rule.

---

# aic8800

[![Release](https://github.com/radxa-pkg/aic8800/actions/workflows/release.yaml/badge.svg)](https://github.com/radxa-pkg/aic8800/actions/workflows/release.yaml)

## Build

1. `git clone --recurse-submodules https://github.com/radxa-pkg/aic8800.git`
2. Open in [`devcontainer`](https://code.visualstudio.com/docs/devcontainers/containers)
3. `make deb`

