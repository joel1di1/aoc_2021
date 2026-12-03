require_relative '../fwk'

lines = File.readlines(File.join(__dir__, 'day03.txt'))

# grid is like :
# #.#
# ...
# .#.
# 
# top left is 0,0
# `#` are positionned at (0,0), (0,2) and (2,1)

rows = []

grid = {}

lines.each_with_index do |line, i|
  rows[i] = []
  line.chomp.chars.each_with_index do |c, j|
    rows[i] << j if c == '#'
    grid[[i, j]] = true if c == '#'
  end
end

total = 0

rows.each_with_index do |row, i|
  row.each_with_index do |j, idx|
    rest_row = row[(idx + 1)..]
    rest_row.each do |k|
      dist = k - j

      next unless grid[[i + dist, j]] && grid[[i + dist, k]]

      total += 1 
    end
    
  end
end

puts "part 1: #{total}"

total = 0
rows.each_with_index do |row, top_left_x|
  row.each_with_index do |top_left_y, idx|
    # puts "checking top left #{top_left_x}, #{top_left_y}"

    rows[top_left_x..].each.with_index(top_left_x) do |other_row, top_right_x|
      other_row.each do |top_right_y|
        next if top_right_y <= top_left_y

        # puts "\n\tchecking top right #{top_right_x}, #{top_right_y}"

        bottom_left_x = top_left_x + (top_right_y - top_left_y)
        bottom_left_y = top_left_y - (top_right_x - top_left_x)
        # puts "\tchecking bottom left #{bottom_left_x}, #{bottom_left_y}"
        next if bottom_left_x < 0 || bottom_left_y < 0
        next unless grid[[bottom_left_x, bottom_left_y]]

        bottom_right_x = bottom_left_x + (top_right_x - top_left_x)
        bottom_right_y = bottom_left_y + (top_right_y - top_left_y)
        # puts "\tchecking bottom right #{bottom_right_x}, #{bottom_right_y}"
        next if bottom_right_x < 0 || bottom_right_y < 0
        next unless grid[[bottom_right_x, bottom_right_y]]

        total += 1

        # puts "\tsquare found with" 
        # puts "\t\ttop left #{top_left_x}, #{top_left_y},"
        # puts "\t\ttop right #{top_right_x}, #{top_right_y}"
        # puts "\t\tbottom left #{bottom_left_x}, #{bottom_left_y}"
        # puts "\t\tbottom right #{bottom_right_x}, #{bottom_right_y}"
      end
    end
  end
end
puts "part 2: #{total}"
