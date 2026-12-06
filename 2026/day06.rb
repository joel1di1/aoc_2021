require_relative '../fwk'
lines = File.readlines(File.join(__dir__, 'day06.txt')).map(&:chomp)

# bags of light, 

class Bags
  def initialize
    @bags = { 1 => Set.new, 2 => Set.new, 3 => Set.new, 4 => Set.new }
  end

  def get_bag(unknow_degrees)
    @bags[unknow_degrees]
  end

  def add_to_bag(unknow_degrees, light)
    @bags[unknow_degrees] << light
  end

  def remove_from_bag(unknow_degrees, light)
    @bags[unknow_degrees].delete(light)
  end
end

# global bags of light
BAGS = Bags.new

class Light
  attr_reader :id, :connections, :right, :bottom, :left, :top, :free_degrees

  def initialize(id)
    @id = id
    @connections = Set.new
    @right = nil
    @bottom = nil
    @left = nil
    @top = nil
    @free_degrees = 0
  end

  # Returns the next connected light that has free degrees available, the lowest degree connection if multiple exist
  def next_light
    @connections.select { |conn| conn.free_degrees > 0 }.min_by { |conn| conn.connections.size }
  end

  def add_connection(light)
    return if @connections.include?(light)

    @connections << light
    light.add_connection(self)

    @free_degrees += 1
  end

  def border_connections(excluded_light)
    bcs = @connections.reject do |conn|
      conn == excluded_light || conn.connections.size>3
    end

    puts "border connections for #{self} excluding #{excluded_light}: #{bcs.map(&:id).join(',')}"
    bcs
  end

  def to_s
    "#{@id}-#{@connections.map(&:id).join(',')}"
  end

  def inspect
    to_s
  end

  def right=(light)
    return if @right == light

    BAGS.remove_from_bag(free_degrees, self)
    @right = light
    @free_degrees -= 1
    @right.left = self
    BAGS.add_to_bag(free_degrees, self) if free_degrees > 0
  end

  def bottom=(light)
    raise 'light already has a bottom connection' if @bottom && @bottom != light

    return if @bottom == light

    BAGS.remove_from_bag(free_degrees, self)
    @bottom = light
    @free_degrees -= 1
    @bottom.top = self
    BAGS.add_to_bag(free_degrees, self) if free_degrees > 0
  end

  def left=(light)
    return if @left == light

    BAGS.remove_from_bag(free_degrees, self)
    @left = light
    @free_degrees -= 1
    @left.right = self
    BAGS.add_to_bag(free_degrees, self) if free_degrees > 0
  end

  def top=(light)
    return if @top == light

    BAGS.remove_from_bag(free_degrees, self)
    @top = light
    @free_degrees -= 1
    @top.bottom = self
    BAGS.add_to_bag(free_degrees, self) if free_degrees > 0
  end
end

lights = {}

lines.each do |line|
  light, connections = line.split('-')
  connections = connections.split(',')

  # Process the light and its connections here
  light = lights[light] ||= Light.new(light)
  connections.each do |conn| 
    conn_light = lights[conn] ||= Light.new(conn)
    light.add_connection(conn_light)
  end
end

# categorize lights into bags based on the number of connections
lights.each_value do |light|
  BAGS.add_to_bag(light.connections.size, light)
end

corners = BAGS.get_bag(2).to_a
top_left_light = corners.first

next_curr = top_left_light.border_connections(nil)
top_left_light.bottom = next_curr.first
top_left_light.right = next_curr.last

current = top_left_light.right

direction = :right

until current.free_degrees == 0 || current.nil?
  puts "inspecting node: #{current}"
  puts "\tfree degrees: #{current.free_degrees}"
  next_light = current.next_light

  case direction
  when :right
    current.right = next_light
    direction = :bottom if corners.include?(next_light)
  when :bottom
    current.bottom = next_light
    direction = :left if corners.include?(next_light)
  when :left
    current.left = next_light
    direction = :top if corners.include?(next_light)
  when :top
    current.top = next_light
    direction = :right if corners.include?(next_light)
  end

  current = next_light
end

# count lights starting from top left until corners

count = 0
current = top_left_light

until current.nil?
  count += 1
  current = current.right
end

puts "Number of lights from top left to corners: #{count}"
