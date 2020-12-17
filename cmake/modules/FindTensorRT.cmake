set(TensorRT_ROOT_DIR ${PROJECT_SOURCE_DIR}/third_party/tensorrt CACHE PATH "Folder contains NVIDIA TensorRT")

set(TensorRT_DIR ${TensorRT_ROOT_DIR} ${CUDA_TOOLKIT_ROOT_DIR} /usr /usr/local)

find_path(TensorRT_INCLUDE_DIRS
          NAMES NvInfer.h
          PATHS ${TensorRT_DIR}
          PATH_SUFFIXES include include/x86_64 include/x64 include/x86_64-linux-gnu include/aarch64-linux-gnu
          NO_DEFAULT_PATH)

set(__looked_for TensorRT_INCLUDE_DIRS)

foreach (_trt_library "nvinfer" "nvinfer_plugin")
  string(TOUPPER "${_trt_library}" _trt_library_upper)
  find_library(TensorRT_${_trt_library_upper}_LIBRARY
               NAMES ${_trt_library}
               PATHS ${TensorRT_DIR}
               PATH_SUFFIXES lib lib64 lib/x86_64 lib/x64 lib/x86_64-linux-gnu lib/aarch64-linux-gnu
               NO_DEFAULT_PATH)
  list(APPEND TensorRT_LIBRARIES ${TensorRT_${_trt_library_upper}_LIBRARY})
  list(APPEND __looked_for TensorRT_${_trt_library_upper}_LIBRARY)
endforeach ()

mark_as_advanced(TensorRT_ROOT_DIR ${__looked_for})
unset(TensorRT_DIR)

if (TensorRT_INCLUDE_DIRS)
  set(__version_files "NvInfer.h" "NvInferVersion.h")
  foreach (__version_file ${__version_files})
    if (NOT NV_TENSORRT_MAJOR AND EXISTS ${TensorRT_INCLUDE_DIRS}/${__version_file})
      parse_header(${TensorRT_INCLUDE_DIRS}/${__version_file}
                   NV_TENSORRT_MAJOR NV_TENSORRT_MINOR NV_TENSORRT_PATCH)
    endif ()
  endforeach ()
  if (NV_TENSORRT_MAJOR)
    set(TensorRT_VERSION "${NV_TENSORRT_MAJOR}.${NV_TENSORRT_MINOR}.${NV_TENSORRT_PATCH}")
  else ()
    set(TensorRT_VERSION "?")
  endif ()
endif ()

include(FindPackageHandleStandardArgs)
find_package_handle_standard_args(TensorRT
                                  REQUIRED_VARS ${__looked_for}
                                  VERSION_VAR TensorRT_VERSION)
