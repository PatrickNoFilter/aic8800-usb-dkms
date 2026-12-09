#!/usr/bin/env bash
# Repair AIC8800 Wi-Fi after a kernel update.
#
# Symptom: `lsusb` still shows the dongle (a69c:8800 aicsemi AIC Wlan) but
# there is no wlan interface. Usually the kernel was updated and DKMS could
# not rebuild the module because the matching headers were missing.
#
#   ./fix-aic8800.sh
set -euo pipefail

if [[ ${EUID} -ne 0 ]]; then
  echo "Requesting root..."
  exec sudo -- "$0" "$@"
fi

kernel="$(uname -r)"
dkms_bin="$(command -v dkms || echo /usr/sbin/dkms)"

echo "==> Installing headers for $kernel"
apt-get install -y "linux-headers-$kernel"

echo "==> Rebuilding the AIC8800 DKMS modules"
"$dkms_bin" autoinstall -k "$kernel"

echo "==> Loading the driver"
modprobe aic8800_fdrv || modprobe aic8800_fdrv_usb || true

echo "==> Enabling the Wi-Fi radio"
rfkill unblock wifi || true
if command -v nmcli >/dev/null; then
  nmcli radio wifi on || true
fi

echo "==> Interfaces"
ip -brief link
