lines = File.readlines('05/input').map(&:strip)
buttons = lines[0].split(' ').map { |button| button[1..-2] }

class Machine
  def initialize(octal: false, value: 0)
    @octal = octal
    @value = value
  end

  def copy
    Machine.new(octal: @octal, value: @value)
  end

  def value
    @displayed_value.to_i(@octal ? 8 : 10)
  end

  def push(button)
    if button.start_with?('*')
      @value *= button[1..].to_i
    elsif button.start_with?('/')
      @value /= button[1..].to_i
    elsif button == 'oct'
      @value = displayed_value.to_i.to_s(8).to_i
    elsif button == 'bksp'
      @value = displayed_value[0..-2].to_i
    elsif button.include?('->')
      a, b = button.split('->')
      @value = displayed_value.gsub(a, b).to_i
    elsif ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'].include?(button)
      @value = 10 * @value + button.to_i
    else
      raise "Unknown button: #{button}"
    end

    displayed_value
  end

  def displayed_value
    @value.to_s
  end
end

possible_values = Set.new
machine = Machine.new

possible_values << machine.displayed_value

buttons.each do |button|
  machine_1 = machine.copy
  value_1 = machine_1.push(button)
  possible_values << value_1

  buttons.each do |other_button|
    machine_2 = machine_1.copy
    value_2 = machine_2.push(other_button)
    possible_values << value_2
    if value_2 == '91'
      puts "Found 91 with buttons: #{button}, #{other_button}, #{third_button}"
    end

    buttons.each do |third_button|
      machine_3 = machine_2.copy
      value_3 = machine_3.push(third_button)
      possible_values << value_3
      if value_3 == '91'
        puts "Found 91 with buttons: #{button}, #{other_button}, #{third_button}"
      end
    end
  end
end

puts "Part 1: #{possible_values.map(&:to_i).reduce(&:+)}"

possible_numbers = Set.new
possible_numbers << '0'
new_numbers = true
while new_numbers
  new_numbers = false
  new_possible_numbers = Set.new
  possible_numbers.each do |value|
    new_possible_numbers << value
    buttons.each do |button|
      machine = Machine.new(value: value.to_i)
      new_value = machine.push(button)
      if new_value.length > 4 || possible_numbers.include?(new_value)
        # We already got this, or it's too big. Skip.
      else
        new_numbers = true
        new_possible_numbers << new_value
      end
    end
  end

  possible_numbers = new_possible_numbers
end

puts "Part 2: #{possible_numbers.map(&:to_i).reduce(&:+)}"