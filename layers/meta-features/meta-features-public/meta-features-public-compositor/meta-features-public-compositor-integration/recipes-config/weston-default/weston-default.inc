# Copyright 2026 Elektrobit. All rights reserved.

SUMMARY = "Default weston configuration for ${MACHINE}"
LICENSE = "CLOSED"

inherit dpkg-raw

MAINTAINER = "Elektrobit <info@elektrobit.com>"

DEBIAN_DEPENDS = "weston"

SRC_URI = "file://weston.ini"

do_install() {
    install -Dm0644 ${WORKDIR}/weston.ini ${D}/etc/xdg/weston/weston.ini
}

DEBIAN_RULES_REQUIRES_ROOT = "no"
