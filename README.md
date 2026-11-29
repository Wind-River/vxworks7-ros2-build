# VxWorks® 7 ROS 2 Build

## VxWorks SDK and ROS 2 support

Wind River provides VxWorks ROS 2 build for selected SDKs and ROS 2 releases, see the following table for more details. The latest ROS 2 release is `lyrical` and the latest VxWorks SDK is `26.09`; `26.03` is still built.

| VxWorks | QEMU x86_64 | Raspberry Pi 4 |
|---|---|---|
| 26.09 | ![ ](https://github.com/Wind-River/vxworks7-ros2-build/actions/workflows/lyrical-26.09-qemu.yaml/badge.svg) | ![ ](https://github.com/Wind-River/vxworks7-ros2-build/actions/workflows/lyrical-26.09-raspberrypi4b.yaml/badge.svg) |
| 26.03 | ![ ](https://github.com/Wind-River/vxworks7-ros2-build/actions/workflows/lyrical-26.03-qemu.yaml/badge.svg) | ![ ](https://github.com/Wind-River/vxworks7-ros2-build/actions/workflows/lyrical-26.03-raspberrypi4b.yaml/badge.svg) |

## Prebuilt image

Prebuilt VxWorks ROS 2 images for the `lyrical` distributions are available for testing and can be downloaded from their respective GitHub Actions workflows

## Overview

The VxWorks 7 ROS 2 Build project provides a build environment to automate building
ROS 2 with a VxWorks SDK.

The Robot Operating System 2 is a set of software libraries and tools that
aid in building robot applications. ROS 2 is a re-architecture of the
framework to include support for new use cases.

These new use cases include:
* Teams of multiple robots
* Small embedded platforms
* Real-time systems
* Non-ideal networks
* Production environment
* Design patterns for building and structuring systems

The default configuration build configuration will build a minimal set of
ROS 2 packages are necessary for running the Turtlebot 3 and example Python and C++ applications.

This configuration is suited for prototyping and personal
use.  Please refer to the details of each ROS 2 package for details
on what requirements and terms of use they may have.

*NOTE*: ROS 2 is not part of any VxWorks® product. If you need help,
use the resources available or contact your Wind River sales representative
to arrange for consulting services.

## Project License

The source code for this project is provided under the Apache 2.0 license.
Text for the ROS 2 dependencies and other applicable license notices can be found in
the LICENSE file in the project top level directory. Different
files may be under different licenses. Each source file should include a
license notice that designates the licensing terms for the respective file.

*NOTE*: Your use of the VxWorks SDK is subject to the non-commercial use
license agreement that accompanies the software (the "License"). To review
the License, please read the file NCLA.txt which can be viewed from a
browser here: Non-Commercial License Agreement.

By downloading, installing or using the software, you acknowledge that you
have read, understand, and are agreeing to the terms of the License.
Subject to the License, you can proceed to download the VxWorks SDK.

## Prerequisite(s)

* Download a VxWorks Software Development Kit from Wind River Labs
   * [26.09 or 26.03 SDK](https://forums.windriver.com/t/vxworks-software-development-kit-sdk/43)

* The build system will need to download source code from github.com and bitbucket.org.  A
  working Internet connection with access to both sites is required.

For the standard build, you must also have:

* Supported Linux host for both ROS 2 and VxWorks 7
   * ROS 2 Target Platforms
      * http://www.ros.org/reps/rep-2000.html
   * VxWorks 7 26.09
      * https://docs.windriver.com/bundle/vxworks_release_notes_26_09/page/index-release_notes.html
   * VxWorks 7 26.03
      * https://docs.windriver.com/bundle/vxworks_release_notes_26_03/page/index-release_notes.html
   * For ROS 2 Lyrical Luth, Ubuntu (26.04) 64-bit LTS is the Tier 1 host
* Docker Engine installed on your Linux host
   * https://docs.docker.com/engine/install/ubuntu/

## Branches

The following branches are active

- [x] `master` - builds ROS2 `lyrical` against the VxWorks `26.09` or `26.03` SDK depending on what VxWorks SDK and what Docker image are used

## Directory Structure

The project uses Makefile to invoke a ros2 and turtlebot3 `colcon`-based build and also builds some dependencies.

```bash
├── pkg
│   ├── asio        - Fast-RTPS dependency
│   ├── colcon      - build dependency
│   ├── eigen       - Eigen library
│   ├── netifaces   - ROS 2 dependency   
│   ├── python      - Python build
│   ├── pyyaml      - ROS 2 dependency
│   ├── ros2        - ROS 2 middleware
│   ├── sdk         - various SDK improvements necessary to build ROS 2
│   ├── tinyxml2    - Fast-RTPS dependency
│   ├── turtlebot3  - Turtlebot3 packages
│   └── unixextra   - extra Unix functions necessary to build ROS 2
```

After the build following artifacts will be created under the `output.<bsp>` directory, one per BSP of the
sourced SDK (the harness `TGT_BSP`: `output.itl_generic` for qemu, `output.rpi_4` for raspberrypi4b):

```bash
output.itl_generic
├── build
│   ├── asio        - pkg build artifacts
│   ├── eigen
│   ├── pyyaml
│   ├── ros2
│   │   ├── patches
│   │   └── ros2_ws - ROS 2 workspace
│   ├── tinyxml2
│   └── unixextra
├── downloads
└── export
    ├── deploy      - a ready-to-deploy filesystem with ROS 2 libraries and binaries
    └── root        - development artifacts with ROS 2 libraries and headers
```

## ROS 2 VxWorks patches

Patches are necessary to build ROS 2 for VxWorks and are located in the separate [`layer` repository](https://github.com/Wind-River/vxworks7-layer-for-ros2)
The repository is cloned during the build to the *patches* dir.

```bash
output.itl_generic
├── build
│   ├── ros2
│   │   ├── patches
```

A corresponding branch is selected automatically based on the VxWorks and ROS 2 releases.

## Build ROS 2 and its dependencies

### Clone this repository using the `master` branch

```bash
git clone https://github.com/Wind-River/vxworks7-ros2-build.git
cd vxworks7-ros2-build
```

### Build Docker image

A Docker (Ubuntu 26.04) based build is recommended to avoid the necessity of installing build dependencies.

```bash
docker build --no-cache -t vxbuild:26.04 Docker/26.04/vxbuild/.
docker build --no-cache -t vxros2build:lyrical Docker/26.04/vxros2build/.
```

### Download and extract the VxWorks SDK

The `26.09` SDK for IA - QEMU x86_64 (for `26.03`: `wrsdk-vxworks7-qemu-1.17.0`) shall be used from https://forums.windriver.com/t/vxworks-software-development-kit-sdk/43

```bash
cd ~/Downloads 
wget https://d13321s3lxgewa.cloudfront.net/wrsdk-vxworks7-qemu-1.18.0.tar.bz2
mkdir ~/Downloads/wrsdk && cd ~/Downloads/wrsdk
tar -jxvf ~/Downloads/wrsdk-vxworks7-qemu-1.18.0.tar.bz2 --strip 1
```

The `26.09` SDK for Raspberry Pi 4 (for `26.03`: `wrsdk-vxworks7-raspberrypi4b-1.9.0`) shall be used from https://forums.windriver.com/t/vxworks-software-development-kit-sdk/43

```bash
cd ~/Downloads 
wget https://d13321s3lxgewa.cloudfront.net/wrsdk-vxworks7-raspberrypi4b-1.10.0.tar.bz2
mkdir ~/Downloads/wrsdk && cd ~/Downloads/wrsdk
tar -jxvf ~/Downloads/wrsdk-vxworks7-raspberrypi4b-1.10.0.tar.bz2 --strip 1
```

### Run Docker image e.g. `lyrical`

```bash
cd vxworks7-ros2-build
docker run -ti -h vxros2 -v ~/Downloads/wrsdk:/wrsdk -v $PWD:/work vxros2build:lyrical
```

By default it runs as a user ```wruser``` with ```uid=1000(wruser) gid=1000(wruser)```, if you have different ids, run it as

```bash
$ docker run -ti -h vxros2 -e UID=`id -u` -e GID=`id -g` -v ~/Downloads/wrsdk:/wrsdk -v $PWD:/work vxros2build:lyrical
```

See [Dockerfile](Docker/vxbuild/Dockerfile) for the complete list of environment variables

### Start build

Inside the Docker container: check the `ROS_DISTRO` version, source the development environment, and start build

```bash
wruser@vxros2:/work source /wrsdk/sdkenv.sh

# check environment
wruser@vxros2:/work$ make info
DEFAULT_BUILD:      sdk unixextra asio tinyxml2 eigen libxml2 libxslt ros2 pyyaml netifaces lxml
WIND RELEASE:       26.03
ROS DISTRO:         lyrical
TARGET ARCH:        x86_64
TARGET PYTHON:      Python3.9
HOST PYTHON:        /wrsdk/vxsdk/host/x86_64-linux/bin/python3
CMAKE:              /wrsdk/vxsdk/host/x86_64-linux/bin/cmake
CURDIR:             /work
DOWNLOADS_DIR:      /work/output.itl_generic/downloads
PACKAGE_DIR:        /work/pkg
BUILD_DIR:          /work/output.itl_generic/build
EXPORT_DIR:         /work/output.itl_generic/export
ROOT_DIR:           /work/output.itl_generic/export/root
DEPLOY_DIR:         /work/output.itl_generic/export/deploy
WIND_CC_SYSROOT:    /wrsdk/vxsdk/sysroot
WIND_SDK_HOST_TOOLS:/wrsdk/vxsdk/host
3PP_DEPLOY_DIR:     /wrsdk/vxsdk/sysroot/usr/3pp/deploy
3PP_DEVELOP_DIR:    /wrsdk/vxsdk/sysroot/usr/3pp/develop

wruser@vxros2:/work make
wruser@vxros2:/work exit
```

Build artifacts are in the `export` directory

```bash
wruser@vxros2:/work ls output.itl_generic/export/deploy/
bin  lib  share  vxscript
```

Rebuild from scratch

```bash
wruser@vxros2:/work make distclean
wruser@vxros2:/work make
wruser@vxros2:/work exit
```

It could be that the build fails if it runs behind the firewall, see [#22](https://github.com/Wind-River/vxworks7-ros2-build/issues/22).
In this case, rerun it without a certificate check as

```bash
wruser@vxros2:/work WGET_OPT="--no-check-certificate -O" CURL="" make
```

### Speed up rebuilds with `ccache` (optional)

The ROS 2 C/C++ compile is the dominant build cost. `ccache` caches compiled
objects so unchanged sources are not recompiled on a rebuild. It is **opt-in**:
set `CCACHE_DIR` (with `ccache` installed) and build normally — the Makefile
auto-enables ccache whenever `CCACHE_DIR` is set.

```bash
# ccache must be installed (apt-get install -y ccache)
export CCACHE_DIR=$HOME/.ccache-vxros2       # setting this enables ccache
export CCACHE_COMPILERCHECK=content          # hash wr-cc/wr-c++ by content
export CCACHE_MAXSIZE=10G

make fs                        # first build populates the cache (all misses)
make distclean && make fs
ccache -s                      # rebuild shows direct cache hits -> faster compile
```

When `CCACHE_DIR` is set, the build sets `CMAKE_<LANG>_COMPILER_LAUNCHER=ccache`
for the colcon build so the host `ccache` fronts `wr-cc`/`wr-c++`. No wrapper
script is used. The build also normalizes `LD_LIBRARY_PATH` before invoking
colcon: `sdkenv.sh` appends the SDK host lib dirs starting from an unset
variable, which leaves a trailing `:` — an empty path element that the dynamic
loader treats as the current directory. During the build the compiler runs with
its working directory inside each package's build dir; for `zstd_vendor` that
dir contains a freshly-built VxWorks `libzstd.so.1`. Since the dynamically-linked
host `ccache` depends on `libzstd.so.1`, the loader would otherwise resolve that
dependency from `.` (the VxWorks lib), which needs `libc.so.1` and makes `ccache`
crash (`libc.so.1: cannot open shared object file`). Stripping the empty element
fixes it. `wr-cc`/`wr-c++` are statically linked and unaffected.

Notes: accelerates **compiles only** (not vcs fetch / cmake configure / rosidl
codegen); use a persistent `CCACHE_DIR` so the cache survives `make distclean`.
Unset `CCACHE_DIR` for a plain build with no caching. CI sets `CCACHE_DIR` and
caches it via `actions/cache` (see `.github/workflows/vxworks-ros2-build.yaml`).

## Run ROS 2 examples

QEMU is used to boot VxWorks and run Python and C++ ROS 2 examples, for that `tap0` interface shall be configured.

```bash
sudo apt-get install uml-utilities
sudo tunctl -u $USER -t tap0
sudo ifconfig tap0 192.168.200.254 up
```

The QEMU each target is tested with is set per VxWorks release in
`pkg/sdk/files/<release>/defs.sdk.mk`, per target arch: `QEMU_REPO_<arch>` (the
full repo), `QEMU_RELEASE_<arch>` (a release in it, or `host` for the host's
distro QEMU) and `QEMU_BIN` (`qemu-system-<arch>`). For 26.03 and 26.09 (the same):

| Target | QEMU |
|--------|------|
| x86_64 | the host's distro QEMU (`sudo apt-get install qemu-system-x86`) |
| aarch64 (raspi4b) | `qemu-system-aarch64-raspi4` from https://github.com/razr/qemu-raspi4-deb release `v11.1.91-raspi4genet4` (stock QEMU cannot boot it) |

`make qemu-env` writes the values for the sourced SDK to `output.<bsp>/qemu.env`; the CI
`setup-qemu` action installs from it, and the toolkit's `manifest.json` records it.

A filesystem with ROS 2 artifacts needs to be prepared to boot with VxWorks.

### Create an HDD image

Run `x86_64` QEMU with a prebuilt VxWorks kernel and a prepared HDD image.

#### Run `make image`

It will automatically create an image.

```bash
$ sudo apt-get install dosfstools fusefat
$ make image
```

#### Create an HDD image manually

If you want to do it manually, run

```bash
$ echo create a ready-to-deploy filesystem
$ make fs

$ echo create a disk sized to the content
$ dd if=/dev/zero of=./output.itl_generic/ros2.img count=$(mk/usr/image-size.sh output.itl_generic/export/deploy) bs=1M
$ echo format it as a FAT32
$ mkfs.vfat -F 32 ./output.itl_generic/ros2.img

$ echo mount, copy, unmount, you need to be `sudo`
$ mkdir -p ~/tmp/mount
$ sudo mount -o loop -t vfat ./output.itl_generic/ros2.img ~/tmp/mount
$ sudo cp -r -L ./output.itl_generic/export/deploy/* ~/tmp/mount/.
$ sudo umount ~/tmp/mount
```

### List the built ROS 2 packages

```bash
$ make ros2-packages-list      # after make fs: output.itl_generic/ros2-packages.md
```

The Markdown list has each package's version and license, and whether it is on the
target. See also [supported platforms](docs/supported-platforms.md).

### Run `x86_64 QEMU`

```bash
sudo qemu-system-x86_64 -m 2G -machine q35 -cpu Nehalem -kernel ~/Downloads/wrsdk/vxsdk/bsps/*/vxWorks \
-net nic -net tap,ifname=tap0,script=no,downscript=no -display none -serial mon:stdio \
-append "bootline:fs(0,0)host:/vxWorks h=192.168.200.254 e=192.168.200.1 g=192.168.200.254 u=ftp pw=ftp123 o=gei0 s=/ata0/vxscript" \
-device ich9-ahci,id=ahci -drive file=./output.itl_generic/ros2.img,if=none,id=ros2disk,format=raw -device ide-hd,drive=ros2disk,bus=ahci.0
```

The HDD image is mounted inside VxWorks under the `/usr` directory, and its `opt`
directory under `/opt`. ROS 2 is in `/opt/ros/lyrical`, as in the Debian build;
everything else (the SDK runtime libraries, `unixextra`, the target Python modules)
is in `/usr`. `/usr/vxscript` sets `LD_LIBRARY_PATH`, `VXE_PATH`, `AMENT_PREFIX_PATH` and
`PYTHONPATH` for both.

```bash
-> ls "/usr"
/usr/bin
/usr/lib
/usr/share
/usr/opt
/usr/vxscript
-> ls "/opt/ros/lyrical"
/opt/ros/lyrical/bin
/opt/ros/lyrical/lib
/opt/ros/lyrical/share
```

### Telnet to the VxWorks QEMU target

```bash
telnet 192.168.200.1
```

### Raspberry Pi 4

Follow [README](https://d13321s3lxgewa.cloudfront.net/downloads/wrsdk-vxworks7-docs/2509/README_raspberrypi4b.html) to deploy VxWorks on the SDCard.
Copy the content of the `deploy` directory to the '/usr' directory of the SDCard

```bash
$ sudo cp -r -L ./output.itl_generic/export/deploy/* /usr/.
```

### Run ROS 2 C++ examples

It is possible to run examples by directly invoking binaries

```bash
-> cmd
[vxWorks *]# /opt/ros/lyrical/lib/examples_rclcpp_minimal_timer/timer_lambda
Launching process 'timer_lambda' ...
Process 'timer_lambda' (process Id = 0xffff80000046f070) launched.
[INFO] [minimal_timer]: Hello, world!
[INFO] [minimal_timer]: Hello, world!
```

Or by using the `ros2cli` interface

```bash
-> cmd
[vxWorks *]# python3 ros2 run examples_rclcpp_minimal_timer timer_lambda
Launching process 'python3' ...
Process 'python3' (process Id = 0xffff800008268ac0) launched.
[INFO] [minimal_timer]: Hello, world!
[INFO] [minimal_timer]: Hello, world!
```

### Run ROS 2 Python examples

It is possible to run examples by directly invoking Python scripts. First, figure out the full path.

```bash
[vxWorks *]# python3 ros2 pkg executables --full-path demo_nodes_py
 Launching process 'python3' ...
 Process 'python3' (process Id = 0xffff80000046f070) launched.
/opt/ros/lyrical/lib/demo_nodes_py/add_two_ints_client
/opt/ros/lyrical/lib/demo_nodes_py/add_two_ints_client_async
/opt/ros/lyrical/lib/demo_nodes_py/add_two_ints_server
/opt/ros/lyrical/lib/demo_nodes_py/listener
/opt/ros/lyrical/lib/demo_nodes_py/listener_qos
/opt/ros/lyrical/lib/demo_nodes_py/listener_serialized
/opt/ros/lyrical/lib/demo_nodes_py/talker
/opt/ros/lyrical/lib/demo_nodes_py/talker_qos
```

Then invoke the Python interpreter and pass the script as a parameter

```bash
[vxWorks *]# python3 /opt/ros/lyrical/lib/demo_nodes_py/talker
[INFO] [talker]: Publishing: "Hello World: 0"
[INFO] [talker]: Publishing: "Hello World: 1"
```

Or by using the `ros2cli` interface

```bash
[vxWorks *]# python3 ros2 run demo_nodes_py talker
Launching process 'python3' ...
Process 'python3' (process Id = 0xffff800008269c00) launched.

[INFO] [talker]: Publishing: "Hello World: 0"
[INFO] [talker]: Publishing: "Hello World: 1"
```

### Run SROS2 examples

Use Docker image to create keystore, keys, and certificates for the talker and listener nodes.

```bash
source /opt/ros/lyrical/setup.sh

ros2 security create_keystore demo_keystore
ros2 security create_enclave demo_keystore /talker_listener/talker
ros2 security create_enclave demo_keystore /talker_listener/listener
```

Copy directory `demo_keystore` to the `deploy`, and create `ros2.img`

```bash
cp demo_keystore output.itl_generic/export/deploy/.
make image
```

Start QEMU, enable security and run SROS2 example.

```bash
sudo qemu-system-x86_64 -m 2G -machine q35 -cpu Nehalem -kernel ~/Downloads/wrsdk/vxsdk/bsps/*/vxWorks \
-net nic -net tap,ifname=tap0,script=no,downscript=no -display none -serial mon:stdio \
-append "bootline:fs(0,0)host:/vxWorks h=192.168.200.254 e=192.168.200.1 g=192.168.200.254 u=ftp pw=ftp123 o=gei0 s=/ata0/vxscript" \
-device ich9-ahci,id=ahci -drive file=./output.itl_generic/ros2.img,if=none,id=ros2disk,format=raw -device ide-hd,drive=ros2disk,bus=ahci.0

-> cmd
[vxWorks *]# set env "ROS_SECURITY_ENABLE=true"

[vxWorks *]# python3 ros2 run demo_nodes_cpp talker --ros-args --enclave /talker_listener/talker
[INFO] [1724090590.900000000] [rcl]: Found security directory: /usr/demo_keystore/enclaves/talker_listener/talker
[INFO] [1724090592.800000000] [talker]: Publishing: 'Hello World: 1'
[INFO] [1724090593.800000000] [talker]: Publishing: 'Hello World: 2'
```

### Run `dummy_robot`, see [this](https://docs.ros.org/en/lyrical/Tutorials/Demos/dummy-robot-demo.html) tutorial for more details

On the VxWorks side

```bash
[vxWorks *]# python3 ros2 launch dummy_robot_bringup dummy_robot_bringup_launch.py
Launching process 'python3' ...
```

Start RViz on your Linux machine to see a robot arm moving, or run

```bash
~/ros2_native_ws$ ros2 topic list
/joint_states
/map
/parameter_events
/robot_description
/scan
/tf
/tf_static
```

## Build a simple CMake-based OSS project

```bash
$ cd vxworks7-ros2-build
$ docker run -ti -h vxros2 -v ~/Downloads/wrsdk:/wrsdk -v $PWD:/work vxros2build:lyrical
wruser@vxros2:/work$ source /wrsdk/sdkenv.sh

wruser@vxros2:/work$ git clone https://github.com/ttroy50/cmake-examples.git
wruser@vxros2:/work$ cd cmake-examples/01-basic/A-hello-cmake; mkdir vxworks-build; cd vxworks-build
wruser@vxros2:/work/cmake-examples/01-basic/A-hello-cmake/vxworks-build$ cmake .. -DCMAKE_TOOLCHAIN_FILE=/work/buildspecs/cmake/toolchain.cmake
-- The C compiler identification is Clang 9.0.1
-- The CXX compiler identification is Clang 9.0.1
-- Check for working C compiler: /wrsdk/toolkit/host_tools/x86_64-linux/bin/wr-cc
-- Check for working C compiler: /wrsdk/toolkit/host_tools/x86_64-linux/bin/wr-cc -- works
-- Detecting C compiler ABI info
-- Detecting C compiler ABI info - done
-- Detecting C compile features
-- Detecting C compile features - done
-- Check for working CXX compiler: /wrsdk/toolkit/host_tools/x86_64-linux/bin/wr-c++
-- Check for working CXX compiler: /wrsdk/toolkit/host_tools/x86_64-linux/bin/wr-c++ -- works
-- Detecting CXX compiler ABI info
-- Detecting CXX compiler ABI info - done
-- Detecting CXX compile features
-- Detecting CXX compile features - done
-- Configuring done
-- Generating done
-- Build files have been written to: /work/cmake-examples/01-basic/A-hello-cmake/vxworks-build

wruser@vxros2:/work/cmake-examples/01-basic/A-hello-cmake/vxworks-build$ make
Scanning dependencies of target hello_cmake
[ 50%] Building CXX object CMakeFiles/hello_cmake.dir/main.cpp.o
[100%] Linking CXX executable hello_cmake
[100%] Built target hello_cmake
```

## Native ROS 2 compilation

Native ROS 2 is used mostly for fast prototyping during ROS 2 development. Use the same docker image for that.

```bash
$ cd vxworks7-ros2-build
$ docker run -ti -h ros2native -v $PWD:/work vxros2build:lyrical
wruser@ros2native:/work$ mkdir -p ros2_native/src && cd ros2_native
wruser@ros2native:/work/ros2_native$ vcs import src < /work/output.itl_generic/build/ros2/ros2_ws/ros2.repos
wruser@ros2native:/work/ros2_native$ colcon build --merge-install --cmake-force-configure --packages-up-to-regex \
   examples_rclcpp_minimal_timer \
   examples_rclcpp_minimal_client \
   examples_rclcpp_minimal_service \
   examples_rclcpp_minimal_publisher \
   examples_rclpy_* \
   demo_nodes_cpp \
   demo_nodes_py \
   dummy_robot \
   ros2action ros2cli ros2component ros2doctor \
   ros2interface ros2lifecycle ros2multicast ros2node ros2param ros2pkg \
   ros2run ros2service ros2topic sros2 \
   --cmake-args -DCMAKE_BUILD_TYPE:STRING=Debug -DBUILD_TESTING:BOOL=OFF -DSECURITY=ON

wruser@ros2native:/work/ros2_native/install$ source setup.bash
wruser@ros2native:/work/ros2_native/install$ ros2 run demo_nodes_py talker
[INFO] [talker]: Publishing: "Hello World: 0"
[INFO] [talker]: Publishing: "Hello World: 1"
```

## VxWorks ROS 2 development

The following example shows how to develop and run ROS 2 package called `my_package` under VxWorks. It is recommended to prototype it first under the native ROS 2 build environment that contains the same ROS 2 version as a VxWorks one. After the package is developed and tested, it can be copied and compiled under VxWorks ROS 2 build environment.

### Step 1: create and test a new ROS 2 package under the native ROS 2 build environment

1. Follow [the procedure](#native-ros2-compilation) of how to prepare native ROS 2 build environment.
2. Create a new ROS 2 package

```bash
wruser@ros2native:/work$ cd ros2_native/src
wruser@ros2native:/work/ros2_native/src$ source ../install/setup.bash
wruser@ros2native:/work/ros2_native/src$ ros2 pkg create --build-type ament_cmake my_package
going to create a new package
package name: my_package
destination directory: /work/ros2_ws/src
package format: 3
version: 0.0.0
description: TODO: Package description
maintainer: ['wruser <wruser@todo.todo>']
licenses: ['TODO: License declaration']
build type: ament_cmake
dependencies: []
creating folder ./my_package
creating ./my_package/package.xml
creating source and include folder
creating folder ./my_package/src
creating folder ./my_package/include/my_package
creating ./my_package/CMakeLists.txt
```

3. Create `my_package.cpp` file

```bash
wruser@ros2native:/work/ros2_native/src$ cd my_package/src
wruser@ros2native:/work/ros2_native/src/my_package/src$ cat > my_package.cpp <<EOF
#include <iostream>

using namespace std;

int main(int argc, char * argv[])
{
  cout << "Hello World!" << endl;
  return 0;
}
EOF
```

4. Modify `CMakeLists.txt` to build `my_package`

Add the following lines to the `CMakeLists.txt` before `if(BUILD_TESTING)`

```bash
add_executable(my_package src/my_package.cpp)

install(TARGETS
  my_package
  DESTINATION lib/${PROJECT_NAME}
)
```

You can use `sed` for it.

```bash
wruser@ros2native:/work/ros2_native/src/my_package$ sed -i '/find_package(<depen/aadd_executable(my_package src/my_package.cpp)\ninstall(TARGETS\n  my_package\n  DESTINATION lib/\${PROJECT_NAME}\n)' CMakeLists.txt
```

5. Build `my_package`

```bash
wruser@ros2native:/work/ros2_native/src/my_package$ cd ../..
wruser@ros2native:/work/ros2_native$ colcon build --merge-install --packages-up-to my_package
```

6. Run `my_package`

```bash
wruser@ros2native:/work/ros2_native$ source install/setup.bash
wruser@ros2native:/work/ros2_native/install$ ros2 run my_package my_package
Hello World!
```

### Step 2: Build and run a new ROS 2 package under VxWorks ROS 2 build environment

1. Start docker and copy `my_package` to the VxWorks `ros2_ws` workspace

```bash
$ docker run -ti -h vxros2 -v ~/Downloads/wrsdk:/wrsdk -v $PWD:/work vxros2build:lyrical
wruser@vxros2:/work$ cp -r ros2_native/src/my_package build/ros2/ros2_ws/src/.
```

2. Rebuild ROS 2 with `my_package`

```bash
wruser@vxros2:/work$ source /wrsdk/sdkenv.sh
wruser@vxros2:/work$ rm /work/build/.stamp/ros2.build
wruser@vxros2:/work$ PKG_PKGS_UP_TO=my_package DEFAULT_BUILD=ros2 make
wruser@vxros2:/work$ exit
```

3. Create `ros2.img` as described [here](#create-an-hdd-image) and start QEMU

```bash
$ sudo qemu-system-x86_64 -m 2G -machine q35 -cpu Nehalem -kernel ~/Downloads/wrsdk/vxsdk/bsps/*/vxWorks \
-net nic -net tap,ifname=tap0,script=no,downscript=no -display none -serial mon:stdio \
-append "bootline:fs(0,0)host:/vxWorks h=192.168.200.254 e=192.168.200.1 g=192.168.200.254 u=ftp pw=ftp123 o=gei0 s=/ata0/vxscript" \
-device ich9-ahci,id=ahci -drive file=./output.itl_generic/ros2.img,if=none,id=ros2disk,format=raw -device ide-hd,drive=ros2disk,bus=ahci.0
```

4. Setup environment variables and run `my_package`

```bash
-> cmd
[vxWorks *]# python3 ros2 run my_package my_package
Launching process 'python3' ...
Process 'python3' (process Id = 0xffff80000036cb10) launched.
Hello World!
```

## Legal Notices

All product names, logos, and brands are property of their respective owners. All company,
product and service names used in this software are for identification purposes only.
Wind River and VxWorks are registered trademarks of Wind River Systems, Inc. UNIX is a
registered trademark of The Open Group.

Disclaimer of Warranty / No Support: Wind River does not provide support
and maintenance services for this software, under Wind River’s standard
Software Support and Maintenance Agreement or otherwise. Unless required
by applicable law, Wind River provides the software (and each contributor
provides its contribution) on an “AS IS” BASIS, WITHOUT WARRANTIES OF ANY
KIND, either express or implied, including, without limitation, any warranties
of TITLE, NONINFRINGEMENT, MERCHANTABILITY, or FITNESS FOR A PARTICULAR
PURPOSE. You are solely responsible for determining the appropriateness of
using or redistributing the software and assume any risks associated with
your exercise of permissions under the license.
