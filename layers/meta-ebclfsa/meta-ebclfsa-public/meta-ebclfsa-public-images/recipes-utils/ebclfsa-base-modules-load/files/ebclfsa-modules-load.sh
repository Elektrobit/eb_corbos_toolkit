#!/bin/sh -u
# Copyright 2026 Elektrobit. All rights reserved.

# Minimal replacement for systemd-modules-load. Loads the kernel modules listed
# in modules-load.d(5) style configuration files:
#   - files are named *.conf and contain one module name per line
#   - empty lines and lines starting with '#' or ';' are ignored
#   - a file in a higher priority directory masks a file of the same name in a
#     lower priority one; a symlink to /dev/null masks the file entirely
#   - directory priority: /etc, /run, /usr/local/lib, /usr/lib, /lib
#
# Module names given as arguments are loaded in addition to the configured ones.
# MODULES_LOAD_DIRS and MODPROBE can be used to override the defaults.

MODULES_LOAD_DIRS="${MODULES_LOAD_DIRS:-/etc/modules-load.d /run/modules-load.d /usr/local/lib/modules-load.d /usr/lib/modules-load.d /lib/modules-load.d /etc/modules}"
MODPROBE="${MODPROBE:-modprobe}"

load_module() {
    if ! "${MODPROBE}" -abq -- "$1"; then
        echo "Failed to load module '$1'" >&2
    fi
}

load_file() {
    file="$1"
    while IFS= read -r line || [ -n "${line}" ]; do
        # strip leading and trailing whitespace
        line="${line#"${line%%[![:space:]]*}"}"
        line="${line%"${line##*[![:space:]]}"}"
        case "${line}" in
            ''|'#'*|';'*) continue ;;
        esac
        load_module "${line}"
    done < "${file}"
}

# Collect the configuration files, honoring the masking rules. The seen list
# holds the file names already handled, delimited by newlines.
seen='
'
files=''
for dir in ${MODULES_LOAD_DIRS}; do
    [ -d "${dir}" ] || continue
    for path in "${dir}"/*.conf; do
        [ -e "${path}" ] || [ -L "${path}" ] || continue
        name="${path##*/}"
        case "${seen}" in
            *"
${name}
"*) continue ;;
        esac
        seen="${seen}${name}
"
        # a symlink to /dev/null masks the file in all lower priority dirs
        [ "$(readlink -f "${path}")" = "/dev/null" ] && continue
        [ -f "${path}" ] || continue
        files="${files}${path}
"
    done
done

# Process the files in lexicographic order of their file name, like systemd.
sorted=$(printf '%s' "${files}" | while IFS= read -r path; do
    printf '%s\t%s\n' "${path##*/}" "${path}"
done | LC_ALL=C sort | cut -f2-)

oldifs="${IFS}"
IFS='
'
for path in ${sorted}; do
    IFS="${oldifs}"
    load_file "${path}"
    IFS='
'
done
IFS="${oldifs}"

for module in "$@"; do
    load_module "${module}"
done

# Always succeed: a failing task would keep dependent tasks from starting.
exit 0
