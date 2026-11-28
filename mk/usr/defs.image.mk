# defs.image.mk - the `image` phase: pack the bootable FAT32 ros2.img.
#
# Stamp-aware: the real target is the $(TOP_BUILDDIR)/ros2.img FILE, with the
# per-package *.deploy stamps as prerequisites. The `image` phony alias (in the
# top-level Makefile) first runs `fs` (to refresh those stamps) and then rebuilds
# ros2.img ONLY when a *.deploy stamp is newer than the image -- same "up to date"
# discipline as the package steps, so repeated `make image` / `make toolkit` no
# longer re-dd the image when nothing changed.
#
# Included from the top-level Makefile. Depends on: TOP_BUILDDIR, DEPLOY_DIR,
# STAMP_DIR, DEFAULT_BUILD. It only packs export/deploy as `make fs` left it.
# The `image` phony target itself is declared in the top-level Makefile, which
# calls the build_fs macro defined below via the $(ROS2_IMG) file rule.

IMAGE_DEPLOY_STAMPS = $(addprefix $(STAMP_DIR)/,$(addsuffix .deploy,$(DEFAULT_BUILD)))
ROS2_IMG           ?= $(TOP_BUILDDIR)/ros2.img
# The QEMU the image is tested with (pkg/sdk sdk.get-qemu, KEY=value): written by
# `make qemu-env`, shipped with the image to the test jobs and into the toolkit
# manifest.
QEMU_ENV           ?= $(TOP_BUILDDIR)/qemu.env

# build_fs - pack a bootable FAT32 image from $(TOP_BUILDDIR)/export/deploy, sized
# to its content (mk/usr/image-size.sh).
#   $(1) = output image path
# The image is made and filled in a scratch dir under ${TMPDIR:-/tmp} (tmpfs on most
# hosts) and moved to $(1) at the end: fusefat writes the image in many small
# pieces, which on a spinning disk takes minutes to hours, in RAM seconds. The
# scratch dir needs the image's size in free space (set TMPDIR for another place)
# and is removed on every exit. Defined here, next to the image vars, like the other
# mk/usr macros (python_prepare_deploy, pkg_* in defs.autotools.mk).
define build_fs
	mkdir -p $(dir $(1))
	set -e; \
	T=$$(mktemp -d "$${TMPDIR:-/tmp}/ros2-image.XXXXXX"); \
	trap 'fusermount -u "$$T/mount" 2>/dev/null || true; rm -rf "$$T"' EXIT; \
	dd if=/dev/zero of="$$T/ros2.img" count=$$($(WIND_USR_MK)/image-size.sh $(TOP_BUILDDIR)/export/deploy) bs=1M; \
	mkfs.vfat -F 32 "$$T/ros2.img"; \
	mkdir "$$T/mount"; \
	fusefat -o rw+ "$$T/ros2.img" "$$T/mount"; \
	cp --no-preserve=ownership -r -L $(TOP_BUILDDIR)/export/deploy/* "$$T/mount/." 2>/dev/null; \
	fusermount -u "$$T/mount"; \
	mv -f "$$T/ros2.img" $(1)
endef

# Stamp-aware file rule: rebuild ros2.img only when a *.deploy stamp is newer.
# The `image` phony alias lives in the top-level Makefile and depends on
# `fs $(ROS2_IMG)`, so `make image` refreshes stamps then (re)packs via build_fs.
$(ROS2_IMG): $(IMAGE_DEPLOY_STAMPS)
	$(call build_fs,$(ROS2_IMG))
