lines = File.readlines('01/input').map(&:strip)

occurrences = lines.map(&:to_i).tally
ordered_by_occurrences = occurrences.sort_by { |_, count| count }.map(&:first)

part_1 = ordered_by_occurrences.last(3).reduce(&:*)
puts "Part 1: #{part_1}"

part_2 = ordered_by_occurrences.first(3).reduce(&:*)
puts "Part 2: #{part_2}"
