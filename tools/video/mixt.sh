#!/bin/sh
# mixt.sh topic raw.mp4 out.mp4 — narration + synth music bed
set -e
T=$1; D=~/videos/$T
cp ~/videos/fib/music.wav $D/music.wav 2>/dev/null || true
DD=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$2")
ffmpeg -y -loglevel error -i "$2" -i $D/narracion.wav -i ~/videos/fib/music.wav -filter_complex \
 "[2:a]atrim=0:$DD,volume=0.18,afade=t=in:d=1.5,afade=t=out:st=$(echo "$DD-2.5"|bc):d=2.5[m];[1:a]volume=1.0[v];[v][m]amix=inputs=2:duration=first:normalize=0[a]" \
 -map 0:v -map "[a]" -c:v libx264 -crf 24 -preset slow -pix_fmt yuv420p -c:a aac -b:a 128k -shortest "$3"
ls -la "$3"
