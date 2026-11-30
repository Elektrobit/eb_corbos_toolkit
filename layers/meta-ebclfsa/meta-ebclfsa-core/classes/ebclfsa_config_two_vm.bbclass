# Copyright 2026 Elektrobit. All rights reserved.

EBCL_IMAGE_NAME ??= "coredev"
EBCL_HV_POSSIBLE_VARIANTS = "ml noml"
EBCL_HV_VARIANT ??= "ml"
EBCL_HIVM_ROOTFS ??= "${EBCL_IMAGE_NAME}-hivm"
EBCL_LIVM_ROOTFS ??= "${EBCL_IMAGE_NAME}-livm"
EBCL_HV ??= "${EBCL_IMAGE_NAME}-hv"
EBCL_LIVM_INITRD ??= "${EBCL_LIVM_ROOTFS}-initrd"

python() {
    if d.getVar('EBCL_HV_VARIANT') not in d.getVar('EBCL_HV_POSSIBLE_VARIANTS').split():
        bb.fatal('EBCL_HV_VARIANT must be set to one of: ' + d.getVar('EBCL_HV_POSSIBLE_VARIANTS').strip())
}
