lines = File.readlines('08/input').map(&:strip)

seed = lines[0].split.last
password_start = lines[1].split.last.to_i
password_length = lines[2].split.last.to_i

def go_backwards(position, seed)
  return seed[position] if position < seed.length

  position_in_copies = position - seed.length
  chunk_index = 0
  0.upto($start_indices.length - 2) do |i|
    chunk_index = i
    break if $start_indices[i] <= position_in_copies && $start_indices[i + 1] > position_in_copies
  end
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

def solve(seed, start, length)
  length.times.map do |i|
    go_backwards(start + i - 1, seed)
  end.join
end

puts "Part 1: #{solve(seed, password_start, password_length)}"
puts "Part 2: #{solve(seed, password_start + 100000000000000, password_length)}"
