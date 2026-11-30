# Copyright 2026 Elektrobit. All rights reserved.

LICENSE = "CLOSED"

inherit ebclfsa_image

IMAGE_FSTYPES = "tar.zst"

# Do not use the automatically generated fstab
ROOTFS_CONFIGURE_COMMAND:remove = "image_configure_fstab"

# Remove firmware files to save space
EBCLFSA_LIVM_TRIM_FIRMWARE ??= "1"
# Add the vardep to do_rootfs_install as trim_firmware is a function, not a task
do_rootfs_install[vardeps] += "EBCLFSA_LIVM_TRIM_FIRMWARE"
trim_firmware() {
    sudo rm -rf ${IMAGE_ROOTFS}/lib/firmware/*
}
ROOTFS_POSTPROCESS_COMMAND:append = " \
    ${@ 'trim_firmware' if bb.utils.to_boolean(d.getVar('EBCLFSA_LIVM_TRIM_FIRMWARE')) else ''} \
"

# Install crinit and required additional tools if enabled
EBCLFSA_LIVM_USE_CRINIT ??= "1"
do_rootfs_install[vardeps] += "EBCLFSA_LIVM_USE_CRINIT"
IMAGE_INSTALL:append = " \
    ${@ 'crinit crinit-ctl crinit-sysv' if bb.utils.to_boolean(d.getVar('EBCLFSA_LIVM_USE_CRINIT')) else ''} \
"

# If crinit is used remove the systemd configuration
EBCLFSA_LIVM_REMOVE_SYSTEMD_FILES ??= "${EBCLFSA_LIVM_USE_CRINIT}"
# Add the vardep to do_rootfs_install as remove_systemd_config is a function, not a task
do_rootfs_install[vardeps] += "EBCLFSA_LIVM_REMOVE_SYSTEMD_FILES"
remove_systemd_config() {
    sudo rm -rf ${IMAGE_ROOTFS}/etc/systemd ${IMAGE_ROOTFS}/lib/systemd
}
ROOTFS_POSTPROCESS_COMMAND:append = " \
    ${@ 'remove_systemd_config' if bb.utils.to_boolean(d.getVar('EBCLFSA_LIVM_REMOVE_SYSTEMD_FILES')) else ''} \
"

# Remove any boot files as these are stored externally
trim_boot_files() {
    sudo rm -rf ${IMAGE_ROOTFS}/boot
}
ROOTFS_POSTPROCESS_COMMAND:append = " trim_boot_files"

# Remove unnecessary DTBs (device tree blobs) to reduce image size.
# By default all DTBs for all SoC families are installed by the kernel package.
# Set EBCLFSA_LIVM_DTBS_TO_KEEP to a space-separated list of glob patterns
# relative to the linux-image DTB directory to keep only what is needed.
# An empty EBCLFSA_LIVM_DTBS_TO_KEEP keeps all DTBs (no trimming).
EBCLFSA_LIVM_TRIM_DTBS ??= "1"
EBCLFSA_LIVM_DTBS_TO_KEEP ??= ""
do_rootfs_install[vardeps] += "EBCLFSA_LIVM_TRIM_DTBS EBCLFSA_LIVM_DTBS_TO_KEEP"
trim_dtbs() {
    dtb_dirs=$(find ${IMAGE_ROOTFS}/usr/lib/linux-image-* -maxdepth 0 -type d 2>/dev/null || true)
    for dtb_dir in ${dtb_dirs}; do
        if [ -z "${EBCLFSA_LIVM_DTBS_TO_KEEP}" ]; then
            sudo rm -rf "${dtb_dir}"
        else
            # Build a find expression that excludes the DTBs to keep
            keep_args=""
            for pattern in ${EBCLFSA_LIVM_DTBS_TO_KEEP}; do
                keep_args="${keep_args} -not -path ${dtb_dir}/${pattern}"
            done
            sudo find "${dtb_dir}" -name "*.dtb" ${keep_args} -delete
            sudo find "${dtb_dir}" -type d -empty -delete
        fi
    done
}
ROOTFS_POSTPROCESS_COMMAND:append = " \
    ${@ 'trim_dtbs' if bb.utils.to_boolean(d.getVar('EBCLFSA_LIVM_TRIM_DTBS')) else ''} \
"

# Remove documentation, man pages, locale data, and gconv modules to reduce
# image size.  These are not needed in an embedded LIVM rootfs.
EBCLFSA_LIVM_TRIM_DOCS ??= "1"
do_rootfs_install[vardeps] += "EBCLFSA_LIVM_TRIM_DOCS"
trim_docs() {
    sudo rm -rf \
        ${IMAGE_ROOTFS}/usr/share/doc \
        ${IMAGE_ROOTFS}/usr/share/man \
        ${IMAGE_ROOTFS}/usr/share/info \
        ${IMAGE_ROOTFS}/usr/share/i18n \
        ${IMAGE_ROOTFS}/usr/share/locale \
        ${IMAGE_ROOTFS}/usr/lib/*/gconv
}
ROOTFS_POSTPROCESS_COMMAND:append = " \
    ${@ 'trim_docs' if bb.utils.to_boolean(d.getVar('EBCLFSA_LIVM_TRIM_DOCS')) else ''} \
"

# Remove unnecessary kernel modules to reduce image size
EBCLFSA_LIVM_TRIM_KERNEL_MODULES ??= "1"
# Space-separated list of kernel module names to keep
EBCLFSA_LIVM_KERNEL_MODULES_TO_KEEP ??= "${KERNEL_MODULES}"
# Add the vardep to do_rootfs_install as trim_kernel_modules is a function, not a task
do_rootfs_install[vardeps] += "EBCLFSA_LIVM_KERNEL_MODULES_TO_KEEP EBCLFSA_LIVM_TRIM_KERNEL_MODULES"
trim_kernel_modules() {
    MODULES_TO_KEEP="${@' '.join(f'-not -name \"{m}.ko*\"' for m in d.getVar('EBCLFSA_LIVM_KERNEL_MODULES_TO_KEEP').split())}"

    sudo find ${IMAGE_ROOTFS}/usr/lib/modules -name "*.ko*" ${MODULES_TO_KEEP} -delete
    sudo find ${IMAGE_ROOTFS}/usr/lib/modules -type d -empty -delete
}
ROOTFS_POSTPROCESS_COMMAND:append = " \
    ${@ 'trim_kernel_modules' if bb.utils.to_boolean(d.getVar('EBCLFSA_LIVM_TRIM_KERNEL_MODULES')) else ''} \
"
# During an SDK build the kernel isn't built so don't try to trim
# kernel modules
ROOTFS_POSTPROCESS_COMMAND:remove:class-sdk = "trim_kernel_modules"

# Add user and group for elos
GROUPS += "elos"
GROUP_elos[flags] = "system"

USERS += "elos"
USER_elos[gid] = "elos"
USER_elos[shell] = "/bin/false"

# Support all machines as this is a VM
COMPATIBLE_MACHINE = ".+"

KERNEL_IMAGE_PKG = "${EBCLFSA_LIVM_KERNEL_PKG}"
