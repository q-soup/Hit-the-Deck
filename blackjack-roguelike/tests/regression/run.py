"""Run each scenario in a fresh Godot process. Requires Python 3.9+."""
import argparse
from pathlib import Path
import re
import subprocess
import sys

PROJECT = Path(__file__).resolve().parents[2]
GROUPS = {
    "unit": ["rules", "state", "round_edges", "inventory_stats"],
    "integration": [
        "navigation", "floor", "shop", "bar", "combat", "win", "loss",
        "wager_limits", "combat_upgrades", "exit_match",
    ],
    "e2e": ["run_victory", "run_defeat"],
}
parser = argparse.ArgumentParser()
parser.add_argument("--godot", default="godot", help="Godot executable path")
parser.add_argument("--main-snapshot", action="store_true", help="omit exit-match tests for older main")
parser.add_argument("--group", choices=GROUPS, help="run only one test level")
args = parser.parse_args()
groups = {args.group: GROUPS[args.group]} if args.group else GROUPS
cases = [case for group in groups.values() for case in group]
if args.main_snapshot and "exit_match" in cases:
    cases.remove("exit_match")
failed = []
checks = 0
for case in cases:
    command = [args.godot, "--headless", "--path", str(PROJECT),
               "res://tests/regression/suite.tscn", "--", case]
    try:
        result = subprocess.run(command, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                timeout=30, encoding="utf-8", errors="replace")
    except subprocess.TimeoutExpired as exc:
        print(f"FAIL {case}: timed out\n{(exc.stdout or b'').decode(errors='replace')}")
        failed.append(case)
        continue
    except OSError as exc:
        sys.exit(f"Cannot launch Godot: {exc}")
    output = result.stdout
    marker = re.search(rf"^RESULT {case} checks=([1-9]\d*) failures=0$", output, re.M)
    errors = re.search(r"^(?:SCRIPT ERROR|ERROR):", output, re.M)
    if result.returncode or not marker or errors:
        failed.append(case)
        print(f"FAIL {case}\n{output}")
    else:
        checks += int(marker[1])
        print(f"PASS {case} ({marker[1]} checks)")
print(f"{len(cases) - len(failed)}/{len(cases)} scenarios passed ({checks} passing checks)")
print("Failed scenarios:", ", ".join(failed) if failed else "none")
sys.exit(int(bool(failed)))
