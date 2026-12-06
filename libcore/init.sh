#!/bin/bash

set -e

if [ -d .build ]; then
    chmod -R u+rwX .build
    rm -rf .build
fi

source ../buildScript/lib/core/get_source_env.sh

# Build the binding tools with the same Go and package loader as libcore.
export GOTOOLCHAIN="$(go env GOVERSION)"
tools_version="$(go list -m -f '{{.Version}}' golang.org/x/tools)"
mkdir -p .build/tools
tools_dir="$(realpath .build/tools)"
git clone --quiet https://github.com/MatsuriDayo/gomobile.git "$tools_dir/src"
cd "$tools_dir/src"
git checkout --quiet "$GOMOBILE_REF"
# Go 1.27 always uses types.Alias and rejects the fork's old override.
go mod edit -dropgodebug=gotypesalias
go get "golang.org/x/tools@$tools_version"
go build -o "$tools_dir/gomobile" ./cmd/gomobile
go build -o "$tools_dir/gobind" ./cmd/gobind
