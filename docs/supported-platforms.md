# Lyrical Luth supported platforms on VxWorks

Modeled on [ROS Lyrical supported platforms](https://docs.ros.org/en/lyrical/Releases/lyrical/supported-platforms.html).
ROS 2 Lyrical is built from source for VxWorks 7 user space (RTPs) with this
repository. The platform is **Tier 3** in the sense of the
[ROS platform support tiers](https://docs.ros.org/en/lyrical/The-ROS2-Project/Platform-Support-Tiers.html):
the ROS development team does not run its test suite on it, and there are no
Debian or RPM packages or archives from the ROS project. The installation
instructions are in the [README](../README.md#build-ros-2-and-its-dependencies).

This repository runs its own CI on top of that: the GitHub Actions workflows
`lyrical-26.03-qemu` and `lyrical-26.03-raspberrypi4b` build ROS 2 every Sunday and
run the on-target tests (`tests/`) on QEMU; their results are public, and the
images and toolkits they build can be downloaded from the runs.

| Architecture | VxWorks 26.03 |
|---|---|
| amd64 (QEMU x86_64, BSP `itl_generic`) | Tier 3 |
| arm64 (Raspberry Pi 4, BSP `rpi_4`) | Tier 3 |
| arm32 | |

Build host: Ubuntu 26.04 in the `vxros2build:lyrical` Docker image
(`Docker/26.04/`).

To use ROS Lyrical on any Tier 3 platform, you must build ROS Lyrical from source.

## Minimum Language Requirements

| | VxWorks 26.03 | Source |
|---|---|---|
| C++ | C++17 (the Dinkum library has no C++20 headers) | `toolkit/AGENTS.md` |
| Python | 3.9 (3.9.23 in the SDK) | `pkg/sdk/README.md`, `wr-cc` SDK environment |
| Compiler | clang 18.1.8.2 (`wr-cc`, `wr-c++`) | SDK 1.17.0 |

Lyrical itself asks for C++20 and Python 3.12 - 3.14; this build uses C++17 and
Python 3.9 (the layer repository `vxworks7-layer-for-ros2` carries the source patches).

## Dependency Requirements

Versions of what the build uses from the SDK, QEMU x86_64 SDK 1.17.0
(`vxsdk/sysroot`, `vxsdk/host`). The Raspberry Pi 4 SDK (1.9.0) is not checked.

| Package | VxWorks 26.03 |
|---|---|
| CMake | 3.26.4 (SDK host tools) |
| EmPY | 3.3.4 (`pkg/ros2/files/lyrical/target-requirements.txt`) |
| NumPy | 1.22.3 |
| OpenCV | 4.5 (`libopencv_core.so.4.5` in the SDK) |
| OpenSSL | 3.5.4 |
| Python | 3.9.23 |

Gazebo, Ogre, Qt and PCL: not verified.

## Middleware Implementation support

The default middleware in ROS Lyrical is `rmw_fastrtps_cpp`.

| Middleware | VxWorks 26.03 |
|---|---|
| Fast-DDS | 3.6.2 |
| Cyclone DDS | 11.0.1 |
| Connext DDS | not verified |
| Zenoh | not built (`ros2/rmw_zenoh` is in `ROS_IGNORE_DIRS`) |

| Middleware Library | Middleware Provider | Tested on the target |
|---|---|---|
| `rmw_fastrtps_cpp` | eProsima Fast-DDS | `ros2/test04-talker`, `test06-talker-udpv4` |
| `rmw_cyclonedds_cpp` | Eclipse Cyclone DDS | `ros2/test07-talker-cyclonedds` |

The tests run in CI on QEMU x86_64 and on QEMU raspi4b (`tests/README.md`).

## ROS 2 packages built

`make ros2-packages-list` writes `output.<bsp>/ros2-packages.md`: every package the
build installed, with its version, license and whether it is on the target (in
`ros2.img`). It is generated from the install tree (`opt/ros/lyrical` below
`export/root`) and the deploy tree; run it after `make fs`.

## Known issues

- **Lowercase 8.3 file names on the image.** The VxWorks 26.03 SDK kernel is built
  with `DOSFS_COMPAT_NT=FALSE` (dosFs component default), so dosFs ignores the
  Windows NT lowercase flags (directory entry offset `0x0c`). A FAT writer that
  stores a lowercase 8.3 name such as `codecs.py` with those flags and no long name
  (current `fusefat`, mtools) shows it on the target as `CODECS.PY`, and Python
  cannot import it. `vxscript` turns the compatibility on at boot with
  `memset(&dosFsCompatNT, 1, 1)`: a one-byte write, because an assignment from the
  kernel shell writes 8 bytes and overwrites the next kernel variable.
