require_relative '../fwk'
lines = File.readlines(File.join(__dir__, 'day06.txt')).map(&:chomp)

VISITED = Set.new

class Light
  attr_reader :id, :connections
  
  attr_accessor :right, :bottom, :left, :top

  def initialize(id)
    @id = id
    @connections = Set.new
    @right = nil
    @bottom = nil
    @left = nil
    @top = nil
  end

  def add_connection(light)
    return if @connections.include?(light)

    @connections << light
    light.add_connection(self)
  end

  def to_s
    "#{@id}-#{@connections.map(&:id).join(',')}, right: #{@right&.id}, bottom: #{@bottom&.id}, left: #{@left&.id}, top: #{@top&.id}"
  end

  def inspect
    to_s
  end
end

lights = {}

lines.each do |line|
  light, connections = line.split('-')
  connections = connections.split(',')

  light = light.to_i

  # Process the light and its connections here
  light = lights[light] ||= Light.new(light)
  connections.each do |conn| 
    conn = conn.to_i
    conn_light = lights[conn] ||= Light.new(conn)
    light.add_connection(conn_light)
  end
end


corners = lights.values.select { |light| light.connections.size == 2 }
top_left_light = corners.first

next_curr = top_left_light.connections.to_a
top_left_light.bottom = next_curr.first
top_left_light.bottom.top = top_left_light
top_left_light.right = next_curr.last
top_left_light.right.left = top_left_light

current = top_left_light.right
VISITED << top_left_light.id


direction = :right

loop do # rubocop:disable Metrics/BlockLength
  puts "inspecting node: #{current}"
  if current.id == 641
    puts "inspecting node: #{current}"
    puts 'vuou'
  end
  VISITED << current.id

  non_visited_connexions = current.connections.reject { |conn| VISITED.include?(conn.id) }

  if non_visited_connexions.empty?
    puts "No non-visited connections from current: #{current}"
    break
  end

  if non_visited_connexions.one?
    puts "\t changing direction from #{direction}"
    case direction
    when :right
      direction = :bottom
    when :bottom
      direction = :left
    when :left
      direction = :top
    when :top
      direction = :right
    end
    puts "\t\t to #{direction}"
  end

  raise 'more than 2 non-visited connexions' if non_visited_connexions.size > 2

  next_light, other_light = non_visited_connexions.sort_by { |conn| conn.connections.size }

  next_light, other_light = other_light, next_light if other_light &&
                                                       ((direction == :right && other_light.top) ||
                                                        (direction == :bottom && other_light.right) ||
                                                        (direction == :left && other_light.bottom) ||
                                                        (direction == :top && other_light.left))


  case direction
  when :right
    current.right = next_light
    next_light.left = current
    unless other_light.nil?
      current.bottom = other_light
      other_light.top = current
    end
  when :bottom
    current.bottom = next_light
    next_light.top = current
    unless other_light.nil?
      current.left = other_light
      other_light.right = current
    end
  when :left
    current.left = next_light
    next_light.right = current
    unless other_light.nil?
      current.top = other_light
      other_light.bottom = current
    end
  when :top
    current.top = next_light
    next_light.bottom = current
    unless other_light.nil?
      current.right = other_light
      other_light.left = current
    end
  end

  current = next_light
end

# square_size lights starting from top left until corners

square_size = 0
current = top_left_light

until current.nil?
  square_size += 1
  current = current.right
end

puts "Square size: #{square_size}, square half: #{square_size/2}"


current = top_left_light

(square_size/2).times do
  current = current.right
  current = current.bottom
end

puts "part1: #{current}"

light1 = lights[1]
light2 = lights[2]
light3 = lights[3]

def coord(light)
  x = 0
  y = 0
  current = light
  while current.left
    current = current.left
    x += 1
  end
  current = light
  while current.bottom
    current = current.bottom
    y += 1
  end
  [x, y]
end

puts "coord light1: #{coord(light1)}"
puts "coord light2: #{coord(light2)}"
puts "coord light3: #{coord(light3)}"

x, y = coord(lights[2026])
x += (47 - coord(light1)[0])
y += (30 - coord(light1)[1])

puts "part2: #{[x, y].join(',')}"