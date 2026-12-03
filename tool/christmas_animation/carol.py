"""Render either Christmas boss loop. Requires numpy and ffmpeg."""
import argparse
from pathlib import Path
import subprocess

import numpy as np

args = argparse.ArgumentParser()
args.add_argument('--frost', action='store_true', help='render Shchedryk for the Frost Guardian')
frost = args.parse_args().frost
RATE, BPM = 44100, 146 if frost else 132
meter, bars = (3, 24) if frost else (4, 16)
beat = 60 / BPM
length = round(bars * meter * beat * RATE)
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


# Jingle Bells (J. L. Pierpont, 1857), chorus in G.
melody = [
    [(71,1),(71,1),(71,2)], [(71,1),(71,1),(71,2)],
    [(71,1),(74,1),(67,1.5),(69,.5)], [(71,4)],
    [(72,1),(72,1),(72,1.5),(72,.5)], [(72,1),(71,1),(71,1),(71,.5),(71,.5)],
    [(71,1),(69,1),(69,1),(71,1)], [(69,2),(74,2)],
]
melody += melody[:6] + [[(74,1),(74,1),(72,1),(69,1)], [(67,4)]]
g, c, d = (43,59,62,67), (48,60,64,67), (50,57,62,66)
chords = [g,g,g,g,c,g,d,d,g,g,g,g,c,g,d,g]
if frost:
    # Shchedryk (Ukrainian traditional, Leontovych, 1916). Keep the
    # four-note ostinato audible while the bells climb above it.
    motif = [(70,1),(69,.5),(70,.5),(67,1)]
    melody = [motif]
    chords = [(43,58,62,67),(41,57,60,65),(39,55,58,63),(38,54,57,62)]
for bar in range(bars):
    offset = meter*bar
    bass, *triad = chords[bar % len(chords)]
    for b in ((0,) if frost else (0, 2)):
        note(offset+b,.86,bass+(7 if b == 2 else 0),"bass",.32)
    for b in ((1, 2) if frost else (1, 3)):
        for i, n in enumerate(triad):
            note(offset+b+.018*i,.38,n,"pluck",.13, -.4+i*.34)
    for i in range(2 * meter):
        note(offset+i/2,.28,0,"bells",.07 if i % 2 == 0 else .035, .45*(-1)**i)
    s = 0
    for n, d in melody[bar % len(melody)]:
        note(offset+s,.9*d,n,"celesta",.34,-.14)
        if bar >= 4:
            note(offset+s+.025,.82*d,n-12,"meow",.23,.20)
        s += d
    if frost and bar >= 4:
        top = [79,81,82,84,86,84,82,81][bar % 8]
        note(offset,2.7,top,"celesta",.19,.30)

dry = mix.copy()
mix += .12*np.roll(dry[:, ::-1], round(.079*RATE), axis=0)
mix += .06*np.roll(dry, round(.154*RATE), axis=0)
pcm = np.round(mix * (27000 / np.max(np.abs(mix)))).astype('<i2')
title = 'Carol of the Bells (Shchedryk)' if frost else 'Cascabeles (Jingle Bells)'
file = 'boss_xmas10.mp3' if frost else 'boss_xmas.mp3'
dest = Path(__file__).resolve().parents[2] / 'assets/music' / file
subprocess.run(['ffmpeg','-v','error','-y','-f','s16le','-ar',str(RATE),'-ac','2',
                '-i','pipe:0','-codec:a','libmp3lame','-b:a','112k',
                '-metadata',f'title={title}',str(dest)],
               input=pcm.tobytes(), check=True)
