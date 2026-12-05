"""Génère le son « bip » des notifications (libre de droits, créé par calcul).

Usage : python tool/generate_beep.py
Écrit android/app/src/main/res/raw/beep.wav et ios/Runner/beep.wav.
"""
import math
import struct
import wave

RATE = 44100


def chime(freq, start, duration, total):
    """Note douce : attaque courte puis décroissance exponentielle."""
    out = [0.0] * total
    for i in range(int(duration * RATE)):
        t = i / RATE
        env = min(1.0, t / 0.01) * math.exp(-t * 4.0)
        # fondamentale + harmonique légère pour un timbre de cloche
        v = math.sin(2 * math.pi * freq * t) + 0.3 * math.sin(2 * math.pi * freq * 2.01 * t)
        idx = int(start * RATE) + i
        if idx < total:
            out[idx] += env * v
    return out


def main():
    total = int(1.6 * RATE)
    samples = [0.0] * total
    for freq, start in [(659.25, 0.0), (880.0, 0.35), (1318.5, 0.7)]:
        for i, v in enumerate(chime(freq, start, 0.9, total)):
            samples[i] += v
    peak = max(abs(s) for s in samples)
    data = b"".join(struct.pack("<h", int(s / peak * 0.6 * 32767)) for s in samples)
    for path in ["android/app/src/main/res/raw/beep.wav", "ios/Runner/beep.wav"]:
        with wave.open(path, "wb") as w:
            w.setnchannels(1)
            w.setsampwidth(2)
            w.setframerate(RATE)
            w.writeframes(data)
        print("écrit", path)


if __name__ == "__main__":
    main()
