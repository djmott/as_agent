# FindClangTidy.cmake - Find Clang-Tidy static analysis tool
#
# This module finds the Clang-Tidy static analysis tool and provides
# functions to register Clang-Tidy tests and targets.
#
# Variables defined:
#   ClangTidy_FOUND        - True if Clang-Tidy is found
#   ClangTidy_EXECUTABLE   - Path to the clang-tidy executable
#
# Functions provided:
#   clang_tidy_register_targets([TARGETS target1 target2 ...])
#     - Registers Clang-Tidy targets for the specified targets
#

find_program(ClangTidy_EXECUTABLE
    NAMES clang-tidy clang-tidy-17 clang-tidy-16 clang-tidy-15 clang-tidy-14
    DOC "Path to the clang-tidy executable"
)

include(FindPackageHandleStandardArgs)
find_package_handle_standard_args(ClangTidy
    REQUIRED_VARS ClangTidy_EXECUTABLE
)

if(ClangTidy_FOUND)
    # Function to register Clang-Tidy targets
    function(clang_tidy_register_targets)
        set(options)
        set(oneValueArgs)
        set(multiValueArgs TARGETS)
        cmake_parse_arguments(CLANG_TIDY "${options}" "${oneValueArgs}" "${multiValueArgs}" ${ARGN})

        if(NOT CLANG_TIDY_TARGETS)
            message(FATAL_ERROR "clang_tidy_register_targets: TARGETS argument is required")
        endif()

        foreach(target ${CLANG_TIDY_TARGETS})
            # Get target sources
            get_target_property(target_sources ${target} SOURCES)
            get_target_property(target_source_dir ${target} SOURCE_DIR)
            get_target_property(target_compile_options ${target} COMPILE_OPTIONS)
            get_target_property(target_compile_definitions ${target} COMPILE_DEFINITIONS)
            get_target_property(target_include_directories ${target} INCLUDE_DIRECTORIES)

            if(target_sources)
                # Create clang-tidy target for this target
                set(clang_tidy_target clang-tidy-${target})

                # Build compile command arguments
                set(compile_args)
                if(target_compile_options)
                    list(APPEND compile_args ${target_compile_options})
                endif()
                if(target_compile_definitions)
                    foreach(def ${target_compile_definitions})
                        list(APPEND compile_args "-D${def}")
                    endforeach()
                endif()
                if(target_include_directories)
                    foreach(dir ${target_include_directories})
                        list(APPEND compile_args "-I${dir}")
                    endforeach()
                endif()
                list(APPEND compile_args "-std=c++17")

                # Get build configuration from preset environment
                if(DEFINED ENV{CMAKE_CONFIGURATION_TYPES})
                    set(current_config $ENV{CMAKE_CONFIGURATION_TYPES})
                elseif(DEFINED CMAKE_BUILD_TYPE)
                    set(current_config ${CMAKE_BUILD_TYPE})
                else()
                    set(current_config "unknown")
                endif()

                add_custom_target(${clang_tidy_target}
                    COMMAND ${CMAKE_COMMAND} -E make_directory ${CMAKE_SOURCE_DIR}/analysis_reports/${current_config}/clang-tidy
                    COMMAND ${ClangTidy_EXECUTABLE}
                        ${target_sources}
                        --
                        ${compile_args}
                        > ${CMAKE_SOURCE_DIR}/analysis_reports/${current_config}/clang-tidy/clang-tidy.txt
                    WORKING_DIRECTORY ${target_source_dir}
                    COMMENT "Running Clang-Tidy on target ${target} and generating report"
                    VERBATIM
                )

                # Add dependency on the target
                add_dependencies(${clang_tidy_target} ${target})
            endif()
        endforeach()
    endfunction()
endif()

mark_as_advanced(ClangTidy_EXECUTABLE)