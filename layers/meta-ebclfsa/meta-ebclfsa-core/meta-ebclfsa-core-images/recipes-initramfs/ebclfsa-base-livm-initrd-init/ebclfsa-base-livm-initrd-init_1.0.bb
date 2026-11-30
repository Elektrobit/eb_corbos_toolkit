# Copyright 2026 Elektrobit. All rights reserved.

SUMMARY = "Init script for LIVM initrds"
LICENSE = "CLOSED"

inherit dpkg-raw
# nooelint: oelint.vars.bbvars.INHERIT::Variable - file moved in external layer
INHERIT += "template"

MAINTAINER = "Elektrobit <info@elektrobit.com>"

DEPENDS:append = " \
    kmod \
"

SRC_URI = " \
    file://init.sh.tmpl \
    file://module-setup.sh \
"

do_install() {
    install -Dm0755 ${WORKDIR}/init.sh ${D}/usr/bin/livm-init
    install -Dm0755 ${WORKDIR}/module-setup.sh \
        ${D}/usr/lib/dracut/modules.d/60ebclfsa-base-livm-initrd-init/module-setup.sh
}

TEMPLATE_FILES = " \
    init.sh.tmpl \
"

TEMPLATE_VARS:append = " \
    EBCLFSA_LIVM_DEV \
    KERNEL_MODULES \
"

DEBIAN_RULES_REQUIRES_ROOT = "no"
