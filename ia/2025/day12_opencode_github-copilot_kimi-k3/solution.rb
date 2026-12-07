# Advent of Code 2025 - Day 12: Christmas Tree Farm
#
# Every shape fits inside a 3x3 box, so a region can certainly hold N presents
# if it has room for N disjoint 3x3 blocks. And it certainly cannot hold them
# if their total filled area exceeds the region's area. For this input, every
# region falls into one of those two cases.

blocks = File.read('input.txt').split("\n\n")

# Shape definitions come first ("0:", "1:", ...), region lines follow.
shapes = blocks.select { |b| b.include?('#') }
               .map { |b| b.count('#') }

regions = blocks.last.scan(/(\d+)x(\d+): (.*)/).map do |w, h, counts|
  [w.to_i, h.to_i, counts.split.map(&:to_i)]
end

fittable = regions.count do |width, height, counts|
  area_needed = counts.zip(shapes).sum { |n, cells| n * cells }
  blocks_needed = counts.sum
  area_needed <= width * height &&
    blocks_needed <= (width / 3) * (height / 3)
end

puts "Part 1: #{fittable}"
# Part 2 is story-only ("go look for a ladder"); there is no value to compute.
