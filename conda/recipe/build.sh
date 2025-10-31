#!/usr/bin/env bash
set -euxo pipefail

echo "Building Exablaze libraries (PREFIX is: $PREFIX)"

# Build and stage libs/headers into the Conda prefix
# Use DESTDIR=$PREFIX and an empty PREFIX to install directly under $PREFIX.
make -C libs/exanic install DESTDIR="$PREFIX" PREFIX=""
make -C libs/exasock install DESTDIR="$PREFIX" PREFIX=""

echo "Installing the CMake package file"
cmake_dir="${PREFIX}/lib/cmake/Exablaze"
echo "Creating CMake package dir: ${cmake_dir}"
mkdir -p "${cmake_dir}"
echo "Copying CMake package file from ${RECIPE_DIR}/ExablazeConfig.cmake to: ${cmake_dir}/ExablazeConfig.cmake"
cp -v "${RECIPE_DIR}/ExablazeConfig.cmake" "${cmake_dir}/ExablazeConfig.cmake"
