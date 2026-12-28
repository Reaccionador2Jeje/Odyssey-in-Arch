#!/usr/bin/env python3
"""Prepare original PCM WAV cues as small loop-ready game assets.
Usage: python3 tools/prepare_soundtrack.py /path/to/source-cues
Requires numpy and ffmpeg. One 16-bit stereo WAV per named subdirectory.
"""
import argparse
import pathlib
import subprocess
import tempfile
import wave
import numpy as np

MAP = {
    "menu": "odyssey", "ice": "regions/region_0", "arch": "regions/region_1",
    "debian": "regions/region_2", "ubuntu": "regions/region_3",
    "forest": "regions/region_4", "fedora": "regions/region_5",
    "opensuse": "regions/region_6", "gentoo": "regions/region_7",
    "alpine": "regions/region_8", "void": "regions/region_9",
    "nixos": "regions/region_10", "kali": "regions/region_11",
    **{k:k for k in ("boss", "final", "bonus", "cart", "water", "chase")}
}

def encode(src, dest):
    with wave.open(str(src), "rb") as f:
        channels, width, rate = f.getnchannels(), f.getsampwidth(), f.getframerate()
        if width != 2:
            raise ValueError(f"Expected 16-bit PCM: {src}")
        data = np.frombuffer(f.readframes(f.getnframes()), dtype="<i2").reshape(-1, channels).astype(np.float32) / 32768
    # Trim low-level lead/trail silence conservatively (maximum two seconds).
    block = rate // 20
    frames = data[:len(data)//block*block].reshape(-1,block,channels)
    rms = np.sqrt(np.mean(frames**2, axis=(1,2)))
    active = np.flatnonzero(rms > max(0.006, rms.max()*0.035))
    if len(active):
        lo = min(int(active[0])*block,rate*2)
        hi = max((int(active[-1])+1)*block,len(data)-rate*2)
        data = data[lo:hi]
    # Fold a short overlap of the head into the tail. This prevents a hard
    # discontinuity at the seam without requiring a silence gap.
    n = int(rate*0.18)
    t = np.linspace(0,1,n,dtype=np.float32)[:,None]
    seam = data[-n:]*(1-t) + data[:n]*t
    data = np.concatenate([data[n:-n],seam])
    if len(data)/rate < 45:
        raise ValueError(f"Too short after trim: {src}")
    dest.parent.mkdir(parents=True,exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        wav = pathlib.Path(tmp)/"loop.wav"
        with wave.open(str(wav),"wb") as f:
            f.setnchannels(channels); f.setsampwidth(2); f.setframerate(rate)
            f.writeframes(np.clip(data*32768,-32768,32767).astype("<i2").tobytes())
        subprocess.run(["ffmpeg","-hide_banner","-loglevel","error","-y","-i",str(wav),
            "-af","loudnorm=I=-18:TP=-1.5:LRA=8","-ar","32000","-ac","2",
            "-c:a","libvorbis","-q:a","0",str(dest)],check=True)
    print(dest.name, round(len(data)/rate,2), "s",dest.stat().st_size,"bytes")

if __name__=="__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("sources",type=pathlib.Path)
    parser.add_argument("--require-all",action="store_true")
    args=parser.parse_args()
    output=pathlib.Path(__file__).resolve().parents[1]/"assets/audio"
    for key,target in MAP.items():
        wav=list((args.sources/key).glob("*.wav"))
        if len(wav)!=1:
            if args.require_all:raise SystemExit(f"Expected exactly one WAV for {key}")
            continue
        encode(wav[0],output/(target+".ogg"))
