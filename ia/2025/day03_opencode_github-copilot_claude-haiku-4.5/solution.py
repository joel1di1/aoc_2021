#!/usr/bin/env python3

def solve_part1(line):
    """Find max joltage using exactly 2 batteries."""
    digits = [int(d) for d in line]
    best = 0
    n = len(digits)
    
    # Try all pairs of positions
    for i in range(n):
        for j in range(i + 1, n):
            # Form the number from digits at positions i and j
            value = digits[i] * 10 + digits[j]
            best = max(best, value)
    
    return best

def solve_part2(line):
    """Find max joltage using exactly 12 batteries."""
    n = len(line)
    target_count = 12
    
    if n < target_count:
        return 0
    
    # Greedy approach: remove n - target_count smallest digits from left to right
    # Using a stack to maintain the best sequence
    to_remove = n - target_count
    stack = []
    
    for digit in line:
        # Remove smaller digits from the end if we can still remove
        while stack and stack[-1] < digit and to_remove > 0:
            stack.pop()
            to_remove -= 1
        stack.append(digit)
    
    # If we still need to remove, remove from the end
    while to_remove > 0:
        stack.pop()
        to_remove -= 1
    
    return int(''.join(stack))

def main():
    with open('input.txt', 'r') as f:
        lines = f.read().strip().split('\n')
    
    total_part1 = 0
    total_part2 = 0
    
    for line in lines:
        total_part1 += solve_part1(line)
        total_part2 += solve_part2(line)
    
    print(f"Part 1: {total_part1}")
    print(f"Part 2: {total_part2}")

if __name__ == '__main__':
    main()
