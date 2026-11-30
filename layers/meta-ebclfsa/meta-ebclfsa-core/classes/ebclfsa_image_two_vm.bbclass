# Copyright 2026 Elektrobit. All rights reserved.

LICENSE = "CLOSED"

inherit ebclfsa_config_two_vm
inherit ebclfsa_image

IMAGE_FSTYPES = "wic"

WKS_FILE = "two-vm-${MACHINE}.wks.in"

# Do not update fstab when creating wic images for EBcLfSA
WIC_CREATE_EXTRA_ARGS:append = " --no-fstab-update"

IMAGE_INSTALL = " \
    ${EBCL_HV}-${EBCL_PLATFORM}-${EBCL_HV_VARIANT} \
"

# Install bootloader packages
EBCL_BOOTLOADER = "1"

# Do not copy the device tree as the system boots a HV fit image
EBCL_COPY_DEVICE_TREE = "0"

# Extract HIVM rootfs
# to ensure that the image postprocess task runs when HIVM rootfs was updated.
# do_image_tar is the task that produces the .tar.zst; the .zst is a conversion
# applied inside it, so there is no do_image_tar_zst task to depend on.
do_rootfs_postprocess[depends] += "${EBCL_HIVM_ROOTFS}:do_image_tar"
do_rootfs_postprocess[vardeps] += "EBCL_HIVM_ROOTFS"
create_hivm_root() {
    sudo rm -rf ${IMAGE_ROOTFS}/hivm_root

    sudo install -dm0755 ${IMAGE_ROOTFS}/hivm_root

    sudo tar --numeric-owner -C ${IMAGE_ROOTFS}/hivm_root \
        -xpvf ${DEPLOY_DIR_IMAGE}/${EBCL_HIVM_ROOTFS}-${DISTRO}-${MACHINE}.tar.zst
}

ROOTFS_POSTPROCESS_COMMAND:append = " create_hivm_root"

# Extract LIVM rootfs
# to ensure that the image postprocess task runs when LIVM rootfs was updated
do_rootfs_postprocess[depends] += "${EBCL_LIVM_ROOTFS}:do_image_tar"
do_rootfs_postprocess[vardeps] += "EBCL_LIVM_ROOTFS"
create_livm_root() {
    sudo rm -rf ${IMAGE_ROOTFS}/livm_root

    sudo install -dm0755 ${IMAGE_ROOTFS}/livm_root

    sudo tar --numeric-owner -C ${IMAGE_ROOTFS}/livm_root \
        -xpvf ${DEPLOY_DIR_IMAGE}/${EBCL_LIVM_ROOTFS}-${DISTRO}-${MACHINE}.tar.zst
}

ROOTFS_POSTPROCESS_COMMAND:append = " create_livm_root"

do_copy_boot_files[vardeps] += "EBCL_HV_VARIANT EBCL_PLATFORM"
do_copy_boot_files:append() {
    install -Dm0644  "${IMAGE_ROOTFS}"/usr/share/fiasco/${EBCL_PLATFORM}/images/${EBCL_HV_VARIANT}/bootstrap.uimage \
        "${DEPLOYDIR}"/"${PN}"-"${MACHINE}"-bootstrap.uimage
    ln -svrf "${DEPLOYDIR}"/"${PN}"-"${MACHINE}"-bootstrap.uimage \
        "${DEPLOYDIR}"/bootstrap.uimage
}
