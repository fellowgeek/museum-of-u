"""Prepare the two user-supplied flashlight clicks for shared desktop/VR toggles."""
import array
import hashlib
import json
import math
from pathlib import Path
import sys
import wave

ROOT = Path(__file__).resolve().parents[2]
FILES = [('flashlight_click_on_#1-1792593147736.wav', 'flashlight_on'),
         ('flashlight_click_on_#2-1792593152084.wav', 'flashlight_off')]


def main():
    records = []
    for source_name, target in FILES:
        source = ROOT / 'third_party_assets/sounds' / source_name
        with wave.open(str(source)) as stream:
            assert stream.getnchannels() == 2 and stream.getsampwidth() == 2
            rate = stream.getframerate()
            raw = array.array('h', stream.readframes(stream.getnframes()))
        if sys.byteorder != 'little':
            raw.byteswap()
        mono = [(raw[i] + raw[i + 1]) / 2 for i in range(0, len(raw), 2)]
        gain = min(1.0, 32767 * 10 ** (-9 / 20) / max(1, max(map(abs, mono))))
        output = array.array('h', (round(v * gain * min(1, i / (rate * .002),
                    (len(mono) - 1 - i) / (rate * .02))) for i, v in enumerate(mono)))
        assert 0 < max(map(abs, output)) < 32767
        if sys.byteorder != 'little':
            output.byteswap()
        path = ROOT / 'assets/audio/events' / (target + '.wav')
        with wave.open(str(path), 'wb') as stream:
            stream.setnchannels(1)
            stream.setsampwidth(2)
            stream.setframerate(rate)
            stream.writeframes(output.tobytes())
        records.append(dict(source=source_name, source_sha256=hashlib.sha256(source.read_bytes()).hexdigest(),
                            runtime=str(path.relative_to(ROOT)), runtime_sha256=hashlib.sha256(path.read_bytes()).hexdigest(),
                            seconds=len(mono) / rate, gain_db=20 * math.log10(gain)))
    (ROOT / 'docs/data/flashlight_audio.json').write_text(json.dumps(dict(files=records,
        processing='Stereo average; attenuation only to -9 dBFS peak; 2 ms in / 20 ms out fades; timing retained. Take 1 on, take 2 off.',
        rights='User-supplied; provider licensing metadata not supplied'), indent=2) + '\n')
    print('FLASHLIGHT AUDIO PREP PASS: two mono clips, nonzero and unclipped')


if __name__ == '__main__':
    main()
