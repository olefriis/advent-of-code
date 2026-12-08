lines = File.readlines('08/input').map(&:strip)

seed = lines[0].split.last
password_start = lines[1].split.last.to_i
password_length = lines[2].split.last.to_i

def look_up(position, seed)
  return seed[position] if position < seed.length

  position_in_copies = position - seed.length
  start_of_chunk, n = 0, 1
  until start_of_chunk <= position_in_copies && start_of_chunk + n > position_in_copies
    start_of_chunk = start_of_chunk + n
    n = n + 1
  end

  index_into_chunk = (position - seed.length) - start_of_chunk
  original_position = 2 * (n - 1) - index_into_chunk

  look_up(original_position, seed)
end

def solve(seed, start, length)
  length.times.map { look_up(start + _1 - 1, seed) }.join
end

puts "Part 1: #{solve(seed, password_start, password_length)}"
puts "Part 2: #{solve(seed, password_start + 100000000000000, password_length)}"
