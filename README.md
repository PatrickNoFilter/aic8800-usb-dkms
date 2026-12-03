# AIC8800 USB WiFi/Bluetooth driver for OU Linux / Debian

DKMS driver for the AIC8800 (aicsemi, `a69c:8800` -> `a69c:8801`) USB WiFi/Bluetooth
dongle, based on the vendor SDK 5.0 as packaged by
[radxa-pkg/aic8800](https://github.com/radxa-pkg/aic8800). Tested on OU Linux
(Debian 13) with kernel 6.12.118: WiFi (2.4 GHz + 5 GHz) and Bluetooth working.

## Install (release .debs)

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

```
sudo apt install debhelper devscripts dh-exec dkms quilt fakeroot dpkg-dev build-essential
dpkg-buildpackage -us -uc -b -d
```

## Known quirks

- **Chip wedge:** after a failed/interrupted firmware upload the chip can stop
  answering USB setup packets (descriptor reads time out, `-110`/`-71`).
  Software resets do not revive it; unplug the dongle for ~5 seconds and
  replug it.
- **MAC address:** on some units the driver cannot read the MAC from efuse
  (`no mac address in efuse!`) and generates one, which may change between
  replugs. Pin it with a systemd `.link` file or NetworkManager
  `cloned-mac-address` if your router filters by MAC.
- The two patches `fix-usb-firmware-path.patch` and
  `fix-Lower-the-debugging-log-level.patch` were refreshed in this repo
  because the vendor sources use CRLF line endings and the original hunks
  did not apply.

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

