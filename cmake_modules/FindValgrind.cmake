# FindValgrind.cmake - Find Valgrind dynamic analysis tool
#
# This module finds the Valgrind dynamic analysis tool and provides
# functions to register Valgrind tests and targets.
#
# Variables defined:
#   Valgrind_FOUND        - True if Valgrind is found
#   Valgrind_EXECUTABLE   - Path to the valgrind executable
#
# Functions provided:
#   valgrind_register_targets([TARGETS target1 target2 ...])
#     - Registers Valgrind targets for the specified targets
#

find_program(Valgrind_EXECUTABLE
    NAMES valgrind
    DOC "Path to the valgrind executable"
)

include(FindPackageHandleStandardArgs)
find_package_handle_standard_args(Valgrind
    REQUIRED_VARS Valgrind_EXECUTABLE
)

if(Valgrind_FOUND)
    # Function to register Valgrind targets
    function(valgrind_register_targets)
        set(options)
        set(oneValueArgs)
        set(multiValueArgs TARGETS)
        cmake_parse_arguments(VALGRIND "${options}" "${oneValueArgs}" "${multiValueArgs}" ${ARGN})

        if(NOT VALGRIND_TARGETS)
            message(FATAL_ERROR "valgrind_register_targets: TARGETS argument is required")
        endif()

        # Initialize lists for aggregate targets
        set(valgrind_memcheck_targets)
        set(valgrind_callgrind_targets)
        set(valgrind_cachegrind_targets)
        set(valgrind_massif_targets)
        set(valgrind_helgrind_targets)
        set(valgrind_drd_targets)
        set(valgrind_sgcheck_targets)
        set(valgrind_dhat_targets)
        set(valgrind_bbv_targets)

        foreach(target ${VALGRIND_TARGETS})
            # Get target properties
            get_target_property(target_type ${target} TYPE)
            if(target_type STREQUAL "EXECUTABLE")
                # Create valgrind target for this executable target
                set(valgrind_target valgrind-${target})

                # Get build configuration from preset environment or derive from preset name
                if(DEFINED ENV{CMAKE_CONFIGURATION_TYPES})
                    set(current_config $ENV{CMAKE_CONFIGURATION_TYPES})
                elseif(DEFINED CMAKE_BUILD_TYPE)
                    set(current_config ${CMAKE_BUILD_TYPE})
                else()
                    # Try to derive from preset binary directory structure
                    string(REGEX MATCH "\\.build/([^/]+)" preset_match ${CMAKE_BINARY_DIR})
                    if(preset_match)
                        set(current_config ${CMAKE_MATCH_1})
                    else()
                        set(current_config "unknown")
                    endif()
                endif()

                # Create memcheck target
                set(valgrind_memcheck_target valgrind-memcheck-${target})
                add_custom_target(${valgrind_memcheck_target}
                    COMMAND ${CMAKE_COMMAND} -E make_directory ${CMAKE_SOURCE_DIR}/analysis_reports/${current_config}
                    COMMAND ${Valgrind_EXECUTABLE}
                        --tool=memcheck
                        --leak-check=full
                        --show-leak-kinds=all
                        --track-origins=yes
                        --log-file=${CMAKE_SOURCE_DIR}/analysis_reports/${current_config}/memcheck.txt
                        $<TARGET_FILE:${target}>
                    WORKING_DIRECTORY ${CMAKE_BINARY_DIR}
                    COMMENT "Running Valgrind Memcheck on target ${target} and generating report"
                    VERBATIM
                )
                list(APPEND valgrind_memcheck_targets ${valgrind_memcheck_target})

                # Create callgrind target for profiling
                set(valgrind_callgrind_target valgrind-callgrind-${target})
                add_custom_target(${valgrind_callgrind_target}
                    COMMAND ${CMAKE_COMMAND} -E make_directory ${CMAKE_SOURCE_DIR}/analysis_reports/${current_config}
                    COMMAND ${Valgrind_EXECUTABLE}
                        --tool=callgrind
                        --callgrind-out-file=${CMAKE_SOURCE_DIR}/analysis_reports/${current_config}/callgrind.txt
                        $<TARGET_FILE:${target}>
                    WORKING_DIRECTORY ${CMAKE_BINARY_DIR}
                    COMMENT "Running Valgrind Callgrind on target ${target} and generating report"
                    VERBATIM
                )
                list(APPEND valgrind_callgrind_targets ${valgrind_callgrind_target})

                # Create cachegrind target for cache profiling
                set(valgrind_cachegrind_target valgrind-cachegrind-${target})
                add_custom_target(${valgrind_cachegrind_target}
                    COMMAND ${CMAKE_COMMAND} -E make_directory ${CMAKE_SOURCE_DIR}/analysis_reports/${current_config}
                    COMMAND ${Valgrind_EXECUTABLE}
                        --tool=cachegrind
                        --cachegrind-out-file=${CMAKE_SOURCE_DIR}/analysis_reports/${current_config}/cachegrind.txt
                        $<TARGET_FILE:${target}>
                    WORKING_DIRECTORY ${CMAKE_BINARY_DIR}
                    COMMENT "Running Valgrind Cachegrind on target ${target} and generating report"
                    VERBATIM
                )
                list(APPEND valgrind_cachegrind_targets ${valgrind_cachegrind_target})

                # Create massif target for heap profiling
                set(valgrind_massif_target valgrind-massif-${target})
                add_custom_target(${valgrind_massif_target}
                    COMMAND ${CMAKE_COMMAND} -E make_directory ${CMAKE_SOURCE_DIR}/analysis_reports/${current_config}
                    COMMAND ${Valgrind_EXECUTABLE}
                        --tool=massif
                        --massif-out-file=${CMAKE_SOURCE_DIR}/analysis_reports/${current_config}/massif.txt
                        $<TARGET_FILE:${target}>
                    WORKING_DIRECTORY ${CMAKE_BINARY_DIR}
                    COMMENT "Running Valgrind Massif on target ${target} and generating report"
                    VERBATIM
                )
                list(APPEND valgrind_massif_targets ${valgrind_massif_target})

                # Create helgrind target for thread error detection
                set(valgrind_helgrind_target valgrind-helgrind-${target})
                add_custom_target(${valgrind_helgrind_target}
                    COMMAND ${CMAKE_COMMAND} -E make_directory ${CMAKE_SOURCE_DIR}/analysis_reports/${current_config}
                    COMMAND ${Valgrind_EXECUTABLE}
                        --tool=helgrind
                        --log-file=${CMAKE_SOURCE_DIR}/analysis_reports/${current_config}/helgrind.txt
                        $<TARGET_FILE:${target}>
                    WORKING_DIRECTORY ${CMAKE_BINARY_DIR}
                    COMMENT "Running Valgrind Helgrind on target ${target} and generating report"
                    VERBATIM
                )
                list(APPEND valgrind_helgrind_targets ${valgrind_helgrind_target})

                # Create drd target for data race detection
                set(valgrind_drd_target valgrind-drd-${target})
                add_custom_target(${valgrind_drd_target}
                    COMMAND ${CMAKE_COMMAND} -E make_directory ${CMAKE_SOURCE_DIR}/analysis_reports/${current_config}
                    COMMAND ${Valgrind_EXECUTABLE}
                        --tool=drd
                        --log-file=${CMAKE_SOURCE_DIR}/analysis_reports/${current_config}/drd.txt
                        $<TARGET_FILE:${target}>
                    WORKING_DIRECTORY ${CMAKE_BINARY_DIR}
                    COMMENT "Running Valgrind DRD on target ${target} and generating report"
                    VERBATIM
                )
                list(APPEND valgrind_drd_targets ${valgrind_drd_target})

                # Create sgcheck target for stack and global array overrun detection
                set(valgrind_sgcheck_target valgrind-sgcheck-${target})
                add_custom_target(${valgrind_sgcheck_target}
                    COMMAND ${CMAKE_COMMAND} -E make_directory ${CMAKE_SOURCE_DIR}/analysis_reports/${current_config}
                    COMMAND ${Valgrind_EXECUTABLE}
                        --tool=exp-sgcheck
                        --log-file=${CMAKE_SOURCE_DIR}/analysis_reports/${current_config}/sgcheck.txt
                        $<TARGET_FILE:${target}>
                    WORKING_DIRECTORY ${CMAKE_BINARY_DIR}
                    COMMENT "Running Valgrind SGCheck on target ${target} and generating report"
                    VERBATIM
                )
                list(APPEND valgrind_sgcheck_targets ${valgrind_sgcheck_target})

                # Create dhat target for dynamic heap analysis
                set(valgrind_dhat_target valgrind-dhat-${target})
                add_custom_target(${valgrind_dhat_target}
                    COMMAND ${CMAKE_COMMAND} -E make_directory ${CMAKE_SOURCE_DIR}/analysis_reports/${current_config}
                    COMMAND ${Valgrind_EXECUTABLE}
                        --tool=dhat
                        --dhat-out-file=${CMAKE_SOURCE_DIR}/analysis_reports/${current_config}/dhat.txt
                        $<TARGET_FILE:${target}>
                    WORKING_DIRECTORY ${CMAKE_BINARY_DIR}
                    COMMENT "Running Valgrind DHAT on target ${target} and generating report"
                    VERBATIM
                )
                list(APPEND valgrind_dhat_targets ${valgrind_dhat_target})

                # Create bbv target for basic block vector analysis
                set(valgrind_bbv_target valgrind-bbv-${target})
                add_custom_target(${valgrind_bbv_target}
                    COMMAND ${CMAKE_COMMAND} -E make_directory ${CMAKE_SOURCE_DIR}/analysis_reports/${current_config}
                    COMMAND ${Valgrind_EXECUTABLE}
                        --tool=exp-bbv
                        --bb-out-file=${CMAKE_SOURCE_DIR}/analysis_reports/${current_config}/bbv.txt
                        $<TARGET_FILE:${target}>
                    WORKING_DIRECTORY ${CMAKE_BINARY_DIR}
                    COMMENT "Running Valgrind BBV on target ${target} and generating report"
                    VERBATIM
                )
                list(APPEND valgrind_bbv_targets ${valgrind_bbv_target})

                # Group all valgrind targets under a single target
                add_custom_target(${valgrind_target}
                    DEPENDS ${valgrind_memcheck_target} ${valgrind_callgrind_target} ${valgrind_cachegrind_target} ${valgrind_massif_target} ${valgrind_helgrind_target} ${valgrind_drd_target} ${valgrind_sgcheck_target} ${valgrind_dhat_target} ${valgrind_bbv_target}
                    COMMENT "Running all Valgrind tools on target ${target}"
                )

                # Add dependency on the target
                add_dependencies(${valgrind_memcheck_target} ${target})
                add_dependencies(${valgrind_callgrind_target} ${target})
                add_dependencies(${valgrind_cachegrind_target} ${target})
                add_dependencies(${valgrind_massif_target} ${target})
                add_dependencies(${valgrind_helgrind_target} ${target})
                add_dependencies(${valgrind_drd_target} ${target})
                add_dependencies(${valgrind_sgcheck_target} ${target})
                add_dependencies(${valgrind_dhat_target} ${target})
                add_dependencies(${valgrind_bbv_target} ${target})
            endif()
        endforeach()

        # Create aggregate targets for each tool
        if(valgrind_memcheck_targets)
            add_custom_target(valgrind_memcheck DEPENDS ${valgrind_memcheck_targets} COMMENT "Running Valgrind Memcheck on all targets")
        endif()
        if(valgrind_callgrind_targets)
            add_custom_target(valgrind_callgrind DEPENDS ${valgrind_callgrind_targets} COMMENT "Running Valgrind Callgrind on all targets")
        endif()
        if(valgrind_cachegrind_targets)
            add_custom_target(valgrind_cachegrind DEPENDS ${valgrind_cachegrind_targets} COMMENT "Running Valgrind Cachegrind on all targets")
        endif()
        if(valgrind_massif_targets)
            add_custom_target(valgrind_massif DEPENDS ${valgrind_massif_targets} COMMENT "Running Valgrind Massif on all targets")
        endif()
        if(valgrind_helgrind_targets)
            add_custom_target(valgrind_helgrind DEPENDS ${valgrind_helgrind_targets} COMMENT "Running Valgrind Helgrind on all targets")
        endif()
        if(valgrind_drd_targets)
            add_custom_target(valgrind_drd DEPENDS ${valgrind_drd_targets} COMMENT "Running Valgrind DRD on all targets")
        endif()
        if(valgrind_sgcheck_targets)
            add_custom_target(valgrind_sgcheck DEPENDS ${valgrind_sgcheck_targets} COMMENT "Running Valgrind SGCheck on all targets")
        endif()
        if(valgrind_dhat_targets)
            add_custom_target(valgrind_dhat DEPENDS ${valgrind_dhat_targets} COMMENT "Running Valgrind DHAT on all targets")
        endif()
        if(valgrind_bbv_targets)
            add_custom_target(valgrind_bbv DEPENDS ${valgrind_bbv_targets} COMMENT "Running Valgrind BBV on all targets")
        endif()
    endfunction()
endif()

mark_as_advanced(Valgrind_EXECUTABLE)