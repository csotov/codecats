# Videos animados por tema

Pipeline del video de Fibonacci v4 (`assets/video/fibonacci.mp4`, 106 s,
vertical 720x1280). La v1 usaba manim; la v2 usaba Remotion + three.js en
horizontal con la voz Jorge; la v3 es vertical, con la voz Gemini **Orus**,
sin que el narrador se presente, y dice "Fibonachi" (los carteles escriben
"Fibonacci"). La v4 dice todas las sumas de la cinta y pronuncia "ll" e "y"
como "y", no "sh", con una sola toma de
`gemini-3.8-flash-lite-tts`. La composición `Fibonacci` (1280x720) sigue disponible.

## Pasos

1. **Guion**: una línea de narración por renglón en `lines.txt`, en la voz
   del Profe (voseo, primera persona, sin tecnicismos: "efe de ene").
2. **Voz**: una sola toma con todo el guion (párrafos separados por línea
   en blanco), `POST .../v1beta/models/gemini-3.8-flash-lite-tts:generateContent`
   (o `gemini-3.8-flash-tts`; cada modelo tiene su propio cupo diario)
   con `GEMINI_API_KEY`, `responseModalities: ["AUDIO"]` y
   `prebuiltVoiceConfig.voiceName: "Orus"`; devuelve PCM s16le 24 kHz mono.
   Mandar solo el guion: si el texto lleva instrucciones ("leé con tono..."),
   el modelo las lee en voz alta. El free tier da ~10 pedidos por día y
   modelo, por eso una toma y no una por línea. Medí el inicio de cada línea
   con `faster-whisper` (timestamps por palabra) + `silencedetect`, y escribí
   la tabla `LINES` (`at`, `dur`), `POPS` y `TAPE_BEATS` con esos tiempos.
   **Acento**: no pedir acento rioplatense; con ese pedido Orus dice "shama"
   por "llama" y "ashuda" por "ayuda". Una toma sin instrucciones lo
   pronuncia bien. Para revisar, transcribí a fonemas con
   `facebook/wav2vec2-xlsr-53-espeak-cv-ft`: no debe aparecer `ʃ` suelta
   (`tʃ` de "ocho" o "michis" está bien). Usá la toma completa tal cual, con
   sus pausas naturales: mezclar líneas de tomas distintas cambia el tono.
3. **Animación**: composición Remotion en `tool/christmas_animation/fib.jsx`
   (la tabla de tiempos vive en `LINES`). Escenas 3D con `kitten()` de
   `models.js` solo donde hay colonia en pantalla; durante las escenas
   infográficas el canvas WebGL conserva su último frame (no re-renderiza),
   lo que hace el render ~4× más rápido.
4. **Render** (en `tool/christmas_animation/`, Node 22+):
   `npx remotion render fib.jsx FibonacciV out.mp4 --gl=angle --crf=21`
5. **Mezcla**: la toma de voz recortada al inicio de la línea 1 + música de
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

## Euclides y primos (2026-12-21)

Mismo pipeline, ya sin nada propio del juego (sirven para redes): vertical,
voz Orus, una toma por video, cierre "Ahora te toca a vos".

- Guiones: `tools/video/euclides/lines.txt` y `tools/video/primos/lines.txt`.
- Composiciones: `tool/christmas_animation/euclides.jsx` (id `EuclidesV`) y
  `primos.jsx` (id `PrimosV`); el fondo de gatitos y los paneles compartidos
  viven en `scene.jsx` y `dom.jsx`.
- La cinta de Euclides dice las divisiones completas (48 entre 36 da 1 y
  sobran 12; 36 entre 12 da 3 y sobra 0) y cada renglón aparece cuando la
  voz lo dice; la escena del 91 en primos nombra cada divisor probado.
- La voz de Gemini a veces deja un chasquido y un zumbido grave después de
  la última palabra (rafagas de -5 dB y ruido de -25 dB). Cortar ~0.5 s
  después del final de la última palabra de whisper antes de mezclar, con
  un `afade` de 80 ms.
- Tras despertar la VM, `--gl=angle` puede fallar con "BindToCurrentSequence
  failed"; renderizar sin ese flag (usa swiftshader) funciona igual.
