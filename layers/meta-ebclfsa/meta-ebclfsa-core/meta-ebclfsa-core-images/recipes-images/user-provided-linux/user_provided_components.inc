# Copyright 2026 Elektrobit. All rights reserved.

# common items, independent of the current hardware support

# common location of the files
USER_PROVIDED_LINUX_LOCATION ?= "https://artifactory.elektrobit.com/artifactory/eb_corbos_linux_product-releases-generic/bring_your_linux/initial"

# firmware information
USER_PROVIDED_ATF ?= "s32g2.fip"
USER_PROVIDED_ATF_SHA256 ?= "3b2bce98d5a59887ca0d5f976a82e36bfbe5115eddc848fde0bcc3a3158c46a5"
USER_PROVIDED_ATF_DESTINATION ?= "/usr/lib/arm-trusted-firmware-s32/${MACHINE}/fip.s32"

USER_PROVIDED_UBOOT ?= "uboot.env"
USER_PROVIDED_UBOOT_SHA256 ?= "e65a8018c38875e32ebd3b07e7bd4c85a655d580dc5f64c46e8d3b8b0327c250"
USER_PROVIDED_UBOOT_DESTINATION ?= "/boot/uboot.env"

# Linux kernel information
USER_PROVIDED_LINUX_KERNEL ?= "Image-s32g274ardb2.bin"
USER_PROVIDED_LINUX_KERNEL_SHA256 ?= "e748f313eb47e8dd09ae3db337d7c457b8061266b5b436cd7d8f510e04dbce96"

# Linux root file system
# the current handling of the file expect it to be a tar archive (possibly
# compressed).
USER_PROVIDED_LINUX_ROOT ?= "rfs-s32g274ardb2"
USER_PROVIDED_LINUX_ROOT_SHA256 ?= "b38248443e72f5951c82412dfa31696882a8f6117dfc6b9ef3b374180b9492b9"

# current hardware specific configuration items

# Device trees are expected to contain the Linux kernel boot arguments
# The command line argument from Hypervisor configuration is removed
# so that it doesn't over-ride the device tree setting.

# QEMU support
USER_PROVIDED_LINUX_DTB:ebcl-qemuarm64 ?= "user-provided-linux-qemu.dtb"
USER_PROVIDED_LINUX_DTB_SHA256:ebcl-qemuarm64 ?= "06a7533e68f76b1fd85f5c4d04ec6f5a825a5b9299f322159a09184d07f89613"

# NXP S32G2 support
USER_PROVIDED_LINUX_DTB:s32g274ardb2 ?= "user-provided-linux-s32g2.dtb"
USER_PROVIDED_LINUX_DTB_SHA256:s32g274ardb2 ?= "34f73789cb74785ed89077195e4dbf0981a5da9fcee38b29c3ae81fd94b1b7c2"

# NXP S32G3 support
# Note: the DTB is the same with the S32G2, as both are virtualized
USER_PROVIDED_LINUX_DTB:s32g399ardb3 ?= "user-provided-linux-s32g2.dtb"
USER_PROVIDED_LINUX_DTB_SHA256:s32g399ardb3 ?= "34f73789cb74785ed89077195e4dbf0981a5da9fcee38b29c3ae81fd94b1b7c2"
