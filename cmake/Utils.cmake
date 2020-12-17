####################################################################
# Reads set of version defines from the header file
# Usage:
#   parse_header(<file> <define1> <define2> <define3> ..)
function (parse_header FILENAME)
  set(vars_regex "")
  foreach (name ${ARGN})
    if (vars_regex)
      set(vars_regex "${vars_regex}|${name}")
    else ()
      set(vars_regex "${name}")
    endif ()
  endforeach ()
  set(HEADER_CONTENTS "")
  if (EXISTS ${FILENAME})
    file(STRINGS ${FILENAME} HEADER_CONTENTS REGEX "#define[ \t]+(${vars_regex})[ \t]+[0-9]+")
  endif ()
  foreach (name ${ARGN})
    set(num "")
    if (HEADER_CONTENTS MATCHES ".+[ \t]${name}[ \t]+([0-9]+).*")
      string(REGEX REPLACE ".+[ \t]${name}[ \t]+([0-9]+).*" "\\1" num "${HEADER_CONTENTS}")
    endif ()
    set(${name} ${num} PARENT_SCOPE)
  endforeach ()
endfunction ()

####################################################################
# Find current os platform and architecture
# Usage:
#   find_os_arch(<platform_var> <arch_var>)
function (find_os_arch platform_var arch_var)
  if (MSVC)
    set(${platform_var} windows PARENT_SCOPE)
    set(${arch_var} x86_64 PARENT_SCOPE)
  elseif (ANDROID)
    set(${platform_var} android PARENT_SCOPE)
    set(${arch_var} ${ANDROID_ABI} PARENT_SCOPE)
  elseif (APPLE)
    set(${platform_var} darwin PARENT_SCOPE)
    set(${arch_var} x86_64 PARENT_SCOPE)
  elseif (UNIX)
    set(${platform_var} linux PARENT_SCOPE)
    if (CMAKE_SYSTEM_PROCESSOR STREQUAL "x86_64")
      set(${arch_var} x86_64 PARENT_SCOPE)
    elseif (CMAKE_SYSTEM_PROCESSOR STREQUAL "aarch64")
      set(${arch_var} arm64 PARENT_SCOPE)
    endif ()
  endif ()
endfunction ()

####################################################################
# Find current os version
# Usage:
#   get_os_version(<os_version>)
function (get_os_version os_version)
  execute_process(COMMAND "cat" "/etc/os-release"
                  RESULT_VARIABLE __cmd_res OUTPUT_VARIABLE __cmd_out
                  OUTPUT_STRIP_TRAILING_WHITESPACE)
  set(${os_version} "none" PARENT_SCOPE)
  if (__cmd_res EQUAL 0)
    string(REGEX MATCH "VERSION_ID=\"([0-9]+\\.[0-9]+)\"" __os_version ${__cmd_out})
    if (CMAKE_MATCH_1)
      set(${os_version} ${CMAKE_MATCH_1} PARENT_SCOPE)
    endif ()
  endif ()
endfunction ()
