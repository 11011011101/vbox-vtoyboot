#!/bin/sh
# Host-side diagnostic only. Run on a disposable copy with no VMs running.
# Usage: sh tools/test-vbox-image.sh /absolute/path/to/disk.vhd
set -eu
[ "$#" -eq 1 ] || { echo "Usage: $0 /absolute/path/to/disk.vhd" >&2; exit 2; }
image=$1
case "$image" in /*) ;; *) echo "Absolute path required" >&2; exit 2;; esac
[ -f "$image" ] || { echo "Image not found" >&2; exit 2; }
command -v vboximg-mount >/dev/null || { echo "vboximg-mount missing" >&2; exit 1; }
command -v VBoxManage >/dev/null || { echo "VBoxManage missing" >&2; exit 1; }
work=$(mktemp -d)
log="$PWD/vbox-image-test.log"
mnt="$work/mnt"
mkdir "$mnt"
exec >"$log" 2>&1
mounted=0
cleanup() {
    if [ "$mounted" -eq 1 ]; then
        fusermount -u "$mnt" || echo "Unmount failed: $mnt"
    fi
    rmdir "$mnt" "$work" 2>/dev/null || true
}
trap cleanup EXIT
echo "=== Date / host ==="
date -u
uname -a
echo "=== VirtualBox version ==="
VBoxManage --version
echo "=== Running VMs (must be empty) ==="
running=$(VBoxManage list runningvms)
printf '%s\n' "$running"
[ -z "$running" ] || { echo "Stop all VMs before testing"; exit 1; }
echo "=== Image metadata ==="
ls -l "$image"
VBoxManage showmediuminfo disk "$image"
echo "=== Read-only mount ==="
vboximg-mount --image="$image" "$mnt"
mounted=1
ls -la "$mnt"
if [ -e "$mnt/vhdd" ]; then
    ls -l "$mnt/vhdd"
    echo "=== First 512 bytes (read only) ==="
    dd if="$mnt/vhdd" bs=512 count=1 2>/dev/null | od -Ax -tx1
else
    echo "No vhdd entry found"
    exit 1
fi
echo "Read-only host test complete; this does not validate boot or writes."
