# defs.ros2-packages-list.mk - variables + the `ros2-packages-list` target.
#
# `make ros2-packages-list` writes $(ROS2_PACKAGES_LIST), the list of the ROS 2
# packages the build installed (name, version, license, and whether the package is
# on the target), generated from the install tree by mk/usr/ros2-packages-list.py.
# Like `toolkit`, it consumes the already-built output (export/root, export/deploy);
# building it is not its job: run it after `make fs`.
#
# Included from the top-level Makefile. Depends on: TOP_BUILDDIR, ROOT_DIR,
# DEPLOY_DIR, WIND_USR_MK (defs.common.mk).

ROS2_PACKAGES_LIST ?= $(TOP_BUILDDIR)/ros2-packages.md

# ros2_packages_list - write $(ROS2_PACKAGES_LIST). No args.
define ros2_packages_list
	$(WIND_USR_MK)/ros2-packages-list.py $(ROOT_DIR) $(DEPLOY_DIR) $(ROS2_PACKAGES_LIST)
endef
