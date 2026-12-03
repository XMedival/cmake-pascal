# cmake-pascal

CMake language support for Pascal (Free Pascal, `fpc`).

CMake has no built-in Pascal language, so this module set adds one. Both
`Pascal` and `PASCAL` are accepted as language names.

## Usage

Fetch the modules, add them to the module path, then enable the language.
CMake 4 needs `project()` to be declared before a fetch, so start with `NONE`:

```cmake
cmake_minimum_required(VERSION 4.3)
project(MyProgram NONE)

include(FetchContent)
FetchContent_Declare(pascal_cmake
  GIT_REPOSITORY https://github.com/XMedival/cmake-pascal.git
  GIT_TAG        main)
FetchContent_MakeAvailable(pascal_cmake)
list(APPEND CMAKE_MODULE_PATH "${pascal_cmake_SOURCE_DIR}/cmake")

enable_language(Pascal)   # or PASCAL
add_executable(myprogram main.pas)
```

Requirements: `fpc` on the `PATH`, or set `CMAKE_Pascal_COMPILER` (or
`CMAKE_PASCAL_COMPILER` for the `PASCAL` spelling).

## Limitations

- `fpc` cannot emit relocatable object files. The "object" for each source is
  the complete program built from it, and linking copies it to the target
  path. This suits single-program projects; units are pulled in by `uses`.
