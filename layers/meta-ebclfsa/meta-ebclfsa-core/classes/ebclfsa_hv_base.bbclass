# Copyright 2026 Elektrobit. All rights reserved.

LICENSE = "CLOSED"

inherit dpkg
# nooelint: oelint.vars.bbvars.INHERIT::Variable - file moved in external layer
INHERIT += "template"

# Make the work directory and the sstate manifests machine-specific. These
# properties were copied from image.bbclass.
WORKDIR = "${TMPDIR}/work/${DISTRO}-${DISTRO_ARCH}/${PN}-${MACHINE}/${PV}-${PR}"
SSTATE_MANIFESTS = "${TMPDIR}/sstate-control/${MACHINE}-${DISTRO}-${DISTRO_ARCH}"

DEPENDS:append = " \
    eb-hv-${EBCL_PLATFORM} \
    eb-hv-${EBCL_PLATFORM}-tools \
    eb-hv-${EBCL_PLATFORM}-${EBCL_HV_VARIANT}-config-extension \
    ebcl-hypervisor-configurator \
    eb-hv-safety-configuration-build-${EBCL_PLATFORM} \
    perl \
"

PROVIDES = " \
    ${PN}-${EBCL_PLATFORM}-${EBCL_HV_VARIANT} \
"

# Common include location for debian packaging and qemu configuration files
FILESEXTRAPATHS:prepend := "${LAYERDIR_meta-ebclfsa-core}/common/ebclfsa_hv:"
# BSP-specific configuration files
FILESEXTRAPATHS:prepend := "${@(d.getVar('BSP_LAYERDIR') + '/common/ebclfsa_hv:') if d.getVar('BSP_LAYERDIR') else ''}"

SRC_URI = " \
    file://debian/changelog.tmpl;subdir=${P} \
    file://debian/control.tmpl;subdir=${P} \
    file://debian/rules.tmpl;subdir=${P} \
    file://debian/source/format;subdir=${P} \
    file://common/ebclfsa-shm.yaml;subdir=${P} \
    file://${EBCL_PLATFORM}/hv-${EBCL_PLATFORM}.yaml;subdir=${P} \
    file://${EBCL_PLATFORM}/hv-${HVCONF}-${EBCL_PLATFORM}.yaml;subdir=${P} \
"

TEMPLATE_FILES:append = " \
    ${P}/debian/changelog.tmpl \
    ${P}/debian/control.tmpl \
    ${P}/debian/rules.tmpl \
"

TEMPLATE_VARS:append = " \
    EBCL_PLATFORM \
    EBCL_HV_VARIANT \
    HVCONF \
    MACHINE \
"

# Let Isar know this package can be build natively
DPKG_ARCH = "all"
