#!/bin/bash

# Exit immediately if any command fails
set -e

# Install tools required for project generation
mint bootstrap

# Defaults
USE_CACHE=true

# Parse options (e.g., -f to force regeneration without cache)
while getopts ':f' opt; do
  case $opt in
    f) USE_CACHE=false ;;
  esac
done

# Function to generate Xcode project using XcodeGen
gen_project() {
  local SPEC_PATH=$1
  local SPEC_PATH_MD5
  SPEC_PATH_MD5="$(echo "$SPEC_PATH" | md5)"

  local XCODEGEN_ARGS=""
  if $USE_CACHE; then
    XCODEGEN_ARGS="--use-cache --cache-path=.xcodegen/cache/${SPEC_PATH_MD5} --project ."
  else
    XCODEGEN_ARGS="--project ."
  fi

  mint run xcodegen xcodegen $XCODEGEN_ARGS --spec "$SPEC_PATH"
}

# Generate the project using the specified YAML spec
gen_project ./tools/xcodegen/project.yml

echo "✅ Project generated successfully!"
