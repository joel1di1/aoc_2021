# Finds the shortest repeating instruction sequence that matches all known colors.
def min_instructions(barcode)
  bytes = barcode.bytes
  len = bytes.length
  wildcard = '?'.ord

  (1..len).each do |period|
    valid = true

    period.times do |offset|
      color = nil
      idx = offset

      while idx < len
        byte = bytes[idx]
        if byte != wildcard
          if color.nil?
            color = byte
          elsif color != byte
            valid = false
            break
          end
        end
        idx += period
      end

      break unless valid
    end

    return period if valid
  end
end

if __FILE__ == $PROGRAM_NAME
  input_path = File.join(__dir__, 'input.txt')
  barcodes = File.readlines(input_path, chomp: true).reject(&:empty?)

  part1 = barcodes.sum { |barcode| min_instructions(barcode) }
  part2 = min_instructions(barcodes.join)

  puts "Part 1: #{part1}"
  puts "Part 2: #{part2}"
end
