# defs.tests.mk - variables + the `tests` target.
#
# `make tests` runs the on-target tests (tests/main_script.exp, tests/README.md) on
# QEMU against $(ROS2_IMG). Like `toolkit`, it consumes the already-built image;
# building it is not its job: run it after `make image`. It needs QEMU, expect,
# telnet and tap0 up at 192.168.200.254/24 (tests/README.md, Prerequisites); the
# target follows the sourced SDK (VX_TARGET overrides it).
#
#   make tests                                  the ros2 suite
#   make tests TESTS=ros2/test04-talker         one test (or a list of suites/tests)
#   make tests TESTS=toolkit VX_USB=<dir>       a suite that needs the USB dir
#
# Included from the top-level Makefile. Depends on: ROS2_IMG (defs.image.mk).

TESTS_DIR ?= $(CURDIR)/tests
# the suites and tests to run: main_script.exp's arguments after the image
TESTS     ?= ros2

# run_tests - run $(TESTS) on $(ROS2_IMG). No args. VX_USB and VX_TARGET pass
# through from the environment or the make command line.
define run_tests
	@[ -n "$(strip $(ROS2_IMG))" ] && [ -f "$(ROS2_IMG)" ] || { echo "tests: ROS2_IMG '$(ROS2_IMG)' missing - run 'make image'"; exit 1; }
	$(if $(VX_USB),VX_USB=$(VX_USB)) $(if $(VX_TARGET),VX_TARGET=$(VX_TARGET)) \
	  $(TESTS_DIR)/main_script.exp $(ROS2_IMG) $(TESTS)
endef
