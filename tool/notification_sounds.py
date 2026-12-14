"""Makes Mira's notification sounds. Needs numpy and ffmpeg.

Every sound plays the same three notes, high, low, high, like the tall,
short, tall bars of the logo. Only the instrument changes.

    python tool/notification_sounds.py
"""
import os
import subprocess
import wave

import numpy as np

SR = 44100
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ANDROID = os.path.join(ROOT, 'android/app/src/main/res/raw')
IOS = os.path.join(ROOT, 'ios/Runner/Sounds')

HIGH, LOW = 880.0, 659.26  # A5, E5
rng = np.random.default_rng(7)


def seconds(n):
    return np.arange(int(n * SR)) / SR


def struck(freq, length, partials, attack=0.002):
    """A struck bar or bowl: partials are (ratio, level, decay seconds)."""
    t = seconds(length)
    out = sum(level * np.sin(2 * np.pi * freq * ratio * t) * np.exp(-t / decay)
              for ratio, level, decay in partials)
    return out * np.minimum(1, t / attack)


def tap(length, decay, smooth):
    """The short noise of a finger or mallet."""
    noise = rng.standard_normal(int(length * SR))
    noise = np.convolve(noise, np.ones(smooth) / smooth, 'same')
    return noise * np.exp(-seconds(length) / decay)


def kalimba(freq):
    note = struck(freq, 1.6, [(1, 1, .42), (2, .16, .2), (5.4, .07, .06), (0.5, .12, .3)])
    note[:int(.03 * SR)] += .25 * tap(.03, .006, 12)
    return note


def bowl(freq):
    f = freq * .75
    return struck(f, 3.2, [(1, .7, 1.1), (1.0035, .6, 1.2), (2.71, .3, .6),
                           (2.718, .22, .6), (5.15, .09, .25)], attack=.012)


def wood(freq):
    note = struck(freq, .7, [(1, 1, .11), (3.93, .22, .035), (9.2, .06, .012)])
    note[:int(.02 * SR)] += .4 * tap(.02, .004, 8)
    return note


def drop(freq):
    t = seconds(.5)
    bend = freq * (1 + .55 * (1 - np.exp(-t / .035)))
    out = np.sin(2 * np.pi * np.cumsum(bend) / SR)
    return out * np.minimum(1, t / .004) * np.exp(-t / .075)


def chime(freq):
    return struck(freq * 1.5, 2.4, [(1, 1, .8), (2.76, .3, .4), (5.4, .1, .15)], attack=.003)


def place(notes, length):
    out = np.zeros(int(length * SR))
    for at, level, note in notes:
        i = int(at * SR)
        part = note[:len(out) - i]
        out[i:i + len(part)] += level * part
    return out


def room(x, wet):
    """A small, soft room."""
    n = int(.5 * SR)
    tail = rng.standard_normal(n) * np.exp(-seconds(.5) / .12)
    tail = np.convolve(tail, np.ones(6) / 6, 'same')
    tail /= np.sqrt(np.sum(tail ** 2))
    size = 1 << (len(x) + n).bit_length()
    echo = np.fft.irfft(np.fft.rfft(x, size) * np.fft.rfft(tail, size), size)[:len(x)]
    return x + wet * echo


def motif(play, step, length, wet, last=1.0):
    return room(place([(0, .85, play(HIGH)), (step, .7, play(LOW)),
                       (2 * step, last, play(HIGH))], length), wet)


SOUNDS = {
    'mira_kalimba': motif(kalimba, .17, 1.9, .16),
    'mira_bowl': motif(bowl, .5, 4.0, .12),
    'mira_wood': motif(wood, .13, 1.0, .12),
    'mira_drops': motif(drop, .18, 1.1, .22),
    'mira_chimes': room(place([(0, .8, chime(HIGH)), (.16, .6, chime(LOW)), (.32, .85, chime(HIGH)),
                               (.52, .3, chime(HIGH * 1.25)), (.8, .22, chime(LOW))], 2.8), .15),
}


def loudness(x):
    """Level of the loudest 200 ms, above the bass a phone cannot play."""
    spectrum = np.fft.rfft(x)
    spectrum[np.fft.rfftfreq(len(x), 1 / SR) < 300] = 0
    y = np.fft.irfft(spectrum, len(x)) ** 2
    n = int(.2 * SR)
    return np.sqrt(np.max(np.convolve(y, np.ones(n) / n, 'valid')))


for folder in (ANDROID, IOS):
    os.makedirs(folder, exist_ok=True)

for name, x in SOUNDS.items():
    fade = int(.08 * SR)
    x[-fade:] *= np.linspace(1, 0, fade)
    x = x * min(.2 / loudness(x), .89 / np.max(np.abs(x)))
    path = os.path.join(IOS, name + '.wav')
    with wave.open(path, 'wb') as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(SR)
        f.writeframes((x * 32767).astype('<i2').tobytes())
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', path, '-c:a', 'libvorbis', '-q:a', '5',
                    '-map_metadata', '-1', os.path.join(ANDROID, name + '.ogg')], check=True)
    print(f'{name}: {len(x) / SR:.1f} s, peak {np.max(np.abs(x)):.2f}, level {loudness(x):.3f}')
