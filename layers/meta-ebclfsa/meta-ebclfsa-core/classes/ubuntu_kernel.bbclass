# Copyright 2026 Elektrobit. All rights reserved.

# Note: this uses the ISAR kernel packaging scripts, rather than the standard Ubuntu ones. The
# resulting packages will differ to those from a standard Ubuntu kernel build.

inherit linux-kernel

DEPENDS:append = " \
    bc \
    binutils \
    bison \
    cpio \
    dwarves \
    flex \
    git \
    kmod \
    libelf-dev \
    libncurses-dev \
    libssl-dev \
    linux-base \
    rsync \
    pahole \
"

KBUILD_DEPENDS:append = " pahole,"

# Remove initramfs-tools from the dependencies as we use dracut
KERNEL_DEBIAN_DEPENDS := "${@ d.getVar('KERNEL_DEBIAN_DEPENDS').replace('initramfs-tools | linux-initramfs-tool | dracut,','') }"

# These package names conflict when multiple packages are created using the linux-custom recipe.
# Disable them for now until a solution is found.
RECIPE_PROVIDES:remove = " \
    linux-libc-dev \
    linux-libc-dev-${DISTRO_ARCH}-cross \
"

# Create a defconfig file using the Ubuntu annotations file, if enabled. This
# will be combined with any config fragments specified in the SRC_URI or
# KERNEL_CONFIG_FRAGMENTS.
USE_UBUNTU_KERNEL_ANNOTATIONS ??= "1"
UBUNTU_KERNEL_DERIVATIVE ??= "master"
UBUNTU_KERNEL_FLAVOUR ??= "generic"
KERNEL_DEFCONFIG ?= "${@ 'ubuntu_defconfig' if bb.utils.to_boolean(d.getVar('USE_UBUNTU_KERNEL_ANNOTATIONS')) else 'defconfig' }"

do_generate_defconfig[vardeps] += " \
    KERNEL_ARCH \
    KERNEL_DEFCONFIG \
    UBUNTU_KERNEL_DERIVATIVE \
    UBUNTU_KERNEL_FLAVOUR \
    USE_UBUNTU_KERNEL_ANNOTATIONS \
"
do_generate_defconfig() {
    if [ "${USE_UBUNTU_KERNEL_ANNOTATIONS}" != "1" ]; then
        exit 0
    fi

    (
        cd "${S}"
        python3 ./debian/scripts/misc/annotations \
            --file debian."${UBUNTU_KERNEL_DERIVATIVE}"/config/annotations \
            --arch "${KERNEL_ARCH}" --flavour "${UBUNTU_KERNEL_FLAVOUR}" \
            --export > arch/"${KERNEL_ARCH}"/configs/"${KERNEL_DEFCONFIG}"
    )
}
addtask do_generate_defconfig after do_patch before do_prepare_build
