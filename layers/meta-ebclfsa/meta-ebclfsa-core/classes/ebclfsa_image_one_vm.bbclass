# Copyright 2026 Elektrobit. All rights reserved.

LICENSE = "CLOSED"

inherit ebclfsa_config_one_vm
inherit ebclfsa_image

# use the custom root file system
SRC_URI = " \
    ${USER_PROVIDED_LINUX_LOCATION}/${USER_PROVIDED_LINUX_ROOT};subdir=${P};name=custrt \
"

# and make sure it is the expected file
SRC_URI[custrt.sha256sum] = "${USER_PROVIDED_LINUX_ROOT_SHA256}"

# disable custom actions for root file system
DISTRO_CONFIG_SCRIPT = ""

IMAGE_FSTYPES = "wic"

WKS_FILE = "one-vm-${MACHINE}.wks.in"

# Do not update fstab when creating wic images for EBcLfSA
WIC_CREATE_EXTRA_ARGS:append = " --no-fstab-update"

IMAGE_INSTALL = " \
    dmsetup \
    ${EBCL_HV}-${EBCL_PLATFORM}-${EBCL_HV_VARIANT} \
"

# Install bootloader packages
EBCL_BOOTLOADER = "1"

# Do not copy the device tree as the system boots a HV fit image
EBCL_COPY_DEVICE_TREE = "0"

# Extract LIVM rootfs
expand_custom_root() {
    if [ -z "${IMAGE_ROOTFS}" ]; then
        bbfatal "IMAGE_ROOTFS is not set!"
    fi
    sudo rm -rf ${IMAGE_ROOTFS}/livm_root

    sudo install -dm0755 ${IMAGE_ROOTFS}/livm_root

    sudo tar --numeric-owner -C ${IMAGE_ROOTFS}/livm_root \
        -xpvf ${S}/${USER_PROVIDED_LINUX_ROOT}

}

ROOTFS_POSTPROCESS_COMMAND:append = " expand_custom_root"

do_copy_boot_files[vardeps] += "EBCL_HV_VARIANT EBCL_PLATFORM IMAGE_ROOTFS"
do_copy_boot_files:append() {
    install -Dm0644  "${IMAGE_ROOTFS}"/usr/share/fiasco/${EBCL_PLATFORM}/images/${EBCL_HV_VARIANT}/bootstrap.uimage \
        "${DEPLOYDIR}"/"${PN}"-"${MACHINE}"-bootstrap.uimage
    ln -svrf "${DEPLOYDIR}"/"${PN}"-"${MACHINE}"-bootstrap.uimage \
        "${DEPLOYDIR}"/bootstrap.uimage
}
