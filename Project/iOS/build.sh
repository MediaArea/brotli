#!/bin/bash

set -e

PLATFORMPATH="/Applications/Xcode.app/Contents/Developer/Platforms"

export IPHONEOS_DEPLOYMENT_TARGET="12.0"

script_directory="$(dirname "${BASH_SOURCE[0]}")"

build_lib()
{
    target=$1
    platform=$2
    prefix=$3

    cmake -S "${script_directory}/../.." -B "${script_directory}/build/${target}" -DCMAKE_SYSTEM_NAME=iOS -DCMAKE_OSX_ARCHITECTURES="${target}" -DCMAKE_OSX_SYSROOT="${PLATFORMPATH}/${platform}.platform/Developer/SDKs/${platform}.sdk" -DCMAKE_OSX_DEPLOYMENT_TARGET="${IPHONEOS_DEPLOYMENT_TARGET}" -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=OFF -DBROTLI_BUILD_TOOLS=OFF -DBROTLI_DISABLE_TESTS=ON -DCMAKE_POSITION_INDEPENDENT_CODE=ON -DCMAKE_INSTALL_PREFIX="$prefix"
    cmake --build "${script_directory}/build/${target}" --target install
}

# arm64 is installed in the final prefix: it provides the headers and the
# pkg-config files the consumers use through PKG_CONFIG_PATH;
# the x86_64 (simulator) installation only provides the libraries merged into
# the arm64 ones with lipo
rm -rf "$PWD/native/universal" "${script_directory}/build"
build_lib arm64 iPhoneOS "$PWD/native/universal"
build_lib x86_64 iPhoneSimulator "${script_directory}/build/prefix-x86_64"

LIPO=$(xcrun -sdk iphoneos -find lipo)

for lib in libbrotlicommon libbrotlidec libbrotlienc ; do
    $LIPO -create "$PWD/native/universal/lib/${lib}.a" "${script_directory}/build/prefix-x86_64/lib/${lib}.a" -output "$PWD/native/universal/lib/${lib}.a"

    cp "$PWD/native/universal/lib/${lib}.a" "$PWD/${lib}.a"
done

rm -rf "${script_directory}/build/prefix-x86_64"
