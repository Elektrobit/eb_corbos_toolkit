# Copyright 2026 Elektrobit. All rights reserved.

SUMMARY = "User-provided Linux single VM image"
DESCRIPTION = "Complete bootable user-provided Linux image containing bootloader components, hypervisor running one (mixed criticality) Linux virtual machine"

EBCL_BOOTLOADER_PACKAGES = " \
    user-provided-linux-atf \
    user-provided-linux-u-boot-env \
"

inherit ebclfsa_image_one_vm
require user-provided-linux.inc
