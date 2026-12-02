# Taller de Navidad

Two silent, finite Remotion / Three.js compositions, rendered ahead of time.
Flutter ships the H.264 clips and static frames, not a JS or WebGL runtime.
The second film crowns the tree only after the tenth light is earned.

From this directory (`npm ci`, Node 22+):

```sh
out=../../assets/video
npx remotion render index.jsx Workshop "$out/xmas_workshop.mp4" --gl=angle --crf=21
npx remotion render index.jsx NorthStar "$out/xmas_northstar.mp4" --gl=angle --crf=21
for name in workshop northstar; do
  ffmpeg -y -ss 3.4 -i "$out/xmas_$name.mp4" -frames:v 1 -q:v 3 "$out/xmas_$name.jpg"
done
```

`python3 carol.py` (NumPy + FFmpeg) renders the original 16-bar boss carol,
including the sleigh bells and synthesized meows. No recordings or third-party
music samples are used.
