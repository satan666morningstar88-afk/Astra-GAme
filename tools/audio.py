"""Generate short layered effects with deterministic transients."""
import math, random, struct, wave
from pathlib import Path

rng = random.Random(42)
root = Path(__file__).resolve().parents[1] / 'assets/audio'
for name, notes, noise, slide in [
    ('coin_sell',[1319,1976],.05,0), ('craft',[440,660,880],.24,0),
    ('mine_hit',[150,1250],.5,-.15), ('sword_slash',[290],.88,-.42),
    ('dodge',[190],.6,-.38), ('enemy_hit',[110,75],.45,-.3),
    ('pickup',[880,1175],0,0), ('upgrade',[392,494,587,784,988],.02,0),
    ('loot',[587,880,1175,1760],.08,.016), ('smash',[98,49,196],.65,-.3),
    ('counter',[1760,2349,1175],.27,-.055), ('windup',[146,196],.37,.25),
    ('guard',[118,643,966],.58,-.08), ('parry',[1480,2217,2960],.31,-.025),
    ('bash',[93,55,139],.75,-.19), ('step',[68],.96,-.23)]:
    frames = bytearray()
    low = 0
    for i in range(int(44100*(.31+.085*len(notes)))):
        t = i/44100
        low = .78*low + .22*rng.uniform(-1,1)
        v = noise*low*3*math.exp(-18*t)
        for j, hz in enumerate(notes):
            s = t-j*.085
            if s>=0:
                phase = math.tau*hz*s*(1+slide*s*3)
                v += (.55-noise*.5)*(math.sin(phase)+.2*math.sin(2.01*phase))*math.exp(-16*s)
        frames.extend(struct.pack('<h',int(30000*math.tanh(v)*min(1,t*350))))
    with wave.open(str(root/(name+'.wav')),'wb') as wav:
        wav.setparams((1,2,44100,0,'NONE',''))
        wav.writeframes(frames)

# Periodic harmonics over one second keep the vehicle loop seamless.
with wave.open(str(root/'motor.wav'),'wb') as wav:
    wav.setparams((1,2,44100,0,'NONE',''))
    frames = bytearray()
    for i in range(44100):
        t = math.tau*i/44100
        phase = t*47 + .22*math.sin(t*7) + .08*math.sin(t*13)
        pulse = math.sin(phase)+.68*math.sin(2*phase)+.27*math.sin(5*phase)
        power = .51+.22*math.sin(14*t)+.12*math.sin(28*t)
        frames.extend(struct.pack('<h', int(13900*power*pulse)))
    wav.writeframes(frames)
