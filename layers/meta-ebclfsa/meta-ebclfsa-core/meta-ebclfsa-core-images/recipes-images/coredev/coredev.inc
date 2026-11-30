# Copyright 2026 Elektrobit. All rights reserved.

EBCL_IMAGE_NAME = "coredev"

# Include BSP-specific image configuration if available
# (keep the next line empty - there is a bug in oelint that requires this)

# nooelint: oelint.file.requireinclude oelint.file.includenotfound
include recipes-images/coredev/coredev-bsp.inc

# Default values for qemu environment
EBCLFSA_COREDEV_COMPATIBLE_MACHINE ?= "ebcl-qemuarm64"

COMPATIBLE_MACHINE = "${EBCLFSA_COREDEV_COMPATIBLE_MACHINE}"
