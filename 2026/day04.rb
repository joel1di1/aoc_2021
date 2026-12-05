require_relative '../fwk'

sequences = File.readlines(File.join(__dir__, 'day04.txt')).map(&:chomp)

def sub_sequence_matches_pattern?(sub_sequence, pattern)
  # compare chars, ? matches any char
  sub_sequence_chars = sub_sequence.chars
  pattern_chars = pattern.chars
  
  sub_sequence_chars.each_with_index do |s_char, i|
    return false unless s_char == '?' || s_char == pattern_chars[i % pattern_chars.length]
  end
  true
end

def sequence_matches_pattern?(sequence, pattern)
  sub_sequence = sequence

  sub_sequence = sub_sequence[pattern.length..] while sub_sequence && sub_sequence_matches_pattern?(sub_sequence, pattern)

  sub_sequence.nil? || sub_sequence.empty?
end

def possible_patterns(pattern)
  if pattern.include?('?')
    %w[r g b o v y].flat_map do |char|
      possible_patterns(pattern.sub('?', char))
    end
  else
    [pattern]
  end
end

def compute_sequence_size(sequence)
  # puts "sequence: #{sequence}"
  # loop over the slices (first with one char, then with 2, then with 3, etc.)
  (1..sequence.length).find do |slice_size|
    original_pattern = sequence[0, slice_size]
    rest_sequence = sequence[slice_size..]

    all_patterns = possible_patterns(original_pattern)
    all_patterns.any? do |pattern|
      sequence_matches_pattern?(rest_sequence, pattern)
    end
  end
end

## test sequence_matches_pattern?
# rgbrgbrgbr => 3
# ?rv => 2
# o??v???y => 
# ??bg?v?? => 
# ??b????? => 1
# ??? => 1

iter = 0
total = sequences.inject(0) do |sum, sequence| 
  iter += 1
  sum + compute_sequence_size(sequence)
end

puts "part 1: #{total}"

# concat all sequence into one string
all_sequences = sequences.join
puts "all_sequences: #{all_sequences}"

puts "compute_sequence_size for all_sequences: #{compute_sequence_size(all_sequences)}"