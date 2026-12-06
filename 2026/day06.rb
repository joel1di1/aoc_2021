DIRS = [:right, :bottom, :left, :top].freeze
OPPOSITE = { right: :left, bottom: :top, left: :right, top: :bottom }.freeze

class Light
  attr_reader :id, :connections, :neighbors

  def initialize(id)
    @id = id
    @connections = Set.new
    @neighbors = {}
  end

  def [](dir) = @neighbors[dir]

  def link(dir, other)
    return unless other

    @neighbors[dir] = other
    other.neighbors[OPPOSITE[dir]] = self
  end
end

lights = Hash.new { |h, k| h[k] = Light.new(k) }

File.readlines(File.join(__dir__, 'day06.txt'), chomp: true).each do |line|
  id, conns = line.split('-')
  light = lights[id.to_i]
  conns.split(',').each do |conn|
    other = lights[conn.to_i]
    light.connections << other
    other.connections << light
  end
end

top_left = lights.values.find { |l| l.connections.size == 2 }
bottom, right = top_left.connections.to_a
top_left.link(:bottom, bottom)
top_left.link(:right, right)

visited = Set[top_left.id]
current = top_left[:right]
dir = 0

loop do
  visited << current.id
  unvisited = current.connections.reject { |c| visited.include?(c.id) }
  break if unvisited.empty?
  raise 'more than 2 non-visited connexions' if unvisited.size > 2

  dir = (dir + 1) % 4 if unvisited.one?

  next_light, other_light = unvisited.sort_by { |c| c.connections.size }
  next_light, other_light = other_light, next_light if other_light&.[](DIRS[(dir - 1) % 4])

  current.link(DIRS[dir], next_light)
  current.link(DIRS[(dir + 1) % 4], other_light)
  current = next_light
end

def steps(light, dir)
  n = 0
  n += 1 while (light = light[dir])
  n
end

puts "part1: #{current.id}"

x1 = steps(lights[1], :left)
y1 = steps(lights[1], :bottom)
x = steps(lights[2026], :left)
y = steps(lights[2026], :bottom)
puts "part2: #{x + 47 - x1},#{y + 30 - y1}"
