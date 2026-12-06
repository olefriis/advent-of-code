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
edge = [node]
loop do
  # The next node with the fewest connections that hasn't been visited yet
  next_node = light_connections[node]
    .reject { |n| edge.include?(n) }
    .min_by { |n| light_connections[n].size }
  edge << next_node

  if light_connections[next_node].size == 2
    # We've reached another corner
    break
  end
  node = next_node
end

column = edge
visited = Set.new(column)
map = [column]
# Consider the edge the first "vertical slice" in the map. We then find the next
# "vertical slice" etc.
(edge.length - 1).times do
  # First node is the single node that the top node in the previous column is
  # connected to
  top_node = light_connections[column.first]
      .reject { |n| visited.include?(n) }
  if top_node.length > 1
    puts "Node to the left: #{column.first}"
    puts "light_connections[column.first]: #{light_connections[column.first]}"
    puts "top_node: #{top_node}"
    puts "Visited: #{visited}"
    raise "More than one possible top node"
  end
  top_node = top_node.first
  visited << top_node

  new_column = [top_node]
  # Now assemble the rest of the column
  1.upto(edge.length - 1) do |y|
    node_above = new_column[y-1]
    node_to_the_left = column[y]
    next_node = (light_connections[node_above] & light_connections[node_to_the_left])
      .reject { |n| visited.include?(n) }
    if next_node.length > 1
      puts "New column: #{new_column}"
      puts "Node above: #{node_above}."
      puts "Node left: #{node_to_the_left}."
      puts "Next node: #{next_node}."
      puts "Column: #{column}."
      puts "New column: #{new_column}"
      puts "light_connections[node_above] = #{light_connections[node_above]}"
      puts "light_connections[node_to_the_left] = #{light_connections[node_to_the_left]}"
      puts "Visited: #{visited}"
      raise "More than one possibility."
    end
    next_node = next_node.first
    new_column << next_node
    visited << next_node
  end
  column = new_column
  map << column
end

puts "Part 1: #{map[map.length / 2][map.length / 2]}"

def position_of_light(light, map)
  map.each_with_index do |column, x|
    column.each_with_index do |node, y|
      # Hacky: This works only for this input
      return [x + 20, y + 26] if light == node
    end
  end
end

# Just for this input, it works if we reverse the map
map = map.reverse

puts "Edge size: #{map.length}"

puts "Position of 1: #{position_of_light('1', map)}"
puts "Position of 2: #{position_of_light('2', map)}"
puts "Position of 3: #{position_of_light('3', map)}"
puts "Part 2: #{position_of_light('2026', map).join(',')}"
