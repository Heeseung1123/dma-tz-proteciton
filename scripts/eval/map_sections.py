#!/usr/bin/env python3
"""GNU ld / ld.lld map -> (output_section, input_section, size, object) TSV.
Usage: map_sections.py <file.map> [gnu|lld]"""
import re, sys
path = sys.argv[1]
kind = sys.argv[2] if len(sys.argv) > 2 else "gnu"
out = []
if kind == "gnu":
    lines = open(path, errors="replace").read().split("\n")
    try:
        start = next(i for i, l in enumerate(lines) if l.startswith("Linker script and memory map"))
    except StopIteration:
        start = 0
    osec = None; pend = None
    for l in lines[start:]:
        m = re.match(r"^(\.[\w.$-]+|[\w.$-]+)\s+0x[0-9a-f]+\s+0x([0-9a-f]+)", l)
        if m and not l.startswith(" "):
            osec = m.group(1); pend = None; continue
        m = re.match(r"^(\.[\w.$-]+)\s*$", l)
        if m and not l.startswith(" "):
            osec = m.group(1); pend = None; continue
        m = re.match(r"^ (\S+)\s+0x([0-9a-f]+)\s+0x([0-9a-f]+)\s+(\S+)", l)
        if m and not m.group(1).startswith("*"):
            out.append((osec, m.group(1), int(m.group(3), 16), m.group(4))); pend = None; continue
        m = re.match(r"^ (\S+)\s*$", l)
        if m and not m.group(1).startswith("*"):
            pend = m.group(1); continue
        m = re.match(r"^\s+0x([0-9a-f]+)\s+0x([0-9a-f]+)\s+(\S+)", l)
        if m and pend:
            out.append((osec, pend, int(m.group(2), 16), m.group(3))); pend = None; continue
        m = re.match(r"^ \*fill\*\s+0x[0-9a-f]+\s+0x([0-9a-f]+)", l)
        if m:
            out.append((osec, "*fill*", int(m.group(1), 16), "-")); pend = None
else:  # lld: VMA LMA Size Align Out In Symbol
    osec = None
    for l in open(path, errors="replace"):
        m = re.match(r"^\s*([0-9a-f]+)\s+([0-9a-f]+)\s+([0-9a-f]+)\s+(\d+)\s(\s*)(.*)$", l)
        if not m: continue
        ind = len(m.group(5)); name = m.group(6).strip(); sz = int(m.group(3), 16)
        if ind == 0:
            osec = name
        elif ind <= 9 and ":(" in name:
            obj, isec = name.rsplit(":(", 1)
            out.append((osec, isec.rstrip(")"), sz, obj))
for r in out:
    if r[2]:
        print("\t".join(map(str, r)))
