# Copyright 2026 Elektrobit. All rights reserved.

DESCRIPTION = "Script for running a sanity test against the various userland-utils tools"
LICENSE = "CLOSED"

inherit dpkg-raw

MAINTAINER = "Elektrobit <info@elektrobit.com>"

SRC_URI:append = " \
    file://${BPN} \
"

do_install(){
    install -Dm0755 "${WORKDIR}"/"${BPN}" -t "${D}"/usr/bin
}

DEBIAN_DEPENDS = " \
    \${misc:Depends}, \
    ebcl-li-ut-client, \
    procps, \
"

DEBIAN_RULES_REQUIRES_ROOT = "no"
