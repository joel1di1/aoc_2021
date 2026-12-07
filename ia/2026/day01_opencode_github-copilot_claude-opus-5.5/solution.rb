# Sort IDs by how often they appear, most common first.
ids_by_frequency = File.readlines('input.txt', chomp: true).reject(&:empty?).map(&:to_i)
                       .tally.sort_by { |_id, count| -count }.map(&:first)

puts "Part 1: #{ids_by_frequency.first(3).reduce(:*)}"
puts "Part 2: #{ids_by_frequency.last(3).reduce(:*)}"
