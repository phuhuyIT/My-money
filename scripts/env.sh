#!/usr/bin/env bash
# Source this file before running flutter/dart/gradle commands:
#   source "scripts/env.sh"

_MM_SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
_MM_ROOT_DIR="$(cd "$_MM_SCRIPT_DIR/.." && pwd)"

export JAVA_HOME="/home/mjphuhuy/.local/opt/jdk-17"
export ANDROID_HOME="/home/mjphuhuy/.local/opt/android-sdk"
export ANDROID_SDK_ROOT="/home/mjphuhuy/.local/opt/android-sdk"
export PUB_CACHE="$_MM_ROOT_DIR/.tool_cache/pub"
export GRADLE_USER_HOME="$_MM_ROOT_DIR/.tool_cache/gradle"

export PATH="/home/mjphuhuy/.local/opt/flutter/bin:$JAVA_HOME/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH"
export NO_PROXY="${NO_PROXY:+$NO_PROXY,}127.0.0.1,localhost"
export no_proxy="$NO_PROXY"
