require 'set'

def parse_graph(text)
  adj = Hash.new { |h, k| h[k] = Set.new }
  text.each_line do |line|
    line = line.strip
    next if line.empty?

    node_str, neighbors_str = line.split('-', 2)
    node = node_str.to_i
    neighbors_str.split(',').each do |n_str|
      neighbor = n_str.to_i
      adj[node] << neighbor
      adj[neighbor] << node
    end
  end
  adj
end

def reconstruct_grid(adj)
  n = Integer.sqrt(adj.size)
  raise "Expected square grid, got #{adj.size} nodes" unless n * n == adj.size

  corner = adj.find { |_, neighbors| neighbors.size == 2 }&.first
  raise 'No corner found' unless corner

  grid = Array.new(n) { Array.new(n) }
  visited = Set.new

  # Build top row starting from an arbitrary corner and one of its border neighbors.
  grid[0][0] = corner
  visited << corner

  first_step = adj[corner].first
  grid[0][1] = first_step
  visited << first_step

  (2...n).each do |col|
    prev = grid[0][col - 1]
    nxt = adj[prev].find { |u| !visited.include?(u) && adj[u].size <= 3 }
    raise "Failed to extend top row at col #{col}" unless nxt

    grid[0][col] = nxt
    visited << nxt
  end

  # Once row r-1 is filled, each node in row r-1 has exactly one unvisited neighbor: row r directly below it.
  (1...n).each do |row|
    (0...n).each do |col|
      above = grid[row - 1][col]
      unvisited = adj[above].reject { |u| visited.include?(u) }
      raise "Ambiguous cell at (#{row}, #{col}): #{unvisited}" unless unvisited.size == 1

      grid[row][col] = unvisited.first
      visited << unvisited.first
    end
  end

  # Verify all horizontal edges match the input graph.
  (0...n).each do |row|
    (0...(n - 1)).each do |col|
      raise "Grid verification failed at (#{row}, #{col})" unless adj[grid[row][col]].include?(grid[row][col + 1])
    end
  end

  grid
end

TRANSFORMS = [
  ->(r, c) { [r, c] },
  ->(r, c) { [r, -c] },
  ->(r, c) { [-r, c] },
  ->(r, c) { [-r, -c] },
  ->(r, c) { [c, r] },
  ->(r, c) { [c, -r] },
  ->(r, c) { [-c, r] },
  ->(r, c) { [-c, -r] }
].freeze

def find_orientation(positions, anchors)
  anchor_ids = anchors.keys
  base_id = anchor_ids.first
  base_r, base_c = positions.fetch(base_id)
  base_tx, base_ty = anchors.fetch(base_id)

  matches = TRANSFORMS.filter_map do |t|
    x0, y0 = t.call(base_r, base_c)
    dx = base_tx - x0
    dy = base_ty - y0

    valid = anchor_ids.all? do |id|
      r, c = positions.fetch(id)
      x, y = t.call(r, c)
      x + dx == anchors[id][0] && y + dy == anchors[id][1]
    end

    if valid
      lambda { |r, c|
        x, y = t.call(r, c)
        [x + dx, y + dy]
      }
    end
  end

  raise "Expected unique orientation, found #{matches.size}" unless matches.size == 1

  matches.first
end

def solve(text, anchors, target_id)
  adj = parse_graph(text)
  grid = reconstruct_grid(adj)
  n = grid.size

  middle_id = grid[n / 2][n / 2]

  positions = {}
  grid.each_with_index do |row, r|
    row.each_with_index { |id, c| positions[id] = [r, c] }
  end

  orient = find_orientation(positions, anchors)
  target_coords = orient.call(*positions.fetch(target_id))

  [middle_id, target_coords]
end

if __FILE__ == $PROGRAM_NAME
  # Self-check against the example from problem.md
  example = <<~TXT
    7-8
    6-9,8
    1-4,6
    5-7,6,2
    9-2,4
    3-1
    8-3
  TXT
  ex_anchors = { 1 => [11, 20], 2 => [10, 22], 3 => [12, 20] }
  ex_part1, ex_part2 = solve(example, ex_anchors, 7)
  raise "Example Part 1 failed: #{ex_part1}" unless ex_part1 == 6
  raise "Example Part 2 failed: #{ex_part2}" unless ex_part2 == [12, 22]

  input = File.read(File.join(__dir__, 'input.txt'))
  anchors = { 1 => [47, 30], 2 => [29, 59], 3 => [56, 35] }
  part1, part2 = solve(input, anchors, 2026)

  puts "Part 1: #{part1}"
  puts "Part 2: #{part2.join(',')}"
end
