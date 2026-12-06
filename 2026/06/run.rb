lines = File.readlines('06/input').map(&:strip)

light_connections = {}
lines.each do |line|
  light, connections = line.split("-")
  connected_lights = connections.split(",")
  light_connections[light] ||= []
  connected_lights.each do |connected_light|
    light_connections[light] << connected_light unless light_connections[light].include?(connected_light)
  end

  connected_lights.each do |connected_light|
    light_connections[connected_light] ||= []
    light_connections[connected_light] << light unless light_connections[connected_light].include?(light)
  end
end

# Start with one of the corners
node = light_connections.select { |light, connections| connections.size == 2 }.keys.first
column = [node]
visited = Set.new([node])
loop do
  # The next node with the fewest connections that hasn't been visited yet
  next_node = light_connections[node]
    .reject { |n| visited.include?(n) }
    .min_by { |n| light_connections[n].size }
  column << next_node
  visited << next_node

  if light_connections[next_node].size == 2
    # We've reached another corner
    break
  end
  node = next_node
end
side_length = column.length

map = [column]
(side_length - 1).times do
  # First node is the single node that the top node in the previous column is
  # connected to
  top_node = light_connections[column.first]
      .reject { |n| visited.include?(n) }
  raise "More than one possible top node" if top_node.length > 1
  top_node = top_node.first
  visited << top_node

  new_column = [top_node]
  # Now assemble the rest of the column
  1.upto(side_length - 1) do |y|
    node_above = new_column[y-1]
    node_to_the_left = column[y]
    next_node = (light_connections[node_above] & light_connections[node_to_the_left])
      .reject { |n| visited.include?(n) }
    raise "More than one possibility." if next_node.length > 1
    next_node = next_node.first
    new_column << next_node
    visited << next_node
  end
  column = new_column
  map << column
end

puts "Part 1: #{map[side_length / 2][side_length / 2]}"

def position_of_light(light, map)
  map.each_with_index do |column, x|
    column.each_with_index do |node, y|
      return [x, y] if light == node
    end
  end
  raise "Did not find light #{light}"
end

def solve_2(map)
  p1 = position_of_light('1', map)
  p2 = position_of_light('2', map)
  p3 = position_of_light('3', map)
  correct_orientation = p2[0] - p1[0] == 29 - 47 && p3[0] - p1[0] == 56 - 47 &&
    p2[1] - p1[1] == 59 - 30 && p3[1] - p1[1] == 35 - 30
  return unless correct_orientation

  p1 = position_of_light('1', map)
  offset_x, offset_y = p1[0] - 47, p1[1] - 30
  p2026 = position_of_light('2026', map)
  puts "Part 2: #{p2026[0] - offset_x},#{p2026[1] - offset_y}"
end

4.times do
  solve_2(map)
  solve_2(map.reverse)

  # Rotate
  map = map.transpose.map(&:reverse)
end
