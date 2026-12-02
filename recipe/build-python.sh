#!/bin/bash
set -eux

# get common configuration
. "${RECIPE_DIR}/common.sh"

# create build directory
BUILD_DIR="_build${PY_VER}"
rm -rf "${BUILD_DIR}"
mkdir -p "${BUILD_DIR}"

# if cross-compiling, hardcode the SOABI to help CMake
if [ "${build_platform}" != "${target_platform}" ]; then
  PYTHON_EXTENSION_SUFFIX=$(${PYTHON}${PY_VER}-config --extension-suffix | cut -d. -f2)
  HTCONDOR_CMAKE_ARGS="${HTCONDOR_CMAKE_ARGS} -DPython3_SOABI:STRING=${PYTHON_EXTENSION_SUFFIX}"
fi

# configure
cd "${BUILD_DIR}"
cmake \
  ${SRC_DIR} \
  ${HTCONDOR_CMAKE_ARGS} \
  -DPython3_EXECUTABLE:FILE=${PYTHON} \
  -DWANT_PYTHON3_BINDINGS:BOOL=TRUE \
  -DWITH_PYTHON_BINDINGS:BOOL=TRUE \
  -DWITH_PYTHON_BINDINGS_V2:BOOL=TRUE \
  -DWITH_PYTHON_BINDINGS_V3:BOOL=FALSE \
;

# build
cmake --build src/python-bindings --parallel ${CPU_COUNT} --verbose
cmake --build bindings/python --parallel ${CPU_COUNT} --verbose

# install
cmake --build src/python-bindings --parallel ${CPU_COUNT} --verbose --target install
cmake --build bindings/python --parallel ${CPU_COUNT} --verbose --target install
