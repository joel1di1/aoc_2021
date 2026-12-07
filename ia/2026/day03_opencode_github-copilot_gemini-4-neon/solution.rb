def count_squares(lines)
  height = lines.length
  grid = lines.map { |line| line.each_char.map { |ch| ch == '#' } }

  trees = []
  grid.each_with_index do |row, r|
    row.each_with_index do |is_tree, c|
      trees << [r, c] if is_tree
    end
  end

  aligned = 0
  total = 0

  # Every square has exactly one clockwise edge (dr, dc) with dr >= 0 and dc > 0.
  # Because trees are ordered by (r, c), j > i guarantees dr >= 0.
  trees.each_with_index do |(r1, c1), i|
    ((i + 1)...trees.length).each do |j|
      r2, c2 = trees[j]
      next if c2 <= c1

      dr = r2 - r1
      dc = c2 - c1
      r3 = r2 + dc
      c4 = c1 - dr
      next if r3 >= height || c4 < 0

      if grid[r3][c2 - dr] && grid[r1 + dc][c4]
        total += 1
        aligned += 1 if dr == 0
      end
    end
  end

  [aligned, total]
end

if __FILE__ == $PROGRAM_NAME
  input_path = ARGV[0] || File.join(__dir__, 'input.txt')
  part1, part2 = count_squares(File.readlines(input_path, chomp: true))
  puts "Part 1: #{part1}"
  puts "Part 2: #{part2}"
end
