import calendar
import os
from pathlib import Path
import shutil
import subprocess
import sys

root = Path(__file__).resolve().parent
work = root / ".verify"
work.mkdir(exist_ok=True)
if not (work / "Masm50/MASM.EXE").exists():
    subprocess.run(["tar", "-xf", root / "Masm50.rar", "-C", work, "Masm50"], check=True)

build = ["@echo off", r"path c:\masm50"]
runs = []
cases = []


def program(folder, modules, samples):
    dest = work / folder
    dest.mkdir(exist_ok=True)
    build.append(f"cd \\{folder}")
    for inc in (root / "common").glob("*.inc"):
        shutil.copy(inc, dest)
    for mod in modules:
        shutil.copy(root / folder / (mod + ".asm"), dest)
        build.extend([f"masm {mod}.asm,{mod}.obj,{mod}.lst; > {mod}.log",
                      "if errorlevel 1 goto failed"])
    exe = modules[0]
    build.extend([f"link {'+'.join(modules)},{exe}.exe,{exe}.map; > {exe}.lnk",
                  "if errorlevel 1 goto failed"])
    for entered, expected, status in samples:
        index = len(cases)
        output = dest / f"o{index}.txt"
        output.unlink(missing_ok=True)
        command = f"{exe} > {output.name}"
        if entered is not None:
            file = dest / f"i{index}.txt"
            file.write_bytes(entered.replace("\n", "\r").encode())
            command += f" < {file.name}"
        runs.extend([f"cd \\{folder}", command, "if not errorlevel 1 goto failed"
                     if status else "if errorlevel 1 goto failed"])
        cases.append((output, expected, entered))


alphabet = [" ".join("abcdefghijklm"), " ".join("nopqrstuvwxyz")]
for mod in ("loops", "jumps"):
    program("02", [mod], [(None, alphabet, 0)])
program("03", ["sum"], [("\n", ["5050"], 0), ("42\n", ["903"], 0),
                        ("65536\n", ["Invalid input"], 1)])
program("04a", ["table"], [(None, [" ".join(f"{i}*{j}={i*j}" for j in range(1, i+1))
                            for i in range(9, 0, -1)], 0)])
program("04b", ["check"], [(None, ["x y", "1 1 error", "2 3 error", "4 5 error",
                            "6 6 error", "8 8 error", "accomplish!"], 0)])
program("05", ["fib"], [("1\n", ["1"], 0), ("10\n", ["55"], 0),
                         ("100\n", ["354224848179261915075"], 0),
                         ("101\n", ["Invalid input"], 1)])
calendars = []
for y, m in [(1900,1), (1900,2), (2000,2), (2026,11), (2079,1), (2099,12)]:
    weeks = calendar.Calendar(6).monthdayscalendar(y, m)
    grid = ["".join(f"{d:2d} " if d else "   " for d in week).rstrip() for week in weeks]
    calendars.append((f"{y}\n{m}\n", [f"{y} {calendar.month_name[m]}",
                      "Su Mo Tu We Th Fr Sa", *grid], 0))
calendars.append(("2000\n13\n", ["Invalid date"], 1))
program("06", ["cal"], calendars)
program("07", ["main", "month", "show"], calendars)
incomes = [16,22,382,1356,2390,8000,16000,24486,50065,97479,140417,
           197514,345980,590827,803530,1183000,1843000,2759000,3753000,4649000,5937000]
staff = [3,7,9,13,28,38,130,220,476,778,1001,1442,2258,2793,4037,
         5635,8226,11542,14430,15257,17800]
program("08", ["main", "records", "show"], [(None, [f"{y} {i} {n} {i//n}"
        for y, i, n in zip(range(1975,1996), incomes, staff)], 0)])
program("09", ["into"], [(None, ["100 + 23 = 123", "32767 + 1: signed overflow"], 0)])

marker = work / "pass.txt"
marker.unlink(missing_ok=True)
batch = build + runs + ["cd \\", "echo PASS > pass.txt", ":failed", "exit"]
(work / "test.bat").write_bytes(("\r\n".join(batch) + "\r\n").encode())
dosbox = sys.argv[1] if len(sys.argv) > 1 else os.environ.get(
    "DOSBOX", r"C:\Program Files (x86)\DOSBox-0.74\DOSBox.exe")
subprocess.run([dosbox, "-c", f'mount c "{work}"', "-c", "c:",
                "-c", "test.bat", "-c", "exit"], check=True, timeout=120)
if not marker.exists():
    for path in sorted([*work.glob("*/*.log"), *work.glob("*/*.lnk")]):
        print(path.relative_to(work), path.read_text(errors="replace"))
    raise RuntimeError("DOS build or exit-code check failed")
for path, expected, entered in cases:
    lines = [line.rstrip() for line in path.read_text().splitlines() if line.strip()]
    if path.parent.name == "08":
        lines = [" ".join(line.split()) for line in lines]
    actual = lines[-len(expected):] if entered is not None else lines
    if actual != expected:
        raise AssertionError((path, entered, expected, lines))
print(f"{len(cases)} DOS cases passed.")
