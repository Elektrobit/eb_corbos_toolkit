# Copyright 2026 Elektrobit. All rights reserved.

DESCRIPTION = "Custom user-provided u-boot environment"
LICENSE = "CLOSED"

inherit dpkg-raw
require user-provided-linux.inc

MAINTAINER = "Elektrobit <info@elektrobit.com>"

SRC_URI = " \
    ${USER_PROVIDED_LINUX_LOCATION}/${USER_PROVIDED_UBOOT};name=custdt;downloadfilename=${USER_PROVIDED_UBOOT}_${PV} \
"
SRC_URI[custdt.sha256sum] = "${USER_PROVIDED_UBOOT_SHA256}"

do_install(){
    # copy the user-provided u-boot env
    install -m0755 -D -T ${WORKDIR}/${USER_PROVIDED_UBOOT}_${PV} ${D}${USER_PROVIDED_UBOOT_DESTINATION}
}

DEBIAN_RULES_REQUIRES_ROOT = "no"
