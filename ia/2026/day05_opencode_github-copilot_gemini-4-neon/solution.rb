# frozen_string_literal: true

require 'set'

def parse_buttons(text)
  text.scan(/\[([^\]]+)\]/).flatten.map do |label|
    case label
    when 'oct'          then ->(n) { n.to_s(8).to_i }
    when 'bksp'         then ->(n) { n / 10 }
    when /\A\*(\d+)\z/  then a = Regexp.last_match(1).to_i
                             ->(n) { n * a }
    when %r{\A/(\d+)\z} then a = Regexp.last_match(1).to_i
                             ->(n) { n / a }
    when /\A(\d+)->(\d+)\z/
      from = Regexp.last_match(1)
      to = Regexp.last_match(2)
      ->(n) { n.to_s.gsub(from, to).to_i }
    when /\A(\d+)\z/
      digits = Regexp.last_match(1)
      ->(n) { (n == 0 ? digits : "#{n}#{digits}").to_i }
    else
      raise "Unknown button: [#{label}]"
    end
  end
end

def reachable_sum(buttons, max_presses: nil, max_value: nil)
  visited = Set[0]
  frontier = [0]
  presses = 0

  until frontier.empty? || (max_presses && presses >= max_presses)
    next_frontier = []
    frontier.each do |val|
      buttons.each do |press|
        nxt = press.call(val)
        next if max_value && nxt > max_value
        next unless visited.add?(nxt)

        next_frontier << nxt
      end
    end
    frontier = next_frontier
    presses += 1
  end

  visited.sum
end

# Self-check against the examples in problem.md
example_buttons = parse_buttons('[9] [*9] [/2] [1->9] [oct] [bksp]')
raise 'Part 1 example failed' unless reachable_sum(example_buttons, max_presses: 3) == 4268
raise 'Part 2 example failed' unless reachable_sum(example_buttons, max_value: 9999) == 35_332_647

input_path = File.join(__dir__, 'input.txt')
buttons = parse_buttons(File.read(input_path))

puts "Part 1: #{reachable_sum(buttons, max_presses: 3)}"
puts "Part 2: #{reachable_sum(buttons, max_value: 9999)}"
