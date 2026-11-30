# Copyright 2026 Elektrobit. All rights reserved.

SUMMARY = "Core development image"
DESCRIPTION = "Complete bootable two VM EBcLfSA image containing bootloader components, hypervisor, and Linux images for development purpose"

inherit ebclfsa_image_two_vm
require coredev.inc
