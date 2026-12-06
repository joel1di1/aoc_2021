require_relative '../fwk'

sequences = File.readlines(File.join(__dir__, 'day04.txt')).map(&:chomp)

def sequence_matches_pattern?(sequence, pattern)
  # compare chars, ? matches any char
  sequence_chars = sequence.chars
  pattern_chars = pattern.chars
  
  sequence_chars.each_with_index do |s_char, i|
    return false unless s_char == '?' || s_char == pattern_chars[i % pattern_chars.length]
  end
  true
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

# check if a pattern of that size can even exists
def any_sequence_possible_for(sequence, slice_size) # rubocop:disable Naming/PredicateMethod
  pattern = sequence[0, slice_size].chars
  # for pattern position i, check all characters at positions i + k * slice_size in the sequence
  # are the same character or ?
  # if there are 2 different characters at the same offset, the pattern is not possible
  pattern.each_with_index do |_, i|
    first_char_found = nil

    char_index = i
    while char_index < sequence.length
      current_char = sequence[char_index]

      return false if current_char != '?' && first_char_found && first_char_found != current_char  

      first_char_found = current_char if first_char_found.nil? && current_char != '?'
        
      char_index += pattern.size
    end
  end
  true
end

def compute_sequence_size(sequence)
  # loop over the slices (first with one char, then with 2, then with 3, etc.)
  (1..sequence.length).find do |slice_size|
    any_sequence_possible_for(sequence, slice_size)
  end
end

iter = 0
total = sequences.inject(0) do |sum, sequence| 
  iter += 1
  sum + compute_sequence_size(sequence)
end

puts "part 1: #{total}"

# concat all sequence into one string
all_sequences = sequences.join

puts "part 2: #{compute_sequence_size(all_sequences)}"