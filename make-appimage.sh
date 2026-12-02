#!/bin/sh

set -eu

ARCH=$(uname -m)
export ARCH
export OUTPATH=./dist
export ADD_HOOKS="self-updater.hook"
export UPINFO="gh-releases-zsync|${GITHUB_REPOSITORY%/*}|${GITHUB_REPOSITORY#*/}|latest|*$ARCH.AppImage.zsync"
export ICON="$PWD"/zed.app/share/icons/hicolor/512x512/apps/zed.png
# The upstream 512x512 PNG is ~168 KB and does not fit the fixed 128 KiB
# metadata sidecar. Optimize it in place; keep the 512x512 resolution.
oxipng -o max --strip safe "$ICON"
export DESKTOP="$PWD"/zed.app/share/applications/dev.zed.Zed.desktop
export DEPLOY_VULKAN=1
export URUNTIME_PRELOAD=1
export ZED_ALLOW_ROOT=true
export STARTUPWMCLASS=dev.zed.Zed

# Deploy dependencies
LD_LIBRARY_PATH=./zed.app/lib quick-sharun \
				./zed.app/*/* \
				/usr/bin/env  \
				/usr/lib/libstdc++.so*
ln -s bin ./AppDir/libexec

cc -shared -fPIC -O2 -o ./AppDir/lib/execve-sharun-hack.so execve-sharun-hack.c -ldl
echo 'execve-sharun-hack.so' >> ./AppDir/.preload
echo 'export ANYLINUX_EXECVE_WRAP_PATHS="$DATADIR"' >> ./AppDir/bin/execve-wrap-path.hook

# Turn AppDir into AppImage
quick-sharun --make-appimage

# Test the app for 12 seconds, if the test fails due to the app
# having issues running in the CI use --simple-test instead
quick-sharun --simple-test ./dist/*.AppImage
