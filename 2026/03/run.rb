lines = File.readlines('03/input').map(&:strip)

trees = Set.new
lines.each_with_index do |line, y|
  line.chars.each_with_index do |char, x|
    trees << [x, y] if char == '#'
  end
end

def is_regular_square?(trees, x1, y1, x2, y2)
  return false unless trees.include?([x1, y1]) && trees.include?([x2, y2])
  return false unless trees.include?([x1, y2]) && trees.include?([x2, y1])
  (x2 - x1) == (y2 - y1)
end

def is_rotated_square?(trees, x1, y1, x2, y2)
  return false unless trees.include?([x1, y1]) && trees.include?([x2, y2])
  diff_x = x2 - x1
  diff_y = y2 - y1

  x3, y3 = x1 - diff_y, y1 + diff_x
  x4, y4 = x2 - diff_y, y2 + diff_x
  trees.include?([x3, y3]) && trees.include?([x4, y4])
end

max_x, max_y = lines.first.length - 1, lines.length - 1
part_1, part_2 = 0, 0
0.upto(max_x) do |x|
  0.upto(max_y) do |y|
    next unless trees.include?([x, y])

    (x+1).upto(max_x) do |x2|
      (y).upto(max_y) do |y2|
        next unless trees.include?([x2, y2])

        part_1 += 1 if is_regular_square?(trees, x, y, x2, y2)
        part_2 += 1 if is_rotated_square?(trees, x, y, x2, y2)
      end
    end
  end
end

puts "Part 1: #{part_1}"
puts "Part 2: #{part_2}"
