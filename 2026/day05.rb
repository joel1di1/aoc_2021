require_relative '../fwk'

input = File.readlines(File.join(__dir__, 'day05.txt')).map(&:chomp)

buttons = input.first.split(' ')

# add append function to int
class Integer
  def append(addition)
    (to_s + addition.to_s).to_i
  end

  def multiply(factor)
    self * factor
  end

  def divide(divisor)
    self / divisor
  end
  
  def replace(char_to_replace, replacement)
    to_s.gsub(char_to_replace.to_s, replacement.to_s).to_i
  end

  def oct
    to_s(8).to_i
  end

  def bksp
    to_s[..-2].to_i
  end
end

# add tests with asserts
raise unless 0.append(3) == 3
raise unless 2.append(5) == 25
raise unless 10.append(4) == 104
raise unless 3.multiply(4) == 12
raise unless 5.multiply(0) == 0
raise unless 0.multiply(5) == 0
raise unless 12.divide(3) == 4
raise unless 5.divide(2) == 2
raise unless 0.divide(5) == 0
raise unless 101.replace(1, 8) == 808
raise unless 101.replace(1, 3) == 303
raise unless 0.replace(0, 8) == 8
raise unless 123.oct == 173
raise unless 173.oct == 255
raise unless 173.bksp == 17
raise unless 26.bksp == 2
raise unless 2.bksp == 0

button_str = '[9] [*9] [/2] [1->9] [oct] [bksp]'

def apply_button(number, button)
  case button
  when :append_9 # rubocop:disable Naming/VariableNumber
    number.append(9)
  when :append_4 # rubocop:disable Naming/VariableNumber
    number.append(4)
  when :multiply_9 # rubocop:disable Naming/VariableNumber
    number.multiply(9)
  when :multiply_7 # rubocop:disable Naming/VariableNumber
    number.multiply(7)
  when :divide_2 # rubocop:disable Naming/VariableNumber
    number.divide(2)
  when :divide_3 # rubocop:disable Naming/VariableNumber
    number.divide(3)
  when :replace_1_9 # rubocop:disable Naming/VariableNumber
    number.replace(1, 9)
  when :replace_0_5 # rubocop:disable Naming/VariableNumber
    number.replace(0, 5)
  when :oct
    number.oct
  when :bksp
    number.bksp
  else
    raise "Unknown button: #{button}"
  end
end

test_buttons = [:append_9, :multiply_9, :divide_2, :replace_1_9, :oct, :bksp] # rubocop:disable Naming/VariableNumber

buttons = [:oct, :replace_1_9, :append_9, :divide_3, :replace_0_5, :multiply_9, :bksp, :multiply_7, :append_4]

reached = Set.new([0])
3.times do
  ints = reached.to_a
  reached.merge(buttons.flat_map do |button|
    ints.map do |number|
      apply_button(number, button)
    end
  end)
end

puts "part1: #{reached.to_a.sum}"

reached = Set.new([0])
previous_reached = nil

while previous_reached != reached
  previous_reached = Set.new(reached)
  ints = reached.to_a
  reached.merge(buttons.flat_map do |button|
    ints.map do |number|
      apply_button(number, button)
    end
  end)
  reached.reject! { |n| n>=10000 }
end

puts "part2: #{reached.to_a.sum}"
