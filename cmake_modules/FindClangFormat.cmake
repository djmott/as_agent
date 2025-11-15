# FindClangFormat.cmake - Find Clang-Format code formatting tool
#
# This module finds the Clang-Format code formatting tool and provides
# functions to register Clang-Format targets.
#
# Variables defined:
#   ClangFormat_FOUND        - True if Clang-Format is found
#   ClangFormat_EXECUTABLE   - Path to the clang-format executable
#
# Functions provided:
#   clang_format_register_targets([TARGETS target1 target2 ...])
#     - Registers Clang-Format targets for the specified targets
#

find_program(ClangFormat_EXECUTABLE
    NAMES clang-format clang-format-17 clang-format-16 clang-format-15 clang-format-14
    DOC "Path to the clang-format executable"
)

include(FindPackageHandleStandardArgs)
find_package_handle_standard_args(ClangFormat
    REQUIRED_VARS ClangFormat_EXECUTABLE
)

if(ClangFormat_FOUND)
    # Function to register Clang-Format targets
    function(clang_format_register_targets)
        set(options)
        set(oneValueArgs)
        set(multiValueArgs TARGETS)
        cmake_parse_arguments(CLANG_FORMAT "${options}" "${oneValueArgs}" "${multiValueArgs}" ${ARGN})

        if(NOT CLANG_FORMAT_TARGETS)
            message(FATAL_ERROR "clang_format_register_targets: TARGETS argument is required")
        endif()

        foreach(target ${CLANG_FORMAT_TARGETS})
            # Get target sources
            get_target_property(target_sources ${target} SOURCES)
            get_target_property(target_source_dir ${target} SOURCE_DIR)

            if(target_sources)
                # Filter for source files that can be formatted
                set(format_sources)
                foreach(source ${target_sources})
                    get_filename_component(ext ${source} EXT)
                    if(ext STREQUAL ".cpp" OR ext STREQUAL ".hpp" OR ext STREQUAL ".h" OR ext STREQUAL ".cc" OR ext STREQUAL ".cxx")
                        list(APPEND format_sources ${source})
                    endif()
                endforeach()

                if(format_sources)
                    # Create clang-format target for this target
                    set(clang_format_target clang-format-${target})

                    add_custom_target(${clang_format_target}
                        COMMAND ${ClangFormat_EXECUTABLE}
                            -i
                            --style=file
                            ${format_sources}
                        WORKING_DIRECTORY ${target_source_dir}
                        COMMENT "Running Clang-Format on target ${target}"
                        VERBATIM
                    )

                    # Create check target that doesn't modify files
                    set(clang_format_check_target clang-format-check-${target})
                    add_custom_target(${clang_format_check_target}
                        COMMAND ${ClangFormat_EXECUTABLE}
                            --dry-run
                            --Werror
                            --style=file
                            ${format_sources}
                        WORKING_DIRECTORY ${target_source_dir}
                        COMMENT "Checking Clang-Format on target ${target}"
                        VERBATIM
                    )

                    # Add dependency on the target
                    add_dependencies(${clang_format_target} ${target})
                    add_dependencies(${clang_format_check_target} ${target})
                endif()
            endif()
        endforeach()
    endfunction()
endif()

mark_as_advanced(ClangFormat_EXECUTABLE)