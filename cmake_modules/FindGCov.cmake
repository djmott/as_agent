# FindGCov.cmake - Find GCov code coverage tool
#
# This module finds the GCov code coverage tool and provides
# functions to register GCov instrumentation and targets.
#
# Variables defined:
#   GCov_FOUND        - True if GCov is found
#   GCov_EXECUTABLE   - Path to the gcov executable
#
# Functions provided:
#   gcov_register_targets([TARGETS target1 target2 ...])
#     - Registers GCov targets for the specified targets
#

find_program(GCov_EXECUTABLE
    NAMES gcov gcov-11 gcov-10 gcov-9
    DOC "Path to the gcov executable"
)

include(FindPackageHandleStandardArgs)
find_package_handle_standard_args(GCov
    REQUIRED_VARS GCov_EXECUTABLE
)

if(GCov_FOUND)
    # Function to register GCov targets
    function(gcov_register_targets)
        set(options)
        set(oneValueArgs)
        set(multiValueArgs TARGETS)
        cmake_parse_arguments(GCOV "${options}" "${oneValueArgs}" "${multiValueArgs}" ${ARGN})

        if(NOT GCOV_TARGETS)
            message(FATAL_ERROR "gcov_register_targets: TARGETS argument is required")
        endif()

        foreach(target ${GCOV_TARGETS})
            # Get target sources
            get_target_property(target_sources ${target} SOURCES)
            get_target_property(target_source_dir ${target} SOURCE_DIR)

            if(target_sources)
                # Create gcov target for this target
                set(gcov_target gcov-${target})

                # Collect .gcno files (from compilation with --coverage)
                set(gcov_files)
                foreach(source ${target_sources})
                    get_filename_component(source_name ${source} NAME_WE)
                    get_filename_component(source_path ${source} ABSOLUTE)
                    get_filename_component(source_dir ${source_path} DIRECTORY)

                    # .gcno files are generated in the build directory
                    file(GLOB_RECURSE gcno_files
                        "${CMAKE_BINARY_DIR}/*.gcno"
                        "${CMAKE_BINARY_DIR}/**/*.gcno"
                    )

                    if(gcno_files)
                        list(APPEND gcov_files ${gcno_files})
                    endif()
                endforeach()

                # Get build configuration from preset environment
                if(DEFINED ENV{CMAKE_CONFIGURATION_TYPES})
                    set(current_config $ENV{CMAKE_CONFIGURATION_TYPES})
                elseif(DEFINED CMAKE_BUILD_TYPE)
                    set(current_config ${CMAKE_BUILD_TYPE})
                else()
                    set(current_config "unknown")
                endif()

                if(gcov_files)
                    add_custom_target(${gcov_target}
                        COMMAND ${CMAKE_COMMAND} -E make_directory ${CMAKE_SOURCE_DIR}/analysis_reports/${current_config}/gcov
                        COMMAND ${GCov_EXECUTABLE}
                            -b  # Branch probabilities
                            -c  # Branch counts
                            -f  # Function summaries
                            -p  # Preserve paths
                            ${gcov_files}
                            > ${CMAKE_SOURCE_DIR}/analysis_reports/${current_config}/gcov/gcov.txt
                        WORKING_DIRECTORY ${CMAKE_BINARY_DIR}
                        COMMENT "Running GCov on target ${target} and generating report"
                        VERBATIM
                    )

                    # Add dependency on the target
                    add_dependencies(${gcov_target} ${target})
                endif()
            endif()
        endforeach()
    endfunction()
endif()

mark_as_advanced(GCov_EXECUTABLE)