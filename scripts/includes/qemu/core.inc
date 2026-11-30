# Copyright 2026 Elektrobit. All rights reserved.

SUPPORTED_TARGETS+=(coredev)
SUPPORTED_TARGETS+=(mycoredev)
SUPPORTED_TARGETS+=(user-provided-linux)
SUPPORTED_TARGETS+=(myuser-provided-linux)

CONFIGURE_CMD=`cat <<EOF
${CONFIGURE_CMD}
    case "\\\${TARGET}" in
        coredev|mycoredev)
        KERNEL="\\\${DEPLOY_DIR}/\\\${TARGET}-ebcl-qemuarm64-bootstrap.uimage"
        # Forward SSH ports for both LIVM and HIVM
        NETWORK_ARGS="\\\${NETWORK_ARGS},hostfwd=tcp::10022-:22,hostfwd=tcp::3333-:3333,hostfwd=tcp::20022-192.168.7.100:22,hostfwd=tcp::3334-192.168.7.100:3334"
        ;;
        user-provided-linux|myuser-provided-linux)
        KERNEL="\\\${DEPLOY_DIR}/\\\${TARGET}-ebcl-qemuarm64-bootstrap.uimage"
        # Forward SSH ports to the VM
        NETWORK_ARGS="\\\${NETWORK_ARGS},hostfwd=tcp::10022-:22,hostfwd=tcp::20022-192.168.7.100:22"
        ;;
    esac
EOF
`
