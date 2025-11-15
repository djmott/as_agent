# FindPerf.cmake - Find perf performance profiling tool
#
# This module finds the perf performance profiling tool and provides
# functions to register perf tests and targets.
#
# Variables defined:
#   Perf_FOUND        - True if perf is found
#   Perf_EXECUTABLE   - Path to the perf executable
#
# Functions provided:
#   perf_register_targets([TARGETS target1 target2 ...])
#     - Registers perf targets for the specified targets
#

find_program(Perf_EXECUTABLE
    NAMES perf
    DOC "Path to the perf executable"
)

include(FindPackageHandleStandardArgs)
find_package_handle_standard_args(Perf
    REQUIRED_VARS Perf_EXECUTABLE
)

if(Perf_FOUND)
    # Function to register perf targets
    function(perf_register_targets)
        set(options)
        set(oneValueArgs)
        set(multiValueArgs TARGETS)
        cmake_parse_arguments(PERF "${options}" "${oneValueArgs}" "${multiValueArgs}" ${ARGN})

        if(NOT PERF_TARGETS)
            message(FATAL_ERROR "perf_register_targets: TARGETS argument is required")
        endif()

        foreach(target ${PERF_TARGETS})
            # Get target properties
            get_target_property(target_type ${target} TYPE)
            if(target_type STREQUAL "EXECUTABLE")
                # Create perf target for this executable target
                set(perf_target perf-${target})

                # Get build configuration from preset environment
                if(DEFINED ENV{CMAKE_CONFIGURATION_TYPES})
                    set(current_config $ENV{CMAKE_CONFIGURATION_TYPES})
                elseif(DEFINED CMAKE_BUILD_TYPE)
                    set(current_config ${CMAKE_BUILD_TYPE})
                else()
                    set(current_config "unknown")
                endif()

                # Create perf record target for event profiling
                set(perf_record_target perf-record-${target})
                add_custom_target(${perf_record_target}
                    COMMAND ${CMAKE_COMMAND} -E make_directory ${CMAKE_SOURCE_DIR}/analysis_reports/${current_config}/perf
                    COMMAND ${Perf_EXECUTABLE}
                        record
                        -o ${CMAKE_SOURCE_DIR}/analysis_reports/${current_config}/perf/perf-record-${target}.data
                        --call-graph dwarf
                        -- $<TARGET_FILE:${target}>
                    WORKING_DIRECTORY ${CMAKE_BINARY_DIR}
                    COMMENT "Running perf record on target ${target} and generating report"
                    VERBATIM
                )

                # Create perf stat target for statistics
                set(perf_stat_target perf-stat-${target})
                add_custom_target(${perf_stat_target}
                    COMMAND ${CMAKE_COMMAND} -E make_directory ${CMAKE_SOURCE_DIR}/analysis_reports/${current_config}/perf
                    COMMAND ${Perf_EXECUTABLE}
                        stat
                        -o ${CMAKE_SOURCE_DIR}/analysis_reports/${current_config}/perf/perf-stat-${target}.txt
                        -- $<TARGET_FILE:${target}}
                    WORKING_DIRECTORY ${CMAKE_BINARY_DIR}
                    COMMENT "Running perf stat on target ${target} and generating report"
                    VERBATIM
                )

                # Create perf report target to analyze recorded data
                set(perf_report_target perf-report-${target})
                add_custom_target(${perf_report_target}
                    COMMAND ${CMAKE_COMMAND} -E make_directory ${CMAKE_SOURCE_DIR}/analysis_reports/${current_config}/perf
                    COMMAND ${Perf_EXECUTABLE}
                        report
                        --input=${CMAKE_SOURCE_DIR}/analysis_reports/${current_config}/perf/perf-record-${target}.data
                        --stdio
                        > ${CMAKE_SOURCE_DIR}/analysis_reports/${current_config}/perf/perf-report-${target}.txt
                    WORKING_DIRECTORY ${CMAKE_BINARY_DIR}
                    COMMENT "Running perf report on target ${target} and generating report"
                    DEPENDS ${perf_record_target}
                    VERBATIM
                )

                # Group all perf targets under a single target
                add_custom_target(${perf_target}
                    DEPENDS ${perf_record_target} ${perf_stat_target} ${perf_report_target}
                    COMMENT "Running all perf tools on target ${target}"
                )

                # Add dependency on the target
                add_dependencies(${perf_record_target} ${target})
                add_dependencies(${perf_stat_target} ${target})
            endif()
        endforeach()
    endfunction()
endif()

mark_as_advanced(Perf_EXECUTABLE)