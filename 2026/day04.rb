require_relative '../fwk'

sequences = File.readlines(File.join(__dir__, 'day04.txt')).map(&:chomp)

def sequence_matches_pattern?(sequence, pattern)
  sub_sequence = sequence

  sub_sequence = sub_sequence[pattern.length..] while sub_sequence.start_with?(pattern)
  
  pattern.start_with?(sub_sequence)
end

def possible_sequences(sequence)
  # find first ?
  question_mark_index = sequence.index('?')
  return [sequence] unless question_mark_index

  # generate all possible sequences by replacing ? with digits rgboy
  %w[r g b o v y].flat_map do |char|
    possible_sequences(sequence[0...question_mark_index] + char + sequence[(question_mark_index + 1)..])
  end
end

def compute_sequence_size(sequence)
  # puts "sequence: #{sequence}"
  # loop over the slices (first with one char, then with 2, then with 3, etc.)
  (1..sequence.length).each do |slice_size|
    pattern = sequence[0, slice_size]

    # puts "\tpattern: #{pattern}"
    if sequence_matches_pattern?(sequence, pattern)
      # puts "\t\tsequence matches pattern: #{pattern}, slice size: #{slice_size}"
      return slice_size
    end
  end
end

iter = 0
total = sequences.inject(0) do |sum, sequence| 
  puts "sequence number: #{iter}"
  iter += 1
  sizes = possible_sequences(sequence).map do |seq|
    compute_sequence_size(seq)
  end
  sum + sizes.min
end

puts "part 1: #{total}"