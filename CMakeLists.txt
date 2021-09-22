cmake_minimum_required(VERSION 3.5)
project(download-shadow)

option(USE_CUDA "Use CUDA" ON)
option(USE_CUDNN "Use CUDNN for acceleration" ON)
option(USE_TensorRT "Use TensorRT for acceleration" ON)

list(APPEND CMAKE_MODULE_PATH ${PROJECT_SOURCE_DIR}/cmake/modules)
include(cmake/Config.cmake)
include(cmake/Utils.cmake)

find_os_arch(platform arch)

set(runner_bin_name "runner_${platform}_${arch}")
set(runner_bin_path "${PROJECT_SOURCE_DIR}/bin/${runner_bin_name}")

file(DOWNLOAD "${${runner_bin_name}_url}" ${runner_bin_path})

execute_process(COMMAND "chmod" "+x" "${runner_bin_path}")

set(SHADOW_VERSION "" CACHE STRING "Shadow version string")
if ("${SHADOW_VERSION}" STREQUAL "")
  set(SHADOW_VERSION "0.3.0")
endif ()

set(libshadow_name "libshadow-${SHADOW_VERSION}")

if ("${SHADOW_VERSION}" VERSION_GREATER_EQUAL "0.3.0")
  if (${platform} STREQUAL "linux" OR ${platform} STREQUAL "darwin")
    set(libshadow_name "${libshadow_name}-${platform}-${arch}")
  else ()
    message(FATAL_ERROR "Unsupported platform ${platform}")
  endif ()
else ()
  if (${platform} STREQUAL "linux")
    get_os_version(os_version)
    set(libshadow_name "${libshadow_name}-ubuntu-${os_version}-${arch}")
  elseif (${platform} STREQUAL "darwin")
    set(libshadow_name "${libshadow_name}-darwin-${arch}")
  else ()
    message(FATAL_ERROR "Unsupported platform ${platform}")
  endif ()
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
if (${platform} STREQUAL "linux")
  set(libshadow_name "${libshadow_name}-protobuf-${Protobuf_VERSION}")
elseif (${platform} STREQUAL "darwin")
  set(libshadow_name "${libshadow_name}-protobuf-${PROTOBUF_MAJOR_VERSION}.${PROTOBUF_MINOR_VERSION}")
else ()
  message(FATAL_ERROR "Unsupported platform ${platform}")
endif ()

set(libshadow_name "${libshadow_name}.tar.gz")

execute_process(COMMAND "${runner_bin_path}" "shadow" "load" "--name=${libshadow_name}" "--dir=${CMAKE_INSTALL_PREFIX}")
