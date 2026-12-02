lines = File.readlines('02/input').map(&:strip)

def solve(instructions)
  waypoint_sequence = "roygbv".chars
  position, color = 0, "r"
  instructions.each do |next_color|
    current_index_in_sequence = waypoint_sequence.index(color)
    next_index_in_sequence = waypoint_sequence.index(next_color)
    distance = next_index_in_sequence - current_index_in_sequence
    if distance == 0
      position += waypoint_sequence.length
    elsif distance > 0
      position += distance
    else
      position += waypoint_sequence.length + distance
    end
    color = next_color
  end
  position
end

instructions = lines.first.chars
puts "Part 1: #{solve(instructions)}"

sorted_instructions = instructions.sort_by { |c| "rvbgyo".chars.index(c) }
puts "Part 2: #{solve(sorted_instructions)}"
