instructions = File.readlines(File.join(__dir__, 'day07.txt'), chomp: true)


KNOWN_LOCATIONS = {}
RELATIONS = {}

# find instructios where 3 points are the sames but middle changes (ie: a-b-c and b-a-c)
# that will tell use a = b = c
between_by_ac = {}
between_by_bc = {}
between_by_ab = {}
instructions.each_with_index do |line, index|
  match = line.match(/([A-Z]+) is between ([A-Z]+) and ([A-Z]+)/)
  next unless match

  b, a, c = match.captures
  key_ac = [a, c].sort
  between_by_ac[key_ac] ||= []
  between_by_ac[key_ac] << { a: a, b: b, c: c, index: index, line: line }

  key_bc = [b, c]
  between_by_bc[key_bc] ||= []
  between_by_bc[key_bc] << { a: a, b: b, c: c, index: index, line: line }
  between_by_bc[[b, a]] ||= []
  between_by_bc[[b, a]] << { a: c, b: b, c: a, index: index, line: line }

  key_ab = [a, b]
  between_by_ab[key_ab] ||= []
  between_by_ab[key_ab] << { a: a, b: b, c: c, index: index, line: line }
  between_by_ab[[c, b]] ||= []
  between_by_ab[[c, b]] << { a: c, b: b, c: a, index: index, line: line }
end

EQUIVALENT_POINTS = {}

def resolve_equivalent_points(point_name)
  point_name = EQUIVALENT_POINTS[point_name] while EQUIVALENT_POINTS[point_name]
  point_name
end

def merge_equivalent_points(p1, p2)
  r1 = resolve_equivalent_points(p1)
  r2 = resolve_equivalent_points(p2)
  EQUIVALENT_POINTS[r2] = r1 if r1 != r2
end

between_by_ac.select { |_key, entries| entries.size > 1 }.each do |key, entries|
  puts "Duplicate between relations AC for key #{key}:"
  entries.each do |entry|
    puts "  #{entry[:line]}"
  end

  bs = entries.map { |entry| entry[:b] }
  bs[1..].each { |b| merge_equivalent_points(bs[0], b) }
end

between_by_bc.select { |_key, entries| entries.size > 1 }.each do |key, entries|
  puts "Duplicate between relations BC for key #{key}:"
  entries.each do |entry|
    puts "  #{entry[:line]}"
  end

  as = entries.map { |entry| entry[:a] }
  as[1..].each { |a| merge_equivalent_points(as[0], a) }
end

between_by_ab.select { |_key, entries| entries.size > 1 }.each do |key, entries|
  puts "Duplicate between relations AB for key #{key}:"
  entries.each do |entry|
    puts "  #{entry[:line]}"
  end

  cs = entries.map { |entry| entry[:c] }
  cs[1..].each { |c| merge_equivalent_points(cs[0], c) }
end

from_by_from_and_deltas = {}
from_by_to_and_deltas = {}
instructions.each_with_index do |line, _index|
  match = line.match(/([A-Z]+) is ([+-]\d+),([+-]\d+) from ([A-Z]+)/)
  next unless match

  to, dx, dy, from = match.captures

  dx = dx.to_i
  dy = dy.to_i
  from_by_to_and_deltas[{ dx: dx, dy: dy, from: from }] ||= []
  from_by_to_and_deltas[{ dx: dx, dy: dy, from: from }] << to
  from_by_from_and_deltas[{ dx: dx, dy: dy, to: to }] ||= []
  from_by_from_and_deltas[{ dx: dx, dy: dy, to: to }] << from
end

from_by_to_and_deltas.select { |_key, entries| entries.size > 1 }.each do |key, entries|
  puts "Duplicate from relations for key #{key}:"
  entries.each do |entry|
    puts "  #{entry}"
  end
  entries[1..].each { |e| merge_equivalent_points(entries[0], e) }
end
from_by_from_and_deltas.select { |_key, entries| entries.size > 1 }.each do |key, entries|
  puts "Duplicate from relations (by from) for key #{key}:"
  entries.each do |entry|
    puts "  #{entry}"
  end
  entries[1..].each { |e| merge_equivalent_points(entries[0], e) }
end

instructions.each do |line|
  point_name, instruction = line.match(/([A-Z]+) is (.*)/).captures

  point_name = resolve_equivalent_points(point_name)

  match = instruction.match(/((at) (\d+),(\d+))|((between) ([A-Z]+) and ([A-Z]+))|(([+-]\d+),([+-]\d+) (from) ([A-Z]+))/).captures

  if match[1] == 'at'
    KNOWN_LOCATIONS[point_name] = [match[2].to_i, match[3].to_i]
  elsif match[5] == 'between'
    point_a = resolve_equivalent_points(match[6])
    point_c = resolve_equivalent_points(match[7])
    rel = [:between, { a: point_a, b: point_name, c: point_c }]
    RELATIONS[point_name] ||= []
    RELATIONS[point_name] << rel
    RELATIONS[point_a] ||= []
    RELATIONS[point_a] << rel
    RELATIONS[point_c] ||= []
    RELATIONS[point_c] << rel
  elsif match[11] == 'from'
    from_point = resolve_equivalent_points(match[12])
    rel = [:from, { dx: match[9].to_i, dy: match[10].to_i, from: from_point, to: point_name }]
    RELATIONS[point_name] ||= []
    RELATIONS[point_name] << rel
    RELATIONS[from_point] ||= []
    RELATIONS[from_point] << rel
  else
    raise "unknown relation: #{line}"
  end
end


def resolve_location(point_name, visited = [])
  return KNOWN_LOCATIONS[point_name] if KNOWN_LOCATIONS[point_name]

  puts "#{point_name} unknown, searching with relations #{RELATIONS[point_name]}"

  RELATIONS[point_name].each do |relation|
    next if visited.include?(relation)

    case relation[0]
    when :from
      coords = coords_from_from(point_name, relation, visited + [relation])
    when :between
      coords = coords_from_between(point_name, relation, visited + [relation])
    end
    next unless coords

    puts "FOUND #{point_name} at #{coords}"
    KNOWN_LOCATIONS[point_name] = coords
    return coords
  end
  nil
end

def coords_from_between(point_name, relation, visited)
  if point_name == relation[1][:a]
    b = resolve_location(relation[1][:b], visited)
    return nil if b.nil?

    c = resolve_location(relation[1][:c], visited)
    return nil if c.nil?

    [b[0] - (c[0] - b[0]), b[1] - (c[1] - b[1])]
  elsif point_name == relation[1][:c]
    a = resolve_location(relation[1][:a], visited)
    return nil if a.nil?

    b = resolve_location(relation[1][:b], visited)
    return nil if b.nil?

    [b[0] + (b[0] - a[0]), b[1] + (b[1] - a[1])]
  else
    a = resolve_location(relation[1][:a], visited)
    return nil if a.nil?

    c = resolve_location(relation[1][:c], visited)
    return nil if c.nil?

    [(a[0] + c[0]) / 2, (a[1] + c[1]) / 2]
  end
end

def coords_from_from(point_name, relation, visited)
  if point_name == relation[1][:to]
    sym_to_resolve = :from
    sign = 1
  elsif point_name == relation[1][:from]
    sym_to_resolve = :to
    sign = -1
  else
    raise 'error'
  end
  other = resolve_location(relation[1][sym_to_resolve], visited)
  return nil if other.nil?

  [other[0] + (sign * relation[1][:dx]), other[1] + (sign * relation[1][:dy])]
end


coords_shovel = resolve_location('SHOVEL')

puts "part1: #{coords_shovel.join(',')}"


coords_x = resolve_location('X')

puts "coords_x: #{coords_x}"
puts "part2: #{coords_x.join(',')}"
