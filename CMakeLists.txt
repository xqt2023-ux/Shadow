cmake_minimum_required(VERSION 3.5)
project(download-shadow)

option(USE_CUDA "Use CUDA" ON)
option(USE_CUDNN "Use CUDNN for acceleration" ON)
option(USE_TensorRT "Use TensorRT for acceleration" ON)

list(APPEND CMAKE_MODULE_PATH ${PROJECT_SOURCE_DIR}/cmake/modules)
include(cmake/Utils.cmake)

find_os_arch(platform arch)

set(libshadow_name "libshadow")

if (${platform} STREQUAL "linux")
  get_os_version(os_version)
  set(libshadow_name "${libshadow_name}-ubuntu-${os_version}-x86_64")
  set(runner_bin "${PROJECT_SOURCE_DIR}/bin/runner_linux_amd64")
elseif (${platform} STREQUAL "darwin")
  set(libshadow_name "${libshadow_name}-darwin-x86_64")
  set(runner_bin "${PROJECT_SOURCE_DIR}/bin/runner_darwin_amd64")
else ()
  message(FATAL_ERROR "Unsupported platform ${platform}")
endif ()

if (${USE_CUDA})
  find_package(CUDA REQUIRED QUIET)
  set(libshadow_name "${libshadow_name}-cuda-${CUDA_VERSION}")
  if (${USE_CUDNN})
    find_package(CUDNN REQUIRED QUIET)
    set(libshadow_name "${libshadow_name}-cudnn-${CUDNN_MAJOR}")
  endif ()
  if (${USE_TensorRT})
    find_package(TensorRT REQUIRED QUIET)
    set(libshadow_name "${libshadow_name}-tensorrt-${NV_TENSORRT_MAJOR}.${NV_TENSORRT_MINOR}")
  endif ()
endif ()

find_package(Protobuf REQUIRED QUIET)
set(libshadow_name "${libshadow_name}-protobuf-${Protobuf_VERSION}")

set(libshadow_name "${libshadow_name}.tar.gz")

execute_process(COMMAND "${runner_bin}" "load" "--name=${libshadow_name}" "--dir=${CMAKE_INSTALL_PREFIX}")
