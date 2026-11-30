# Copyright 2026 Elektrobit. All rights reserved.

inherit ebclfsa_hv_base
inherit ebclfsa_config_one_vm

# Use the hypervisor configuration that provides one VM:
# 1. mixed criticality Linux
# therefore the name 'one'
HVCONF = "one"

DEPENDS:append = " \
    user-provided-linux-dtb \
"

DEPENDS:remove = " eb-hv-device-trees-${MACHINE} "

SRC_URI:append = " \
    ${USER_PROVIDED_LINUX_LOCATION}/${USER_PROVIDED_LINUX_KERNEL};subdir=${P};name=custk \
"

SRC_URI[custk.sha256sum] = "${USER_PROVIDED_LINUX_KERNEL_SHA256}"

# Copy the binaries generated from the LIVM recipe
do_copy_images[vardeps] += " \
    USER_PROVIDED_LINUX_KERNEL \
    MACHINE \
"

do_copy_images() {
    # Decompress the kernel if it is gzip compressed
    VMLINUX="${B}/${USER_PROVIDED_LINUX_KERNEL}"
    # compressed image processing remains valid
    if [ "$(file --mime-type --brief "${VMLINUX}")" = "application/gzip" ]; then
        gzip -cd "${VMLINUX}" > "${S}"/livm-vmlinux
    else
        cp "${VMLINUX}" "${S}"/livm-vmlinux
    fi
}

addtask do_copy_images after do_unpack before do_dpkg_source
