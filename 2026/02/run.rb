lines = File.readlines('02/input').map(&:strip)

def solve(instructions)
  waypoint_sequence = "roygbv".chars
  position, color = 0, "r"
  instructions.each do |next_color|
    current_index_in_sequence = waypoint_sequence.index(color)
    next_index_in_sequence = waypoint_sequence.index(next_color)
    distance = next_index_in_sequence - current_index_in_sequence
    position += (distance - 1) % waypoint_sequence.length + 1
    color = next_color
  end
  position
end

instructions = lines.first.chars
puts "Part 1: #{solve(instructions)}"

sorted_instructions = instructions.sort_by { |c| "rvbgyo".chars.index(c) }
puts "Part 2: #{solve(sorted_instructions)}"

# If the input contains all colors, we can calculate the result quickly:
# As long as we stay with the same color, we can move 6 positions. Every time
# we change color, we can move only 5 positions. This happens 5 times, since
# we have 6 different colors and therefore change color 5 times.
puts "Part 2, but clever: #{instructions.length * 6 - 5}"
