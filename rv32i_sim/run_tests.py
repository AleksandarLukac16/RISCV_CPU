#!/usr/bin/env python3
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
SIM = ROOT / "build" / "release" / "rv32i_sim"
TEST_DIR = ROOT / "isa_tests" / "build"

if len(sys.argv) < 2:
    print(f"usage: {sys.argv[0]} all | <test> [<test> ...]")
    sys.exit(1)

if "all" in sys.argv[1:]:
    tests = sorted(TEST_DIR.glob("*.hex"))
else:
    tests = [TEST_DIR / f"{name}.hex" for name in sys.argv[1:]]

for test in tests:
    print(f"=== {test.stem} ===", flush=True)

    if not test.exists():
        print(f"{test} not found")
        continue

    subprocess.run([str(SIM), str(test)])
