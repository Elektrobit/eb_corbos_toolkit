# Copyright 2026 Elektrobit. All rights reserved.

# Common initrd configuration for all two VM images.
# Provides the standard ${ECLFSA_LIVM_INITRD_INIT} dracut module setup.

ECLFSA_LIVM_INITRD_INIT ?= "ebclfsa-base-livm-initrd-init"

inherit ebclfsa_livm_initrd_image

ROOTFS_PACKAGES:append = " \
    ${ECLFSA_LIVM_INITRD_INIT} \
"

DEPENDS:append = " \
    ${ECLFSA_LIVM_INITRD_INIT} \
"

DRACUT_MODULES = " \
    ${ECLFSA_LIVM_INITRD_INIT} \
"
