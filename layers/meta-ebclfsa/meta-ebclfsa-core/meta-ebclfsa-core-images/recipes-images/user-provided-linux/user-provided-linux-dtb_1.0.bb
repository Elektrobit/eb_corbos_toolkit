# Copyright 2026 Elektrobit. All rights reserved.

DESCRIPTION = "Custom user-provided devicetree"
LICENSE = "CLOSED"

inherit dpkg-raw
require user-provided-linux.inc

MAINTAINER = "Elektrobit <info@elektrobit.com>"

DEBIAN_PROVIDES = "eb-hv-device-trees-${MACHINE}"

SRC_URI = " \
    ${USER_PROVIDED_LINUX_LOCATION}/${USER_PROVIDED_LINUX_DTB};name=custdt;downloadfilename=${USER_PROVIDED_LINUX_DTB}_${PV} \
"
SRC_URI[custdt.sha256sum] = "${USER_PROVIDED_LINUX_DTB_SHA256}"

do_install(){
    # copy the user-provided DTB file
    install -m0755 -D -T ${WORKDIR}/${USER_PROVIDED_LINUX_DTB}_${PV} ${D}/boot/virt-livm.dtb
}

DEBIAN_RULES_REQUIRES_ROOT = "no"
