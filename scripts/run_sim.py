"""Compile and run the original waveform-oriented benches with Icarus Verilog."""
import argparse
from pathlib import Path
import shutil
import subprocess
import sys

root = Path(__file__).resolve().parents[1]
benches = sorted(p.stem for p in (root / 'sim').glob('*_tb.v'))
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--bench', choices=benches)
args = parser.parse_args()
for tool in ('iverilog', 'vvp'):
    if not shutil.which(tool):
        sys.exit(f'{tool} was not found. Install Icarus Verilog and add its bin directory to PATH.')
build = root / 'build' / 'sim'
build.mkdir(parents=True, exist_ok=True)
for bench in ([args.bench] if args.bench else benches):
    output = build / (bench + '.vvp')
    subprocess.run(['iverilog', '-g2005', '-Wall', '-s', bench, '-o', str(output),
                    *map(str, sorted((root / 'rtl').glob('*.v'))),
                    str(root / 'sim' / (bench + '.v'))], check=True, cwd=root, timeout=60)
    subprocess.run(['vvp', '-n', str(output)], check=True, cwd=build, timeout=60)
    print(f'{bench}: compiled and ran (waveform bench; no automatic assertions).')
