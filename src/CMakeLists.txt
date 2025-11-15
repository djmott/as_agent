# Enable testing
enable_testing()

# Main executable
add_executable(as_agent main.cpp)
target_link_libraries(as_agent PRIVATE Angelscript::angelscript llama gflags::gflags)

# Test executable
add_executable(as_agent_tests tests/main.cpp)
target_link_libraries(as_agent_tests PRIVATE GTest::gtest GTest::gtest_main)

# Register GTest tests (using vcpkg's built-in CMake support)
add_test(AllTestsInMain as_agent_tests)

if(CppCheck_FOUND)
  cppcheck_register_targets(TARGETS as_agent as_agent_tests)
endif()

if(ClangTidy_FOUND)
  clang_tidy_register_targets(TARGETS as_agent as_agent_tests)
endif()

if(ClangFormat_FOUND)
  clang_format_register_targets(TARGETS as_agent as_agent_tests)
endif()

if(Valgrind_FOUND)
  valgrind_register_targets(TARGETS as_agent as_agent_tests)
endif()

if(Perf_FOUND)
  perf_register_targets(TARGETS as_agent as_agent_tests)
endif()

if(GCov_FOUND)
  gcov_register_targets(TARGETS as_agent as_agent_tests)
endif()

if(LCov_FOUND)
  lcov_register_targets(TARGETS as_agent as_agent_tests)
endif()

if(Gprof_FOUND)
  gprof_register_targets(TARGETS as_agent as_agent_tests)
endif()
