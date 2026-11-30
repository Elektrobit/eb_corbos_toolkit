# Copyright 2026 Elektrobit. All rights reserved.

LICENSE = "CLOSED"

inherit ebclfsa_image

IMAGE_FSTYPES = "tar.zst"

# Create a symlink to the kernel in case it wasn't created in the package
do_copy_boot_files:append() {
    if ! [ -f "${DEPLOYDIR}"/"${KERNEL_IMAGE}" ]; then
        sudo cp "${IMAGE_ROOTFS}"/boot/vmlinu* "${DEPLOYDIR}"/"${KERNEL_IMAGE}"
    fi
}

UNWANTED_PKGS:append = " \
    linux-firmware \
    e2fsprogs \
    wireless-regdb \
"

# Do not use the automatically generated fstab (use ebclfsa-hivm-fstab instead)
ROOTFS_CONFIGURE_COMMAND:remove = "image_configure_fstab"

# Support all machines as this is a VM
COMPATIBLE_MACHINE = ".+"

# Remove device tree files if not needed
EBCLFSA_HIVM_PURGE_DEVICE_TREES ?= "1"
# Add the vardep to do_rootfs_install as purge_device_trees is a function, not a task
do_rootfs_install[vardeps] += "EBCLFSA_HIVM_PURGE_DEVICE_TREES"
purge_device_trees() {
    sudo rm -rf ${IMAGE_ROOTFS}/usr/lib/firmware/*/device-tree
}
ROOTFS_POSTPROCESS_COMMAND:append = " \
    ${@ 'purge_device_trees' if bb.utils.to_boolean(d.getVar('EBCLFSA_HIVM_PURGE_DEVICE_TREES')) else ''} \
"

# Install crinit and required additional tools if enabled
EBCLFSA_HIVM_USE_CRINIT ??= "1"
do_rootfs_install[vardeps] += "EBCLFSA_HIVM_USE_CRINIT"
IMAGE_INSTALL:append = " \
    ${@ 'crinit crinit-ctl crinit-sysv' if bb.utils.to_boolean(d.getVar('EBCLFSA_HIVM_USE_CRINIT')) else ''} \
"

KERNEL_IMAGE_PKG = "${EBCLFSA_HIVM_KERNEL_PKG}"
