#!/bin/sh
# Pass a readable TrueType or OpenType font to run the optional TTF suite.
set -eu
font=${1:-${SDL3_AT_TEST_FONT:-}}
if [ -n "$font" ]; then
    test -r "$font"
    font="$(cd "$(dirname "$font")" && pwd)/$(basename "$font")"
fi
cd "$(dirname "$0")"
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' 0
for profile in --debug --release; do
    ap build "$profile"
    SDL_VIDEO_DRIVER=dummy SDL_RENDER_DRIVER=software ./bin/main
    if [ -n "$font" ]; then
        (cd ttf && ap build "$profile" && SDL_VIDEO_DRIVER=dummy SDL_RENDER_DRIVER=software \
            SDL3_AT_TEST_FONT="$font" SDL3_AT_TEST_BMP="$scratch/roundtrip.bmp" ./bin/main)
    fi
done
