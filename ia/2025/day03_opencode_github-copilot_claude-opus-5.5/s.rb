def best(s,k)
  r="";i=0
  k.downto(1){|n| w=s[i..s.size-n]; m=w.chars.max; i+=w.index(m)+1; r<<m}
  r.to_i
end
L=File.readlines("input.txt",chomp:true).reject(&:empty?)
puts "Part 1: #{L.sum{best(_1,2)}}","Part 2: #{L.sum{best(_1,12)}}"
