#!/usr/bin/env python3
"""Summarise a local spark .sparkprofile (SamplerData protobuf, spark/spark_sampler.proto) per mod.

Self time of every stack node is attributed to the nearest mod frame at or above it (class_sources,
or the mod id embedded in mixin handler names), so vanilla code called by a mod counts for that mod.
"""
import argparse
import gzip
import re
import struct
import sys
from collections import defaultdict
from pathlib import Path


def fields(buf):
    """Yield (field_number, wire_type, value) of one protobuf message."""
    i, n = 0, len(buf)
    while i < n:
        key, i = varint(buf, i)
        num, wt = key >> 3, key & 7
        if wt == 0:
            val, i = varint(buf, i)
        elif wt == 1:
            val, i = buf[i:i + 8], i + 8
        elif wt == 2:
            ln, i = varint(buf, i)
            val, i = buf[i:i + ln], i + ln
        elif wt == 5:
            val, i = buf[i:i + 4], i + 4
        else:
            raise ValueError(f'wire type {wt}')
        yield num, wt, val


def varint(buf, i):
    shift = result = 0
    while True:
        b = buf[i]
        i += 1
        result |= (b & 0x7f) << shift
        if not b & 0x80:
            return result, i
        shift += 7


def packed_doubles(wt, val):
    if wt == 1:
        return [struct.unpack('<d', val)[0]]
    return list(struct.unpack(f'<{len(val) // 8}d', val))


def packed_ints(wt, val):
    if wt == 0:
        return [val]
    out, i = [], 0
    while i < len(val):
        v, i = varint(val, i)
        out.append(v)
    return out


def string_map(entry):
    k = v = ''
    for num, _, val in fields(entry):
        if num == 1:
            k = val.decode('utf-8', 'replace')
        elif num == 2:
            v = val.decode('utf-8', 'replace')
    return k, v


MIXIN = re.compile(r'\$[a-z]{3}\d{3}\$([a-z0-9_]+)\$')


def summarise(data, top, callers=None):
    if data[:2] == b'\x1f\x8b':
        data = gzip.decompress(data)
    threads, class_sources = [], {}
    for num, _, val in fields(data):
        if num == 2:
            threads.append(val)
        elif num == 3:
            k, v = string_map(val)
            class_sources[k] = v
    report = []
    for raw in threads:
        name, nodes, roots = '', [], []
        for num, wt, val in fields(raw):
            if num == 1:
                name = val.decode('utf-8', 'replace')
            elif num == 3:
                node = {'cls': '', 'method': '', 'time': 0.0, 'refs': []}
                for n2, w2, v2 in fields(val):
                    if n2 == 3:
                        node['cls'] = v2.decode('utf-8', 'replace')
                    elif n2 == 4:
                        node['method'] = v2.decode('utf-8', 'replace')
                    elif n2 == 8:
                        node['time'] += sum(packed_doubles(w2, v2))
                    elif n2 == 9:
                        node['refs'] += packed_ints(w2, v2)
                nodes.append(node)
            elif num == 5:
                roots += packed_ints(wt, val)
        per_mod, per_method, paths = defaultdict(float), defaultdict(float), defaultdict(float)
        total = sum(nodes[r]['time'] for r in roots)
        stack = [(r, 'minecraft/java', ()) for r in roots]
        while stack:
            idx, owner, path = stack.pop()
            node = nodes[idx]
            mixin = MIXIN.search(node['method'])
            src = class_sources.get(node['cls']) or (mixin and mixin.group(1))
            if src:
                owner = src
            child_time = sum(nodes[c]['time'] for c in node['refs'])
            self_time = max(0.0, node['time'] - child_time)
            per_mod[owner] += self_time
            per_method[f"{owner} | {node['cls'].rsplit('.', 1)[-1]}.{node['method']}"] += self_time
            label = f"{node['cls'].rsplit('.', 1)[-1]}.{node['method']}"
            path = path + (label,)
            if callers and re.search(callers, label):
                # Inclusive time of the match, keyed by the 8 frames above it.
                paths[' <- '.join(reversed(path[-9:-1]))] += node['time']
            else:
                stack += [(c, owner, path) for c in node['refs']]
        report.append((total, name, per_mod, per_method, paths))
    report.sort(key=lambda r: -r[0])
    lines = []
    for total, name, per_mod, per_method, paths in report[:3]:
        if not total:
            continue
        if callers:
            lines.append(f'== thread {name}: appelants de /{callers}/ (temps inclusif)')
            for p, t in sorted(paths.items(), key=lambda kv: -kv[1])[:top]:
                lines.append(f'  {100 * t / total:5.1f}%  {p}')
            continue
        lines.append(f'== thread {name}: {total / 1000:.1f} s echantillonnees')
        for mod, t in sorted(per_mod.items(), key=lambda kv: -kv[1])[:top]:
            lines.append(f'  {100 * t / total:5.1f}%  {mod}')
        lines.append('  -- methodes les plus couteuses (temps propre)')
        for m, t in sorted(per_method.items(), key=lambda kv: -kv[1])[:top]:
            lines.append(f'  {100 * t / total:5.1f}%  {m}')
    return '\n'.join(lines)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('profile', type=Path)
    ap.add_argument('--top', type=int, default=25)
    ap.add_argument('--callers', help='regex on Class.method: show the stacks leading to it instead')
    args = ap.parse_args()
    sys.stdout.reconfigure(encoding='utf-8')
    print(summarise(args.profile.read_bytes(), args.top, args.callers))


if __name__ == '__main__':
    main()
