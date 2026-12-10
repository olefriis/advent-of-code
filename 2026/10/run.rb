lines = File.readlines('10/input').map(&:strip)

def solve_robot(map, x, y)
  puts "Solving for robot at #{x},#{y}"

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
        next if ['#', '@'].include?(cell)
        next if visited.include?(position)

        if cell == 'S'
          puts "Got there in #{i} steps"
          return i
        end
        visited << position
        new_edge << position
      end
    end
    edge = new_edge
  end

  raise "No solution!"
end

def solve(map)
  puts "Solving:"
  map.each do |line|
    puts line.join
  end

  robots = []
  0.upto(map.length-1) do |y|
    0.upto(map.first.length-1) do |x|
      robots << [x, y] if map[y][x] == '@'
    end
  end
  puts "Robots: #{robots}"

  robots.map { solve_robot(map, _1[0], _1[1]) }.reduce(&:+)
end

map = []
part_1 = []
lines.each do |line|
  if line.empty?
    part_1 << solve(map)
    map = []
  else
    map << line.chars
  end
end
part_1 << solve(map)

puts "Part 1: #{part_1.reduce(&:*)}"
