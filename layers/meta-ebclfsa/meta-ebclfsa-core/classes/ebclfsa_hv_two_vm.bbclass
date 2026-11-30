# Copyright 2026 Elektrobit. All rights reserved.

inherit ebclfsa_hv_base
inherit ebclfsa_config_two_vm

# Use the hypervisor configuration that provides two VMs:
# 1. low integrity Linux (LIVM)
# 2. high integrity VM (HIVM)
# therefore the name 'base'
HVCONF = "base"

DEPENDS:append = " \
    eb-hv-device-trees-${MACHINE} \
"

# Copy the binaries generated from the LIVM and HIVM recipes.
# Depend on the individual deploying tasks instead of do_build, so that image
# tasks unrelated to these binaries stay out of the signature of this recipe.
do_copy_images[depends] += " \
    ${EBCL_LIVM_ROOTFS}:do_copy_boot_files \
    ${EBCL_HIVM_ROOTFS}:do_copy_boot_files \
    ${EBCL_LIVM_INITRD}:do_generate_initramfs \
"
do_copy_images[vardeps] += " \
    DEPLOY_DIR_IMAGE \
    DISTRO \
    EBCL_HIVM_ROOTFS \
    EBCL_LIVM_INITRD \
    EBCL_LIVM_ROOTFS \
    MACHINE \
"
do_copy_images() {
    # Decompress the kernel if it is gzip compressed
    VMLINUX="${DEPLOY_DIR_IMAGE}/${EBCL_LIVM_ROOTFS}-${DISTRO}-${MACHINE}-vmlinux"
    if [ "$(file --mime-type --brief "${VMLINUX}")" = "application/gzip" ]; then
        gzip -cd "${VMLINUX}" > "${S}"/livm-vmlinux
    else
        cp "${VMLINUX}" "${S}"/livm-vmlinux
    fi

    install -Dm0644 ${DEPLOY_DIR_IMAGE}/${EBCL_LIVM_INITRD}-${DISTRO}-${MACHINE}-initrd.img \
        ${S}/livm-initrd.img

    install -Dm0644 ${DEPLOY_DIR_IMAGE}/${EBCL_HIVM_ROOTFS}-${DISTRO}-${MACHINE}-vmlinux \
        ${S}/hivm-vmlinux
}

addtask do_copy_images before do_dpkg_source
