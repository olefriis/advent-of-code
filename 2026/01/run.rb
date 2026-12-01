lines = File.readlines('01/input').map(&:strip)

ids = lines.map { |line| line.to_i }
occurrences = Hash.new(0)
ids.each do |id|
  occurrences[id] += 1
end

part_1 = occurrences.sort_by { |_, count| -count }.first(3).map(&:first).map(&:to_i).reduce(&:*)
puts "Part 1: #{part_1}"

part_2 = occurrences.sort_by { |_, count| count }.first(3).map(&:first).map(&:to_i).reduce(&:*)
puts "Part 2: #{part_2}"