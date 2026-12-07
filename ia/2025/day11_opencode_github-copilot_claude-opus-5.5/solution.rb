graph = File.readlines('input.txt', chomp: true).to_h do |line|
  name, outputs = line.split(': ')
  [name, outputs.split]
end

# Number of paths from `from` to `to` (graph is acyclic), memoized per target.
def count_paths(graph, from, to, memo = {})
  return 1 if from == to

  memo[from] ||= graph.fetch(from, []).sum { |nxt| count_paths(graph, nxt, to, memo) }
end

puts "Part 1: #{count_paths(graph, 'you', 'out')}"

# In a DAG only one of dac->fft or fft->dac can have paths, so summing both orders is safe.
via = ->(a, b) { count_paths(graph, 'svr', a) * count_paths(graph, a, b) * count_paths(graph, b, 'out') }
puts "Part 2: #{via.call('dac', 'fft') + via.call('fft', 'dac')}"
