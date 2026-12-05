lines = File.readlines('05/input').map(&:strip)
buttons = lines[0].split(' ').map { |button| button[1..-2] }

def process(button, current_value)
  if button.start_with?('*')
    current_value * button[1..].to_i
  elsif button.start_with?('/')
    current_value / button[1..].to_i
  elsif button == 'oct'
    current_value.to_s(8).to_i
  elsif button == 'bksp'
    current_value.to_s[0..-2].to_i
  elsif button.include?('->')
    a, b = button.split('->')
    current_value.to_s.gsub(a, b).to_i
  elsif ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'].include?(button)
    10 * current_value + button.to_i
  else
    raise "Unknown button: #{button}"
  end
end

part_1 = Set.new([0])
buttons.each do |button_1|
  current_value_1 = process(button_1, 0)
  part_1 << current_value_1

  buttons.each do |button_2|
    current_value_2 = process(button_2, current_value_1)
    part_1 << current_value_2

    buttons.each do |button_3|
      current_value_3 = process(button_3, current_value_2)
      part_1 << current_value_3
    end
  end
end
puts "Part 1: #{part_1.reduce(&:+)}"

part_2 = Set.new([0])
loop do
  new_part_2 = Set.new
  part_2.each do |value|
    new_part_2 << value
    buttons.each do |button|
      new_value = process(button, value)
      new_part_2 << new_value if new_value < 10000 && !part_2.include?(new_value)
    end
  end

  break if part_2.size == new_part_2.size
  part_2 = new_part_2
end
puts "Part 2: #{part_2.reduce(&:+)}"
