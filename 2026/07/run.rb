lines = File.readlines('07/input').map(&:strip)

def check_between(item1, item2, item3, positions)
  i1, i2, i3 = positions[item1], positions[item2], positions[item3]
  raise "X doesn't add up" unless i2[0] - i1[0] == i3[0] - i2[0]
  raise "Y doesn't add up" unless i2[1] - i1[1] == i3[1] - i2[1]
end

$distances = Hash.new { |hash, key| hash[key] = {} }

def known_distance?(a, b)
  $distances[a][b] || $distances[b][a]
end

def apply(rule, positions)
  if rule =~ /(.+) is at (.+),(.+)/
    item, x, y = $1, $2.to_i, $3.to_i
    positions[item] = [x, y]
    true
  elsif rule =~ /(.+) is (.+),(.+) from (.+)/
    item, x, y, other_item = $1, $2.to_i, $3.to_i, $4

    $distances[item][other_item] = [x, y]

    other_item_position = positions[other_item]
    item_position = positions[item]
    if other_item_position
      positions[item] = [other_item_position[0] + x, other_item_position[1] + y]
      true
    elsif item_position
      positions[other_item] = [item_position[0] - x, item_position[1] - y]
      true
    else
      false
    end
  elsif rule =~ /(.+) is between (.+) and (.+)/
    item, other_item_1, other_item_2 = $1, $2, $3
    item_position = positions[item]
    other_item_1_position = positions[other_item_1]
    other_item_2_position = positions[other_item_2]
    if other_item_1_position && other_item_2_position
      mid_x = (other_item_1_position[0] + other_item_2_position[0]) / 2
      mid_y = (other_item_1_position[1] + other_item_2_position[1]) / 2
      positions[item] = [mid_x, mid_y]
      check_between(other_item_1, item, other_item_2, positions)
      true
    elsif item_position && other_item_1_position
      diff_x = item_position[0] - other_item_1_position[0]
      diff_y = item_position[1] - other_item_1_position[1]
      positions[other_item_2] = [item_position[0] + diff_x, item_position[1] + diff_y]
      check_between(other_item_1, item, other_item_2, positions)
      true
    elsif item_position && other_item_2_position
      diff_x = item_position[0] - other_item_2_position[0]
      diff_y = item_position[1] - other_item_2_position[1]
      positions[other_item_1] = [item_position[0] + diff_x, item_position[1] + diff_y]
      check_between(other_item_1, item, other_item_2, positions)
      true
    elsif item_position || other_item_1_position || other_item_2_position
      if known_distance?(item, other_item_1) || known_distance?(item, other_item_2) || known_distance?(other_item_1, other_item_2)
        raise "Yay!"
      end
      false
    elsif other_item_1_position && ($distances[item][other_item] || $distances[other_item][item])
    else
      false
    end
  else
    raise "Invalid rule: #{rule}"
  end
end

positions = {}
rules = lines
until positions['SHOVEL'] #&& positions['X']
  puts "Still #{rules.length} instructions left. #{$distances.length} distances"
  rules = rules.reject do |rule|
    apply(rule, positions)
  end
end

puts "Part 1: #{positions['SHOVEL'].join(',')}"
puts "Part 2: #{positions['X'].join(',')}"
