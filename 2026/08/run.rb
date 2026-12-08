lines = File.readlines('08/input').map(&:strip)

seed = lines[0].split.last
password_start = lines[1].split.last.to_i
password_length = lines[2].split.last.to_i

puts "Seed: #{seed}"
puts "Start: #{password_start}"
puts "Length: #{password_length}"

s = seed
n = 0
until s.length >= password_start + password_length
  s += s[n..n+n].reverse
  #puts s
  n = n + 1
end

puts "Part 1: #{s[password_start-1..password_start+password_length-2]}"

$s = s
def go_backwards(position, seed)
  return $s[position] if position < seed.length

  position_in_copies = position - seed.length
  chunk_index = 0
  0.upto($start_indices.length - 2) do |i|
    chunk_index = i
    break if $start_indices[i] <= position_in_copies && $start_indices[i + 1] > position_in_copies
  end
  #chunk_index = $start_indices.index { _1 >= position_in_copies }
  chunk_size = chunk_index + 1
  start_of_chunk = $start_indices[chunk_index]
  index_into_chunk = (position - seed.length) - start_of_chunk
  reversed_index = chunk_size - (index_into_chunk + 1)
  original_position = chunk_index + reversed_index

  go_backwards(original_position, seed)
end

$start_indices = [0]
n = 1
until $start_indices.last > password_start + password_length + 100000000000000
  $start_indices << $start_indices.last + n
  n = n + 1
end

part_1 = ""
(password_start - 1).upto(password_start + password_length-2) do |i|
  part_1 += go_backwards(i, seed)
end
puts "Part 1 (2): #{part_1}"

part_2 = ""
(password_start - 1 + 100000000000000).upto(password_start + password_length-2 + 100000000000000) do |i|
  part_2 += go_backwards(i, seed)
end
puts "Part 2: #{part_2}"
