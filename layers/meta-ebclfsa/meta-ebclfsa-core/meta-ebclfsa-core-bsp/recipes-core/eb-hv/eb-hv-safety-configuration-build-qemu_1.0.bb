#
# Copyright 2026 Elektrobit. All rights reserved.
#

DESCRIPTION = "This recipe builds EBHV safety configurations defined by SRC_URI for qemu"

inherit eb_hv_safety_configuration_build

COMPATIBLE_MACHINE = "ebcl-qemuarm64"

PROVIDES = "eb-hv-safety-configurations-build-qemu"

EBHV_PLATFORM_VARIANT = ""
EBHV_PLATFORM_TYPE = "arm_virt"

# Optional: Place own configuration files in ${THISDIR}/eb-hv-safety-configuration-build-qemu to overwrite the default configuration
FILESEXTRAPATHS:prepend := "${THISDIR}/eb-hv-safety-configuration-build-qemu:"

SRC_URI += "\
    file://safehm_config_lisa.cc;subdir=${P}/debian/user_configs \
    file://safehm_config_ml.cc;subdir=${P}/debian/user_configs \
    file://safehm_config_ml_lisa.cc;subdir=${P}/debian/user_configs \
    file://salt_config_lisa.cc;subdir=${P}/debian/user_configs \
    file://salt_config_lisa_noml.cc;subdir=${P}/debian/user_configs \
"
