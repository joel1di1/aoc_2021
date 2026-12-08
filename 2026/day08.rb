lines = File.readlines(File.join(__dir__, 'day08.txt'), chomp: true)

seed = lines[0].match(/Seed: (\w+)/).captures[0]
password_start = lines[1].match(/Password start: (\d+)/).captures[0].to_i
password_lenght = lines[2].match(/Password length: (\d+)/).captures[0].to_i

needed_length = password_start + password_lenght
extended_seed = seed
index = 0

until extended_seed.length > needed_length
  index += 1
  extended_seed += extended_seed[index-1, index].reverse
end

password = extended_seed[password_start-1, password_lenght]
puts "part1: #{password}"

############################

MAX_ITER = 100

def find_iteration(seed, position)
  current_iter = MAX_ITER

  current_iter -= 1 until max_iter(seed, current_iter) < position
  current_iter + 1
end

def max_iter(seed, iter_num)
  seed.length + ((iter_num * (iter_num+1))/2)
end

def find_char(seed, position)
  return seed[position-1] if position <= seed.length

  iter_num = find_iteration(seed, position)
  max_previous_iter = max_iter(seed, iter_num-1)
  previous = iter_num + iter_num - (position-max_previous_iter)

  find_char(seed, previous)
end

def find_password(seed, start, length)
  password_idx = (start...(start + length)).to_a.reverse
  password_idx.map do |idx| 
    c = find_char(seed, idx) 
    puts "found: #{c}"
    c
  end.reverse.join
end

puts "part1: #{find_password(seed, password_start, password_lenght)}"

MAX_ITER = 100000000 # rubocop:disable Lint/ConstantReassignment

puts "part2: #{find_password(seed, password_start + 100_000_000_000_000, password_lenght)}"
