# FindGprof.cmake - Find GNU gprof performance profiling tool
#
# This module finds the GNU gprof performance profiling tool and provides
# functions to register gprof targets for performance analysis.
#
# Variables defined:
#   GPROF_FOUND        - True if gprof is found
#   GPROF_EXECUTABLE   - Path to the gprof executable
#
# Functions provided:
#   gprof_register_targets([TARGETS target1 target2 ...])
#     - Registers gprof targets for the specified targets
#

find_program(GPROF_EXECUTABLE
    NAMES gprof
    DOC "Path to the gprof executable"
)

include(FindPackageHandleStandardArgs)
find_package_handle_standard_args(Gprof
    REQUIRED_VARS GPROF_EXECUTABLE
)

if(GPROF_FOUND)
    # Function to register gprof targets
    function(gprof_register_targets)
        set(options)
        set(oneValueArgs)
        set(multiValueArgs TARGETS)
        cmake_parse_arguments(GPROF "${options}" "${oneValueArgs}" "${multiValueArgs}" ${ARGN})

        if(NOT GPROF_TARGETS)
            message(FATAL_ERROR "gprof_register_targets: TARGETS argument is required")
        endif()

        foreach(target ${GPROF_TARGETS})
            # Get target properties
            get_target_property(target_type ${target} TYPE)
            if(target_type STREQUAL "EXECUTABLE")
                # Create gprof target for this executable target
                set(gprof_target gprof-${target})

                # Get build configuration from preset environment
                if(DEFINED ENV{CMAKE_CONFIGURATION_TYPES})
                    set(current_config $ENV{CMAKE_CONFIGURATION_TYPES})
                elseif(DEFINED CMAKE_BUILD_TYPE)
                    set(current_config ${CMAKE_BUILD_TYPE})
                else()
                    set(current_config "unknown")
                endif()

                # Create gprof target
                add_custom_target(${gprof_target}
                    COMMAND ${CMAKE_COMMAND} -E make_directory ${CMAKE_SOURCE_DIR}/analysis_reports/${current_config}/gprof
                    COMMAND $<TARGET_FILE:${target}>
                    COMMAND ${GPROF_EXECUTABLE}
                        $<TARGET_FILE:${target}>
                        > ${CMAKE_SOURCE_DIR}/analysis_reports/${current_config}/gprof/gprof-${target}.txt
                    WORKING_DIRECTORY ${CMAKE_BINARY_DIR}
                    COMMENT "Running gprof performance analysis on target ${target} and generating report"
                    VERBATIM
                )

                # Add dependency on the target
                add_dependencies(${gprof_target} ${target})
            endif()
        endforeach()
    endfunction()
endif()

mark_as_advanced(GPROF_EXECUTABLE)