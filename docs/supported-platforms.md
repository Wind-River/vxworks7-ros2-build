# Lyrical Luth supported platforms on VxWorks

Modeled on [ROS Lyrical supported platforms](https://docs.ros.org/en/lyrical/Releases/lyrical/supported-platforms.html).
ROS 2 Lyrical is built from source for VxWorks 7 user space (RTPs) with this
repository. The platform is **Tier 3** in the sense of the
[ROS platform support tiers](https://docs.ros.org/en/lyrical/The-ROS2-Project/Platform-Support-Tiers.html):
the ROS development team does not run its test suite on it, and there are no
Debian or RPM packages or archives from the ROS project. The installation
instructions are in the [README](../README.md#build-ros-2-and-its-dependencies).

This repository runs its own CI on top of that: the GitHub Actions workflows
`lyrical-26.09-qemu`, `lyrical-26.09-raspberrypi4b`, `lyrical-26.03-qemu` and
`lyrical-26.03-raspberrypi4b` build ROS 2 every Sunday and
run the on-target tests (`tests/`) on QEMU; their results are public, and the
images and toolkits they build can be downloaded from the runs.

| Architecture | VxWorks 26.09 | VxWorks 26.03 |
|---|---|---|
| amd64 (QEMU x86_64, BSP `itl_generic`) | Tier 3 | Tier 3 |
| arm64 (Raspberry Pi 4, BSP `rpi_4`) | Tier 3 | Tier 3 |

Build host: Ubuntu 26.04 in the `vxros2build:lyrical` Docker image
(`Docker/26.04/`).

To use ROS Lyrical on any Tier 3 platform, you must build ROS Lyrical from source.

## Minimum Language Requirements

| | VxWorks 26.09 | VxWorks 26.03 |
|---|---|---|
| C++ | C++17 | C++17 |
| Python | 3.12 (3.12.13) | 3.9 (3.9.23) |
| Compiler | clang 21.1.8.1 (`wr-cc`, `wr-c++`) | clang 18.1.8.2 (`wr-cc`, `wr-c++`) |
| Rust | 1.85.0 (`rustc`, `cargo`) | 1.85.0 (`rustc`, `cargo`) |

Lyrical itself asks for C++20 and Python 3.12 - 3.14; this build uses C++17 and
the SDK's Python, 3.12 or 3.9 (the layer repository `vxworks7-layer-for-ros2` carries the source patches).

## Dependency Requirements

Versions of what the build uses from the SDK, QEMU x86_64 SDK 1.18.0 (26.09) and
1.17.0 (26.03) (`vxsdk/sysroot`, `vxsdk/host`). The Raspberry Pi 4 SDKs (1.10.0,
1.9.0) are not checked.

| Package | VxWorks 26.09 | VxWorks 26.03 |
|---|---|---|
| CMake | 3.26.4 | 3.26.4 |
| EmPY | 3.3.4 | 3.3.4 |
| NumPy | 2.1.1 | 1.22.3 |
| OpenCV | 4.5 | 4.5 |
| OpenSSL | 3.5.7 | 3.5.4 |
| Python | 3.12.13 | 3.9.23 |

Gazebo, Ogre, Qt and PCL: not verified.

## Middleware Implementation support

The default middleware in ROS Lyrical is `rmw_fastrtps_cpp`.

| Middleware | VxWorks 26.09 | VxWorks 26.03 |
|---|---|---|
| Fast-DDS | 3.6.2 | 3.6.2 |
| Cyclone DDS | 11.0.1 | 11.0.1 |
| Connext DDS | N/A: not built for VxWorks (no RTI Connext DDS; the `rmw_connextdds*` packages build empty) | N/A |
| iceoryx2 | 0.9.3 | not built |
| Zenoh | not built | not built |

| Middleware Library | Middleware Provider | Tested on the target |
|---|---|---|
| `rmw_fastrtps_cpp` | eProsima Fast-DDS | Yes |
| `rmw_cyclonedds_cpp` | Eclipse Cyclone DDS | Yes |
| `rmw_iceoryx2_cxx` | Eclipse iceoryx2 | Yes (VxWorks 26.09 only) |

The tests run in CI on QEMU x86_64 and on QEMU raspi4b (`tests/README.md`).

## ROS 2 packages built

`make ros2-packages-list` writes `output.<bsp>/ros2-packages.md`: every package the
build installed, with its version, license and whether it is on the target (in
`ros2.img`). It is generated from the install tree (`opt/ros/lyrical` below
`export/root`) and the deploy tree; run it after `make fs`.

## Known issues

VxWorks 26.09.

- **Lowercase 8.3 file names on the image.** The SDK kernel is built
  with `DOSFS_COMPAT_NT=FALSE` (dosFs component default), so dosFs ignores the
  Windows NT lowercase flags (directory entry offset `0x0c`). A FAT writer that
  stores a lowercase 8.3 name such as `codecs.py` with those flags and no long name
  (current `fusefat`, mtools) shows it on the target as `CODECS.PY`, and Python
  cannot import it. `vxscript` turns the compatibility on at boot with
  `memset(&dosFsCompatNT, 1, 1)`: a one-byte write, because an assignment from the
  kernel shell writes 8 bytes and overwrites the next kernel variable.
- **`_rtld_dladdr` for libcrypto.** The SDK `libcrypto.so.3` is built
  with OpenSSL's `dlfcn` DSO method and needs `_rtld_dladdr` and the other
  `_rtld_*` loader functions. They come from the static `libdl.a`, so an
  executable must export them; it exports by default only those its own shared
  libraries use. Without the export, loading `librmw_fastrtps_cpp.so` fails with
  `Undefined PLT symbol "_rtld_dladdr"`. `buildspecs/cmake/toolchain.cmake` links
  every executable with `-Wl,--export-dynamic-symbol=_rtld_*`; executables built
  without this toolchain need the same flag.
- **Thread stacks with `rmw_iceoryx2_cxx`.** iceoryx2 needs up to about 210 KB of
  stack per rmw call (`rmw_create_publisher` 206 KB, `rmw_wait` 187 KB,
  `rmw_shutdown` 125 KB, measured on QEMU). A VxWorks `std::thread` gets 60 KB and
  a pthread 20 KB by default. `rmw_iceoryx2_cxx` raises the `std::thread` stack to
  512 KB when it initializes, which covers the threads of `rclcpp`. A raw pthread
  that calls into ROS 2 needs a larger stack: set it with `pthread_attr_setstacksize`,
  or for all pthreads of the RTP with the environment variable
  `PTHREAD_STACK_SIZE_DEFAULT` (e.g. `0x80000`).
- **Record locks are released by path-based calls.** VxWorks releases all
  `fcntl()` record locks a process holds on a file whenever a descriptor of that
  file is closed in the process, and its I/O system opens and closes files on its
  own: `readdir()` `lstat()`s every entry it returns, and `stat()`, `access()` and
  `chmod()` by path are an open, an ioctl and a close. A process that lists the
  directory of a file it has locked, or `stat()`s that file, loses the lock.
  iceoryx2 marks a live node with such a lock and lists the node directory, so
  another process saw the node as dead and removed it. The iceoryx2 of
  `iceoryx2.repos` sets its locks again after each of these calls; the lock is not
  held in between. Other code that relies on `fcntl()` locks needs the same care.
