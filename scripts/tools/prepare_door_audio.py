"""Prepare user-supplied door takes without requiring ignored source files at runtime."""
import array
import hashlib
import json
import math
from pathlib import Path
import sys
import wave
ROOT = Path(__file__).resolve().parents[2]
FILES = [
    ('player_opens_the_doo_#2-1792592153117.wav', 'door_open_01'),
    ('player_opens_the_doo_#3-1792592149105.wav', 'door_open_02'),
    ('player_opens_the_doo_#4-1792592136052.wav', 'door_open_03'),
    ('player_closes_the_do_#1-1792592185715.wav', 'door_close'),
    ('failed_to_open_the_d_#3-1792592882138.wav', 'door_blocked_01'),
    ('failed_to_open_the_d_#4-1792592920487.wav', 'door_blocked_02'),
]

def main():
    records = []
    for name, target in FILES:
        source = ROOT / 'third_party_assets/sounds' / name
        with wave.open(str(source)) as stream:
            assert stream.getnchannels() == 2 and stream.getsampwidth() == 2
            rate = stream.getframerate()
            raw = array.array('h', stream.readframes(stream.getnframes()))
        if sys.byteorder != 'little': raw.byteswap()
        mono = [(raw[i]+raw[i+1])/2 for i in range(0,len(raw),2)]
        peak = max(abs(v) for v in mono)
        gain = min(1.0,32767*10**(-9/20)/max(1,peak))
        out = array.array('h',(round(v*gain*min(1,i/(rate*.002),(len(mono)-1-i)/(rate*.02))) for i,v in enumerate(mono)))
        peak_frame = max(range(len(out)),key=lambda i: abs(out[i]))
        path = ROOT / 'assets/audio/events' / (target+'.wav')
        if sys.byteorder != 'little': out.byteswap()
        with wave.open(str(path),'wb') as stream:
            stream.setnchannels(1);stream.setsampwidth(2);stream.setframerate(rate);stream.writeframes(out.tobytes())
        records.append(dict(source=name,source_sha256=hashlib.sha256(source.read_bytes()).hexdigest(),runtime=str(path.relative_to(ROOT)),runtime_sha256=hashlib.sha256(path.read_bytes()).hexdigest(),seconds=len(mono)/rate,peak_time=peak_frame/rate,source_full_scale_samples=sum(abs(v)>=32767 for v in raw),gain_db=20*math.log10(gain),processing='Stereo average; attenuation only to -9 dBFS peak; 2ms in/20ms out fades; timing retained'))
    (ROOT/'docs/data/door_audio.json').write_text(json.dumps(dict(files=records,rights='User-supplied; provider licensing metadata not supplied',listening='In-game perceived mix requires player feedback'),indent=2)+'\n')
    print('DOOR AUDIO PREP PASS:',len(records),'mono clips; original timing retained')
    print([(r['runtime'],r['peak_time'],r['source_full_scale_samples']) for r in records])
if __name__=='__main__': main()
