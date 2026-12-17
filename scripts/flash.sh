#!/usr/bin/env bash
# Copyright 2026 Elektrobit. All rights reserved.

set -e
set -o pipefail

# Determine script location
FULL_PATH=$(readlink -f $0)
EXEC_NAME=$(basename $FULL_PATH)
SH_DIR=${FULL_PATH%"$EXEC_NAME"}

# Source common.inc to get common variables and functions
source ${SH_DIR}/includes/common/common.inc

# Default values
DEF_DEVICE="/dev/mmcblk0"
DEF_COMPARE="yes"

# Initialized variables
DEVICE="${DEF_DEVICE}"
COMPARE="${DEF_COMPARE}"

# Uninitialized variables
IMAGE=""
IMAGE_INPUT=""
IMAGE_DISPLAY=""
IMAGE_NAME=""
IMAGE_URL_PATH=""
BMAP=""
BMAP_DISPLAY=""
USE_BMAP="no"
USE_BMAPTOOL="no"
IMAGE_COMPRESSED="no"
IMAGE_IS_REMOTE="no"
COMPRESSED_IMAGE_SIZE=""
DOWNLOAD_DIR=""

usage()
{
  cat <<USAGE
Usage:
$EXEC_NAME -i/--image <IMAGE> [OPTIONS]
Flash a local or HTTP(S) image file to an SD card (or other block device).

Tool-specific command-line options
  Option                    Help                                            Default
  -i/--image <IMAGE>        Path or HTTP(S) URL to the wic image (required)
  -d/--device <DEVICE>      Target block device                             [ $DEF_DEVICE ]
  -n/--no-compare           Skip verifying the written image against source  [ compare: $DEF_COMPARE ]

$COMMON_ARGS

If 'bmaptool' is installed, it is used when a bmap file is available and for
compressed '*.wic.zst' images. Otherwise compressed images are streamed through
zstd directly to the device.
HTTP(S) images are streamed with curl without saving an intermediate image.
Only neighboring bmap files are downloaded. Curl uses the default NETRC file.

Example:
  $EXEC_NAME -i fastdev-trixie-ebclfsa-rpi4b.wic -d /dev/mmcblk0
USAGE
}

check_dependencies()
{
    local missing=()
    for tool in dd pv wc sudo blockdev numfmt cmp lsblk umount findmnt; do
        if ! command -v "${tool}" > /dev/null 2>&1; then
            missing+=("${tool}")
        fi
    done
    if [[ "${IMAGE_IS_REMOTE}" == "yes" ]]; then
        for tool in curl mktemp; do
            if ! command -v "${tool}" > /dev/null 2>&1; then
                missing+=("${tool}")
            fi
        done
    fi
    if [[ "${IMAGE_COMPRESSED}" == "yes" ]] && ! command -v zstd > /dev/null 2>&1; then
        missing+=("zstd")
    fi
    if [[ ${#missing[@]} -gt 0 ]]; then
        echo "Error: missing required tool(s): ${missing[*]}"
        exit 1
    fi
}

check_commandline_arguments()
{
    [ -z "${IMAGE_INPUT}" ] \
        && { echo "Error: no image file specified." ; usage ; exit 1; } \
        || true

    if [[ "${IMAGE_INPUT}" =~ ^https?:// ]]; then
        IMAGE_IS_REMOTE="yes"
        IMAGE_URL_PATH="${IMAGE_INPUT%%\?*}"
        IMAGE_URL_PATH="${IMAGE_URL_PATH%%#*}"
        IMAGE_NAME="${IMAGE_URL_PATH##*/}"
        [ -n "${IMAGE_NAME}" ] \
            || { echo "Error: image URL must include a file name." ; exit 1; }
        IMAGE_DISPLAY="remote image '${IMAGE_NAME}'"
        if [[ "${IMAGE_URL_PATH}" == *.wic.zst ]]; then
            IMAGE_COMPRESSED="yes"
        fi
    else
        IMAGE="${IMAGE_INPUT}"
        IMAGE_NAME="${IMAGE_INPUT##*/}"
        IMAGE_DISPLAY="${IMAGE_INPUT}"
        [ -f "${IMAGE}" ] \
            || { echo "Error: image file '${IMAGE}' does not exist or is not a regular file." ; exit 1; }
        if [[ "${IMAGE}" == *.wic.zst ]]; then
            IMAGE_COMPRESSED="yes"
        fi
    fi

    [ -b "${DEVICE}" ] \
        || { echo "Error: target device '${DEVICE}' does not exist or is not a block device." ; exit 1; }
}

stream_remote_image()
{
    echo "Streaming ${IMAGE_DISPLAY}..." >&2
    if [[ "${IMAGE_COMPRESSED}" == "yes" ]]; then
        curl --netrc-optional --fail --location --progress-bar --show-error \
            "${IMAGE_INPUT}" | zstd -dc
    else
        curl --netrc-optional --fail --location --progress-bar --show-error "${IMAGE_INPUT}"
    fi
}

human_size()
{
    numfmt --to=iec --suffix=B "$1"
}

check_image_fits()
{
    if [[ "${IMAGE_IS_REMOTE}" == "yes" ]]; then
        if [[ "${USE_BMAP}" == "yes" ]]; then
            IMAGE_SIZE="$(sed -nE \
                's/^[[:space:]]*<ImageSize>[[:space:]]*([0-9]+)[[:space:]]*<\/ImageSize>[[:space:]]*$/\1/p' \
                "${BMAP}")"
            if [[ ! "${IMAGE_SIZE}" =~ ^[0-9]+$ ]]; then
                echo "Error: invalid image size in '${BMAP_DISPLAY}'." >&2
                exit 1
            fi
        else
            echo "Determining remote image size (no bmap available)..."
            if ! IMAGE_SIZE="$(stream_remote_image | wc -c)"; then
                echo "Error: could not determine the size of ${IMAGE_DISPLAY}." >&2
                exit 1
            fi
        fi
    elif [[ "${IMAGE_COMPRESSED}" == "yes" ]]; then
        COMPRESSED_IMAGE_SIZE="$(wc -c < "${IMAGE}")"
        IMAGE_SIZE="$(zstd -lv -- "${IMAGE}" 2>/dev/null \
            | sed -nE 's/^Decompressed Size:.*\(([0-9]+) B\)$/\1/p')"
        if [[ ! "${IMAGE_SIZE}" =~ ^[0-9]+$ ]]; then
            if ! IMAGE_SIZE="$(zstd -dc -- "${IMAGE}" | wc -c)"; then
                echo "Error: could not determine the uncompressed size of ${IMAGE_DISPLAY}." >&2
                exit 1
            fi
        fi
    else
        IMAGE_SIZE="$(wc -c < "${IMAGE}")"
    fi
    DEVICE_SIZE="$(sudo blockdev --getsize64 "${DEVICE}")"

    if [[ "${IMAGE_SIZE}" -gt "${DEVICE_SIZE}" ]]; then
        echo "Error: image ($(human_size "${IMAGE_SIZE}")) is larger than target device '${DEVICE}' ($(human_size "${DEVICE_SIZE}"))."
        exit 1
    fi
}

check_bmap()
{
    if [[ "${IMAGE_COMPRESSED}" == "yes" ]]; then
        BMAP="${IMAGE%.zst}.bmap"
        if [[ ! -f "${BMAP}" && -f "${IMAGE}.bmap" ]]; then
            BMAP="${IMAGE}.bmap"
        fi
    else
        BMAP="${IMAGE}.bmap"
    fi

    if [[ "${IMAGE_IS_REMOTE}" == "yes" ]]; then
        DOWNLOAD_DIR="$(mktemp -d)"
        trap 'rm -rf -- "${DOWNLOAD_DIR}"' EXIT
        BMAP=""
        if command -v bmaptool > /dev/null 2>&1; then
            local url_without_fragment="${IMAGE_INPUT%%#*}"
            local url_path="${url_without_fragment%%\?*}"
            local url_query=""
            local candidate
            local candidate_path
            local candidate_rc
            local -a bmap_urls=()

            if [[ "${url_without_fragment}" == *\?* ]]; then
                url_query="?${url_without_fragment#*\?}"
            fi
            if [[ "${IMAGE_COMPRESSED}" == "yes" ]]; then
                bmap_urls+=("${url_path%.zst}.bmap${url_query}")
                bmap_urls+=("${url_path}.bmap${url_query}")
            else
                bmap_urls+=("${url_path}.bmap${url_query}")
            fi

            for candidate in "${bmap_urls[@]}"; do
                candidate_path="${candidate%%\?*}"
                BMAP_DISPLAY="${candidate_path##*/}"
                BMAP="${DOWNLOAD_DIR}/${BMAP_DISPLAY}"
                if download_remote_bmap "${candidate}" "${BMAP}"; then
                    USE_BMAP="yes"
                    break
                else
                    candidate_rc=$?
                    if [[ ${candidate_rc} -ne 1 ]]; then
                        exit "${candidate_rc}"
                    fi
                    BMAP=""
                fi
            done
        fi
    elif [[ -f "${BMAP}" ]] && command -v bmaptool > /dev/null 2>&1; then
        BMAP_DISPLAY="${BMAP}"
        USE_BMAP="yes"
    fi

    if [[ "${USE_BMAP}" == "yes" ]] && command -v bmaptool > /dev/null 2>&1; then
        USE_BMAPTOOL="yes"
        echo "Using bmaptool with block map '${BMAP_DISPLAY}'."
    elif [[ "${IMAGE_COMPRESSED}" == "yes" ]] && command -v bmaptool > /dev/null 2>&1; then
        USE_BMAPTOOL="yes"
        echo "Using bmaptool without a block map for the compressed image."
    fi
}

download_remote_bmap()
{
    local url="$1"
    local destination="$2"
    local http_status

    echo "Checking neighboring bmap for ${IMAGE_DISPLAY}..." >&2
    if ! http_status=$(curl --netrc-optional --location --progress-bar --show-error \
        --output "${destination}" --write-out '%{http_code}' "${url}"); then
        rm -f -- "${destination}"
        echo "Error: failed to download the bmap for ${IMAGE_DISPLAY}." >&2
        return 2
    fi
    if [[ "${http_status}" == "404" ]]; then
        rm -f -- "${destination}"
        return 1
    fi
    if [[ ! "${http_status}" =~ ^2[0-9][0-9]$ || ! -s "${destination}" ]]; then
        rm -f -- "${destination}"
        echo "Error: invalid HTTP response downloading the bmap for ${IMAGE_DISPLAY} (${http_status})." >&2
        return 2
    fi
    return 0
}

confirm_flash()
{
    echo "About to flash:"
    if [[ "${IMAGE_IS_REMOTE}" == "yes" ]]; then
        echo "  Input  (image) : ${IMAGE_DISPLAY} ($(human_size "${IMAGE_SIZE}") uncompressed)"
    elif [[ "${IMAGE_COMPRESSED}" == "yes" ]]; then
        printf '  Input  (image) : %s (%s compressed, %s uncompressed)\n' \
            "${IMAGE_DISPLAY}" "$(human_size "${COMPRESSED_IMAGE_SIZE}")" \
            "$(human_size "${IMAGE_SIZE}")"
    else
        echo "  Input  (image) : ${IMAGE_DISPLAY} ($(human_size "${IMAGE_SIZE}"))"
    fi
    echo "  Output (device): ${DEVICE} ($(human_size "${DEVICE_SIZE}"))"
    echo
    echo "WARNING: ALL DATA ON ${DEVICE} WILL BE DESTROYED!"
    read -r -p "Proceed? [y/N] " answer
    case "${answer}" in
        [yY]|[yY][eE][sS]) ;;
        *) echo "Aborted."; exit 0 ;;
    esac
}

unmount_device()
{
    # bmaptool opens the device with O_EXCL, so the device and any mounted
    # partition must be free; dd benefits from this too to avoid a stale mount.
    local dev
    for dev in $(lsblk -nro PATH "${DEVICE}"); do
        if mountpoint -q "${dev}" 2>/dev/null || findmnt -nrS "${dev}" > /dev/null 2>&1; then
            echo "Unmounting ${dev}..."
            sudo umount "${dev}" 2>/dev/null || sudo umount -l "${dev}"
        fi
    done
    # Let udev finish any re-scan that could keep the device busy
    sudo udevadm settle 2>/dev/null || true
}

device_busy_hint()
{
    if [[ "${IMAGE_COMPRESSED}" == "yes" ]]; then
        cat >&2 <<HINT

Error: flashing failed. The compressed image may be invalid, or the device may be busy.
This script tried to unmount the device, but if you are running inside a container the
host's mounts are not visible here, so they cannot be unmounted from within.

If '${DEVICE}' is mounted on the host (e.g. auto-mounted after inserting the
card), unmount it there before flashing, for example on the host run:

  for p in ${DEVICE}*; do sudo umount "\$p" 2>/dev/null; done

Then re-run this script.
HINT
        return
    fi

    cat >&2 <<HINT

Error: could not get exclusive access to '${DEVICE}' (device is busy).
This script tried to unmount it, but if you are running inside a container the
host's mounts are not visible here, so they cannot be unmounted from within.

If '${DEVICE}' is mounted on the host (e.g. auto-mounted after inserting the
card), unmount it there before flashing, for example on the host run:

  for p in ${DEVICE}*; do sudo umount "\$p" 2>/dev/null; done

Then re-run this script.
HINT
}

flash_image()
{
    local rc=0
    if [[ "${USE_BMAPTOOL}" == "yes" ]]; then
        bold "Flashing ${IMAGE_DISPLAY} to ${DEVICE} using bmaptool..."
        if [[ "${IMAGE_IS_REMOTE}" == "yes" ]]; then
            local -a bmap_args=(--nobmap)
            if [[ "${USE_BMAP}" == "yes" ]]; then
                bmap_args=(--bmap "${BMAP}")
            fi
            stream_remote_image | (
                local copy_rc=0
                sudo bmaptool copy "${bmap_args[@]}" - "${DEVICE}" || copy_rc=$?
                # Maps may omit trailing holes; consume them to avoid a broken pipe upstream.
                cat > /dev/null
                exit "${copy_rc}"
            ) || rc=$?
        elif [[ "${USE_BMAP}" == "yes" ]]; then
            sudo bmaptool copy --bmap "${BMAP}" "${IMAGE}" "${DEVICE}" || rc=$?
        else
            sudo bmaptool copy --nobmap "${IMAGE}" "${DEVICE}" || rc=$?
        fi
    elif [[ "${IMAGE_IS_REMOTE}" == "yes" ]]; then
        bold "Flashing ${IMAGE_DISPLAY} to ${DEVICE} using dd..."
        { stream_remote_image | pv -s "${IMAGE_SIZE}" | \
            sudo dd of="${DEVICE}" bs=4M iflag=fullblock oflag=direct conv=fsync; } || rc=$?
    elif [[ "${IMAGE_COMPRESSED}" == "yes" ]]; then
        bold "Flashing ${IMAGE_DISPLAY} to ${DEVICE} using zstd streaming and dd..."
        { zstd -dc -- "${IMAGE}" | pv -s "${IMAGE_SIZE}" | \
            sudo dd of="${DEVICE}" bs=4M iflag=fullblock oflag=direct conv=fsync; } || rc=$?
    else
        bold "Flashing ${IMAGE_DISPLAY} to ${DEVICE} using dd..."
        { dd if="${IMAGE}" | pv -s "${IMAGE_SIZE}" | \
            sudo dd of="${DEVICE}" bs=4M iflag=fullblock oflag=direct conv=fsync; } || rc=$?
    fi
    if [[ ${rc} -ne 0 ]]; then
        echo "Error: flashing failed; check the transfer and device errors above." >&2
        device_busy_hint
        exit "${rc}"
    fi
    echo "Done."
}

compare_image()
{
    bold "Verifying ${DEVICE} against ${IMAGE_DISPLAY}..."
    # Drop caches so the device is read back from hardware, not from memory
    sync
    echo 3 | sudo tee /proc/sys/vm/drop_caches > /dev/null 2>&1 || true
    # Compare only the first IMAGE_SIZE bytes, since the device is usually larger
    if [[ "${IMAGE_IS_REMOTE}" == "yes" ]]; then
        if stream_remote_image | pv -s "${IMAGE_SIZE}" | \
            sudo cmp -s -n "${IMAGE_SIZE}" - "${DEVICE}"; then
            echo "Verification succeeded: ${DEVICE} matches ${IMAGE_DISPLAY}."
        else
            echo "Error: verification failed, ${DEVICE} does not match ${IMAGE_DISPLAY}."
            exit 1
        fi
    elif [[ "${IMAGE_COMPRESSED}" == "yes" ]]; then
        if zstd -dc -- "${IMAGE}" | pv -s "${IMAGE_SIZE}" | \
            sudo cmp -s -n "${IMAGE_SIZE}" - "${DEVICE}"; then
            echo "Verification succeeded: ${DEVICE} matches ${IMAGE_DISPLAY}."
        else
            echo "Error: verification failed, ${DEVICE} does not match ${IMAGE_DISPLAY}."
            exit 1
        fi
    elif pv -s "${IMAGE_SIZE}" "${IMAGE}" | \
        sudo cmp -s -n "${IMAGE_SIZE}" - "${DEVICE}"; then
        echo "Verification succeeded: ${DEVICE} matches ${IMAGE_DISPLAY}."
    else
        echo "Error: verification failed, ${DEVICE} does not match ${IMAGE_DISPLAY}."
        exit 1
    fi
}

# Check commandline arguments
while [[ $# -gt 0 ]] ; do
    key="$1"
    case $key in
    -i|--image)
    IMAGE_INPUT=$2
    shift ; shift
    ;;
    -d|--device)
    DEVICE=$2
    shift ; shift
    ;;
    -n|--no-compare)
    COMPARE="no"
    shift
    ;;
    *)
    COMMON_ARGS_CHECK_LIST="${COMMON_ARGS_CHECK_LIST} $key"
    shift
    ;;
    esac
done

# Check if leftover args belong to common arguments
check_common_args ${COMMON_ARGS_CHECK_LIST}

echo "WARNING: This script requires sudo access for several operations, and you may"
echo "be prompted to enter your password. Flashing is performed at your own risk;"
echo "all data on the target device may be permanently destroyed."

check_commandline_arguments
check_dependencies
check_bmap
check_image_fits
confirm_flash
unmount_device
flash_image

# Compare directly unless bmaptool is verifying the image with a bmap.
if [[ "${COMPARE}" == "yes" && \
    ( "${USE_BMAPTOOL}" != "yes" || "${USE_BMAP}" != "yes" ) ]]; then
    compare_image
fi
