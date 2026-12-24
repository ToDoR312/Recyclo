"""Synthèse de tous les sons de Recyclo. Usage : python make_audio.py dossier_de_sortie"""
import numpy as np, sys, os, subprocess, wave
from scipy.signal import butter, sosfilt
SR = 44100; out = sys.argv[1]; os.makedirs(out, exist_ok=True); rng = np.random.default_rng(3)
T = lambda d: np.arange(int(SR * d)) / SR
def env(t, a, d): return np.minimum(t / a, 1) * np.exp(-np.maximum(t - a, 0) / d)
def filt(x, f, kind="low"): return sosfilt(butter(2, f, kind, fs=SR, output="sos"), x)
def tone(f, d, a=.002, dec=.1, h=(1, .3, .12)):
    t = T(d); return sum(k * np.sin(2 * np.pi * f * (i + 1) * t) * np.exp(-t * i * 6) for i, k in enumerate(h)) * env(t, a, dec)
def sweep(f0, f1, d, k=20, a=.001, dec=.08):
    t = T(d); f = f1 + (f0 - f1) * np.exp(-t * k); return np.sin(2 * np.pi * np.cumsum(f) / SR) * env(t, a, dec)
def noise(d, f, kind="low", a=.001, dec=.05): t = T(d); return filt(rng.standard_normal(len(t)), f, kind) * env(t, a, dec)
def mix(*parts):
    n = max(int(o * SR) + len(x) for o, x in parts); y = np.zeros(n)
    for o, x in parts: i = int(o * SR); y[i:i + len(x)] += x
    return y
def wood(f, d=.35, dec=.07): t = T(d); return (np.sin(2*np.pi*f*t) + .35*np.sin(2*np.pi*f*3.93*t)*np.exp(-t*60) + .15*np.sin(2*np.pi*f*9.2*t)*np.exp(-t*120)) * env(t, .001, dec)
def bell(f, d=1.2, dec=.35): t = T(d); return sum(k*np.sin(2*np.pi*f*r*t)*np.exp(-t/(dec/(1+i*.9))) for i, (r, k) in enumerate(((1,1),(2,.5),(3.01,.25),(4.2,.12)))) * np.minimum(t/.002, 1)
def save(name, x, peak=.8):
    x = x / np.abs(x).max() * peak; n = min(400, len(x)); x[-n:] *= np.linspace(1, 0, n)
    w = wave.open(f"{out}/{name}.wav", "wb"); w.setparams((1, 2, SR, 0, "NONE", "")); w.writeframes((x * 32767).astype("<i2").tobytes()); w.close()
def soft(f, d=.35, dec=.06):
    """Touche feutrée : fondamentale grave, une harmonique brève, aucun claquement aigu."""
    t = T(d); return (np.sin(2*np.pi*f*t) + .45*np.sin(2*np.pi*f*2.01*t)*np.exp(-t*25) + .1*np.sin(2*np.pi*f*3.9*t)*np.exp(-t*90)) * env(t, .003, dec)
N = lambda n: 440 * 2 ** ((n - 69) / 12)

save("hover", mix((0, soft(392, .16, .04)), (0, .2*noise(.03, 1300, dec=.006))), .6)
save("click", mix((0, sweep(330, 190, .2, 45, a=.002, dec=.05)), (0, .6*soft(247, .25, .05)), (0, .3*noise(.05, 900, dec=.01)), (.06, .3*soft(185, .2, .04))), .65)
save("select", mix((0, soft(262, .3, .055)), (0, .25*noise(.04, 900, dec=.008)), (.065, .9*soft(349, .35, .075))), .6)
save("place", mix((0, sweep(230, 85, .28, 28, dec=.075)), (0, .5*noise(.12, 1400, dec=.022)), (.01, .45*wood(430, .3, .05)), (.075, .22*wood(640, .2, .03))), .85)
save("place_big", mix((0, 1.2*sweep(170, 48, .5, 18, dec=.14)), (0, .8*noise(.25, 900, dec=.05)), (.012, .4*wood(270, .4, .08)), (.09, .3*wood(405, .3, .05)), (.13, .25*wood(540, .3, .05))), .95)
save("place_belt", mix((0, wood(523, .25, .05)), (0, .3*sweep(260, 120, .1, 40, dec=.03)), (0, .15*noise(.04, 3000, "high", dec=.006))), .6)
save("rotate", mix((0, .5*noise(.03, 2200, "high", dec=.005)), (0, sweep(480, 720, .12, 30, dec=.035)), (.05, .5*noise(.03, 2600, "high", dec=.005))), .5)
save("remove", mix((0, sweep(300, 900, .13, 14, dec=.045)), (.02, .3*noise(.1, 1800, "high", dec=.02))), .55)
save("clear", mix(*[(i*.045, sweep(300+60*i, 900+90*i, .13, 14, dec=.045)) for i in range(6)]), .6)
save("undo", mix((0, soft(349, .25, .05)), (.07, soft(262, .3, .06))), .55)
save("cancel", mix((0, soft(277, .25, .045)), (.06, soft(196, .3, .055))), .55)
save("deny", mix((0, filt(np.sign(tone(150, .11, dec=.06)), 900)), (.1, filt(np.sign(tone(125, .16, dec=.07)), 900))), .45)
save("run", mix((0, sweep(120, 420, .5, 5, a=.03, dec=.25)), (.02, .35*noise(.4, 1200, dec=.12, a=.05)), (.16, .6*bell(N(67), .7, .16)), (.26, .7*bell(N(72), .9, .2))), .7)
save("stop", mix((0, sweep(420, 90, .45, 8, dec=.14)), (0, .3*noise(.3, 900, dec=.08))), .65)
save("craft", mix((0, .7*noise(.16, 1500, dec=.03)), (0, sweep(260, 150, .18, 30, dec=.045)), (.05, .35*wood(880, .2, .03))), .5)
save("deliver", mix((0, bell(N(76), .6, .13)), (.05, .7*bell(N(83), .7, .15)), (0, .3*wood(400, .2, .03))), .6)
save("output_full", mix(*[(i*.07, bell(N(n), 1.0, .22)) for i, n in enumerate((72, 76, 79, 84))]), .7)
save("star", mix((0, bell(N(79), 1.2, .3)), (.0, .8*bell(N(86), 1.2, .28)), (0, .5*sweep(200, 90, .2, 30, dec=.05)), (.04, .25*noise(.5, 6000, "high", dec=.09))), .75)
save("popup", mix((0, sweep(160, 310, .22, 18, a=.004, dec=.07)), (.08, .45*soft(349, .3, .06))), .55)
save("robot", mix(*[(i*.075, filt(np.sign(tone(f, .07, a=.004, dec=.04)), 1800)) for i, f in enumerate((520, 690, 610, 880))]), .32)
x = T(.55); n = filt(rng.standard_normal(len(x)), [350, 2600], "band") * np.sin(np.pi * np.minimum(x / .55, 1)) ** 2
save("whoosh", n, .4)
w = [(0, 72), (.12, 72), (.24, 72), (.36, 76), (.52, 79), (.68, 84), (.68, 76), (.68, 67)]
save("win", mix(*[(o, bell(N(n), 1.8 if o > .6 else .6, .5 if o > .6 else .16) + .4*tone(N(n - 12), 1.8 if o > .6 else .6, dec=.2)) for o, n in w], (.68, .5*noise(1.2, 5000, "high", dec=.3)), (.68, sweep(150, 60, .5, 15, dec=.18))), .85)

# --- Musique : 32 mesures à 92 à la minute, en boucle parfaite ----------------------------
bpm = 92; beat = 60 / bpm; bars = 32; L = int(round(bars * 4 * beat * SR)); dry = np.zeros(L); wet = np.zeros(L)
def put(buf, at, x, g):
    i = int(at * beat * SR); idx = (i + np.arange(len(x))) % L; np.add.at(buf, idx, x * g)      # la fin déborde sur le début
chords = [(48, (60, 64, 67, 71)), (45, (60, 64, 67, 69)), (41, (60, 65, 69, 72)), (43, (59, 62, 67, 69)), (48, (60, 64, 67, 71)), (40, (59, 62, 64, 67)), (41, (57, 60, 65, 67)), (43, (59, 62, 65, 67))]
def pad(f, d):
    t = T(d); x = sum(np.sin(2*np.pi*f*r*t + p) * k for r, k, p in ((1, 1, 0), (1.003, .8, 1), (2.002, .25, 2))); return x * np.minimum(t / .8, 1) * np.minimum((d - t) / .9, 1)
penta = [72, 74, 76, 79, 81, 84]; r2 = np.random.default_rng(12); motif = [[(0, 2), (1.5, 3), (2, 4), (3, 3)], [(0, 4), (1, 3), (2.5, 2)], [(0, 1), (.5, 2), (1.5, 3), (3, 5)], [(0, 3), (2, 1), (3, 0)]]
for b in range(bars):
    root, ch = chords[b % 8]; at = b * 4; sec = b // 8
    for n in ch: put(wet, at, pad(N(n), 4.6 * beat), .035)
    for o, k in ((0, 1), (1.5, .6), (2.5, .8)): put(dry, at + o, filt(tone(N(root - 12 + (7 if o == 2.5 and b % 2 else 0)), .7, a=.006, dec=.22, h=(1, .5, .2)), 600), .26 * k)
    for i in range(8):                                   # arpège de marimba
        if sec == 0 and i % 2: continue
        put(wet, at + i * .5 + (.04 if i % 2 else 0), wood(N(ch[(i * 3 + b) % 4] + (12 if i % 4 == 3 else 0)), .5, .13), .10 * (1 if i % 2 == 0 else .65))
    if sec in (1, 3):
        for o, k in motif[b % 4]: put(wet, at + o, bell(N(penta[k]), 1.2, .28), .085)
    if sec == 2 and b % 2 == 0:
        for j in range(3): put(wet, at + 1 + j * .75, bell(N(penta[r2.integers(2, 6)]), 1.2, .3), .07)
    if sec >= 1:
        for o in (0, 2): put(dry, at + o, sweep(120, 45, .25, 30, dec=.09), .30)
        for o in (1, 3): put(dry, at + o, noise(.12, 1800, "high", dec=.03), .05); put(dry, at + o, wood(330, .15, .03), .07)
        for i in range(8): put(dry, at + i * .5 + (.04 if i % 2 else 0), noise(.05, 7000, "high", dec=.012), .035 if i % 2 else .02)
# réverbération circulaire (la boucle reste sans coupure)
ir = rng.standard_normal((2, int(1.6 * SR))) * np.exp(-T(1.6) / .35); ir = np.array([filt(c, 3500) for c in ir]); W = np.fft.rfft(wet)
st = np.array([dry + wet + .055 * np.fft.irfft(W * np.fft.rfft(c, L), L) for c in ir]); st = st / np.abs(st).max() * .7
raw = (st.T * 32767).astype("<i2").tobytes()
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "s16le", "-ar", str(SR), "-ac", "2", "-i", "-", "-c:a", "libvorbis", "-q:a", "5", f"{out}/music.ogg"], input=raw, check=True)
