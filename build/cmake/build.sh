#!/usr/bin/env bash
# Sokit CMake 构建脚本 (Linux)
# 用法:
#   ./build.sh              # Release 构建
#   ./build.sh debug        # Debug 构建

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="${SCRIPT_DIR}/build"
CONFIG="${1:-release}"

if [ "$CONFIG" = "debug" ]; then
    CMAKE_BUILD_TYPE="Debug"
else
    CMAKE_BUILD_TYPE="Release"
fi

echo "=== Sokit CMake Build ==="
echo "  Build Dir: ${BUILD_DIR}"
echo "  Config   : ${CMAKE_BUILD_TYPE}"
echo ""

# --- 配置 ---
echo "[1/2] Configuring..."
cmake -B "${BUILD_DIR}" -S "${SCRIPT_DIR}" \
    -DCMAKE_BUILD_TYPE="${CMAKE_BUILD_TYPE}"

# --- 编译 ---
echo "[2/2] Building..."
cmake --build "${BUILD_DIR}" -- -j"$(nproc)"

# --- 结果 ---
EXE_PATH="${BUILD_DIR}/sokit"
if [ -x "${EXE_PATH}" ]; then
    echo ""
    echo "=== Build Successful ==="
    echo "  ${EXE_PATH}"
else
    echo ""
    echo "=== Build output not found ==="
    exit 1
fi
