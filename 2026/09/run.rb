lines = File.readlines('09/input').map(&:strip)

Connections = Struct.new(:left, :right, :up, :down)

$components_to_possible_connections = {
  '#' => Connections.new(false, false, false, false),
  '.' => Connections.new(true, true, true, true),
  '|' => Connections.new(false, false, true, true),
  '-' => Connections.new(true, true, false, false),
  'F' => Connections.new(false, true, false, true),
  '7' => Connections.new(true, false, false, true),
  'L' => Connections.new(false, true, true, false),
  'J' => Connections.new(true, false, true, false),
}
$components_to_necessary_connections = $components_to_possible_connections.clone
$components_to_necessary_connections['.'] = Connections.new(false, false, false, false)

$connections_to_components = {
  Connections.new(false, false, false, false) => '#',
  Connections.new(true, true, true, true) => '.',
  Connections.new(false, false, true, true) => '|',
  Connections.new(true, true, false, false) => '-',
  Connections.new(false, true, false, true) => 'F',
  Connections.new(true, false, false, true) => '7',
  Connections.new(false, true, true, false) => 'L',
  Connections.new(true, false, true, false) => 'J',
}

$map = lines.map(&:chars)

def right_connection(connecton_type, x, y) = x < $map.first.length - 1 && connecton_type[$map[y][x+1]].left
def left_connection(connecton_type, x, y) = x > 0 && connecton_type[$map[y][x-1]].right
def up_connection(connecton_type, x, y) = y > 0 && connecton_type[$map[y-1][x]].down
def down_connection(connecton_type, x, y) = y < $map.length - 1 && connecton_type[$map[y+1][x]].up

def possible_right_connection(x, y) = right_connection($components_to_possible_connections, x, y)
def possible_left_connection(x, y) = left_connection($components_to_possible_connections, x, y)
def possible_up_connection(x, y) = up_connection($components_to_possible_connections, x, y)
def possible_down_connection(x, y) = down_connection($components_to_possible_connections, x, y)

def necessary_right_connection(x, y) = right_connection($components_to_necessary_connections, x, y)
def necessary_left_connection(x, y) = left_connection($components_to_necessary_connections, x, y)
def necessary_up_connection(x, y) = up_connection($components_to_necessary_connections, x, y)
def necessary_down_connection(x, y) = down_connection($components_to_necessary_connections, x, y)

def matches?(component, possible_connections)
  return false if component.left && !possible_connections.left
  return false if component.right && !possible_connections.right
  return false if component.up && !possible_connections.up
  return false if component.down && !possible_connections.down
  true
end

def possible_items(x, y, debug: false)
  necessary_connections = Connections.new(
    necessary_left_connection(x, y),
    necessary_right_connection(x, y),
    necessary_up_connection(x, y),
    necessary_down_connection(x, y)
  )
  result = []
  $components_to_necessary_connections.each do |component, connection|
    next if component == '#' # Ugh!
    next if component == '.' # Ugh!
    result << component if matches?(connection, necessary_connections)
  end
  raise "More than one necessary connection: #result" if result.count > 1
  puts "Necessary connections: #{result}" if debug
  return result if result.count == 1

  possible_connections = Connections.new(
    possible_left_connection(x, y),
    possible_right_connection(x, y),
    possible_up_connection(x, y),
    possible_down_connection(x, y)
  )
  $components_to_possible_connections.each do |component, connection|
    next if component == '#' # Ugh!
    next if component == '.' # Ugh!
    result << component if matches?(connection, possible_connections)
  end
  puts "Possible connections: #{result} - #{possible_connections}" if debug
  result
end

def print_map
  0.upto($map.length-1) do |y|
    puts $map[y].join
  end
end

changed = true
while changed
  changed = false
  0.upto($map.length - 1) do |y|
    0.upto($map.first.length - 1) do |x|
      next unless $map[y][x] == '.'
      possibilities = possible_items(x, y)
      next unless possibilities.length == 1
      $map[y][x] = possibilities.first
      changed = true
    end
  end
end

part_1 = 0
def calculate_cost
  costs = { '|' => 2, '-' => 3, 'F' => 5, '7' => 7, 'L' => 11, 'J' => 13 }
  result = 0
  0.upto($map.length - 1) do |y|
    0.upto($map.first.length - 1) do |x|
      c = $map[y][x]
      result += (costs[c] || 0) * (1 + y + x * 1000)
    end
  end
  result
end

puts "Part 1: #{calculate_cost}"

def check_solution
  0.upto($map.length-1) do |y|
    0.upto($map.first.length-1) do |x|
      return false if $map[y][x] == '.'
    end
  end

  #print_map
  puts "Part 2: #{calculate_cost}"
  exit
end

def other_end_of_path(x, y, from_x, from_y)
  while (component = $map[y][x]) != '.' do
    raise "Hit a wall!" if component == '#'
    connections = $components_to_possible_connections[component]
    next_positions = []
    next_positions << [x-1, y  ] if connections.left
    next_positions << [x+1, y  ] if connections.right
    next_positions << [x  , y-1] if connections.up
    next_positions << [x  , y+1] if connections.down
    raise "Not possible: No end points to where we came from" unless next_positions.include?([from_x, from_y])
    raise "More than two next positions" if next_positions.length != 2

    next_position = (next_positions - [[from_x, from_y]]).first
    from_x, from_y = x, y
    x, y = next_position[0], next_position[1]
  end

  [x, y]
end

changed = true
while changed
  changed = false
  0.upto($map.length - 1) do |y|
    0.upto($map.first.length - 1) do |x|
      next unless $map[y][x] == '.'
      possibilities = possible_items(x, y)

      # New rule: If one of our sides point to us, follow that wire to the end.
      # If that path ends up at another neighboring field, we know that we
      # should NOT go to that, since that will create a closed "sub loop".
      other_ends = []
      if x > 0 && ['-', 'F', 'L'].include?($map[y][x-1])
        other_ends << other_end_of_path(x-1, y, x, y)
      elsif x < $map.first.length - 1 && ['-', '7', 'J'].include?($map[y][x+1])
        other_ends << other_end_of_path(x+1, y, x, y)
      elsif y > 0 && ['|', '7', 'F'].include?($map[y-1][x])
        other_ends << other_end_of_path(x, y-1, x, y)
      elsif y < $map.length - 1 && ['|', 'J', 'L'].include?($map[y+1][x])
        other_ends << other_end_of_path(x, y+1, x, y)
      end
      other_ends.each do |other_end|
        possibilities = possibilities.select do |possibility|
          if other_end == [x-1, y]
            # The other end is to the left, so we cannot extend to the left
            !['-', 'J', '7'].include?(possibility)
          elsif other_end == [x+1, y]
            # The other end is to the right, so we cannot extend to the right
            !['-', 'L', 'F'].include?(possibility)
          elsif other_end == [x, y-1]
            # The other end is above...
            !['|', 'L', 'J'].include?(possibility)
          elsif other_end == [x, y+1]
            # It's below...
            !['|', 'F', '7'].include?(possibility)
          else
            # The other end is too far away, so we don't have anything intelligent to say about it.
            # Keep the possibility open.
            true
          end
        end
      end

      next unless possibilities.length == 1
      $map[y][x] = possibilities.first
      changed = true
    end
  end
end

puts "Part 2: #{calculate_cost}"
