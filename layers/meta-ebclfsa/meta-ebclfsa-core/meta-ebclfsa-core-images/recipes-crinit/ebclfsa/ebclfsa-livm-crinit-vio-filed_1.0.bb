# Copyright 2026 Elektrobit. All rights reserved.

SUMMARY = "Crinit files for vio-filed"
LICENSE = "CLOSED"

inherit dpkg-raw

MAINTAINER = "Elektrobit <info@elektrobit.com>"

# nooelint: oelint.vars.bbvars.INHERIT::Variable - file moved in external layer
INHERIT += "template"

DEBIAN_DEPENDS:append = " eb-hv-${EBCL_PLATFORM}-vio-filed"
DEPENDS:append = " eb-hv-${EBCL_PLATFORM}-vio-filed"

SRC_URI = " \
    file://vio_hi_root.crinit.tmpl \
    file://vio_hi_data.crinit.tmpl \
"

TEMPLATE_FILES = " \
    vio_hi_root.crinit.tmpl \
    vio_hi_data.crinit.tmpl \
"

TEMPLATE_VARS = " \
    EBCLFSA_LIVM_HI_ROOT_DEV \
    EBCLFSA_LIVM_HI_DATA_DEV \
"

do_install() {
    install -Dm0755 -t ${D}/etc/crinit/crinit.d \
        ${WORKDIR}/vio_hi_root.crinit \
        ${WORKDIR}/vio_hi_data.crinit
}

DEBIAN_RULES_REQUIRES_ROOT = "no"
