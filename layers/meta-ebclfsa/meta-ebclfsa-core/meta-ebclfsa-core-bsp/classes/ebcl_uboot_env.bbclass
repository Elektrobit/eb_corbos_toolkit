# Copyright 2026 Elektrobit. All rights reserved.

SUMMARY = "U-Boot environment for ${MACHINE}"
LICENSE = "CLOSED"

inherit dpkg
# nooelint: oelint.vars.bbvars.INHERIT::Variable - file moved in external layer
INHERIT += "template"

DEPENDS:append = " \
    u-boot-tools \
"

FILESEXTRAPATHS:prepend := "${LAYERDIR_meta-ebclfsa-core-bsp}/common/ebcl_uboot_env"

SRC_URI = " \
    file://debian/changelog.tmpl;subdir=${P} \
    file://debian/control.tmpl;subdir=${P} \
    file://debian/copyright;subdir=${P} \
    file://debian/rules.tmpl;subdir=${P} \
    file://debian/source/format;subdir=${P} \
    file://uboot.env.in;subdir=${P} \
"

TEMPLATE_FILES = " \
    ${P}/debian/control.tmpl \
    ${P}/debian/changelog.tmpl \
    ${P}/debian/rules.tmpl \
"

do_deploy[dirs] = "${DEPLOY_DIR_IMAGE}"
do_deploy() {
    dpkg --fsys-tarfile ${WORKDIR}/${BPN}_*.deb | \
        tar xOf - ./boot/uboot.env \
        > "${DEPLOY_DIR_IMAGE}/uboot.env"
}
addtask deploy before do_deploy_deb after do_dpkg_build
