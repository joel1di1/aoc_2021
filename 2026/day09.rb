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