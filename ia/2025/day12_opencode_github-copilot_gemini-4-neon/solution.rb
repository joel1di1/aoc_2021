#!/usr/bin/env ruby
# frozen_string_literal: true

def parse_input(text)
  shapes = []
  regions = []
  lines = text.lines.map(&:strip)
  i = 0

  while i < lines.size
    case lines[i]
    when /^(\d+):$/
      idx = Regexp.last_match(1).to_i
      i += 1
      cells = []
      row = 0
      while i < lines.size && !lines[i].empty?
        lines[i].each_char.with_index { |ch, col| cells << [row, col] if ch == '#' }
        row += 1
        i += 1
      end
      shapes[idx] = normalize(cells)
    when /^(\d+)x(\d+):\s*(.+)$/
      regions << [Regexp.last_match(1).to_i, Regexp.last_match(2).to_i, Regexp.last_match(3).split.map(&:to_i)]
      i += 1
    else
      i += 1
    end
  end

  [shapes, regions]
end

def normalize(cells)
  min_r = cells.map(&:first).min
  min_c = cells.map(&:last).min
  cells.map { |r, c| [r - min_r, c - min_c] }.sort
end

def orientations(cells)
  result = []
  current = cells
  2.times do
    4.times do
      result << normalize(current)
      current = current.map { |r, c| [c, -r] }
    end
    current = cells.map { |r, c| [r, -c] }
  end
  result.uniq
end

def can_fit?(width, height, counts, shapes, max_dim)
  area = width * height
  needed = counts.each_with_index.sum { |n, i| n * shapes[i].size }
  return false if needed > area

  # Every shape fits inside a max_dim x max_dim box, so disjoint boxes guarantee a fit.
  return true if counts.sum <= (width / max_dim) * (height / max_dim)

  backtrack_fit?(width, height, counts.dup, shapes, area - needed)
end

def backtrack_fit?(width, height, counts, shapes, slack)
  area = width * height
  # Precompute placement bitmasks anchored at each orientation's first cell (top-leftmost '#').
  placements = Array.new(area) { Array.new(shapes.size) { [] } }

  shapes.each_with_index do |cells, idx|
    next if counts[idx].zero?

    orientations(cells).each do |orient|
      anchor_r, anchor_c = orient.first
      height.times do |r|
        width.times do |c|
          mask = 0
          valid = true
          orient.each do |dr, dc|
            nr = r + dr - anchor_r
            nc = c + dc - anchor_c
            if nr < 0 || nr >= height || nc < 0 || nc >= width
              valid = false
              break
            end
            mask |= 1 << (nr * width + nc)
          end
          placements[r * width + c][idx] << mask if valid
        end
      end
    end
  end

  dfs = lambda do |pos, board, remaining, free_cells|
    return true if remaining.zero?

    pos += 1 while pos < area && board[pos] == 1
    return false if pos == area

    counts.each_with_index do |n, idx|
      next if n.zero?

      placements[pos][idx].each do |mask|
        next unless (board & mask).zero?

        counts[idx] -= 1
        return true if dfs.call(pos + 1, board | mask, remaining - 1, free_cells)

        counts[idx] += 1
      end
    end

    # Leaving this cell empty is only possible while unused slack remains.
    free_cells > 0 && dfs.call(pos + 1, board, remaining, free_cells - 1)
  end

  dfs.call(0, 0, counts.sum, slack)
end

def solve(text)
  shapes, regions = parse_input(text)
  max_dim = shapes.flat_map { |cells| cells.flatten }.max + 1
  regions.count { |w, h, counts| can_fit?(w, h, counts, shapes, max_dim) }
end

if __FILE__ == $PROGRAM_NAME
  if ARGV.include?('--test')
    example = <<~TXT
      0:
      ###
      ##.
      ##.

      1:
      ###
      ##.
      .##

      2:
      .##
      ###
      ##.

      3:
      ##.
      ###
      ##.

      4:
      ###
      #..
      ###

      5:
      ###
      .#.
      ###

      4x4: 0 0 0 0 2 0
      12x5: 1 0 1 0 2 2
      12x5: 1 0 1 0 3 2
    TXT
    got = solve(example)
    raise "Example failed: expected 2, got #{got}" unless got == 2

    puts "Self-test passed (example = #{got})"
  else
    path = ARGV[0] || File.join(__dir__, 'input.txt')
    puts "Part 1: #{solve(File.read(path))}"
  end
end
