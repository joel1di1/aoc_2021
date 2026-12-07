from collections import Counter
from math import prod

counts = Counter(open("input.txt").read().split()).most_common()
print("Part 1:", prod(int(id_) for id_, _ in counts[:3]))
print("Part 2:", prod(int(id_) for id_, _ in counts[-3:]))
