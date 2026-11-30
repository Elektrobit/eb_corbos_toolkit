# Copyright 2026 Elektrobit. All rights reserved.

EBCL_IMAGE_NAME ??= "user-provided-linux"
EBCL_HV_POSSIBLE_VARIANTS = "ml noml"
EBCL_HV_VARIANT ??= "ml"
EBCL_HV ??= "user-provided-linux-hv"
# the NXP's build (bsp39) doesn't produce an initrd image, so disable it for now
#EBCL_LIVM_INITRD ??= "${EBCL_LIVM_ROOTFS}-initrd"

python() {
    if d.getVar('EBCL_HV_VARIANT') not in d.getVar('EBCL_HV_POSSIBLE_VARIANTS').split():
        bb.fatal('EBCL_HV_VARIANT must be set to one of: ' + d.getVar('EBCL_HV_POSSIBLE_VARIANTS').strip())
}

