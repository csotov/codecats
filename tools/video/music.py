"""Loop suave estilo chiptune (C-Am-F-G, 72 bpm) para el video."""
import struct
import wave

SR = 24000
BPM = 72
BEAT = 60.0 / BPM
CHORDS = [(60, 64, 67), (57, 60, 64), (53, 57, 60), (55, 59, 62),
          (60, 64, 67), (57, 60, 64), (53, 57, 60), (55, 59, 62)]


def freq(m):
    return 440.0 * 2 ** ((m - 69) / 12)


def note(out, m, start, dur, vol=0.16):
    f = freq(m)
    n0 = int(start * SR)
    n1 = int((start + dur) * SR)
    for n in range(n0, n1):
        tt = (n - n0) / SR
        env = min(1.0, tt * 12) * (1 - tt / dur) ** 0.7
        # Cuadrada suavizada + octava grave.
        ph = (f * n / SR) % 1.0
        sq = 1.0 if ph < 0.5 else -1.0
        ph2 = (f * 0.5 * n / SR) % 1.0
        sq2 = 1.0 if ph2 < 0.5 else -1.0
        out[n] += vol * env * (0.7 * sq + 0.3 * sq2)


total = 16 * len(CHORDS) * 4 * BEAT  # 16 vueltas del progreso
samples = [0.0] * int(total * SR)
t = 0.0
for rep in range(16):
    for chord in CHORDS:
        bar = 4 * BEAT
        # Bajo en negras, arpegio en corcheas.
        note(samples, chord[0] - 12, t, bar, vol=0.10)
        for i, tone in enumerate(chord + chord[::-1][1:]):
            note(samples, tone + 12, t + i * BEAT / 2, BEAT / 2, vol=0.14)
        t += bar

peak = max(abs(x) for x in samples) or 1.0
with wave.open('music.wav', 'wb') as w:
    w.setnchannels(1)
    w.setsampwidth(2)
    w.setframerate(SR)
    w.writeframes(b''.join(
        struct.pack('<h', int(16000 * x / peak)) for x in samples))
print(len(samples) / SR)
