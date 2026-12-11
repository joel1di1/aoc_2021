# require 'byebug'

$lines = File.readlines(File.join(__dir__, 'day09.txt'), chomp: true)

# count '#' in all the lines
$hash_count = $lines.sum { |line| line.count('#') }

DIRS = {
  up: { deltas: [-1, 0], set_chars: ['|', 'F', '7'] },
  down: { deltas: [1, 0], set_chars: ['|', 'J', 'L'] },
  left: { deltas: [0, -1], set_chars: ['-', 'F', 'L'] },
  right: { deltas: [0, 1], set_chars: ['-', 'J', '7'] }
}.freeze

def possible?(grid, x, y, possible_neighbors, direction)
  deltas = DIRS[direction][:deltas]
  return false unless possible_neighbors.include?(deltas)

  char = grid[x + deltas[0]][y + deltas[1]]
  char == '.' || DIRS[direction][:set_chars].include?(char)
end

def forced?(grid, x, y, possible_neighbors, direction)
  deltas = DIRS[direction][:deltas]
  return false unless possible_neighbors.include?(deltas)

  char = grid[x + deltas[0]][y + deltas[1]]
  DIRS[direction][:set_chars].include?(char)
end

def find_char(grid, x, y, possible_neighbors) # rubocop:disable Metrics/CyclomaticComplexity,Metrics/PerceivedComplexity
  up_forced = forced?(grid, x, y, possible_neighbors, :up)
  down_forced = forced?(grid, x, y, possible_neighbors, :down)
  left_forced = forced?(grid, x, y, possible_neighbors, :left)
  right_forced = forced?(grid, x, y, possible_neighbors, :right)

  return '|' if up_forced && down_forced
  return 'J' if up_forced && left_forced
  return 'L' if up_forced && right_forced
  return '7' if down_forced && left_forced
  return 'F' if down_forced && right_forced
  return '-' if left_forced && right_forced

  up_possible = possible?(grid, x, y, possible_neighbors, :up)
  down_possible = possible?(grid, x, y, possible_neighbors, :down)
  left_possible = possible?(grid, x, y, possible_neighbors, :left)
  right_possible = possible?(grid, x, y, possible_neighbors, :right)

  count_forced = [up_forced, down_forced, left_forced, right_forced].select { |b| b }.size
  count_possible = [up_possible, down_possible, left_possible, right_possible].select { |b| b }.size
  
  return nil if count_forced == 0 && count_possible >= 3
  return nil if count_forced == 1 && count_possible - count_forced >= 2

  if up_forced
    return 'J' if left_possible
    return 'L' if right_possible    
    return '|' if down_possible
  elsif down_forced
    return '7' if left_possible
    return 'F' if right_possible    
  elsif left_forced
    return '-' if right_possible    
  end

  return '|' if up_possible && down_possible
  return 'J' if up_possible && left_possible
  return 'L' if up_possible && right_possible
  return '7' if down_possible && left_possible
  return 'F' if down_possible && right_possible
  return '-' if left_possible && right_possible

  nil
end

def verify(grid, x, y)
  return if x < 0 || x >= grid.size || y < 0 || y >= grid[0].size

  # puts "Verifying cell at (#{x}, #{y})"
  return if grid[x][y] != '.'

  possible_neighbors = [[0, 1], [-1, 0], [1, 0], [0, -1]].select do |dx, dy|
    new_x = x + dx
    new_y = y + dy
    new_x>=0 && new_x<grid.size && new_y>=0 && new_y < grid[0].size && grid[new_x][new_y] != '#'
  end

  # puts "\tNumber of neighbors: #{possible_neighbors.size}"

  char = find_char(grid, x, y, possible_neighbors)
  return if char.nil?

  # puts "\tCharacter to set: #{char}"

  set(grid, x, y, char)
end

def set(grid, x, y, c)
  grid[x][y] = c
  [[-1, 0], [1, 0], [0, 1], [0, -1]].each do |dx, dy|
    verify(grid, x+dx, y+dy)
  end
end

## assert find_char

def assert_find_char(grid, x, y, expected)
  possible_neighbors = [[-1, 0], [1, 0], [0, 1], [0, -1]].select do |dx, dy|
    new_x = x + dx
    new_y = y + dy
    new_x>=0 && new_x<grid.size && new_y>=0 && new_y < grid[0].size && grid[new_x][new_y] != '#'
  end
  actual = find_char(grid, x, y, possible_neighbors)
  raise "Assertion failed at (#{x}, #{y}): expected #{expected}, got #{actual}" unless actual == expected
end

assert_find_char(
  [['.', '.'], 
   ['.', '.']], 
  0, 0, 'F'
) 
assert_find_char(
  [['.', '.'], 
   ['.', '.']], 
  1, 0, 'L'
) 
assert_find_char(
  [['.', '.'], 
   ['.', '.']], 
  0, 1, '7'
) 
assert_find_char(
  [['.', '.'], 
   ['.', '.']], 
  1, 1, 'J'
) 
assert_find_char(
  [['-', '.', '-'], 
   ['|', '#', '.']], 
  0, 1, '-'
) 
assert_find_char(
  [['#', '.', '-'], 
   ['|', 'L', '.']], 
  0, 1, 'F'
) 
assert_find_char(
  [['7', '.', '-'], 
   ['|', '|', '.']], 
  0, 1, 'F'
) 

puts "🟢 All assertions passed."


COSTS = { '|' => 2,
          '-' => 3,
          'F' => 5,
          '7' => 7,
          'L' => 11,
          'J' => 13,
          '.' => 0, 
          '#' => 0 }.freeze

def cost(grid, x, y)
  base_cost = COSTS[grid[x][y]]
  base_cost * (1 + x + (1000 * y))
end

grid = $lines.map(&:chars)

grid.each_with_index do |row, i|
  row.each_with_index do |_cell, j|
    verify(grid, i, j)
  end
end

# grid.each do |row|
#   row.each do |cell|
#     putc(cell)
#   end
#   puts
# end

price = (0...grid.size).flat_map do |x|
  (0...grid[x].size).map do |y|
    cost(grid, x, y)
  end
end.sum

puts "part1: #{price}"

map = {}
empty_positions = Set.new

grid.each_with_index do |row, x|
  row.each_with_index do |c, y|
    map[[x, y]] = c
    empty_positions << [x, y] if c == '.'
  end
end

# array of symbols at empty positions
SYMBOLS = ['|', '-', 'F', '7', 'L', 'J'].freeze

FOR_DOWN_LINK = ['|', 'L', 'J', '.'].freeze
FOR_UP_LINK = ['|', '7', 'F', '.'].freeze
FOR_LEFT_LINK = ['-', 'F', 'L', '.'].freeze
FOR_RIGHT_LINK = ['-', '7', 'J', '.'].freeze

FOR_UP_WALL = ['-', 'L', 'J', '#', nil, '.'].freeze
FOR_DOWN_WALL= ['-', 'F', '7', '#', nil, '.'].freeze
FOR_LEFT_WALL = ['|', '7', 'J', '#', nil, '.'].freeze
FOR_RIGHT_WALL = ['|', 'F', 'L', '#', nil, '.'].freeze

def sym_with(map, test_map, pos)
  test_map[pos] || map[pos]
end

def find_direction(symbol, dir)
  case symbol
  when '|'
    dir == :up ? :up : :down
  when '-'
    dir == :left ? :left : :right
  when 'F'
    dir == :up ? :right : :down
  when '7'
    dir == :up ? :left : :down
  when 'L'
    dir == :down ? :right : :up
  when 'J'
    dir == :down ? :left : :up
  else
    dir
  end
end

def no_local_loop?(map, x, y, test_map, visited = Set.new, dir = nil) # rubocop:disable Metrics/ParameterLists
  loop do
    return true if map.size == visited.size + $hash_count
    return false if visited.include?([x, y])

    symbol = sym_with(map, test_map, [x, y])
    return true if symbol == '.'

    visited << [x, y]

    dir = find_direction(symbol, dir)
    x, y = case dir
           when :up    then [x-1, y]
           when :down  then [x+1, y]
           when :left  then [x, y-1]
           when :right then [x, y+1]
           end
  end
end

def valid?(map, x, y, symbol, test_map)
  fit = case symbol
        when '|'
          FOR_UP_LINK.include?(sym_with(map, test_map, [x-1, y])) &&
          FOR_DOWN_LINK.include?(sym_with(map, test_map, [x+1, y])) && 
          FOR_LEFT_WALL.include?(sym_with(map, test_map, [x, y-1])) &&
          FOR_RIGHT_WALL.include?(sym_with(map, test_map, [x, y+1]))
        when '-'
          FOR_UP_WALL.include?(sym_with(map, test_map, [x-1, y])) &&
          FOR_DOWN_WALL.include?(sym_with(map, test_map, [x+1, y])) &&
          FOR_LEFT_LINK.include?(sym_with(map, test_map, [x, y-1])) &&
          FOR_RIGHT_LINK.include?(sym_with(map, test_map, [x, y+1]))
        when 'F'
          FOR_UP_WALL.include?(sym_with(map, test_map, [x-1, y])) &&
          FOR_DOWN_LINK.include?(sym_with(map, test_map, [x+1, y])) &&
          FOR_LEFT_WALL.include?(sym_with(map, test_map, [x, y-1])) &&
          FOR_RIGHT_LINK.include?(sym_with(map, test_map, [x, y+1]))
        when '7'
          FOR_UP_WALL.include?(sym_with(map, test_map, [x-1, y])) &&
          FOR_DOWN_LINK.include?(sym_with(map, test_map, [x+1, y])) &&
          FOR_LEFT_LINK.include?(sym_with(map, test_map, [x, y-1])) &&
          FOR_RIGHT_WALL.include?(sym_with(map, test_map, [x, y+1]))
        when 'L'
          FOR_UP_LINK.include?(sym_with(map, test_map, [x-1, y])) &&
          FOR_DOWN_WALL.include?(sym_with(map, test_map, [x+1, y])) &&
          FOR_LEFT_WALL.include?(sym_with(map, test_map, [x, y-1])) &&
          FOR_RIGHT_LINK.include?(sym_with(map, test_map, [x, y+1]))
        when 'J'
          FOR_UP_LINK.include?(sym_with(map, test_map, [x-1, y])) &&
          FOR_DOWN_WALL.include?(sym_with(map, test_map, [x+1, y])) &&
          FOR_LEFT_LINK.include?(sym_with(map, test_map, [x, y-1])) &&
          FOR_RIGHT_WALL.include?(sym_with(map, test_map, [x, y+1]))
        end
  fit && no_local_loop?(map, x, y, test_map)
end

def display_map(map, test_map)
  (0...$lines.size).each do |x|
    (0...$lines[x].size).each do |y|
      putc sym_with(map, test_map, [x, y])
    end
    puts
  end
end

def fill_hole(map, positions, idx, test_map)
  return true if idx == positions.size

  x, y = positions[idx]

  (0...SYMBOLS.size).each do |i|
    sym = SYMBOLS[i]
    next unless valid?(map, x, y, sym, test_map.merge({ [x, y] => sym }))

    test_map[[x, y]] = sym
    return true if fill_hole(map, positions, idx + 1, test_map)

    test_map.delete([x, y])
  end

  false
end

test_map = {}
fill_hole(map, empty_positions.to_a, 0, test_map)
test_map.each do |coords, sym|
  x, y = coords
  map[[x, y]] = sym
end

def cost_map(map, x, y)
  base_cost = COSTS[map[[x, y]]]
  base_cost * (1 + x + (1000 * y))
end

price = (0...$lines.size).flat_map do |x|
  (0...$lines[x].size).map do |y|
    cost_map(map, x, y)
  end
end.sum

display_map(map, {})

puts "part2: #{price}"

# === Version optimisée (bitmasks + Union-Find en O(α(N))) ===
# Directions en bitmask : 1=up, 2=down, 4=left, 8=right
OPT_MASK = { '|' => 3, '-' => 12, 'F' => 10, '7' => 6, 'L' => 9, 'J' => 5 }.freeze
OPT_CHAR = OPT_MASK.invert.freeze
OPT_OPP  = { 1 => 2, 2 => 1, 4 => 8, 8 => 4 }.freeze

def solve_fast(lines)
  h = lines.size
  w = lines[0].size
  n = h * w
  grid = lines.join.chars
  forbid = Array.new(n, 0)
  parent = Array.new(n) { |i| i }
  comp_size = Array.new(n, 1)
  total_pipes = 0

  find = lambda do |u|
    u = parent[u] = parent[parent[u]] while parent[u] != u
    u
  end

  union = lambda do |u, v|
    ru = find.call(u)
    rv = find.call(v)
    return if ru == rv

    ru, rv = rv, ru if comp_size[ru] < comp_size[rv]
    parent[rv] = ru
    comp_size[ru] += comp_size[rv]
  end

  neighbors = lambda do |u|
    r = u / w
    c = u % w
    res = []
    res << [1, u - w] if r > 0
    res << [2, u + w] if r + 1 < h
    res << [4, u - 1] if c > 0
    res << [8, u + 1] if c + 1 < w
    res
  end

  connect_pipe = lambda do |u, mask|
    neighbors.call(u).each { |bit, v| union.call(u, v) if (mask & bit) != 0 }
  end

  n.times do |u|
    ch = grid[u]
    next if ch == '#'

    total_pipes += 1
    connect_pipe.call(u, OPT_MASK[ch]) if ch != '.'
  end

  propagate = lambda do |queue|
    in_q = {}
    queue.each { |u| in_q[u] = true }
    until queue.empty?
      u = queue.shift
      in_q.delete(u)
      next unless grid[u] == '.'

      forced = 0
      possible = 0
      f_cnt = 0
      p_cnt = 0
      neighbors.call(u).each do |bit, v|
        next if (forbid[u] & bit) != 0

        vch = grid[v]
        next if vch == '#'

        if vch == '.'
          possible |= bit
          p_cnt += 1
        elsif (OPT_MASK[vch] & OPT_OPP[bit]) != 0
          forced |= bit
          possible |= bit
          f_cnt += 1
          p_cnt += 1
        end
      end

      mask = if f_cnt == 2
               forced
             else
               (p_cnt == 2 ? possible : nil)
             end
      next unless mask

      grid[u] = OPT_CHAR[mask]
      connect_pipe.call(u, mask)
      neighbors.call(u).each do |_bit, v|
        if grid[v] == '.' && !in_q[v]
          in_q[v] = true
          queue << v
        end
      end
    end
  end

  score = lambda do
    s = 0
    n.times do |u|
      c = COSTS[grid[u]]
      s += c * (1 + (u / w) + (1000 * (u % w))) if c > 0
    end
    s
  end

  # Part 1 : propagation locale uniquement
  dots = (0...n).select { |u| grid[u] == '.' }
  propagate.call(dots.dup)
  part1 = score.call

  # Part 2 : interdit toute arête entre deux '.' qui fermerait une sous-boucle (DSU en O(1))
  dots.select! { |u| grid[u] == '.' }
  loop do
    to_check = []
    dots.each do |u|
      next unless grid[u] == '.'

      ru = find.call(u)
      next if comp_size[ru] >= total_pipes

      neighbors.call(u).each do |bit, v|
        next if [1, 4].include?(bit) # ne teste chaque arête qu'une fois (down / right)
        next if (forbid[u] & bit) != 0 || grid[v] != '.'
        next unless find.call(v) == ru

        forbid[u] |= bit
        forbid[v] |= OPT_OPP[bit]
        to_check << u << v
      end
    end
    break if to_check.empty?

    propagate.call(to_check)
    dots.select! { |u| grid[u] == '.' }
  end

  # shortcut: pas de fallback backtracking si un input avait un trou encore ambigu après DSU
  raise "Unresolved dots: #{dots.size}" unless dots.empty?

  [part1, score.call]
end

t0 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
opt_p1, opt_p2 = solve_fast($lines)
elapsed_ms = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - t0) * 1000).round(1)
puts "optimized part1: #{opt_p1}, part2: #{opt_p2} (#{elapsed_ms} ms)"
raise "Mismatch part2: #{opt_p2} != #{price}" unless opt_p2 == price