#
# Copyright 2026 Elektrobit. All rights reserved.
#
# Machine definition for the NXP S32G platform.

DISTRO_ARCH ?= "arm64"
MACHINE_SERIAL ?= "ttyLF0"
BAUDRATE_TTY ?= "115200"

EBCL_BOOTLOADER_PACKAGES ?= " \
    arm-trusted-firmware-s32-hv \
    ebcl-u-boot-env-${MACHINE} \
"

EBCLFSA_LIVM_KERNEL_PKG = "linux-image-ebclfsa-livm-s32g"
# Use the default kernel for the HIVM

# Modules needed at boot-time
KERNEL_MODULES:append = " \
    dwmac-s32 \
    stmmac-platform \
    pfeng \
"

# Partition layout of the two-VM image: p1 boot, p2 LIVM root, p3 FIP (read by BL2), p4 extended,
# p5 LIVM data, p6 HIVM root, p7 HIVM data
EBCLFSA_LIVM_DEV = "mmcblk0p2"
EBCLFSA_LIVM_HI_ROOT_DEV = "mmcblk0p6"
EBCLFSA_LIVM_HI_DATA_DEV = "mmcblk0p7"

BSP_LAYERDIR := "${LAYERDIR_meta-ebclfsa-core-bsp-s32}"
