#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
case "${1:-}" in
    static|inertia) ;;
    *) exit 2 ;;
esac
mkdir -p out
iverilog -g2005 -s lens_endpoint_tb -o out/endpoint.vvp lab/endpoint.v
vvp out/endpoint.vvp "+$1"
