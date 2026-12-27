#!/usr/bin/env bash
# Run from project root with Godot 4.6 and FFmpeg. Shortwave hiss and
# mechanical transients are rendered offline to avoid blocking game input.
set -eu
tmp=$(mktemp -d)
trap 'rm -f "$tmp"/*.raw; rmdir "$tmp"' EXIT
RADIO_MIX="$tmp" "${GODOT:-godot}" --headless --script res://tools/radio_samples.gd
for tape in supper rain; do
    bed=kitchen
    if test "$tape" = rain; then bed=waterworks; fi
    ffmpeg -hide_banner -loglevel error -y -ss 2 -t 10 -i "assets/audio/$bed.ogg" \
        -f s16le -ar 22050 -ac 1 -i "$tmp/$tape.raw" \
        -f s16le -ar 22050 -ac 1 -i "$tmp/radio.raw" \
        -f s16le -ar 22050 -ac 1 -i "$tmp/relay.raw" \
        -filter_complex '
[0:a]highpass=f=210,lowpass=f=4300,volume=0.78,afade=t=in:d=0.32,afade=t=out:st=8.7:d=1[b];
[1:a]asplit=2[fx1][fx2];
[fx1]adelay=440:all=1[x];
[fx2]asetrate=21168,aresample=22050,volume=0.57,adelay=4630:all=1[y];
[2:a]volume=0.6[h];
[3:a]volume=0.7,adelay=9480:all=1[end];
[b][x][y][h][end]amix=inputs=5:normalize=0:duration=first,alimiter=limit=0.86:level=false,afade=t=out:st=9.9:d=0.1[m]' \
        -map '[m]' -ar 44100 -ac 2 -c:a libvorbis -q:a 5 "assets/audio/$tape.ogg"
done
