# Copyright 2026 Elektrobit. All rights reserved.

SUMMARY = "Default machine-id for systems without systemd"
LICENSE = "CLOSED"

inherit dpkg-raw

MAINTAINER = "Elektrobit <info@elektrobit.com>"

SRC_URI = " \
    file://machine-id \
"

# Do not install to /etc: postinst writes the file to avoid conffile registration.
# dh auto-conffile detection (compat 13) marks any /etc file as a conffile,
# causing dpkg to prompt interactively when /etc/machine-id already exists.
do_install() {
    :
}

DEBIAN_RULES_REQUIRES_ROOT = "no"

do_prepare_build:append() {
    printf '%s\n' '#!/bin/sh' 'set -e' \
        "printf 'uninitialized\\\n' > /etc/machine-id" \
        'chmod 0444 /etc/machine-id' \
        > ${S}/debian/${PN}.postinst
    chmod 755 ${S}/debian/${PN}.postinst
}
