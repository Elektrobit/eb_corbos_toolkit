# Copyright 2026 Elektrobit. All rights reserved.

SUMMARY = "Coredev LIVM reference rootfs"
LICENSE = "CLOSED"

inherit ebclfsa_livm_image
require coredev.inc
require coredev-rootfs.inc

# Default values for qemu environment
EBCLFSA_COREDEV_LIVM_FSTAB_CONFIG ?= "ebclfsa-livm-fstab"
EBCLFSA_COREDEV_LIVM_NETWORK_CONFIG ?= "ebclfsa-livm-network"

# Currently set by ebclfsa_livm_image
# KERNEL_IMAGE_PKG = "${EBCLFSA_LIVM_KERNEL_PKG}"

# Additional userland image packages (beyond common base)
IMAGE_INSTALL:append = " \
    eb-hv-${EBCL_PLATFORM}-vio-filed \
"

# Additional LIVM-specifc config packages
IMAGE_INSTALL:append = " \
    ebclfsa-livm-crinit-earlysetup \
    ebclfsa-livm-crinit-vio-filed \
"

# Add included features to rootfs
IMAGE_INSTALL:append = " \
    ${EBCLFSA_LIVM_FEATURES_CONTENT} \
"

SDK_INSTALL:append = " \
    ${EBCLFSA_LIVM_FEATURE_SDK_CONTENT} \
"

# BSP-specific packages
IMAGE_INSTALL:append = " \
    ${EBCLFSA_COREDEV_LIVM_FSTAB_CONFIG} \
    ${EBCLFSA_COREDEV_LIVM_NETWORK_CONFIG} \
"

# Demo application
IMAGE_INSTALL:append = " \
    ebclfsa-li-demo \
"
