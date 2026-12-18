#!/bin/sh
# Runtime SPI preparation for the Lyra Plus profile. GPIO uses belong to callers.
set -eu
if [ "$#" -lt 2 ]; then
    echo "usage: $0 module-root gpio-offset ..." >&2
    exit 2
fi
board_dir=$(CDPATH= cd "$(dirname "$0")/.." && pwd)
. "$board_dir/profile.env"
model=$(tr -d '\000' </proc/device-tree/model 2>/dev/null || true)
[ "$model" = "$EVV_BOARD_MODEL" ] || { echo "unsupported board: $model" >&2; exit 2; }
module_root=$1
shift
for gpio in "$@"; do
    case " $EVV_BOARD_GPIO_LINES " in
        *" $gpio "*) ;;
        *) echo "GPIO is outside the board profile: $gpio" >&2; exit 2 ;;
    esac
done
if command -v iomux >/dev/null 2>&1; then
    for pair in $EVV_BOARD_SPI_IOMUX; do
        iomux 0 "${pair%:*}" "${pair#*:}" >/dev/null
    done
    for gpio in "$@"; do iomux 0 "$gpio" 0 >/dev/null; done
fi
if [ ! -e "$EVV_BOARD_SPI_DEVICE" ]; then
    module_dir="$module_root/$(uname -r)"
    [ -d "$module_dir" ] || { echo "no SPI modules for $(uname -r)" >&2; exit 11; }
    grep -q '^spi_rockchip ' /proc/modules || insmod "$module_dir/spi-rockchip.ko"
    grep -q '^spidev ' /proc/modules || insmod "$module_dir/spidev.ko"
    [ -e "$EVV_BOARD_SPI_DEVICE" ] || sleep 1
fi
[ -e "$EVV_BOARD_SPI_DEVICE" ] || { echo "$EVV_BOARD_SPI_DEVICE is unavailable" >&2; exit 11; }
