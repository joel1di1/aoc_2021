require_relative '../fwk'

lines = File.readlines(File.join(__dir__, 'day01.txt'))

numbers = lines.map(&:to_i)
tallies = numbers.tally

sorted_tallies = tallies.sort_by { |_key, value| -value }

three_most_frequents = sorted_tallies.to_h.take(3)

part1 = three_most_frequents.map { |arr| arr[0] }.inject(:*)
puts "part1: #{part1}"

three_least_frequents = sorted_tallies.reverse.to_h.take(3)

part2 = three_least_frequents.map { |arr| arr[0] }.inject(:*)
puts "part2: #{part2}"