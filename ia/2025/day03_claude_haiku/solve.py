import sys

def best(line, k):
    # Greedily pick the largest digit in each window, leftmost on ties.
    n = len(line)
    out = []
    start = 0
    for picked in range(k):
        end = n - (k - picked) + 1  # last index allowed for this pick (exclusive)
        i = max(range(start, end), key=lambda j: (line[j], -j))
        out.append(line[i])
        start = i + 1
    return int("".join(out))

def main(path):
    lines = [l.strip() for l in open(path) if l.strip()]
    p1 = sum(best(l, 2) for l in lines)
    p2 = sum(best(l, 12) for l in lines)
    print(f"Part 1: {p1}")
    print(f"Part 2: {p2}")

if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "input.txt")
