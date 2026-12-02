lines = File.readlines('02/input').map(&:strip)

$waypoint_sequence = "roygbv".chars

instructions = lines.first.chars
current_index = 0
position, color = 0, "r"
instructions.each do |next_color|
  current_index_in_sequence = $waypoint_sequence.index(color)
  next_index_in_sequence = $waypoint_sequence.index(next_color)
  if next_index_in_sequence > current_index_in_sequence
    position += next_index_in_sequence - current_index_in_sequence
  else
    position += $waypoint_sequence.length - (current_index_in_sequence - next_index_in_sequence)
  end
  color = next_color
end

puts "Part 1: #{position}"

def distance_to(current_color, next_color)
  current_index_in_sequence = $waypoint_sequence.index(current_color)
  next_index_in_sequence = $waypoint_sequence.index(next_color)
  if next_index_in_sequence == current_index_in_sequence
    $waypoint_sequence.length
  elsif next_index_in_sequence > current_index_in_sequence
    next_index_in_sequence - current_index_in_sequence
  else
    $waypoint_sequence.length - (current_index_in_sequence - next_index_in_sequence)
  end
end

current_index = 0
position, color = 0, "r"
remaining_instructions = lines.first.chars
while remaining_instructions.any?
  next_color = remaining_instructions.max_by { |c| distance_to(color, c) }
  position += distance_to(color, next_color)
  color = next_color
  remaining_instructions.delete_at(remaining_instructions.index(next_color))
end
puts "Part 2: #{position}"
