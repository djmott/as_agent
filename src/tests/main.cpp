#include <gtest/gtest.h>

// Basic test to ensure test framework is working
TEST(BasicTest, TestFrameworkWorks) {
  EXPECT_TRUE(true);
  EXPECT_EQ(1 + 1, 2);
  EXPECT_FALSE(false);
}

// Test basic functionality
TEST(BasicTest, Assertions) {
  ASSERT_EQ(2 * 2, 4);
  ASSERT_NE(1, 2);
  ASSERT_LT(1, 2);
  ASSERT_LE(1, 1);
  ASSERT_GT(2, 1);
  ASSERT_GE(2, 2);
}

int main(int argc, char **argv) {
  ::testing::InitGoogleTest(&argc, argv);
  return RUN_ALL_TESTS();
}
