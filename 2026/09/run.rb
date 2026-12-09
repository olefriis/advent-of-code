lines = File.readlines('09/input').map(&:strip)

PossibleConnections = Struct.new(:left, :right, :up, :down)

$components_to_possible_connections = {
  '#' => PossibleConnections.new(false, false, false, false),
  '.' => PossibleConnections.new(true, true, true, true),
  '|' => PossibleConnections.new(false, false, true, true),
  '-' => PossibleConnections.new(true, true, false, false),
  'F' => PossibleConnections.new(false, true, false, true),
  '7' => PossibleConnections.new(true, false, false, true),
  'L' => PossibleConnections.new(false, true, true, false),
  'J' => PossibleConnections.new(true, false, true, false),
}
$components_to_necessary_connections = $components_to_possible_connections.clone
$components_to_necessary_connections['.'] = PossibleConnections.new(false, false, false, false)

$connections_to_components = {
  PossibleConnections.new(false, false, false, false) => '#',
  PossibleConnections.new(true, true, true, true) => '.',
  PossibleConnections.new(false, false, true, true) => '|',
  PossibleConnections.new(true, true, false, false) => '-',
  PossibleConnections.new(false, true, false, true) => 'F',
  PossibleConnections.new(true, false, false, true) => '7',
  PossibleConnections.new(false, true, true, false) => 'L',
  PossibleConnections.new(true, false, true, false) => 'J',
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

def possible_items(x, y)
  necessary_connections = PossibleConnections.new(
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
  return result if result.count == 1

  possible_connections = PossibleConnections.new(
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

print_map

costs = {
  '|' => 2,
  '-' => 3,
  'F' => 5,
  '7' => 7,
  'L' => 11,
  'J' => 13
}

part_1 = 0
0.upto($map.length - 1) do |y|
  0.upto($map.first.length - 1) do |x|
    c = $map[y][x]
    cost = costs[c]
    next unless cost
    part_1 += cost * (1 + y + x * 1000)
  end
end

puts "Part 1: #{part_1}"
