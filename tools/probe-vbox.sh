#!/bin/sh
# Read-only host capability probe. Does not mount or modify any image.
set -eu
printf '%s\n' '=== Host ==='
uname -srmo
printf '\n%s\n' '=== VirtualBox tools ==='
for tool in VBoxManage vboximg-mount; do
    if command -v "$tool" >/dev/null 2>&1; then
        command -v "$tool"
        if [ "$tool" = VBoxManage ]; then
            "$tool" --version || true
        else
            "$tool" --help 2>&1 || true
        fi
    else
        printf '%s not found\n' "$tool"
    fi
done
printf '\n%s\n' '=== FUSE availability ==='
if [ -c /dev/fuse ]; then
    ls -l /dev/fuse
else
    echo '/dev/fuse not present'
fi
printf '\n%s\n' '=== Loop devices ==='
if command -v losetup >/dev/null 2>&1; then
    losetup --version
fi
printf '\n%s\n' '=== Runtime dependencies ==='
if command -v vboximg-mount >/dev/null 2>&1 && command -v ldd >/dev/null 2>&1; then
    ldd "$(command -v vboximg-mount)" || true
fi
echo 'Probe complete. No disk images were opened.'
