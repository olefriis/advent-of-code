lines = File.readlines('10/input').map(&:strip)

# A really poor man's priority queue, since Ruby doesn't have one in the standard library
class PriorityQueue
  def initialize
    @rows = []
    @entries = 0
    @lowest = 0
  end

  def empty? = @entries == 0
  def size = @entries
  
  def push(entry, priority)
    @lowest = [@lowest, priority].min
    @entries += 1
    @rows[priority] ||= []
    @rows[priority] << entry
  end

  def pop
    raise 'Empty' if empty?
    @lowest += 1 until @rows[@lowest] && !@rows[@lowest].empty?
    @entries -= 1
    @rows[@lowest].pop
  end
end

def robot_positions(map)
  robots = []
  0.upto(map.length-1) do |y|
    0.upto(map.first.length-1) do |x|
      robots << [x, y] if map[y][x] == '@'
    end
  end
  robots
end

def solve_robot(map, x, y)
  return 0 if map[y][x] == 'S'
  visited = Set.new([[x, y]])
  edge = [[x, y]]
  i = 0
  until edge.empty?
    i += 1
    new_edge = []
    edge.each do |old_position|
      [[-1, 0], [1, 0], [0, -1], [0, 1]].each do |diff|
        position = [old_position[0] + diff[0], old_position[1] + diff[1]]
        cell = map[position[1]][position[0]]
        next if cell == '#'
        next if visited.include?(position)

        return i if cell == 'S'
        visited << position
        new_edge << position
      end
    end
    edge = new_edge
  end

  raise "No solution for #{x}, #{y}"
end

def move(position, direction, map)
  new_position = [position[0] + direction[0], position[1] + direction[1]]
  return position if map[new_position[1]][new_position[0]] == '#'
  new_position
end

def distance(cache, map, position)
  cached = cache[position]
  return cached if cached
  d = solve_robot(map, position[0], position[1])
  cache[position] = d
  d
end

def serialize(points)
  result = ""
  points.each do |pair|
    result << pair[0].chr
    result << pair[1].chr
  end
  result
end

def deserialize(string)
  result = []
  (string.length / 2).times do |i|
    result << [string[i*2].ord, string[i*2+1].ord]
  end
  result
end

def priority(robots, map, distance_cache, moves_so_far)
  robots.map { distance(distance_cache, map, _1) }.max + moves_so_far
end

def solve_2(map)
  robots = robot_positions(map)

  queue = PriorityQueue.new
  initial = serialize(robots)
  distance_cache = {}
  number_of_instructions = {
    initial => 0
  }
  queue.push([initial, 0], priority(robots, map, distance_cache, 0))
  until queue.empty?
    old_serialized_robot_positions, moves = queue.pop
    old_number_of_instructions = number_of_instructions[old_serialized_robot_positions]
    old_robot_positions = deserialize(old_serialized_robot_positions)
    return old_number_of_instructions if old_robot_positions.all? { map[_1[1]][_1[0]] == 'S' }

    new_number_of_instructions = old_number_of_instructions + 1

    [[-1, 0], [1, 0], [0, -1], [0, 1]].each do |diff|
      robot_positions = old_robot_positions.map { move(_1, diff, map) }
      serialized_robot_positions = serialize(robot_positions)

      next if new_number_of_instructions >= number_of_instructions.fetch(serialized_robot_positions, Float::INFINITY)
      number_of_instructions[serialized_robot_positions] = new_number_of_instructions
      queue.push([serialized_robot_positions, new_number_of_instructions], priority(robot_positions, map, distance_cache, new_number_of_instructions))
    end
  end

  raise "No solution!"
end

def solve_1(map)
  robot_positions(map).map { solve_robot(map, _1[0], _1[1]) }.reduce(&:+)
end

map = []
part_1, part_2 = [], []
lines.each do |line|
  if line.empty?
    part_1 << solve_1(map)
    part_2 << solve_2(map)
    map = []
  else
    map << line.chars
  end
end
part_1 << solve_1(map)
part_2 << solve_2(map)

puts "Part 1: #{part_1.reduce(&:*)}"
puts "Part 2: #{part_2.reduce(&:*)}"
