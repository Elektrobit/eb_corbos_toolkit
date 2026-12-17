#!/bin/sh -eu
# Copyright 2026 Elektrobit. All rights reserved.

# Generate SSH host keys if they have not already been generated. This is based
# off the postinst script from the openssh-server package.

create_key() {
    msg="$1"
    shift
    file="$1"
    shift

    if [ ! -f "${file}.pub" ] ; then
        printf %s "${msg}"
        rm -f "${file}"
        ssh-keygen -q -f "${file}" -N '' "$@"
        echo
        if command -v restorecon >/dev/null 2>&1; then
            restorecon "${file}" "${file}.pub"
        fi
        ssh-keygen -l -f "${file}.pub"
    fi
}

# The generated key types can be restricted, e.g. in test images, by setting
# SSH_HOST_KEY_TYPES in /etc/default/ebclfsa-openssh-server-host-keys. sshd must
# then be configured with matching HostKey entries.
SSH_HOST_KEY_TYPES="rsa ecdsa ed25519"
if [ -r /etc/default/ebclfsa-openssh-server-host-keys ]; then
    . /etc/default/ebclfsa-openssh-server-host-keys
fi

for type in ${SSH_HOST_KEY_TYPES}; do
    case "${type}" in
        rsa|ecdsa|ed25519) ;;
        *)
            echo "Unsupported SSH host key type: ${type}" >&2
            exit 1
            ;;
    esac
    name=$(echo "${type}" | tr '[:lower:]' '[:upper:]')
    create_key "Creating SSH2 ${name} key; this may take some time ..." \
        "/etc/ssh/ssh_host_${type}_key" -t "${type}"
done
