# FindLCov.cmake - Find LCov coverage report generation tool
#
# This module finds the LCov coverage report generation tool and provides
# functions to generate coverage reports.
#
# Variables defined:
#   LCov_FOUND        - True if LCov is found
#   LCov_EXECUTABLE   - Path to the lcov executable
#
# Functions provided:
#   lcov_register_targets([TARGETS target1 target2 ...])
#     - Registers LCov targets for the specified targets
#

find_program(LCov_EXECUTABLE
    NAMES lcov genhtml
    DOC "Path to the lcov executable"
)

include(FindPackageHandleStandardArgs)
find_package_handle_standard_args(LCov
    REQUIRED_VARS LCov_EXECUTABLE
)

if(LCov_FOUND)
    # Function to register LCov targets
    function(lcov_register_targets)
        set(options)
        set(oneValueArgs)
        set(multiValueArgs TARGETS)
        cmake_parse_arguments(LCOV "${options}" "${oneValueArgs}" "${multiValueArgs}" ${ARGN})

        if(NOT LCOV_TARGETS)
            message(FATAL_ERROR "lcov_register_targets: TARGETS argument is required")
        endif()

        foreach(target ${LCOV_TARGETS})
            # Create lcov target for this target
            set(lcov_target lcov-${target})

            # Get build configuration from preset environment
            if(DEFINED ENV{CMAKE_CONFIGURATION_TYPES})
                set(current_config $ENV{CMAKE_CONFIGURATION_TYPES})
            elseif(DEFINED CMAKE_BUILD_TYPE)
                set(current_config ${CMAKE_BUILD_TYPE})
            else()
                set(current_config "unknown")
            endif()

            # LCov target to generate HTML coverage reports
            add_custom_target(${lcov_target}
                COMMAND ${CMAKE_COMMAND} -E make_directory ${CMAKE_SOURCE_DIR}/analysis_reports/${current_config}/lcov
                COMMAND ${LCov_EXECUTABLE}
                    --capture
                    --directory ${CMAKE_BINARY_DIR}
                    --output-file ${CMAKE_SOURCE_DIR}/analysis_reports/${current_config}/lcov/coverage-${target}.info
                    --test-name ${target}
                    --quiet
                COMMAND genhtml
                    ${CMAKE_SOURCE_DIR}/analysis_reports/${current_config}/lcov/coverage-${target}.info
                    --output-directory ${CMAKE_SOURCE_DIR}/analysis_reports/${current_config}/lcov/coverage-${target}-html
                    --title "Coverage Report for ${target}"
                    --quiet
                    --legend
                WORKING_DIRECTORY ${CMAKE_BINARY_DIR}
                COMMENT "Generating LCov coverage report for target ${target} and storing in analysis_reports"
                VERBATIM
            )

            # Add dependency on the target (assuming tests have been run and .gcda files exist)
            add_dependencies(${lcov_target} ${target})
        endforeach()
    endfunction()
endif()

mark_as_advanced(LCov_EXECUTABLE)