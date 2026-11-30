# Copyright 2026 Elektrobit. All rights reserved.

# Common base rootfs content for coredev VMs

require recipes-images/common/ebclfsa-common.inc

require recipes-images/common/ebclfsa-dev.inc

# VM-specific EBcLfSA configuration packages
IMAGE_INSTALL:append = " \
    ebclfsa-common-crinit-getty \
"
