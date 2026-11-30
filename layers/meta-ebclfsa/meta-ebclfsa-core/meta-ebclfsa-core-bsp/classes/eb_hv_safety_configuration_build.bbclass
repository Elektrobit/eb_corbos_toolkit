#
# Copyright 2026 Elektrobit. All rights reserved.
#

SUMMARY = "Build the EB corbos Hypervisor safety components configurations"
MAINTAINER = "Elektrobit <info@elektrobit.com>"
LICENSE = "CLOSED"

inherit dpkg
# nooelint: oelint.vars.bbvars.INHERIT::Variable - file moved in external layer
INHERIT += "template"

DEPENDS:append = " \
    clang-format-17 \
    clang-17 \
    lld-17 \
    llvm-17 \
    eb-hv-${EBCL_PLATFORM}-ml-sdk \
"

DEBIAN_BUILD_DEPENDS:append = "\
    clang-format-17:native, \
    clang-17:native, \
    lld-17:native, \
    llvm-17:native, \
    eb-hv-${EBCL_PLATFORM}-ml-sdk:native \
"

# append location of debian templates and default EBHV safety configurations
FILESEXTRAPATHS:append := ":${LAYERDIR_meta-ebclfsa-core-bsp}/common/eb-hv-safety-configuration-build/:${LAYERDIR_meta-ebclfsa-core-bsp}/common/eb-hv-safety-configuration-build/safety_configs/"

SRC_URI = " \
    file://debian/rules.tmpl;subdir=${P} \
    file://debian/control.tmpl;subdir=${P} \
    file://debian/changelog.tmpl;subdir=${P} \
    file://debian/source/format;subdir=${P} \
"

TEMPLATE_FILES = " \
    ${P}/debian/rules.tmpl \
    ${P}/debian/control.tmpl \
    ${P}/debian/changelog.tmpl \
"

TEMPLATE_VARS = " \
  EBHV_PLATFORM_TYPE \
  EBHV_PLATFORM_VARIANT \
  EBCL_PLATFORM \
  PN \
  PV \
  MACHINE \
  DEBIAN_BUILD_DEPENDS \
"
