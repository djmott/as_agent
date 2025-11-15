cmake_minimum_required(VERSION 3.20)

# Configure vcpkg toolchain
if(DEFINED ENV{VCPKG_ROOT})
    set(CMAKE_TOOLCHAIN_FILE "$ENV{VCPKG_ROOT}/scripts/buildsystems/vcpkg.cmake")
else()
    set(CMAKE_TOOLCHAIN_FILE "/opt/vcpkg/scripts/buildsystems/vcpkg.cmake")
endif()

project(as_agent LANGUAGES CXX)

# Add cmake_modules to CMAKE_MODULE_PATH
list(APPEND CMAKE_MODULE_PATH "${CMAKE_SOURCE_DIR}/cmake_modules")

# Find required packages
find_package(AngelScript REQUIRED)
find_package(GTest REQUIRED)
find_package(llama CONFIG REQUIRED)
find_package(gflags CONFIG REQUIRED)

# Find analysis tools
find_package(CppCheck)
find_package(ClangTidy)
find_package(ClangFormat)
find_package(Valgrind)
find_package(Perf)
find_package(GCov)
find_package(LCov)
find_package(Gprof)
find_package(GTest)

add_subdirectory(src)