#!/usr/bin/env python3
"""Summarise a local spark .sparkheap (HeapData protobuf, spark/spark_heap.proto): heaviest types and packages.

Sizes are shallow (the objects themselves, not what they reference), as spark's heap summary gives them.
"""
import argparse
import gzip
import sys
from collections import defaultdict
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))  # python -I leaves the script folder out
from spark_profile import fields  # noqa: E402


def entries(data):
    if data[:2] == b'\x1f\x8b':
        data = gzip.decompress(data)
    for num, _, val in fields(data):
        if num == 2:  # HeapEntry: order 1, instances 2, size 3, type 4
            entry = {n: v for n, _, v in fields(val)}
            yield entry.get(4, b'?').decode('utf-8', 'replace'), entry.get(2, 0), entry.get(3, 0)


def package(type_name, depth):
    name = type_name.rstrip('[]')
    parts = name.split('.')
    return '.'.join(parts[:depth]) if len(parts) > depth else name


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('heap', type=Path)
    ap.add_argument('--top', type=int, default=30)
    ap.add_argument('--depth', type=int, default=3, help='package components to group by')
    args = ap.parse_args()
    sys.stdout.reconfigure(encoding='utf-8')
    rows = list(entries(args.heap.read_bytes()))
    total = sum(size for _, _, size in rows)
    print(f'{total / 2**30:.2f} Gio, {len(rows)} types')
    print('-- types')
    for name, count, size in sorted(rows, key=lambda r: -r[2])[:args.top]:
        print(f'  {size / 2**20:8.1f} Mio  {count:>11,}  {name}')
    per_package = defaultdict(int)
    for name, _, size in rows:
        per_package[package(name, args.depth)] += size
    print(f'-- packages ({args.depth} niveaux)')
    for name, size in sorted(per_package.items(), key=lambda kv: -kv[1])[:args.top]:
        print(f'  {size / 2**20:8.1f} Mio  {name}')


if __name__ == '__main__':
    main()
