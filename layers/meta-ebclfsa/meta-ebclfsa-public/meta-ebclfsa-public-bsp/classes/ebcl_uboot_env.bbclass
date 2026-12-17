# Copyright 2026 Elektrobit. All rights reserved.

SUMMARY = "U-Boot environment for ${MACHINE}"
LICENSE = "CLOSED"
UBOOT_ENV_SIZE ?= "8192"

inherit dpkg
# nooelint: oelint.vars.bbvars.INHERIT::Variable - file moved in external layer
INHERIT += "template"

DEPENDS:append = " \
    u-boot-tools \
"

FILESEXTRAPATHS:prepend := "${LAYERDIR_meta-ebclfsa-public-bsp}/common/ebcl_uboot_env:"

SRC_URI = " \
    file://debian/changelog.tmpl;subdir=${P} \
    file://debian/control.tmpl;subdir=${P} \
    file://debian/copyright;subdir=${P} \
    file://debian/rules.tmpl;subdir=${P} \
    file://debian/source/format;subdir=${P} \
    file://uboot.env.in.tmpl;subdir=${P} \
"

TEMPLATE_FILES = " \
    ${P}/debian/control.tmpl \
    ${P}/debian/changelog.tmpl \
    ${P}/debian/rules.tmpl \
    ${P}/uboot.env.in.tmpl \
"

TEMPLATE_VARS:append = " UBOOT_ENV_SIZE MACHINE_SERIAL BAUDRATE_TTY EBCLFSA_LIVM_DEV EBCL_KERNEL_FILE"

do_deploy[dirs] = "${DEPLOY_DIR_IMAGE}"
do_deploy() {
    dpkg --fsys-tarfile ${WORKDIR}/${BPN}_*.deb | \
        tar xOf - ./boot/uboot.env \
        > "${DEPLOY_DIR_IMAGE}/uboot.env"
}
addtask deploy before do_deploy_deb after do_dpkg_build
