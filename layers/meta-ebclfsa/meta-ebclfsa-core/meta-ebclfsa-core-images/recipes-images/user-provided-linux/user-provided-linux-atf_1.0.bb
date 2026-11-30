# Copyright 2026 Elektrobit. All rights reserved.

DESCRIPTION = "Custom user-provided ARM trusted firmware"
LICENSE = "CLOSED"

inherit dpkg-raw
require user-provided-linux.inc

MAINTAINER = "Elektrobit <info@elektrobit.com>"

SRC_URI = " \
    ${USER_PROVIDED_LINUX_LOCATION}/${USER_PROVIDED_ATF};name=atf;downloadfilename=${USER_PROVIDED_ATF}_${PV} \
"
SRC_URI[custdt.sha256sum] = "${USER_PROVIDED_ATF_SHA256}"

do_install(){
    # copy the user-provided ATF file
    install -m0755 -D -T ${WORKDIR}/${USER_PROVIDED_ATF}_${PV} ${D}${USER_PROVIDED_ATF_DESTINATION}
}

DEBIAN_RULES_REQUIRES_ROOT = "no"
