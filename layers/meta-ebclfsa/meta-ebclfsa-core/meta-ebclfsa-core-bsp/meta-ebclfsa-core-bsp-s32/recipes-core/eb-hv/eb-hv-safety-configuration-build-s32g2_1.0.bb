#
# Copyright 2026 Elektrobit. All rights reserved.
#

DESCRIPTION = "This recipe builds EBHV safety configurations defined by SRC_URI for s32g2"

inherit eb_hv_safety_configuration_build

COMPATIBLE_MACHINE = "s32g274ardb2"

PROVIDES = "eb-hv-safety-configurations-build-s32g2"

EBHV_PLATFORM_VARIANT = "s32g2"
EBHV_PLATFORM_TYPE = "s32g"

# Optional: Place own configuration files in ${THISDIR}/eb-hv-safety-configuration-build-s32g2 to overwrite the default configuration
FILESEXTRAPATHS:prepend := "${THISDIR}/eb-hv-safety-configuration-build-s32g2:"

SRC_URI += "\
    file://safehm_config_lisa.cc;subdir=${P}/debian/user_configs \
    file://safehm_config_ml.cc;subdir=${P}/debian/user_configs \
    file://safehm_config_ml_lisa.cc;subdir=${P}/debian/user_configs \
    file://salt_config_lisa.cc;subdir=${P}/debian/user_configs \
    file://salt_config_lisa_noml.cc;subdir=${P}/debian/user_configs \
"
