# Feasibility notes

## Upstream constraints
- Ventoy's Linux vtoyboot plugin documents fixed-size VHD/VDI and raw images; dynamic VHD is not supported by that documented path. https://www.ventoy.net/en/plugin_vtoyboot.html
- ventoy_vhdboot.img is a Windows boot plugin, not the Linux vtoyboot mechanism. https://www.ventoy.net/en/plugin_vhdboot.html
- VirtualBox documents vboximg-mount as a host-side FUSE utility exposing a raw image through its runtime. It is not a Linux kernel block driver. https://docs.oracle.com/en/virtualization/virtualbox/7.2/user/vboxmanage.html
- The documented utility uses registered image UUIDs and the VirtualBox runtime; check actual version, libraries and permissions before attempting an initramfs port. It cannot simply be copied as a standalone boot driver.

## Proposed experiment
1. Inspect upstream vtoyboot initramfs scripts and the Ventoy handoff to identify the host partition and image path.
2. Establish whether a minimal redistributable VirtualBox storage runtime can open a dynamic VHD in an initramfs.
3. Investigate how the raw FUSE file can be exposed as a writable block device, with correct lifetime, root mount and shutdown handling. Avoid concurrent access.
4. Test with disposable images and VM snapshots, including writes across unallocated VHD blocks and reboot persistence.
5. Only package a boot artifact after a successful end-to-end boot and license review.

## Status
No bootable artifact or validated release yet. This is a feasibility investigation, not an implementation. Mint version, boot mode, host filesystem and exact VirtualBox version must be established for reproducible testing.
