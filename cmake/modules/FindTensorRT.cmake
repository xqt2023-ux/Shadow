include(FindPackageHandleStandardArgs)

set(TensorRT_ROOT_DIR ${PROJECT_SOURCE_DIR}/third_party/tensorrt CACHE PATH "Folder contains NVIDIA TensorRT")

set(TensorRT_DIR ${TensorRT_ROOT_DIR} ${CUDA_TOOLKIT_ROOT_DIR} /usr /usr/local)

find_path(TensorRT_INCLUDE_DIRS
          NAMES NvInfer.h
          PATHS ${TensorRT_DIR}
          PATH_SUFFIXES include include/x86_64 include/x64 include/x86_64-linux-gnu include/aarch64-linux-gnu
          NO_DEFAULT_PATH)

find_library(TensorRT_NVINFER_LIBRARY
             NAMES nvinfer
             PATHS ${TensorRT_DIR}
             PATH_SUFFIXES lib lib64 lib/x86_64 lib/x64 lib/x86_64-linux-gnu lib/aarch64-linux-gnu
             NO_DEFAULT_PATH)

find_library(TensorRT_NVINFER_PLUGIN_LIBRARY
             NAMES nvinfer_plugin
             PATHS ${TensorRT_DIR}
             PATH_SUFFIXES lib lib64 lib/x86_64 lib/x64 lib/x86_64-linux-gnu lib/aarch64-linux-gnu
             NO_DEFAULT_PATH)

set(__looked_for TensorRT_INCLUDE_DIRS TensorRT_NVINFER_LIBRARY TensorRT_NVINFER_PLUGIN_LIBRARY)

find_package_handle_standard_args(TensorRT DEFAULT_MSG ${__looked_for})

set(TensorRT_LIBRARIES ${TensorRT_NVINFER_LIBRARY} ${TensorRT_NVINFER_PLUGIN_LIBRARY})

if (TensorRT_FOUND)
  if (EXISTS ${TensorRT_INCLUDE_DIRS}/NvInferVersion.h)
    parse_header(${TensorRT_INCLUDE_DIRS}/NvInferVersion.h
                 NV_TENSORRT_MAJOR NV_TENSORRT_MINOR NV_TENSORRT_PATCH)
  else ()
    parse_header(${TensorRT_INCLUDE_DIRS}/NvInfer.h
                 NV_TENSORRT_MAJOR NV_TENSORRT_MINOR NV_TENSORRT_PATCH)
  endif ()
  if (NOT NV_TENSORRT_MAJOR)
    set(TensorRT_VERSION "?")
  else ()
    set(TensorRT_VERSION "${NV_TENSORRT_MAJOR}.${NV_TENSORRT_MINOR}.${NV_TENSORRT_PATCH}")
  endif ()
  if (NOT TensorRT_FIND_QUIETLY)
    message(STATUS "Found TensorRT: ${TensorRT_INCLUDE_DIRS}, ${TensorRT_LIBRARIES} (found version ${TensorRT_VERSION})")
  endif ()
  mark_as_advanced(TensorRT_ROOT_DIR ${__looked_for})
else ()
  if (TensorRT_FIND_REQUIRED)
    message(FATAL_ERROR "Could not find TensorRT")
  endif ()
endif ()
