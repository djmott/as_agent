# FindCppCheck.cmake - Find CppCheck static analysis tool
#
# This module finds the CppCheck static analysis tool and provides
# functions to register CppCheck tests and targets.
#
# Variables defined:
#   CppCheck_FOUND        - True if CppCheck is found
#   CppCheck_EXECUTABLE   - Path to the cppcheck executable
#
# Functions provided:
#   cppcheck_register_targets([TARGETS target1 target2 ...])
#     - Registers CppCheck targets for the specified targets
#

find_program(CppCheck_EXECUTABLE
    NAMES cppcheck
    DOC "Path to the cppcheck executable"
)

include(FindPackageHandleStandardArgs)
find_package_handle_standard_args(CppCheck
    REQUIRED_VARS CppCheck_EXECUTABLE
)

if(CppCheck_FOUND)
    # Function to register CppCheck targets
    function(cppcheck_register_targets)
        set(options)
        set(oneValueArgs)
        set(multiValueArgs TARGETS)
        cmake_parse_arguments(CPPCHECK "${options}" "${oneValueArgs}" "${multiValueArgs}" ${ARGN})

        if(NOT CPPCHECK_TARGETS)
            message(FATAL_ERROR "cppcheck_register_targets: TARGETS argument is required")
        endif()

        foreach(target ${CPPCHECK_TARGETS})
            # Get target sources
            get_target_property(target_sources ${target} SOURCES)
            get_target_property(target_source_dir ${target} SOURCE_DIR)

            if(target_sources)
                # Create cppcheck target for this target
                set(cppcheck_target cppcheck-${target})

                # Get build configuration from preset environment
                if(DEFINED ENV{CMAKE_CONFIGURATION_TYPES})
                    set(current_config $ENV{CMAKE_CONFIGURATION_TYPES})
                elseif(DEFINED CMAKE_BUILD_TYPE)
                    set(current_config ${CMAKE_BUILD_TYPE})
                else()
                    set(current_config "unknown")
                endif()

                add_custom_target(${cppcheck_target}
                    COMMAND ${CMAKE_COMMAND} -E make_directory ${CMAKE_SOURCE_DIR}/analysis_reports/${current_config}/cppcheck
                    COMMAND ${CppCheck_EXECUTABLE}
                        --enable=all
                        --std=c++17
                        --language=c++
                        --platform=unix64
                        --error-exitcode=1
                        --inline-suppr
                        --suppress=missingIncludeSystem
                        --suppress=unusedFunction
                        --xml
                        --xml-version=2
                        ${target_sources}
                        > ${CMAKE_SOURCE_DIR}/analysis_reports/${current_config}/cppcheck/cppcheck.xml
                    WORKING_DIRECTORY ${target_source_dir}
                    COMMENT "Running CppCheck on target ${target} and generating report"
                    VERBATIM
                )

                # Add dependency on the target
                add_dependencies(${cppcheck_target} ${target})
            endif()
        endforeach()
    endfunction()
endif()

mark_as_advanced(CppCheck_EXECUTABLE)