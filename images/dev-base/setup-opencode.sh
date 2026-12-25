#!/usr/bin/env bash
set -eo pipefail

if [ $(uname -m) = "x86_64" ]; then
	url=https://github.com/anomalyco/opencode/releases/download/v2.6.7/opencode-linux-x64.tar.gz
else
	url=https://github.com/anomalyco/opencode/releases/download/v2.6.7/opencode-linux-arm64.tar.gz
fi

curl -L -o /tmp/opencode.tar.gz "$url"
tar xvf /tmp/opencode.tar.gz -C ~/.local/bin

if [ $(uname -m) = "x86_64" ]; then
	url=https://github.com/colbymchenry/codegraph/releases/download/v1.6.7/codegraph-linux-x64.tar.gz
else
	url=https://github.com/colbymchenry/codegraph/releases/download/v1.6.7/codegraph-linux-arm64.tar.gz
fi

curl -L -o /tmp/codegraph.tar.gz "$url"
mkdir -p ~/.local/lib/codegraph
tar xvf /tmp/codegraph.tar.gz -C ~/.local/lib/codegraph --strip-components 1
ln -s ~/.local/lib/codegraph/bin/codegraph ~/.local/bin/codegraph

mkdir -p ~/.config/opencode
cp /tmp/opencode.jsonc ~/.config/opencode/opencode.jsonc

