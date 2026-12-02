"""Original 16-bar loop: Cascabel, cascabel, ¡miau! Requires numpy and ffmpeg."""
from pathlib import Path
import subprocess

import numpy as np

RATE, BPM = 44100, 132
beat = 60 / BPM
length = round(16 * 4 * beat * RATE)
mix = np.zeros((length, 2))
rng = np.random.default_rng(202612)


def note(start, beats, midi, voice, gain, pan=0):
    t = np.arange(round(beats * beat * RATE)) / RATE
    u = np.arange(len(t)) / len(t)
    hz = 440 * 2 ** ((midi - 69) / 12)
    a = 2 * np.pi * hz * t
    env = np.minimum(1, t / .008) * np.minimum(1, (1 - u) * len(t) / (RATE * .026))
    if voice == "meow":
        # A scooped note and a closing vowel turn the B phrase into a cat choir.
        f = hz * (1 - .22*np.exp(-13*u) + .055*np.sin(np.pi*u) - .17*u**3
                  + .013*np.sin(2*np.pi*5.7*t))
        phase = np.cumsum(f) * (2*np.pi / RATE)
        formant = 1550 - 920*u
        sound = .42*np.sin(phase)
        for k in range(2, 10):
            amp = (.14/k + .31*np.exp(-((k*f-formant)/330)**2)
                   + .11*np.exp(-((k*f-2600+680*u)/490)**2))
            sound += amp*np.sin(k*phase)
        env *= np.sin(np.pi*u)**.42
    elif voice == "celesta":
        sound = (np.sin(a) + .43*np.sin(2*a)*np.exp(-5*t)
                 + .19*np.sin(3.98*a)*np.exp(-9*t)) * np.exp(-4.2*t)
    elif voice == "bass":
        sound = (np.sin(a) + .27*np.sin(2*a) + .14*np.sin(3*a)) * np.exp(-4*t)
    elif voice == "pluck":
        sound = (np.sin(a) + .4*np.sin(2*a) + .2*np.sin(3*a)) * np.exp(-13*t)
    else:
        sound = sum(np.sin(2*np.pi*t*k + rng.uniform(0, 6)) for k in
                    (2630, 3876, 4512, 5875, 6921)) / 4
        sound *= np.exp(-24*t)
    wave = gain * env * sound
    # Wrap tails onto the beginning so the backing can repeat without a cut.
    idx = (round(start*beat*RATE) + np.arange(len(t))) % length
    mix[idx, 0] += wave*np.sqrt((1-pan)/2)
    mix[idx, 1] += wave*np.sqrt((1+pan)/2)


# Each phrase leaves space for a lower answering "mrr-ow".
melody = [
    [(0,.45,71),(.67,.28,71),(1,.72,74),(2,.46,71),(2.7,.26,69),(3,.74,67)],
    [(0,.72,72),(1,.44,76),(1.67,.25,74),(2,1.05,72)],
    [(0,.45,69),(.67,.28,69),(1,.77,74),(2,.45,78),(2.67,.28,76),(3,.75,74)],
    [(0,.56,71),(1,.4,69),(1.67,.26,66),(2,1.25,67)],
    [(0,.66,76),(1,.32,76),(1.67,.26,74),(2,.66,71),(3,.72,67)],
    [(0,.66,72),(1,.35,76),(1.67,.25,79),(2,.8,76),(3,.55,72)],
    [(0,.42,69),(.68,.25,72),(1,.8,74),(2,.65,78),(3,.66,81)],
    [(0,.5,79),(1,.5,74),(2,1.15,67)],
]
chords = [(43,59,62,67),(48,60,64,67),(50,57,62,66),(43,59,62,67),
          (40,59,64,67),(48,60,64,67),(50,60,62,66),(43,59,62,67)]
for bar in range(16):
    offset = 4*bar
    bass, *triad = chords[bar % 8]
    for b in (0, 2):
        note(offset+b,.86,bass+(7 if b == 2 else 0),"bass",.32)
    for b in (1, 3):
        for i, n in enumerate(triad):
            note(offset+b+.018*i,.38,n,"pluck",.13, -.4+i*.34)
    for i in range(8):
        note(offset+i/2,.28,0,"bells",.07 if i % 2 == 0 else .035, .45*(-1)**i)
    for s, d, n in melody[bar % 8]:
        note(offset+s,d+.16,n,"celesta",.28,-.14)
        if bar >= 8:
            note(offset+s+.025,d,n-12,"meow",.32,.20)
    if bar % 4 in (1, 3):
        for s, n, d in [(3.2,67,.24),(3.56,62,.39)]:
            note(offset+s,d,n,"meow",.36,-.24)

dry = mix.copy()
mix += .12*np.roll(dry[:, ::-1], round(.079*RATE), axis=0)
mix += .06*np.roll(dry, round(.154*RATE), axis=0)
pcm = np.round(mix * (27000 / np.max(np.abs(mix)))).astype('<i2')
dest = Path(__file__).resolve().parents[2] / 'assets/music/boss_xmas.mp3'
subprocess.run(['ffmpeg','-v','error','-y','-f','s16le','-ar',str(RATE),'-ac','2',
                '-i','pipe:0','-codec:a','libmp3lame','-b:a','112k',
                '-metadata','title=Cascabel, cascabel, ¡miau!',str(dest)],
               input=pcm.tobytes(), check=True)
