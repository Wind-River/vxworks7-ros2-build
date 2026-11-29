# Makefile fragment for defs.vxworks.mk
#
# Copyright (c) 2022 Wind River Systems, Inc.
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#
# modification history
# --------------------
# 05aug22,akh created
#

ifeq ($(__vxworks_defs),)
__vxworks_defs = TRUE

WIND_SDK_HOME ?= $(shell echo $$WIND_SDK_HOME)

# Goals that need no SDK: `make toolkit` only packs build outputs. Without a
# sourced SDK they take the SDK identity (release, arch, name) from the SDK
# overlay in <output>/sdk-overlay-build/ (made by `make sdk-overlay`), and the
# BSP from that output dir's name (output.<bsp>). The output dir is TOP_BUILDDIR
# when given, else the one output.<bsp> that holds an SDK overlay.
SDK_LESS_GOALS := toolkit toolkit-info
ifeq ($(WIND_SDK_HOME),)
ifneq ($(MAKECMDGOALS),)
ifeq ($(filter-out $(SDK_LESS_GOALS),$(MAKECMDGOALS)),)
  ifeq ($(origin TOP_BUILDDIR),file)
    SDK_FROM_OVERLAY := $(wildcard $(CURDIR)/output.*/sdk-overlay-build/sdk-overlay-*/sdk_overlay.json)
  else
    SDK_FROM_OVERLAY := $(wildcard $(TOP_BUILDDIR)/sdk-overlay-build/sdk-overlay-*/sdk_overlay.json)
  endif
  ifneq ($(words $(SDK_FROM_OVERLAY)),1)
    $(error no SDK sourced and not exactly one SDK overlay in output.<bsp>/sdk-overlay-build/ (found: $(SDK_FROM_OVERLAY)))
  endif
endif
endif
endif

ifneq ($(SDK_FROM_OVERLAY),)
export TOP_BUILDDIR    := $(abspath $(dir $(SDK_FROM_OVERLAY))/../..)
export TGT_BSP         := $(patsubst output.%,%,$(notdir $(TOP_BUILDDIR)))
sdk_overlay_id = $(shell python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["sdk"][sys.argv[2]])' $(SDK_FROM_OVERLAY) $(1))
export WIND_RELEASE_ID := $(call sdk_overlay_id,release)
export TGT_ARCH        := $(call sdk_overlay_id,arch)
export SDK_NAME        := $(call sdk_overlay_id,name)
$(info SDK identity from the SDK overlay: $(WIND_RELEASE_ID) $(TGT_ARCH) $(SDK_NAME), BSP $(TGT_BSP), $(TOP_BUILDDIR))
else

# WIND_SDK_HOME must be in the environment
ifeq ($(WIND_SDK_HOME),)
  $(error WIND_SDK_HOME is not set, please export it before running make)
endif
export WIND_SDK_HOME

# Derive WIND_SDK_HOST_TOOLS immediately
WIND_SDK_HOST_TOOLS := $(WIND_SDK_HOME)/vxsdk/host
export WIND_SDK_HOST_TOOLS

# Handle WIND_CC_SYSROOT fallback
ifeq ($(WIND_CC_SYSROOT),)
  ifeq ($(WIND_SDK_CC_SYSROOT),)
    $(error WIND_CC_SYSROOT is not set, please source the SDK environment)
  else
    export WIND_CC_SYSROOT=$(WIND_SDK_CC_SYSROOT)
  endif
endif

## Add missing variablse from SDK
export TOOL=llvm
export TGT_ARCH=$(shell wr-cc -print-target-triple -c README.md | cut -d '-' -f 1 | sed -e 's/arm64/aarch64/g')
export TGT_BSP=$(shell grep _WRS_CONFIG_BSP $(WIND_CC_SYSROOT)/h/config/autoconf.h | grep -Ev '_BASED|_ARM|_CORE|_BSP_CONFIG' | awk '{print $$2}' | sed -E 's/^_WRS_CONFIG_BSP_//' | awk '{ if (min==""||length($$0)<length(min)) min=$$0 } END{ print min }')

3PP_DIR?=$(WIND_CC_SYSROOT)/usr/3pp
3PP_DEVELOP_DIR=$(3PP_DIR)/develop
3PP_DEPLOY_DIR=$(3PP_DIR)/deploy

WIND_RELEASE_ID=$(shell grep _WRS_CONFIG_CORE_RELEASE $(WIND_CC_SYSROOT)/h/config/auto.conf | cut -d '=' -f 2)
# move it to cmake
ifeq ($(WIND_RELEASE_ID),)
	WIND_RELEASE_ID=SR0640
	TGT_PYTHON_MINOR=8
else ifeq ($(WIND_RELEASE_ID),26.09)
	TGT_PYTHON_MINOR=12
else
        TGT_PYTHON_MINOR=9
endif
Python3_NumPy_INCLUDE_DIR=$(shell python3 -c "import numpy; print(numpy.get_include())")
Python_INCLUDE_DIR=$(3PP_DEVELOP_DIR)/usr/include/python3.$(TGT_PYTHON_MINOR)
Python_LIBRARY=$(3PP_DEVELOP_DIR)/usr/lib/libpython3.$(TGT_PYTHON_MINOR).so
Python_SOABI=cpython-3${TGT_PYTHON_MINOR}-vxworks
# pybind-specific: names the extension .so (pybind11's PYTHON_MODULE_EXTENSION)
PYTHON_MODULE_EXTENSION=.$(Python_SOABI).so
export TGT_PYTHON_MINOR
export Python3_NumPy_INCLUDE_DIR
export Python_INCLUDE_DIR
export Python_LIBRARY
export Python_SOABI
export PYTHON_MODULE_EXTENSION

export WIND_RELEASE_ID

# the SDK's own name (sdk.version, e.g. wrsdk-vxworks7-qemu-1.17.0; falls back to
# its directory name): recorded in the SDK overlay and the toolkit manifest
export SDK_NAME := $(or $(shell cat $(WIND_SDK_HOME)/sdk.version 2>/dev/null),$(notdir $(WIND_SDK_HOME)))
endif

wind_release_id = $(shell echo $(1) | sed 's/\.//g')

endif
