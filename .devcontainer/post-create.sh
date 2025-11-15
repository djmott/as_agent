#!/bin/bash
set -e

echo "Installing build tools and analysis tools for as_agent..."

# Update package list
sudo apt-get update

# Install build tools
echo "Installing build tools..."
sudo apt-get install -y \
	gcc \
	g++ \
	cmake \
	ninja-build \
	make \
	build-essential

# Install additional packages that were previously handled by features
echo "Installing additional system packages..."
sudo apt-get install -y \
	build-essential \
	htop \
	git \
	cmake \
	clang-tidy \
	python3 \
	python3-pip \
	python3-venv \
	lldb \
	lld \
	gdb \
	linux-tools-generic \
	linux-cloud-tools-generic

# Install static analysis tools
echo "Installing static analysis tools..."
sudo apt-get install -y \
	cppcheck \
	clang-format \
	clang-tidy \
	python3-pip

# Install cpplint (try package first, then pip)
if sudo apt-get install -y cpplint 2>/dev/null; then
	echo "cpplint installed successfully via apt"
else
	echo "cpplint not available as package, trying pip..."
	sudo pip3 install cpplint || echo "cpplint installation failed, will need manual installation"
fi

# Install gcovr (additional coverage reporting tool)
echo "Installing gcovr..."
sudo pip3 install gcovr || echo "gcovr installation failed, will need manual installation"

# Install dynamic analysis tools
echo "Installing dynamic analysis tools..."
sudo apt-get install -y \
	valgrind

# Install coverage analysis tools
echo "Installing coverage analysis tools..."
# Note: gcov is part of gcc package, not a separate package
sudo apt-get install -y \
	lcov

# Install performance analysis tools
echo "Installing performance analysis tools..."
# Note: linux-perf is not a package; perf is provided by linux-tools-generic
sudo apt-get install -y \
	linux-tools-generic \
	google-perftools \
	libgoogle-perftools-dev \
	gperf

# Install sanitizers (part of compiler toolchain, but ensure runtime libraries are available)
echo "Installing sanitizer support..."
# Note: Sanitizers are built-in to GCC/Clang; these are runtime libraries
sudo apt-get install -y \
	libasan8 \
	libtsan2 \
	liblsan0 \
	libubsan1

# Install cargo-llvm-cov directly via cargo
echo "Installing cargo-llvm-cov..."
if command -v cargo &> /dev/null; then
	cargo install cargo-llvm-cov || echo "cargo-llvm-cov installation failed, will need manual installation"
else
	echo "cargo not available, skipping cargo-llvm-cov installation"
fi

# Install vcpkg dependencies manager
echo "Installing vcpkg..."
if [ ! -d "/opt/vcpkg" ]; then
	cd /tmp
	git clone https://github.com/Microsoft/vcpkg.git
	cd vcpkg
	./bootstrap-vcpkg.sh
	sudo mv vcpkg /opt/vcpkg
	sudo chown -R vscode:vscode /opt/vcpkg
	echo 'export PATH="/opt/vcpkg:$PATH"' >> ~/.bashrc
	echo 'export VCPKG_ROOT="/opt/vcpkg"' >> ~/.bashrc
fi

# Install GTest via vcpkg (will be done per-project, but ensure vcpkg is ready)
echo "vcpkg installed at /opt/vcpkg"

# Verify installations
echo ""
echo "Verifying installations..."
echo "gcc version: $(gcc --version | head -n1)"
echo "cmake version: $(cmake --version | head -n1)"
echo "ninja version: $(ninja --version)"
echo "cppcheck version: $(cppcheck --version)"
echo "clang-format version: $(clang-format --version)"
echo "clang-tidy version: $(clang-tidy --version | head -n1)"
echo "valgrind version: $(valgrind --version)"
echo "gcov version: $(gcov --version | head -n1)"
echo "lcov version: $(lcov --version | head -n1)"
echo "gcovr version: $(gcovr --version | head -n1)"

# Check for perf (may require kernel permissions)
if command -v perf &> /dev/null; then
	echo "perf is available"
else
	echo "Note: perf may require additional kernel configuration"
fi

# Check for gperftools
if command -v pprof &> /dev/null; then
	echo "gperftools (pprof) is available"
else
	echo "gperftools installed (library available)"
fi

# Check for gperf
if command -v gperf &> /dev/null; then
	echo "gperf version: $(gperf --version | head -n1)"
else
	echo "gperf is available"
fi

echo ""
echo "Dev container setup complete!"
echo "Workspace is mounted at /workspace"

