# Copyright 2026 Elektrobit. All rights reserved.

inherit initrd-dracut

# Note: modify INITRAMFS_INSTALL for binary .deb packages and ROOTFS_PACKAGES
# for packages that are built in a recipe.

# Use the configured kernel package rather than the one generated from
# KERNEL_NAME
KERNEL_NAME = ""
INITRAMFS_INSTALL:append = " ${KERNEL_IMAGE_PKG}"

# Use Dracut instead of initramfs-tools
ROOTFS_PACKAGES:remove = "initramfs-tools"
INITRAMFS_INSTALL:append = " \
    binutils \
    busybox \
    dracut \
    libpam-runtime \
    zstd \
"

IMAGE_PREINSTALL += "dracut"

DRACUT_EXTRA_MODULES:append = " busybox"
KERNEL_MODULES ??= ""

do_generate_initramfs[vardeps] += " \
    DEPLOYDIR \
    DRACUT_MODULES \
    INITRAMFS_IMAGE_NAME \
    INITRAMFS_ROOTFS \
    KERNEL_MODULES \
"
# Modified version of the original function to use dracut
do_generate_initramfs() {
    rootfs_do_mounts

    trap 'exit 1' INT HUP QUIT TERM ALRM USR1
    trap 'rootfs_do_umounts' EXIT

    sudo rm -f "${INITRAMFS_ROOTFS}"/boot/initrd.img*

    rootfs_do_qemu

    sudo -E chroot "${INITRAMFS_ROOTFS}" sh -c '\
        export kernel_version=$(basename /boot/vmlinu[xz]-* | cut -d'-' -f2-); \
        dracut --verbose --force --kver "$kernel_version" --zstd \
            --modules "'"${@ ' '.join(d.getVar('DRACUT_MODULES').split())}"'" \
            --add-drivers "'"${@ ' '.join(d.getVar('KERNEL_MODULES').split())}"'"; \
    '

    rootfs_do_umounts

    if [ ! -e "${INITRAMFS_ROOTFS}"/boot/initrd.img-* ]; then
        bberror "No initrd was found after running dracut!"
    fi

    # Automatic generation during apt install was disabled, so a symlink should
    # be created here
    sudo ln -sfvr "${INITRAMFS_ROOTFS}"/boot/initrd.img-* \
        "${INITRAMFS_ROOTFS}"/boot/initrd.img

    sudo install -Dm0644 --owner $(id -u) "${INITRAMFS_ROOTFS}"/boot/initrd.img \
        ${DEPLOYDIR}/${INITRAMFS_IMAGE_NAME}

}

# Set a default SRC_URI to make oelint-happy
SRC_URI ??= ""

# Disable automatic initrd generation during apt installation; this will be
# generated later on in another task
rootfs_install_pkgs_install:prepend() {
    export INITRD="No"
}
