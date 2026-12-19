##
#  Copyright (c) 2011 - 2022, ARM Limited. All rights reserved.
#  Copyright (c) 2014, Linaro Limited. All rights reserved.
#  Copyright (c) 2015 - 2020, Intel Corporation. All rights reserved.
#  Copyright (c) 2018, Bingxing Wang. All rights reserved.
#  Copyright (c) Microsoft Corporation.
#
#  SPDX-License-Identifier: BSD-2-Clause-Patent
##

################################################################################
#
# Defines Section - statements that will be processed to create a Makefile.
#
################################################################################
[Defines]
  PLATFORM_NAME                  = h7000
  PLATFORM_GUID                  = DCA174E0-A9FD-4258-A8E0-C2C4E9D816FD
  PLATFORM_VERSION               = 0.1
  DSC_SPECIFICATION              = 0x00010005
  OUTPUT_DIRECTORY               = Build/h7000Pkg
  SUPPORTED_ARCHITECTURES        = AARCH64
  BUILD_TARGETS                  = RELEASE|DEBUG
  SKUID_IDENTIFIER               = DEFAULT
  FLASH_DEFINITION               = h7000Pkg/h7000.fdf

  #
  # 0 = SimpleFbDxe publishes a GOP over the framebuffer ABL has already
  #     initialized at 0x9D400000. This is the h7000 default: the panel is
  #     initialized before UEFI starts and does not need a vendor DXE.
  # 1 = load the stock DisplayDxe chain. There is no h7000 vendor binary yet;
  #     see PORTING.md before switching this on.
  #
  USE_CUSTOM_DISPLAY_DRIVER      = 0

!include BlackboltPkg/BlackboltPkg.dsc.inc

[PcdsFixedAtBuild]
  #
  # DDR Memory
  #
  # h7000 low bank: 0x80000000 + 2 GiB; the unit is 4 GB with the high bank
  # starts at 0x100000000 and is not mapped by this firmware.
  #
  gArmTokenSpaceGuid.PcdSystemMemoryBase|0x80000000

  #
  # UEFI Stack
  #
  gArmPlatformTokenSpaceGuid.PcdCPUCoresStackBase|0x9FF90000
  gArmPlatformTokenSpaceGuid.PcdCPUCorePrimaryStackSize|0x40000

  #
  # SMBIOS
  #
  gSiliciumPkgTokenSpaceGuid.PcdSmbiosSystemManufacturer|"EEBBK"
  gSiliciumPkgTokenSpaceGuid.PcdSmbiosSystemModel|"S5"
  gSiliciumPkgTokenSpaceGuid.PcdSmbiosSystemRetailModel|"S5"
  gSiliciumPkgTokenSpaceGuid.PcdSmbiosSystemRetailSku|"S5_h7000"
  gSiliciumPkgTokenSpaceGuid.PcdSmbiosSystemBoardModel|"S5"

  #
  # Simple Frame Buffer
  #
  # 1600x2176 from the h7000 dtb panel node (nt35597 split DSI: 800x2176 per link; the board dsc uses 1600x2176).
  # assumes the ABL scan-out stride is width * 4 bytes (4320), the same
  # assumption the previous h7000 work verified.
  #
  gSiliciumPkgTokenSpaceGuid.PcdFrameBufferWidth|1600
  gSiliciumPkgTokenSpaceGuid.PcdFrameBufferHeight|2176
  gSiliciumPkgTokenSpaceGuid.PcdFrameBufferColorDepth|32

  #
  # Platform PEI
  #
  gQcomPkgTokenSpaceGuid.PcdPlatformType|"LA"

  #
  # This build has no stock vendor DXE stack. PlatformPeim must not scan the
  # leftover XBL FD window or install the stock scheduler protocol; h7000
  # memory is described by the FDT through H7000BootMemoryDxe instead.
  #
  gQcomPkgTokenSpaceGuid.PcdBuildXblHobs|FALSE

[LibraryClasses]
  #
  # Memory Libraries
  #
  MemoryMapLib|h7000Pkg/Library/MemoryMapLib/MemoryMapLib.inf

  #
  # QCOM Libraries
  #
  ConfigurationMapLib|h7000Pkg/Library/ConfigurationMapLib/ConfigurationMapLib.inf

  #
  # UniXNU Libraries
  #
  UniXNULib|UniXNUPkg/Library/UniXNULib/UniXNULib.inf
  FdtLib|MdePkg/Library/BaseFdtLib/BaseFdtLib.inf

[Components]
  #
  # H7000 platform glue
  #
  h7000Pkg/Drivers/H7000BootMemoryDxe/H7000BootMemoryDxe.inf

  #
  # UniXNU application and payload handoff
  #
  UniXNUPkg/Application/UniXNU/UniXNU.inf
  UniXNUPkg/Driver/UniXNUDxe/UniXNUDxe.inf
  UniXNUPkg/Driver/UniXNURamDiskDxe/UniXNURamDiskDxe.inf
  DarwinBootPkg/Driver/DarwinBoot.inf
