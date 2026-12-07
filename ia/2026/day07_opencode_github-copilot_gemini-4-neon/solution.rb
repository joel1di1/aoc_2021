# frozen_string_literal: true

# Solves the system of 2D linear equations using sparse Gauss-Jordan elimination
# with exact Rational arithmetic. Each pivot row represents:
#   pivot_var + sum(coeff * var) = [rx, ry]
def add_equation(pivots, terms, rx, ry)
  coeffs = Hash.new(0r)
  terms.each { |var, c| coeffs[var] += c }
  coeffs.delete_if { |_, c| c == 0 }
  rx = rx.to_r
  ry = ry.to_r

  # Substitute already-known pivots into this equation
  while (pvar = coeffs.keys.find { |v| pivots.key?(v) })
    c = coeffs.delete(pvar)
    pcoeffs, prx, pry = pivots[pvar]
    pcoeffs.each do |v, pc|
      nv = coeffs[v] - c * pc
      nv == 0 ? coeffs.delete(v) : coeffs[v] = nv
    end
    rx -= c * prx
    ry -= c * pry
  end

  if coeffs.empty?
    raise 'Inconsistent equation' unless rx == 0 && ry == 0

    return
  end

  pvar = coeffs.keys.first
  scale = coeffs.delete(pvar)
  coeffs.transform_values! { |c| c / scale }
  rx /= scale
  ry /= scale

  # Eliminate pvar from all existing pivot rows to maintain reduced row echelon form
  pivots.each_value do |row|
    rcoeffs = row[0]
    next unless rcoeffs.key?(pvar)

    rc = rcoeffs.delete(pvar)
    coeffs.each do |v, pc|
      nv = rcoeffs[v] - rc * pc
      nv == 0 ? rcoeffs.delete(v) : rcoeffs[v] = nv
    end
    row[1] -= rc * rx
    row[2] -= rc * ry
  end

  pivots[pvar] = [coeffs, rx, ry]
end

def solve(lines)
  pivots = {}
  lines.each do |line|
    case line
    when /\A([A-Z]+) is at (-?\d+),(-?\d+)\z/
      add_equation(pivots, [[Regexp.last_match(1), 1]], Regexp.last_match(2).to_i, Regexp.last_match(3).to_i)
    when /\A([A-Z]+) is ([+-]\d+),([+-]\d+) from ([A-Z]+)\z/
      add_equation(pivots, [[Regexp.last_match(1), 1], [Regexp.last_match(4), -1]], Regexp.last_match(2).to_i,
                   Regexp.last_match(3).to_i)
    when /\A([A-Z]+) is between ([A-Z]+) and ([A-Z]+)\z/
      add_equation(pivots, [[Regexp.last_match(1), 2], [Regexp.last_match(2), -1], [Regexp.last_match(3), -1]], 0, 0)
    else
      raise "Unrecognized instruction: #{line}"
    end
  end
  pivots
end

def coords_of(pivots, name)
  row = pivots[name]
  raise "#{name} is not uniquely determined" unless row && row[0].empty?

  _, x, y = row
  raise "#{name} has non-integer coordinates: #{x},#{y}" unless x.denominator == 1 && y.denominator == 1

  "#{x.to_i},#{y.to_i}"
end

if __FILE__ == $PROGRAM_NAME
  input_path = File.join(__dir__, 'input.txt')
  lines = File.readlines(input_path, chomp: true).reject(&:empty?)
  pivots = solve(lines)

  puts "Part 1: #{coords_of(pivots, 'SHOVEL')}"
  puts "Part 2: #{coords_of(pivots, 'X')}"
end
