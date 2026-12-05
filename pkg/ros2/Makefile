# Makefile - for ros2
#
# Copyright (c) 2019 Wind River Systems, Inc.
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
# 15nov19,rcw  created
# 12mar18,akh  created
#

# SYNOPSIS        automate the build of ROS 2
include $(WIND_USR_MK)/defs.common.mk
include $(WIND_USR_MK)/defs.packages.mk
include $(WIND_USR_MK)/defs.crossbuild.mk
include $(WIND_USR_MK)/defs.ros2.mk

PACKAGES += ros2

PKG_NAME = ros2
PKG_VER = $(ROS_DISTRO)

PKG_LAYER_URL ?= https://github.com/Wind-River/vxworks7-layer-for-ros2.git
PKG_URL = $(PKG_LAYER_URL)

# layer branch is calculated as $(ROS_DISTRO)-release-$(WIND_RELEASE_ID)
ifeq ($(ROS_DISTRO),rolling)
PKG_LAYER_COMMIT_ID ?= $(ROS_DISTRO)-$(WIND_RELEASE_ID)
PKG_REPO_COMMIT_ID = $(ROS_DISTRO)
else
PKG_LAYER_COMMIT_ID ?= $(ROS_DISTRO)-release-$(WIND_RELEASE_ID)
PKG_REPO_COMMIT_ID = $(ROS_DISTRO)-release
endif

PKG_COMMIT_ID = $(PKG_LAYER_COMMIT_ID)

PKG_TYPE = git

PKG_REPO_URL = https://raw.githubusercontent.com/ros2/ros2/${PKG_REPO_COMMIT_ID}/${PKG_NAME}.repos
# The ros2-vendors manifest is fetched from the ros2-vendors org (per-distro branch),
# NOT kept as a local copy — mirrors how ros2.repos is pulled from ros2/ros2.
PKG_VENDORS_REPO_URL = https://raw.githubusercontent.com/ros2-vendors/ros2_vendors/$(ROS_DISTRO)/ros2_vendors.repos

PKG_LICENSE = BSD

PKG_BUILD_DIR = ros2_ws
PKG_SRC_DIR = patches

PKG_BUILD_TYPE := Debug

include $(PACKAGE_DIR)/ros2/files/$(ROS_DISTRO)/packages.mk

# ROS_PREFIX - the ROS 2 install tree on the build host (colcon --install-base, the
# ROS 2 SDK the toolkit ships); ROS_DEPLOY - the same tree on the target (in the
# image). ROS_INSTALL_DIR (files/<distro>/packages.mk, e.g. opt/ros/lyrical) is
# where it lives below ROOT_DIR and below the target root; empty: the tree is
# ROOT_DIR itself, merged with everything else under /usr.
ROS_PREFIX = $(ROOT_DIR)$(if $(ROS_INSTALL_DIR),/$(ROS_INSTALL_DIR))
ROS_DEPLOY = $(DEPLOY_DIR)$(if $(ROS_INSTALL_DIR),/$(ROS_INSTALL_DIR))
export ROS_PREFIX

# ccache (opt-in): if CCACHE_DIR is set in the environment, wrap the compiler with
# ccache for faster rebuilds via CMAKE_<LANG>_COMPILER_LAUNCHER. Empty unless
# CCACHE_DIR is set, so default builds are unchanged. Set CCACHE_DIR (e.g.
# $HOME/.ccache-vxros2) to enable.
ifneq ($(CCACHE_DIR),)
ROS2_CCACHE_ENV = export CMAKE_C_COMPILER_LAUNCHER=ccache; \
	export CMAKE_CXX_COMPILER_LAUNCHER=ccache;
else
ROS2_CCACHE_ENV =
endif

# Drop empty elements from LD_LIBRARY_PATH (leading/trailing/duplicate ':') so the
# dynamic loader never falls back to the current working directory.
#
# Why this is needed: sdkenv.sh builds LD_LIBRARY_PATH as "<dir>:${LD_LIBRARY_PATH}"
# starting from an unset LD_LIBRARY_PATH, leaving a trailing ':' -- an empty path
# element, which the loader treats as the current directory. During the build make
# runs the compiler with CWD inside each package's build dir; for zstd_vendor that
# dir holds the freshly-built *VxWorks* libzstd.so.1. The host ccache links
# libzstd.so.1, so its loader would resolve that dependency from '.' = the VxWorks
# libzstd, which NEEDs libc.so.1 -> ccache dies with
# "libc.so.1: cannot open shared object file". (Only zstd_vendor builds a libzstd,
# which is why it was the only package to fail.) Applied in the build subshells
# below so colcon and every compiler it spawns get a clean path.
LD_PATH_SANITIZE = export LD_LIBRARY_PATH="$$(printf '%s' "$$LD_LIBRARY_PATH" | sed -E 's/::+/:/g; s/^://; s/:$$//')";

ros2.unpack: ros2.download
	@$(call echo_action,Unpacking,$*)
	$(call pkg_unpack,$(PKG_NAME))
	mkdir -p $(BUILD_DIR)/$(PKG_NAME)/$(PKG_BUILD_DIR); \
	cd $(BUILD_DIR)/$(PKG_NAME)/$(PKG_BUILD_DIR) || exit 1; \
	mkdir -p src; \
	echo "Fetching + importing ros2.repos ($(PKG_REPO_COMMIT_ID))..."; \
	bash $(PACKAGE_DIR)/ros2/files/vcs_import_checked.sh --url "$(PKG_REPO_URL)" src $(PKG_NAME).repos; \
	echo "Fetching + importing ros2-vendors manifest..."; \
	bash $(PACKAGE_DIR)/ros2/files/vcs_import_checked.sh --url "$(PKG_VENDORS_REPO_URL)" src ros2-vendors.repos; \
	if ls $(PACKAGE_DIR)/ros2/files/$(ROS_DISTRO)/*.repos >/dev/null 2>&1; then \
		echo "Importing additional local repos..."; \
		for repo in $(PACKAGE_DIR)/ros2/files/$(ROS_DISTRO)/*.repos; do \
			echo "Importing $$(basename $$repo)"; \
			bash $(PACKAGE_DIR)/ros2/files/vcs_import_checked.sh --file "$$repo" src; \
		done; \
	fi
	# NOTE: everything above is ONE make recipe line (one shell, cwd = ros2_ws),
	# which is what makes the relative "src" in it safe. A make recipe line is a
	# run of physical lines joined by backslashes, so the line ended at the "fi"
	# above: a comment line without a trailing backslash breaks the chain, and
	# every recipe line after it runs in a FRESH shell starting in pkg/ros2.
	# That is why the iceoryx2 imports below deliberately use the absolute
	# $(BUILD_DIR)/$(PKG_NAME)/$(PKG_BUILD_DIR)/src instead of "src" -- a
	# relative "src" there would land in pkg/ros2/src.
	if ls $(PACKAGE_DIR)/ros2/files/$(ROS_DISTRO)/$(WIND_RELEASE_ID)/*.repos >/dev/null 2>&1; then \
		echo "Importing additional local repos of VxWorks $(WIND_RELEASE_ID)..."; \
		for repo in $(PACKAGE_DIR)/ros2/files/$(ROS_DISTRO)/$(WIND_RELEASE_ID)/*.repos; do \
			echo "Importing $$(basename $$repo)"; \
			bash $(PACKAGE_DIR)/ros2/files/vcs_import_checked.sh --file "$$repo" $(BUILD_DIR)/$(PKG_NAME)/$(PKG_BUILD_DIR)/src; \
		done; \
	fi
	# sqlite_vendor needs the VxWorks SQLite patches from the layer
	# (sqlite_vendor/usr_src). Layer branches without them keep the SDK sqlite.
	if ! ls $(BUILD_DIR)/$(PKG_NAME)/$(PKG_SRC_DIR)/sqlite_vendor/usr_src/0001-* >/dev/null 2>&1; then \
		touch $(BUILD_DIR)/$(PKG_NAME)/$(PKG_BUILD_DIR)/src/ros2-vendors/sqlite_vendor/COLCON_IGNORE 2>/dev/null || true; \
	fi
	# Record the layer this build checked out (url, branch, commit) with the ROS 2
	# SDK, so its consumers (make toolkit: manifest + release notes) pin the commit,
	# not just the moving branch.
	mkdir -p $(ROS_PREFIX)/share
	printf 'PKG_LAYER_URL=%s\nPKG_LAYER_COMMIT_ID=%s\nPKG_LAYER_COMMIT=%s\n' \
	  "$(PKG_LAYER_URL)" "$(PKG_LAYER_COMMIT_ID)" \
	  "$$(git -C $(BUILD_DIR)/$(PKG_NAME)/$(PKG_SRC_DIR) rev-parse HEAD)" \
	  > $(ROS_PREFIX)/share/vxworks7-layer-for-ros2.env
	@$(MAKE_STAMP)

ros2.patch: ros2.unpack
	@$(call echo_action,Patching,$*)
	$(call ros2_patch,$(ROS2_PATCH_DIRS))
	@$(MAKE_STAMP)

ros2.configure: ros2.patch
	@$(call echo_action,Configuring,$*)
	$(call ros2_ignore,$(ROS_IGNORE_DIRS))
	mkdir -p $(BUILD_DIR)/$(PKG_NAME)/$(PKG_BUILD_DIR)/.colcon/mixin/default;
	cp files/$(ROS_DISTRO)/*.mixin $(BUILD_DIR)/$(PKG_NAME)/$(PKG_BUILD_DIR)/.colcon/mixin/default/.;
	VX_CROSS_CMAKE_TOOLCHAINFILE=$(VX_CROSS_CMAKE_TOOLCHAINFILE) ROS2_RUST_TARGET=$(ROS2_RUST_TARGET) \
	  envsubst < files/$(ROS_DISTRO)/vxworks.mixin.template > $(BUILD_DIR)/$(PKG_NAME)/$(PKG_BUILD_DIR)/.colcon/mixin/default/vxworks.mixin
	# Rust (rclrs) cross-build support (ROS 2 specific). The VxWorks Rust toolchain
	# fixes (patched libloading under $(WIND_CC_SYSROOT)/usr/rust/vxworks-crates, and
	# the patched cargo-ament-build) are delivered by pkg/sdk. Here we only generate
	# the workspace cargo config (points [patch.crates-io] at the SDK's patched
	# libloading + sets the VxWorks link flags). The ROS 2 install libs no longer
	# land on the host LD_LIBRARY_PATH during the build (the ament library_path env
	# hook is suppressed for cross-builds -- see the ament_cmake CMAKE_CROSSCOMPILING
	# patch), so no host-linker strip wrapper is needed for cargo's build scripts.
	mkdir -p $(BUILD_DIR)/$(PKG_NAME)/$(PKG_BUILD_DIR)/src/.cargo
	ROOT_DIR=$(ROOT_DIR) ROS_PREFIX=$(ROS_PREFIX) ROS2_RUST_CRATES_DIR=$(WIND_CC_SYSROOT)/usr/rust/vxworks-crates \
	  envsubst < files/$(ROS_DISTRO)/rust-cargo-config.toml.template \
	  > $(BUILD_DIR)/$(PKG_NAME)/$(PKG_BUILD_DIR)/src/.cargo/config.toml
	@$(MAKE_STAMP)

# colcon extensions the build must not use: library_path (the ROS 2 install libs must
# not land on the host LD_LIBRARY_PATH), cargo_workspace (it turns every crate of a
# Cargo workspace with a package.xml at its root, e.g. iceoryx2, into a package)
ROS2_COLCON_BLOCKLIST = colcon_core.environment.library_path:colcon_core.package_identification.cargo_workspace

ros2.build: ros2.configure
	@$(call echo_action,Building,$*)
	@echo "=== Phase 1: building ROS2_VENDORS before the workspace ==="
	cd $(BUILD_DIR)/$(PKG_NAME)/$(PKG_BUILD_DIR); \
	[ -f /etc/ssl/certs/ca-certificates.crt ] && export SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt; \
	[ -d /etc/ssl/certs ] && export SSL_CERT_DIR=/etc/ssl/certs; \
	export COLCON_HOME=$(BUILD_DIR)/$(PKG_NAME)/$(PKG_BUILD_DIR)/.colcon; \
	export COLCON_EXTENSION_BLOCKLIST=$(ROS2_COLCON_BLOCKLIST); \
	$(LD_PATH_SANITIZE) \
	$(ROS2_CCACHE_ENV) \
	colcon build --install-base $(ROS_PREFIX) --merge-install \
	  --mixin $(ROS2_MIXINS) --packages-skip-build-finished --packages-up-to-regex $(ROS2_VENDORS)
	@echo "=== Phase 2: building the ROS2 workspace (only reached if Phase 1 succeeded) ==="
	cd $(BUILD_DIR)/$(PKG_NAME)/$(PKG_BUILD_DIR); \
	[ -f /etc/ssl/certs/ca-certificates.crt ] && export SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt; \
	[ -d /etc/ssl/certs ] && export SSL_CERT_DIR=/etc/ssl/certs; \
	export COLCON_HOME=$(BUILD_DIR)/$(PKG_NAME)/$(PKG_BUILD_DIR)/.colcon; \
	export COLCON_EXTENSION_BLOCKLIST=$(ROS2_COLCON_BLOCKLIST); \
	export CARGO_BUILD_TARGET=$(ROS2_RUST_TARGET); \
	$(LD_PATH_SANITIZE) \
	$(ROS2_CCACHE_ENV) \
	colcon build --install-base $(ROS_PREFIX) --merge-install \
	  --mixin $(ROS2_MIXINS) --packages-skip-build-finished --packages-up-to-regex $(PKG_PKGS_UP_TO)
	@$(MAKE_STAMP)

ros2.install : ros2.build
	@$(call echo_action,Installing mixin,$*)
	cp -r $(BUILD_DIR)/$(PKG_NAME)/$(PKG_BUILD_DIR)/.colcon $(ROS_PREFIX)
	@$(MAKE_STAMP)

# colcon's build dir: one dir per package, with what the package installed
ROS2_COLCON_BUILD = $(BUILD_DIR)/$(PKG_NAME)/$(PKG_BUILD_DIR)/build
# the deploy files of the ROS_NATIVE_PKGS, removed by ros2.deploy
ROS2_NATIVE_FILES = $(BUILD_DIR)/$(PKG_NAME)/native-files.txt
# the deploy files matching ROS_TARGET_EXCLUDE, removed by ros2.deploy
ROS2_EXCLUDED_FILES = $(BUILD_DIR)/$(PKG_NAME)/excluded-files.txt

ros2.deploy : ros2.install
	@$(call echo_action,Installing runtime dependencies,$*)
ifneq ($(wildcard files/$(ROS_DISTRO)/target-requirements.txt),)
	# the target Python modules, pinned (files/<distro>/target-requirements.txt)
	pip3 install --ignore-installed --no-deps --prefix=$(DEPLOY_DIR) -r files/$(ROS_DISTRO)/target-requirements.txt
else
	# setuptools>=81 REMOVED the bundled pkg_resources; ROS2 Python entry points
	# import pkg_resources at runtime. Pin to 58.1.0 (matches the SDK cross-venv,
	# still ships pkg_resources) so it deploys to the target site-packages.
	pip3 install --ignore-installed --prefix=$(DEPLOY_DIR) "setuptools==58.1.0"
	pip3 install --ignore-installed --prefix=$(DEPLOY_DIR) catkin_pkg
	pip3 install --ignore-installed --prefix=$(DEPLOY_DIR) empy==3.3.4
	pip3 install --ignore-installed --prefix=$(DEPLOY_DIR) pyelftools
	pip3 install --ignore-installed --prefix=$(DEPLOY_DIR) packaging
	pip3 install --ignore-installed --prefix=$(DEPLOY_DIR) lark-parser
	# rclpy.qos imports typing_extensions (TypeAlias); pure-python, must ship to target.
	pip3 install --ignore-installed --prefix=$(DEPLOY_DIR) "typing_extensions==4.12.2"
	# launch_ros imports osrf_pycommon (process utils); pure-python, not in the ws source.
	pip3 install --ignore-installed --prefix=$(DEPLOY_DIR) "osrf-pycommon==2.0.2"
endif
	@$(call echo_action,Installing build artifacts,$*)
	# Dereference symlinks here (-L) so the deploy tree is symlink-free; FAT/mcopy
	# cannot store symlinks, and doing it once at deploy lets the image step use a
	# fast one-pass tree->FAT copy (no FUSE). --no-preserve=ownership: no host uid/gid.
	# Remove any stale symlinks first so a re-run's cp -rL writes real files (cp does
	# not replace an existing symlink's target).
	mkdir -p $(ROS_DEPLOY)/bin $(ROS_DEPLOY)/lib
	find $(ROS_DEPLOY)/bin $(ROS_DEPLOY)/lib -type l -delete 2>/dev/null || true
	cp -rL --no-preserve=ownership $(ROS_PREFIX)/bin/* $(ROS_DEPLOY)/bin/.
	cp -rL --no-preserve=ownership $(ROS_PREFIX)/lib/* $(ROS_DEPLOY)/lib/.
	cp -rL --no-preserve=ownership $(ROS_PREFIX)/share $(ROS_DEPLOY)/.
	@$(call echo_action,Removing the build-host-only packages,$*)
	# ROS_NATIVE_PKGS (files/<distro>/packages.mk): what each of them installed (its
	# CMake install_manifest.txt, or colcon's install.log for Python packages), its
	# share/<pkg> (with the hooks colcon writes there) and colcon's package entry,
	# the .pyc compiled from its .py files; then the directories that leaves empty
	for p in $(filter $(ROS_NATIVE_PKGS),$(notdir $(wildcard $(ROS2_COLCON_BUILD)/*))); do \
	  for f in install_manifest.txt install.log; do cat $(ROS2_COLCON_BUILD)/$$p/$$f 2>/dev/null; echo; done; \
	  echo $(ROS_PREFIX)/share/$$p; echo $(ROS_PREFIX)/share/colcon-core/packages/$$p; \
	done | sed -n 's|^$(ROS_PREFIX)/|$(ROS_DEPLOY)/|p' | sort -u > $(ROS2_NATIVE_FILES)
	xargs -r -d '\n' rm -rf < $(ROS2_NATIVE_FILES)
	sed -n 's|/\([^/]*\)\.py$$|/__pycache__/\1.|p' $(ROS2_NATIVE_FILES) | \
	  while read -r pre; do rm -f "$$pre"*.pyc; echo "$${pre%/*}/x"; done >> $(ROS2_NATIVE_FILES)
	xargs -r -d '\n' -n1 dirname < $(ROS2_NATIVE_FILES) | sort -u | \
	  xargs -r -d '\n' rmdir -p --ignore-fail-on-non-empty 2>/dev/null || true
	@$(call echo_action,Removing the files the target does not need,$*)
	# ROS_TARGET_EXCLUDE / ROS_TARGET_INCLUDE (files/<distro>/packages.mk): the
	# deployed files matching an exclude and no include, then the directories that
	# leaves empty
	find $(sort $(DEPLOY_DIR)/bin $(DEPLOY_DIR)/lib $(DEPLOY_DIR)/share $(ROS_DEPLOY)/bin $(ROS_DEPLOY)/lib $(ROS_DEPLOY)/share) -not -type d \
	  \( $(foreach p,$(ROS_TARGET_EXCLUDE),-path '$(p)' -o) -false \) \
	  ! \( $(foreach p,$(ROS_TARGET_INCLUDE),-path '$(p)' -o) -false \) \
	  > $(ROS2_EXCLUDED_FILES)
	xargs -r -d '\n' rm -f < $(ROS2_EXCLUDED_FILES)
	xargs -r -d '\n' -n1 dirname < $(ROS2_EXCLUDED_FILES) | sort -u | \
	  xargs -r -d '\n' rmdir -p --ignore-fail-on-non-empty 2>/dev/null || true
	# vxscript.<bsp>: @TGT_PYTHON_MINOR@ is the target Python's minor version (the SDK's
	# Python: 3.9 in 26.03, 3.12 in 26.09)
	sed 's/@TGT_PYTHON_MINOR@/$(TGT_PYTHON_MINOR)/g' files/$(ROS_DISTRO)/vxscript.$(TGT_BSP) > $(DEPLOY_DIR)/vxscript
	! grep -n '@[A-Z_]*@' $(DEPLOY_DIR)/vxscript
	@$(MAKE_STAMP)
	
include $(WIND_USR_MK)/rules.packages.mk

