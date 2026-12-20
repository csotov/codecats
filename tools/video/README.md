# Videos animados por tema

Pipeline del video de Fibonacci v2 (`assets/video/fibonacci.mp4`, 121 s,
1280x720). La v1 usaba manim; la v2 usa Remotion + three.js con el gatito 3D
de las escenas navideñas y habla en primera persona como `examen_obi.mp4`.

## Pasos

1. **Guion**: una línea de narración por renglón en `lines.txt`, en la voz
   del Profe (voseo, primera persona, sin tecnicismos: "efe de ene").
2. **Voz**: POST por línea a `$CODECATS_SUPABASE_URL/functions/v1/tts` con
   header `apikey: $CODECATS_SUPABASE_ANON_KEY` y body `{"text": ...}`;
   guarda `n0.mp3`, `n1.mp3`, ... Mide cada duración con `ffprobe` y arma la
   tabla de tiempos (`at` acumulado + gaps de 0.35 s).
3. **Animación**: composición Remotion en `tool/christmas_animation/fib.jsx`
   (la tabla de tiempos vive en `LINES`). Escenas 3D con `kitten()` de
   `models.js` solo donde hay colonia en pantalla; durante las escenas
   infográficas el canvas WebGL conserva su último frame (no re-renderiza),
   lo que hace el render ~4× más rápido.
4. **Render** (en `tool/christmas_animation/`, Node 22+):
   `npx remotion render fib.jsx Fibonacci out.mp4 --gl=angle --crf=21`
5. **Mezcla**: `adelay` por línea + `amix` para la voz; música de
   `music.py` recortada al largo con `afade`, volumen ~0.18. Al muxar,
   mapear explícito: `-map 0:v -map 1:a` (el render trae una pista de audio
   vacía que ffmpeg elegiría por defecto) y `-shortest`.
6. **Compresión final**: `-c:v libx264 -crf 24 -preset slow -pix_fmt yuv420p
   -c:a copy` (≈5 MB).
7. **Registro**: entrada en `lib/data/topic_videos.dart` con `seconds` y
   `version` (subir `version` al rehacer un video para que se ofrezca de
   nuevo a quien ya vio el corte anterior).

`fib.py` era la escena manim de la v1 (ya no se usa). `music.py` sigue
generando la cama musical.
