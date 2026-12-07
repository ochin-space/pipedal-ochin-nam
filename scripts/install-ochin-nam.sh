#!/usr/bin/env bash
#
# Ochin NAM - Device Tree installer and diagnostic
# Raspberry Pi CM4 / Raspberry Pi OS
#

set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

DTS="$REPO_ROOT/hardware/ochin-nam/device-tree/ochin-codecs-overlay.dts"
BOOT_DIR="${OCHIN_BOOT_DIR:-/boot/firmware}"
OVERLAY_DIR="$BOOT_DIR/overlays"
CONFIG="$BOOT_DIR/config.txt"
DTBO="$OVERLAY_DIR/ochin-codecs.dtbo"

info() { echo "[INFO] $*"; }
warn() { echo "[WARN] $*"; }
error() { echo "[ERROR] $*" >&2; exit 1; }

check_config() {
    if grep -Eq '^[[:space:]]*dtparam=i2c_arm=on([[:space:]]|$)' "$CONFIG"; then
        echo "[OK] I2C enabled in config.txt"
    else
        echo "[WARN] dtparam=i2c_arm=on not found"
    fi

    if grep -Eq '^[[:space:]]*dtoverlay=ochin-codecs([,[:space:]]|$)' "$CONFIG"; then
        echo "[OK] Ochin NAM overlay enabled in config.txt"
    else
        echo "[WARN] dtoverlay=ochin-codecs not found"
    fi
}

check_system() {
    echo
    info "Ochin NAM system verification"

    [[ -f "$CONFIG" ]] || error "Missing $CONFIG"
    [[ -f "$DTBO" ]] || warn "Overlay not found: $DTBO"

    check_config

    echo
    info "I2C bus 1"
    if command -v i2cdetect >/dev/null 2>&1; then
        i2cdetect -y 1 || warn "I2C scan failed"
        echo "Expected codec addresses: 0x4a (PCM1864), 0x4d (PCM5242)"
    else
        warn "i2cdetect not installed (package: i2c-tools)"
    fi

    echo
    info "ALSA cards"
    if [[ -r /proc/asound/cards ]]; then
        cat /proc/asound/cards
        if grep -qi "Ochin NAM" /proc/asound/cards; then
            echo "[OK] Ochin NAM ALSA card detected"
        else
            warn "Ochin NAM ALSA card not detected"
        fi
    else
        warn "/proc/asound/cards unavailable"
    fi

    echo
    info "ALSA playback devices"
    if command -v aplay >/dev/null 2>&1; then
        aplay -l || warn "No playback devices detected"
    else
        warn "aplay not installed"
    fi

    echo
    info "ALSA capture devices"
    if command -v arecord >/dev/null 2>&1; then
        arecord -l || warn "No capture devices detected"
    else
        warn "arecord not installed"
    fi

    echo
    info "Verification completed"
}

install_overlay() {
    [[ $EUID -eq 0 ]] || error "Run installation with sudo"
    [[ -f "$DTS" ]] || error "Device Tree source not found: $DTS"
    [[ -f "$CONFIG" ]] || error "Boot configuration not found: $CONFIG"
    command -v dtc >/dev/null 2>&1 || error "dtc not installed"

    info "Compiling Device Tree overlay"
    mkdir -p "$OVERLAY_DIR"

    local tmp_dtbo
    tmp_dtbo="$(mktemp)"
    trap 'rm -f "$tmp_dtbo"' EXIT

    dtc -@ -I dts -O dtb -o "$tmp_dtbo" "$DTS"

    if [[ -f "$DTBO" ]]; then
        local overlay_backup="${DTBO}.bak.$(date +%Y%m%d-%H%M%S)"
        cp -a "$DTBO" "$overlay_backup"
        info "Previous overlay backup: $overlay_backup"
    fi

    install -m 0644 "$tmp_dtbo" "$DTBO"

    info "Installed: $DTBO"

    local add_i2c=0
    local add_overlay=0

    grep -Eq '^[[:space:]]*dtparam=i2c_arm=on([[:space:]]|$)' "$CONFIG" || add_i2c=1
    grep -Eq '^[[:space:]]*dtoverlay=ochin-codecs([,[:space:]]|$)' "$CONFIG" || add_overlay=1

    if (( add_i2c || add_overlay )); then
        local backup="${CONFIG}.bak.$(date +%Y%m%d-%H%M%S)"
        cp -a "$CONFIG" "$backup"
        info "Configuration backup: $backup"

        {
            printf '\n# Ochin NAM audio interface\n'
            (( add_i2c )) && printf 'dtparam=i2c_arm=on\n'
            (( add_overlay )) && printf 'dtoverlay=ochin-codecs\n'
        } >> "$CONFIG"
    else
        info "config.txt already contains the required settings"
    fi

    echo
    info "Installation completed"
    echo "A reboot is required:"
    echo "  sudo reboot"
    echo
    echo "After reboot, run:"
    echo "  sudo $SCRIPT_DIR/$(basename "$0") --check"
}

case "${1:-}" in
    --check)
        check_system
        ;;
    "")
        install_overlay
        ;;
    *)
        echo "Usage: $0 [--check]"
        exit 2
        ;;
esac
