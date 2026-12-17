# Copyright 2026 Elektrobit. All rights reserved.

inherit ebcl_uboot_env

COMPATIBLE_MACHINE = "rpi4b"
FILESEXTRAPATHS:prepend := "${THISDIR}/files/${MACHINE}:"
UBOOT_ENV_SIZE = "16384"
