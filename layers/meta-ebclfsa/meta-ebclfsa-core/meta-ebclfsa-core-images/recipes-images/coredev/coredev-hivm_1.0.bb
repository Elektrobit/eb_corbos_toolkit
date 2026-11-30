# Copyright 2026 Elektrobit. All rights reserved.

SUMMARY = "Coredev HIVM reference rootfs"
LICENSE = "CLOSED"

inherit ebclfsa_hivm_image
require coredev.inc
require coredev-rootfs.inc

# Additional HIVM-specifc config packages
IMAGE_INSTALL:append = " \
    ebclfsa-hivm-crinit-earlysetup \
    ebclfsa-hivm-fstab \
    ebclfsa-hivm-network \
"

# Add included features to rootfs
IMAGE_INSTALL:append = " \
    ${EBCLFSA_HIVM_FEATURES_CONTENT} \
"

SDK_INSTALL:append = " \
    ${EBCLFSA_HIVM_FEATURE_SDK_CONTENT} \
"

# Demo application
IMAGE_INSTALL:append = " \
    ebclfsa-hi-cflinit \
    ebclfsa-hi-demo \
"

EBCLFSA_HIVM_USE_CRINIT = "1"

# Start cflinit automatically on boot, which will then start crinit
set_init_symlink() {
    sudo ln -svrf "${IMAGE_ROOTFS}"/usr/bin/ebclfsa-cflinit \
        "${IMAGE_ROOTFS}"/init
}
ROOTFS_POSTPROCESS_COMMAND:append = " set_init_symlink"
