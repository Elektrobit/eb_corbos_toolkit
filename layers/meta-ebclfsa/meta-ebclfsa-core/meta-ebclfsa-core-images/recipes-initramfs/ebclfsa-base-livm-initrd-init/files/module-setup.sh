#!/bin/bash
# Copyright 2026 Elektrobit. All rights reserved.

check() {
    require_binaries livm-init modprobe || return 1

    return 0
}

depends() {
    echo busybox

    return 0
}

install() {
    inst_binary livm-init

    ln -svrf ${initdir}/usr/bin/livm-init ${initdir}/init

    # Remove modprobe link installed by the busybox module and replace it with
    # the real modprobe binary in order to support compressed modules.

    unlink ${initdir}/usr/sbin/modprobe
    inst_binary modprobe

    return 0
}
