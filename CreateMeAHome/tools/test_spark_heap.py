"""Self-check for spark_heap.py on a hand-encoded HeapData message. Run: python -I tools/test_spark_heap.py"""
import gzip
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from spark_heap import entries, package  # noqa: E402


def varint(n):
    out = b''
    while True:
        b = n & 0x7f
        n >>= 7
        out += bytes([b | (0x80 if n else 0)])
        if not n:
            return out


def field(num, wire, payload):
    key = varint(num << 3 | wire)
    return key + (varint(payload) if wire == 0 else varint(len(payload)) + payload)


def entry(order, instances, size, name):
    return field(2, 2, field(1, 0, order) + field(2, 0, instances) + field(3, 0, size) + field(4, 2, name.encode()))


heap = field(1, 2, b'') + entry(1, 3, 5_000_000_000, 'java.lang.Object[]') + entry(2, 7, 300, 'net.minecraft.class_1799')
assert list(entries(heap)) == [('java.lang.Object[]', 3, 5_000_000_000), ('net.minecraft.class_1799', 7, 300)]
assert list(entries(gzip.compress(heap))) == list(entries(heap))
assert package('java.lang.Object[]', 2) == 'java.lang' and package('int[]', 3) == 'int'
print('ok')
