lines = File.readlines('10/input').map(&:strip)

# Too high:
# Part 2: [26, 30, 35, 56, 468]
# Part 2: 715478400

# Correct part 2 test output: 11424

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

def solve_2(map)
  robots = robot_positions(map)
  puts "Solving for robots: #{robots}"
  distance_cache = {}

  visited = Set.new([robots])
  edge = [robots]
  i = 0
  until edge.empty?
    puts "Edge size: #{edge.size} Visited: #{visited.size}"
    i += 1
    new_edge = []
    edge.each do |old_robot_positions|
      old_distances = old_robot_positions.sum { distance(distance_cache, map, _1) }

      [[-1, 0], [1, 0], [0, -1], [0, 1]].each do |diff|
        robot_positions = old_robot_positions.map { move(_1, diff, map) }
        new_distances = robot_positions.sum { distance(distance_cache, map, _1) }
        next if visited.include?(robot_positions)
        if new_distances > old_distances + robots.count / 2
          #puts 'Pruning'
          next
        end

        all_done = robot_positions.all? { map[_1[1]][_1[0]] == 'S' }
        return i if all_done
        visited << robot_positions
        new_edge << robot_positions
      end
    end
    edge = new_edge
  end

  raise "No solution!"
end

def solve_1(map)
  robot_positions(map).map { solve_robot(map, _1[0], _1[1]) }.reduce(&:+)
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

map = []
#part_1 = []
part_2 = []
lines.each do |line|
  if line.empty?
    #part_1 << solve_1(map)
    part_2 << solve_2(map)
    map = []
  else
    map << line.chars
  end
end
#part_1 << solve_1(map)
part_2 << solve_2(map)

#puts "Part 1: #{part_1.reduce(&:*)}"
puts "Part 2: #{part_2}"
puts "Part 2: #{part_2.reduce(&:*)}"
