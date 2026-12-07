# Greedily pick each digit as the largest one that still leaves room for the rest.
def max_joltage(bank, count)
  start = 0
  (1..count).map do |picked|
    window = bank[start..bank.size - 1 - (count - picked)]
    digit = window.max
    start += window.index(digit) + 1
    digit
  end.join.to_i
end

banks = File.readlines(File.join(__dir__, 'input.txt'), chomp: true).reject(&:empty?).map(&:chars)
puts "Part 1: #{banks.sum { |bank| max_joltage(bank, 2) }}"
puts "Part 2: #{banks.sum { |bank| max_joltage(bank, 12) }}"
