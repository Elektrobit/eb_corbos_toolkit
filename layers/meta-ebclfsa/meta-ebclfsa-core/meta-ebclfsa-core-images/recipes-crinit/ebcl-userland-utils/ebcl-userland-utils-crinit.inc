# Copyright 2026 Elektrobit. All rights reserved.

DESCRIPTION = "crinit config file for ${BPN}"
MAINTAINER = "Elektrobit <info@elektrobit.com>"
LICENSE = "CLOSED"

inherit dpkg-raw

CRINIT_NAME = "${@ d.getVar('BPN').removesuffix('-crinit') }"

SRC_URI = "file://${CRINIT_NAME}.crinit"

do_install() {
    install -Dm0644 -t ${D}/etc/crinit/crinit.d \
        ${WORKDIR}/${CRINIT_NAME}.crinit
}

DEBIAN_RULES_REQUIRES_ROOT = "no"
