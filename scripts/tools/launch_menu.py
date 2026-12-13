#!/usr/bin/env python3
"""Development preset picker; standard-library only, without persistent settings."""
import argparse
import os
from pathlib import Path
import re
import shutil
import sys

ROOT = Path(__file__).resolve().parents[2]
# name, description, config, game arguments
PLAY = [
    ('balanced', 'Balanced · everyday gallery visits', 'balanced', ()),
    ('max-frames', 'Max Frames · prioritize frame rate', 'max-frames', ()),
    ('performance', 'Performance · low graphics with a frame cap', 'performance', ()),
]

def seed(value):
    if not re.fullmatch(r'-?[0-9]+', value):
        raise argparse.ArgumentTypeError('Seed must be a signed 32-bit integer.')
    digits = value.lstrip('-').lstrip('0') or '0'
    if len(digits) > 10:
        raise argparse.ArgumentTypeError('Seed must be a signed 32-bit integer.')
    number = int(('-' if value.startswith('-') else '') + digits)
    if not -2147483648 <= number <= 2147483647:
        raise argparse.ArgumentTypeError('Seed must be a signed 32-bit integer.')
    return str(number)


def paint(text, code):
    enabled = sys.stdout.isatty() and 'NO_COLOR' not in os.environ and os.environ.get('TERM') != 'dumb'
    return f'\033[{code}m{text}\033[0m' if enabled else text


def choose(title, rows, back=False):
    print('\n' + paint('╭─ MUSEUM OF U / ' + title.upper(), '1;36'))
    for index, row in enumerate(rows, 1):
        print(f'│ {paint(str(index).rjust(2), "33")}  {row[1]}')
    print('╰─ ' + ('b  Back  ·  ' if back else '') + 'q  Quit\n')
    while True:
        value = input(paint('Select [1]: ', '1;32')).strip().lower() or '1'
        if value == 'q':
            raise EOFError
        if back and value == 'b':
            return None
        if value.isascii() and value.isdigit() and len(value) < 5 and 1 <= int(value) <= len(rows):
            return rows[int(value) - 1]
        print('Choose a listed number' + (', b to go back' if back else '') + ', or q to quit.')


def pick():
    return choose("development launcher", PLAY)


def engine(source=False):
    app = ROOT / 'build/Museum of U.app/Contents/MacOS/Museum of U'
    if not source and os.access(app, os.X_OK) and app.is_file():
        return [str(app)], 'current macOS build'
    configured = os.environ.get('GODOT_BIN')
    candidate = configured or ('/Applications/Godot.app/Contents/MacOS/Godot'
                               if os.access('/Applications/Godot.app/Contents/MacOS/Godot', os.X_OK)
                               else shutil.which('godot4') or shutil.which('godot'))
    executable = shutil.which(candidate) if candidate else None
    if not executable:
        raise ValueError('Godot not found. Set GODOT_BIN to its executable or build the macOS app.')
    return [executable, '--path', str(ROOT)], 'Godot source'


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--seed', type=seed, help='signed 32-bit world seed')
    parser.add_argument('--preset', help='JSON preset name, without .json')
    parser.add_argument('--source', action='store_true', help='use Godot source even if a build exists')
    parser.add_argument('--list', action='store_true', help='list presets without launching')
    parser.add_argument('game_args', nargs=argparse.REMAINDER, help='extra game arguments after --')
    args = parser.parse_args(argv)
    if args.list:
        print('Presets: ' + ', '.join(p.stem for p in sorted((ROOT / 'configs').glob('*.json'))))
        return 0
    try:
        if args.preset:
            row = (args.preset, args.preset, args.preset, ())
        else:
            row = pick()
        if not re.fullmatch(r'[\w-]+', row[2], flags=re.ASCII):
            raise ValueError('Preset must be a name from configs/, without .json.')
        config = ROOT / 'configs' / (row[2] + '.json')
        if not config.is_file():
            raise ValueError(f'Missing preset: {config.name}')
        world_seed = args.seed
        command, target = engine(args.source)
        extra = args.game_args[1:] if args.game_args[:1] == ['--'] else args.game_args
        command += ['--', '--world-settings', str(config), *row[3], *extra]
        if world_seed is not None:
            command += ['--seed', world_seed]
        print(paint(f'\nLaunching {row[1]} · {target}', '1;32'), flush=True)
        os.execv(command[0], command)
    except (EOFError, KeyboardInterrupt):
        print('\nLaunch cancelled.')
        return 0
    except (ValueError, OSError) as error:
        print(f'Launcher: {error}', file=sys.stderr)
        return 1


if __name__ == '__main__':
    sys.exit(main())
