require_relative '../fwk'

lines = File.readlines(File.join(__dir__, 'day02.txt'))

program = lines.first

pattern = 'roygbv'
pattern_index = pattern.chars.each_with_index.to_h

instructions = program.chars.map { |c| pattern_index[c] }
total_distance = 0

current = 0

instructions.each do |instruction|
  distance = (instruction - current) % 6
  distance = 6 if distance == 0
  current = (current + distance) % 6
  total_distance += distance
end

puts "part 1: #{total_distance}"

max_distance = (6 * program.size) - 5

puts "part 2: #{max_distance}"
