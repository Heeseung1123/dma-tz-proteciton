#!/usr/bin/env python3
"""Diff two map_sections.py TSVs by input section. Usage: map_diff.py <old.tsv> <new.tsv>"""
import sys, re, os, collections
def norm(o):
    b=os.path.basename(o)
    b=re.sub(r"\(.*\)$","",b)
    b=re.sub(r"\.o$","",b); b=re.sub(r"_c$","",b)
    for k in ("_Src_","_Source_","_portable_"):
        if k in b: b=b.rsplit(k,1)[1]
    return b
def load(f):
    d=collections.Counter(); objs={}
    for l in open(f):
        o,i,s,ob=l.rstrip("\n").split("\t")
        if i=="*fill*": key=(o,"*fill*"); 
        else: key=(o,i if i not in (".text",".data",".bss",".rodata") else i+"@"+norm(ob))
        d[key]+=int(s); objs[key]=norm(ob)
    return d,objs
a,oa=load(sys.argv[1]); b,ob=load(sys.argv[2])
for k in sorted(set(a)|set(b), key=lambda k:(k[0], -(b[k]-a[k]))):
    if a[k]!=b[k]:
        print(f"{k[0]}\t{k[1]}\t{ob.get(k,oa.get(k))}\t{a[k]}\t{b[k]}\t{b[k]-a[k]:+d}")
