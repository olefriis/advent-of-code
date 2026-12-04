lines = File.readlines('04/input').map(&:strip)

$all_colors = "roygbv".chars

def works?(barcode, colors)
  0.upto(barcode.length - 1) do |i|
    return false unless barcode[i] == colors[i % colors.length]
  end
  true
end

def solve(barcode)
  1.upto(barcode.length) do |i|
    prefix = barcode[0...i]
    return i if works?(barcode, prefix)
  end

  raise "No solution for #{barcode}"
end

def solve_with_missing_parts(barcode)
  index_of_question_mark = barcode.index('?')
  return solve(barcode) if index_of_question_mark.nil?

  minimum_solution = nil
  $all_colors.each do |color|
    barcode[index_of_question_mark] = color
    result = solve_with_missing_parts(barcode)
    minimum_solution ||= result
    minimum_solution = [minimum_solution, result].min
  end
  barcode[index_of_question_mark] = '?'

  minimum_solution
end

part_1 = 0
lines.each do |line|
  r = solve_with_missing_parts(line)
  puts "#{line} => #{r}"
  part_1 += r
end

puts "Part 1: #{part_1}"
