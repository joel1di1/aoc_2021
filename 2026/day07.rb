instructions = File.readlines(File.join(__dir__, 'day07.txt'), chomp: true)

instr_by_points = {}
instructions.each do |line|
  match = line.match(/([A-Z]+) is (.*)/)
  point_name, instruction = match.captures
  instr_by_points[point_name] = instruction
end

def resolves(instr_by_points, point)
  instruction = instr_by_points[point]
  match = instruction.match(/((at) (\d+),(\d+))|((between) ([A-Z]+) and ([A-Z]+))|(([+-]\d+),([+-]\d+) from ([A-Z]+))/).captures
  return [match[2].to_i, match[3].to_i] if match[1] == 'at'
    
  if match[5] == 'between'
    coords_a = resolves(instr_by_points, match[6])
    coords_b = resolves(instr_by_points, match[7])

    return [(coords_b[0] + coords_a[0])/2, (coords_b[1] + coords_a[1])/2]
  end

  delta_x = match[9].to_i
  delta_y = match[10].to_i

  coords_a = resolves(instr_by_points, match[11])
  [coords_a[0] + delta_x, coords_a[1] + delta_y]
end

puts instr_by_points['SHOVEL']
coords_shovel = resolves(instr_by_points, 'SHOVEL')

puts "part1: #{coords_shovel.join(',')}"

