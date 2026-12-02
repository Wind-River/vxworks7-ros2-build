# rospackages.mk - for ros2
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
# 15may22,akh  created
#

# SYNOPSIS        variables for ROS 2 packages

# ROS_INSTALL_DIR - where the ROS 2 install tree lives: below ROOT_DIR on the build
# host (colcon --install-base; the ROS 2 SDK) and below the target root (the image,
# /opt/ros/<distro> on the target), as in the Debian build. Everything that is not
# ROS 2 (the SDK runtime libraries, unixextra, the target Python modules) stays in
# /usr. pkg/ros2/Makefile: ROS_PREFIX, ROS_DEPLOY.
ROS_INSTALL_DIR=opt/ros/$(ROS_DISTRO)

# ROS2_VENDORS — third-party-lib vendor packages (from ros2-vendors.repos) that
# must build and install into the sysroot BEFORE the main ROS2 workspace, because
# their consumers reference the libs by SYSTEM/rosdep name (liborocos-kdl, lz4,
# zstd, ...) rather than a <depend> on the vendor, so colcon can't order them.
# Built in a dedicated Phase-1 colcon pass in ros2.build (see pkg/ros2/Makefile).
# All *_vendor packages (ours + ros2 shipped: libyaml/spdlog/console_bridge/
# foonathan/mcap/...) build in Phase 1 before the workspace, via regex — so a
# new vendor (e.g. pyyaml_vendor) is picked up automatically, no list to maintain.
ROS2_VENDORS=.*_vendor

ROS2_BASE=action_msgs ament_cmake ament_cmake_auto ament_cmake_copyright \
	ament_cmake_core ament_cmake_cppcheck ament_cmake_cpplint ament_cmake_export_definitions \
	ament_cmake_export_dependencies ament_cmake_export_include_directories \
	ament_cmake_export_libraries ament_cmake_export_link_flags ament_cmake_export_targets \
	ament_cmake_flake8 ament_cmake_gen_version_h ament_cmake_gmock ament_cmake_gtest \
	ament_cmake_include_directories ament_cmake_libraries ament_cmake_lint_cmake ament_cmake_pep257 \
	ament_cmake_pytest ament_cmake_python ament_cmake_ros ament_cmake_target_dependencies \
	ament_cmake_test ament_cmake_uncrustify ament_cmake_version ament_cmake_xmllint \
	ament_copyright ament_cppcheck ament_cpplint ament_flake8 ament_index_cpp ament_index_python \
	ament_lint ament_lint_auto ament_lint_cmake ament_lint_common ament_package ament_pep257 \
	ament_uncrustify ament_xmllint builtin_interfaces class_loader common_interfaces \
	composition_interfaces console_bridge_vendor cyclonedds diagnostic_msgs domain_coordinator \
	eigen3_cmake_module fastcdr fastdds foonathan_memory_vendor \
	geometry2 geometry_msgs iceoryx_binding_c iceoryx_hoofs \
	iceoryx_posh kdl_parser keyboard_handler launch launch_ros launch_xml launch_yaml \
	lz4_cmake_module \
	libstatistics_collector libyaml_vendor lifecycle_msgs mcap_vendor message_filters \
	nav_msgs pluginlib \
	rcl rcl_action rclcpp rclcpp_action rclcpp_components \
	rclcpp_lifecycle rcl_interfaces rcl_lifecycle rcl_logging_interface rcl_logging_spdlog \
	rclpy rcl_yaml_param_parser rcpputils rcutils rmw rmw_connextdds rmw_connextdds_common \
	rmw_cyclonedds_cpp rmw_dds_common rmw_fastrtps_cpp rmw_fastrtps_shared_cpp \
	rmw_implementation rmw_implementation_cmake robot_state_publisher ros2action ros2bag \
	ros2cli ros2cli_common_extensions ros2component ros2doctor ros2interface ros2launch \
	ros2lifecycle ros2multicast ros2node ros2param ros2pkg ros2plugin ros2run ros2service \
	ros2topic rosbag2 rosbag2_compression rosbag2_compression_zstd rosbag2_cpp \
	rosbag2_interfaces rosbag2_py rosbag2_storage rosbag2_storage_default_plugins \
	rosbag2_storage_mcap rosbag2_storage_sqlite3 rosbag2_transport ros_environment \
	rosgraph_msgs rosidl_adapter rosidl_cli rosidl_cmake rosidl_core_generators \
	rosidl_core_runtime rosidl_default_generators rosidl_default_runtime \
	rosidl_dynamic_typesupport rosidl_dynamic_typesupport_fastrtps rosidl_generator_c \
	rosidl_generator_cpp rosidl_generator_py rosidl_generator_type_description rosidl_parser \
	rosidl_pycommon rosidl_runtime_c rosidl_runtime_cpp rosidl_runtime_py rosidl_typesupport_c \
	rosidl_typesupport_cpp rosidl_typesupport_fastrtps_c rosidl_typesupport_fastrtps_cpp \
	rosidl_typesupport_interface rosidl_typesupport_introspection_c rosidl_typesupport_introspection_cpp \
	ros_workspace rpyutils rti_connext_dds_cmake_module sensor_msgs sensor_msgs_py service_msgs \
	shape_msgs spdlog_vendor sros2 sros2_cmake statistics_msgs std_msgs \
	std_srvs stereo_msgs tf2 tf2_bullet tf2_eigen tf2_eigen_kdl tf2_geometry_msgs tf2_kdl \
	tf2_msgs tf2_py tf2_ros tf2_ros_py tf2_sensor_msgs tf2_tools \
	trajectory_msgs type_description_interfaces uncrustify_vendor unique_identifier_msgs urdf \
	urdfdom urdfdom_headers urdf_parser_plugin visualization_msgs yaml_cpp_vendor zstd_cmake_module

# ROS_NATIVE_PKGS - packages that run on the build host only (as Yocto's -native
# recipes): the ament build and lint tools. They are built, but not deployed to the
# target (ros2.deploy removes the files each installed). Make patterns.
# Not here: ament_index_cpp/ament_index_python (the resource index at run time),
# ament_copyright (ros2pkg's create verb imports it; ros2cli loads every verb).
ROS_NATIVE_PKGS=ament_cmake ament_cmake_% ament_package \
	ament_lint ament_lint_% ament_clang_format ament_clang_tidy \
	ament_cppcheck ament_cpplint ament_flake8 ament_mypy ament_pclint ament_pep257 \
	ament_pycodestyle ament_pyflakes ament_uncrustify ament_xmllint

# ROS_TARGET_EXCLUDE, ROS_TARGET_INCLUDE - the files of the target packages the
# target does not need at run time: what only a build of other packages uses (CMake
# files, headers, static libraries, pkg-config files) and the docs; and what is kept
# nevertheless (the headers of Python packages). Tests need no entry: the test
# packages are not built (ROS_IGNORE_TESTING_DIRS), the others build none
# (build-testing-off). dpkg --path-exclude / --path-include globs, * also matches
# /. ros2.deploy removes the files matching an exclude and no include; the target
# roots built from the debs pass them to dpkg.
ROS_TARGET_EXCLUDE=*/cmake/* *.cmake */include/* *.a *.pc /usr/share/doc/*
ROS_TARGET_INCLUDE=*/python3.*/include/* */python3.*/*/include/*

ROS2_PATCH_DIRS=ament/ament_cmake \
		ros2-rust/ros2_rust/rclrs \
		ros2-vendors/asio_vendor \
		ros2-vendors/sqlite_vendor \
		ros2-vendors/pyyaml_vendor \
		ros2/libyaml_vendor \
		ros2/rosbag2/mcap_vendor \
		ros2/ament_cmake_ros \
		ros2/rcl \
		ament/googletest \
		ament/uncrustify_vendor \
		eclipse-iceoryx/iceoryx \
                eclipse-cyclonedds/cyclonedds \
                eProsima/Fast-DDS \
                osrf/osrf_testing_tools_cpp \
                ros/class_loader \
                ros/urdfdom \
		ros2/geometry2 \
                ros2/mimick_vendor \
                ros2/rclcpp \
                ros2/rclpy \
                ros2/rcpputils \
                ros2/rcutils \
                ros2/rmw \
                ros2/rmw_implementation \
                ros2/rosbag2 \
                ros2/ros2_tracing \
                ros2/ros2cli \
                ros2/yaml_cpp_vendor

ROS2_MIXINS=vxworks warnings-low build-testing-off

# Check if ROS2_MIXINS contains "build-testing-off"
ifeq ($(findstring build-testing-off,$(ROS2_MIXINS)),build-testing-off)
ROS_IGNORE_TESTING_DIRS = osrf/osrf_testing_tools_cpp \
                          ament/google_benchmark_vendor \
                          ros2/mimick_vendor \
                          ros2/performance_test_fixture \
                          ament/googletest \
                          ros2/test_interface_files \
                          ros2/rcl_interfaces/test_msgs \
                          ros2/ament_cmake_ros/rmw_test_fixture \
                          ros2/ament_cmake_ros/rmw_test_fixture_implementation \
                          ros2/launch/launch_testing \
                          ros2/launch/launch_testing_ament_cmake \
                          ros2/launch/launch_pytest \
                          ros2/launch_ros/launch_testing_ros \
                          ros2/examples/launch_testing \
                          ros2/ros_testing \
                          ros2/ros2cli/ros2cli_test_interfaces \
                          ros2/ros2cli/ros2lifecycle_test_fixtures \
                          ros2/rosbag2/rosbag2_test_common \
                          ros2/rosbag2/rosbag2_test_msgdefs \
                          ros2/rosbag2/rosbag2_tests \
                          ros2/rosbag2/rosbag2_performance
endif

# Ignore not used
ROS_IGNORE_DIRS=ros-visualization \
		ros2/rviz \
                ros-planning \
                ros2/rmw_zenoh \
                gazebo-release/gz_cmake_vendor \
                gazebo-release/gz_math_vendor \
                gazebo-release/gz_utils_vendor \
		$(ROS_IGNORE_TESTING_DIRS)

# Ignore Python-specific packages
ROS_IGNORE_PYTHON_DIRS+= \
                ament/ament_cmake/ament_cmake_pytest \
                osrf/osrf_pycommon \
                ros2/demos/demo_nodes_py \
                ros2/geometry2/tf2_py \
                ros2/kdl_parser/kdl_parser_py \
                ros2/rclpy \
                ros2/rosidl_python/rosidl_generator_py \
                ros-visualization/rqt/rqt_gui_py

ROS2_EXAMPLES=examples_rclcpp_minimal_timer \
              examples_rclcpp_minimal_client \
              examples_rclcpp_minimal_service \
              examples_rclcpp_minimal_publisher \
              examples_rclcpp_minimal_subscriber \
              examples_rclpy_* \
              demo_nodes_cpp \
              demo_nodes_py \
              dummy_robot

ROS2_PYTHON_TOOLS=ros2action ros2cli ros2component ros2doctor \
	ros2interface ros2lifecycle ros2multicast ros2node ros2param ros2pkg \
	ros2run ros2service ros2topic

ROS2_UR_DEPS=tf2_geometry_msgs trajectory_msgs yaml_cpp_vendor

# Rust client library (ament_cargo). Building up-to rclrs pulls its Rust deps
# (rosidl_runtime_rs, rosidl_generator_rs). Imported via files/<distro>/rust.repos;
# built by colcon-cargo/colcon-ros-cargo with the SDK Rust toolchain.
# VxWorks Rust target triple + where our patched crates live (patched libloading
# etc.), referenced by the generated src/.cargo/config.toml.
# Rust target triple built from the established $(TGT_ARCH) convention
# (defs.vxworks.mk; x86_64/aarch64/... ) so ARM/RISC-V ports work unchanged.
# Never hardcode the arch here.
ROS2_RUST_TARGET=$(TGT_ARCH)-wrs-vxworks
ROS2_RUST=rclrs examples_rclrs_minimal_pub_sub

# rmw_iceoryx2_cxx: only on VxWorks 26.09. Its layer patches (rmw_iceoryx2/usr_src)
# exist only on the lyrical-release-26.09 layer branch; iceoryx2.repos is imported for
# 26.09 only (pkg/ros2/Makefile, files/lyrical/26.09/).
ifeq ($(WIND_RELEASE_ID),26.09)
ROS2_BASE+= rmw_iceoryx2_cxx
ROS2_PATCH_DIRS+= ekxide/rmw_iceoryx2
ROS_IGNORE_DIRS+= ekxide/rmw_iceoryx2/rmw_iceoryx2_cxx_test_msgs \
		ekxide/rmw_iceoryx2/rmw_iceoryx2_cxx_demo_nodes
endif

PKG_PKGS_UP_TO+= $(ROS2_BASE) $(ROS2_EXAMPLES) $(ROS2_RUST)

#	pendulum_control

