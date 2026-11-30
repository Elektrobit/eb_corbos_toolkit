# Copyright 2026 Elektrobit. All rights reserved.

EBCL_IMAGE_NAME = "user-provided-linux"
USER_PROVIDED_LINUX_COMPATIBLE_MACHINE ?= "^(ebcl-qemuarm64|s32g274ardb2|s32g399ardb3)$"
COMPATIBLE_MACHINE = "${USER_PROVIDED_LINUX_COMPATIBLE_MACHINE}"

require user_provided_components.inc
