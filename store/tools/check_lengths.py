#!/usr/bin/env python3
"""Vérifie les longueurs des champs des fiches store (store/fiche_*.md)."""
import re, sys, pathlib

LIMITS = {  # champ : (limite, unité)
    "name": (30, "car."), "subtitle": (30, "car."), "short": (80, "car."),
    "promo": (170, "car."), "keywords": (100, "octets"),
    "description": (4000, "car."), "whatsnew": (4000, "car."),
}
root = pathlib.Path(__file__).resolve().parents[1]
ok = True
for f in sorted(root.glob("fiche_*.md")):
    text = f.read_text(encoding="utf-8")
    for field, (limit, unit) in LIMITS.items():
        m = re.search(rf"<!-- {field} -->\n(.*?)\n<!-- /{field} -->", text, re.S)
        if not m:
            print(f"{f.name}: champ {field} absent"); ok = False; continue
        value = m.group(1).strip()
        n = len(value.encode()) if unit == "octets" else len(value)
        flag = "OK " if n <= limit else "TROP LONG"
        ok &= n <= limit
        print(f"{f.name:14} {field:12} {n:5}/{limit} {unit:6} {flag}")
sys.exit(0 if ok else 1)
