#!/usr/bin/env bash
# Enable binfmt_misc's "C" (credentials) flag for qemu-aarch64 so setuid
# binaries like sudo work inside emulated linux/arm64 containers.
#
# Without this, arm64 builds under qemu on an x86_64 host fail with:
#   sudo: effective uid is not 0, is /usr/bin/sudo on a file system with
#   the 'nosuid' option set or an NFS file system without root privileges?
#
# Run as root: sudo ./enable-qemu-credentials.sh
set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
    echo "This script must be run as root (sudo $0)" >&2
    exit 1
fi

conf_name=qemu-aarch64.conf
src=
for candidate in /usr/lib/binfmt.d/"$conf_name" /usr/share/qemu/binfmt.d/"$conf_name"; do
    if [ -f "$candidate" ]; then
        src="$candidate"
        break
    fi
done

if [ -z "$src" ]; then
    echo "Could not find $conf_name in /usr/lib/binfmt.d or /usr/share/qemu/binfmt.d" >&2
    exit 1
fi

dst=/etc/binfmt.d/"$conf_name"
mkdir -p /etc/binfmt.d

# Append C to the flags field (last colon-separated field) if not already set.
awk -F: 'BEGIN { OFS = ":" } { if ($NF !~ /C/) $NF = $NF "C"; print }' "$src" > "$dst"
echo "Wrote $dst (from $src)"

if command -v systemctl >/dev/null 2>&1 && systemctl list-unit-files systemd-binfmt.service >/dev/null 2>&1; then
    systemctl restart systemd-binfmt
else
    # Fallback for systems without systemd-binfmt: re-register directly.
    if [ -f /proc/sys/fs/binfmt_misc/qemu-aarch64 ]; then
        echo -1 > /proc/sys/fs/binfmt_misc/qemu-aarch64
    fi
    cat "$dst" > /proc/sys/fs/binfmt_misc/register
fi

flags=$(awk '/^flags:/ { print $2 }' /proc/sys/fs/binfmt_misc/qemu-aarch64)
case "$flags" in
    *C*) echo "qemu-aarch64 flags: $flags (credentials enabled)" ;;
    *)
        echo "qemu-aarch64 flags: $flags (C flag missing)" >&2
        exit 1
        ;;
esac
