# Copyright 2026 Elektrobit. All rights reserved.

SUMMARY = "Shell script loading kernel modules listed in modules-load.d style config files"
LICENSE = "CLOSED"

inherit dpkg-raw

MAINTAINER = "Elektrobit <info@elektrobit.com>"

DEPENDS:append = " \
    kmod \
"

DEBIAN_DEPENDS:append = " , ${@ ', '.join(d.getVar('DEPENDS').split()) }"

SRC_URI = " \
    file://ebclfsa-modules-load.sh \
"

do_install(){
    install -dm0755 ${D}/etc/modules-load.d
    install -Dm0755 -t ${D}/usr/sbin ${WORKDIR}/ebclfsa-modules-load.sh
}

DEBIAN_RULES_REQUIRES_ROOT = "no"
