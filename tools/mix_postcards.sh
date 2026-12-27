#!/usr/bin/env bash
# Offline reply tapes. Use the same frog and enamel foley as in the game.
set -eu
temp=$(mktemp -d)
trap 'rm -f "$temp"/*.raw; rmdir "$temp"' EXIT
RADIO_MIX="$temp" "${GODOT:-godot}" --headless --script res://tools/radio_samples.gd
for clip in frogs spoons; do
    bed=waterworks
    voice=croak
    third=splash
    if test "$clip" = spoons; then bed=kitchen; voice=bowl; third=paper; fi
    ffmpeg -v error -y -ss 1 -t 10 -i "assets/audio/$bed.ogg" \
      -f s16le -ar 22050 -ac 1 -i "$temp/$voice.raw" \
      -f s16le -ar 22050 -ac 1 -i "$temp/$third.raw" \
      -f s16le -ar 22050 -ac 1 -i "$temp/radio.raw" \
      -f s16le -ar 22050 -ac 1 -i "$temp/relay.raw" \
      -filter_complex '
[0:a]highpass=f=185,lowpass=f=4100,volume=0.73,afade=t=in:d=0.4,afade=t=out:st=8.8:d=1[base];
[1:a]asplit=5[n1][n2][n3][n4][n5];
[n1]volume=0.77,adelay=810:all=1[f1];
[n2]asetrate=19175,aresample=22050,volume=0.55,adelay=1570:all=1[f2];
[n3]asetrate=24100,aresample=22050,volume=0.31,adelay=3920:all=1[f3];
[n4]asetrate=19120,aresample=22050,volume=0.45,adelay=6020:all=1[f4];
[n5]volume=0.62,adelay=6890:all=1[f5];
[2:a]volume=0.54,adelay=7840:all=1[rustle];
[3:a]volume=0.48[hiss];
[4:a]volume=0.67,adelay=9460:all=1[end];
[base][f1][f2][f3][f4][f5][rustle][hiss][end]amix=inputs=9:normalize=0:duration=first,alimiter=limit=0.86:level=false,volume=1.32,afade=t=out:st=9.9:d=0.1[m]' \
      -map '[m]' -ar 44100 -ac 2 -c:a libvorbis -q:a 5 "assets/audio/$clip.ogg"
done
