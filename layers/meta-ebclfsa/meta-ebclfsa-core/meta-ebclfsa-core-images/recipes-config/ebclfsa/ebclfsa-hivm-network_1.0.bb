# Copyright 2026 Elektrobit. All rights reserved.

SUMMARY = "Network configuration files for EBcLfSA HIVM images"

inherit ebclfsa_netifd_network

NETIFD_IPADDR = "192.168.7.100/24"
NETIFD_GATEWAY = "192.168.7.1"
NETIFD_MAIN_DEVICE = "eth0"

# Use recipe-local template without bridge
FILESEXTRAPATHS:prepend := "${THISDIR}/${BPN}:"
