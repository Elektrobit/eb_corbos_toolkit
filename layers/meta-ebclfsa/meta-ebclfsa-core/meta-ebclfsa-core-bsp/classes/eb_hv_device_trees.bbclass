# Copyright 2026 Elektrobit. All rights reserved.

inherit dpkg
# nooelint: oelint.vars.bbvars.INHERIT::Variable - file moved in external layer
INHERIT += "template"

DEPENDS:append = " \
    device-tree-compiler \
"

PROVIDES = "eb-hv-device-trees"

FILESEXTRAPATHS:append := "${LAYERDIR_meta-ebclfsa-core-bsp}/common/eb_hv_device_trees"

SRC_URI = " \
    file://debian/changelog.tmpl;subdir=${P} \
    file://debian/control.tmpl;subdir=${P} \
    file://debian/copyright;subdir=${P} \
    file://debian/rules.tmpl;subdir=${P} \
    file://debian/source/format;subdir=${P} \
    file://shm-base.dtsi;subdir=${P} \
    file://shm-hivm.dtsi;subdir=${P} \
    file://virt-common.dtsi;subdir=${P} \
    file://virt-hivm.dts;subdir=${P} \
    file://virt-livm-common.dtsi;subdir=${P} \
    file://virt-livm.dts;subdir=${P} \
"

TEMPLATE_FILES = " \
    ${P}/debian/control.tmpl \
    ${P}/debian/changelog.tmpl \
    ${P}/debian/rules.tmpl \
"
