<?php

declare(strict_types=1);

function part1(string $program): int {
    $cur = $dist = 0;
    foreach (str_split($program) as $c) {
        $next = strpos('roygbv', $c);
        $dist += ($next - $cur + 5) % 6 + 1;
        $cur = $next;
    }
    return $dist;
}

function part2(string $program): int {
    $counts = array_map(fn($c) => substr_count($program, $c), str_split('roygbv'));
    $cur = $dist = 0;
    for ($i = strlen($program); $i > 0; $i--) {
        for ($step = 6; !$counts[($cur + $step) % 6]; $step--);
        $cur = ($cur + $step) % 6;
        $counts[$cur]--;
        $dist += $step;
    }
    return $dist;
}

assert(part1('obbvb') === 16);
assert(part1('roygbv') === 11);
assert(part1('vbgyor') === 30);
assert(part1('vvvvvv') === 35);
assert(part2('rybryb') === 32);
assert(part2('vrvbvg') === 33);
assert(part2('groovyyoyo') === 55);
assert(part2('roygbvroygbvroygbv') === 103);

$input = trim(file_get_contents(__DIR__ . '/input.txt'));
echo "Part 1: " . part1($input) . "\n";
echo "Part 2: " . part2($input) . "\n";
