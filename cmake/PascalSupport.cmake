# Shared implementation of the Pascal (Free Pascal, fpc) language for CMake.
#
# CMake's language name is case-sensitive: "Pascal" and "PASCAL" are different
# languages to CMake, each with its own CMakeDetermine<Lang>Compiler.cmake and
# CMake<Lang>Information.cmake files, and each with its own CMAKE_<LANG>_* variables.
# The thin wrapper modules in this directory (one per spelling) call the macros
# below with the spelling they were loaded for, so the same logic serves both.

# Find fpc and generate CMake<Lang>Compiler.cmake in the platform info directory.
macro(pascal_support_determine lang)
  if(NOT CMAKE_${lang}_COMPILER)
    find_program(CMAKE_${lang}_COMPILER NAMES fpc)
  endif()
  if(NOT CMAKE_${lang}_COMPILER)
    message(FATAL_ERROR
      "No Free Pascal compiler (fpc) found. Install it or set CMAKE_${lang}_COMPILER.")
  endif()
  mark_as_advanced(CMAKE_${lang}_COMPILER)

  execute_process(
    COMMAND "${CMAKE_${lang}_COMPILER}" -iV
    OUTPUT_VARIABLE _pascal_support_version
    OUTPUT_STRIP_TRAILING_WHITESPACE
    ERROR_QUIET)

  file(CONFIGURE
    OUTPUT "${CMAKE_PLATFORM_INFO_DIR}/CMake${lang}Compiler.cmake"
    CONTENT "set(CMAKE_${lang}_COMPILER \"${CMAKE_${lang}_COMPILER}\")
set(CMAKE_${lang}_COMPILER_ID \"FPC\")
set(CMAKE_${lang}_COMPILER_VERSION \"${_pascal_support_version}\")
set(CMAKE_${lang}_COMPILER_ENV_VAR \"FPC\")
set(CMAKE_${lang}_COMPILER_LOADED 1)
set(CMAKE_${lang}_SOURCE_FILE_EXTENSIONS pas;pp;p)
set(CMAKE_${lang}_IGNORE_EXTENSIONS h;H;o;O;obj;OBJ;def;DEF)
set(CMAKE_${lang}_OUTPUT_EXTENSION .o)
set(CMAKE_${lang}_LINKER_PREFERENCE 1)
")
endmacro()

# Compile/link rules and default flags for CMake<Lang>Information.cmake.
#
# fpc has no "compile only" mode that produces a relocatable object, so the
# "object" produced for each source file is the complete program built from it;
# the link step then places that program at the target path. This works for a
# single-source program (the only case this project needs); multi-file programs
# are pulled in by fpc itself through `uses`.
macro(pascal_support_information lang)
  set(CMAKE_${lang}_FLAGS_INIT "")
  set(CMAKE_${lang}_FLAGS_DEBUG_INIT "-g")
  set(CMAKE_${lang}_FLAGS_MINSIZEREL_INIT "-Os")
  set(CMAKE_${lang}_FLAGS_RELEASE_INIT "-O2")
  set(CMAKE_${lang}_FLAGS_RELWITHDEBINFO_INIT "-O2 -g")

  set(CMAKE_${lang}_COMPILE_OBJECT
    "<CMAKE_${lang}_COMPILER> <FLAGS> -FU\"<OBJECT_DIR>\" -o\"<OBJECT>\" \"<SOURCE>\"")
  set(CMAKE_${lang}_LINK_EXECUTABLE
    "<CMAKE_COMMAND> -E copy \"<OBJECTS>\" \"<TARGET>\"")

  set(CMAKE_INCLUDE_FLAG_${lang} "-Fu")
endmacro()

# Verify that the compiler actually builds a program (run from CMakeTest<Lang>Compiler.cmake).
macro(pascal_support_test lang)
  if(NOT CMAKE_${lang}_COMPILER_WORKS)
    set(_pascal_support_test_dir "${CMAKE_PLATFORM_INFO_DIR}/PascalTest${lang}")
    file(MAKE_DIRECTORY "${_pascal_support_test_dir}")
    file(WRITE "${_pascal_support_test_dir}/test.pas" "program test; begin end.\n")
    execute_process(
      COMMAND "${CMAKE_${lang}_COMPILER}" "-o${_pascal_support_test_dir}/test" "${_pascal_support_test_dir}/test.pas"
      WORKING_DIRECTORY "${_pascal_support_test_dir}"
      RESULT_VARIABLE _pascal_support_test_result
      OUTPUT_QUIET ERROR_VARIABLE _pascal_support_test_error)
    if(NOT _pascal_support_test_result EQUAL 0)
      message(FATAL_ERROR
        "The Pascal compiler\n  ${CMAKE_${lang}_COMPILER}\nis not working:\n${_pascal_support_test_error}")
    endif()
    message(STATUS "Check for working Pascal compiler: ${CMAKE_${lang}_COMPILER} - works")
    set(CMAKE_${lang}_COMPILER_WORKS 1 CACHE INTERNAL "")
  endif()
endmacro()
