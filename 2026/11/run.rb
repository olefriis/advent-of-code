lines = File.readlines('11/input').map(&:strip)

def number_of_intervals(numbers)
  sorted = numbers.sort
  result = 1
  0.upto(numbers.length - 2) do |i|
    result += 1 if sorted[i+1] > sorted[i] + 1
  end
  result
end

def numbers_in_intervals(intervals)
  intervals.map { _1[1] - _1[0] + 1 }.sum
end

def merged(intervals)
  sorted = intervals.map { _1.sort }.sort_by(&:first)
  current = sorted.first
  result = []
  sorted[1..-1].each do |interval|
    if interval[0] > current[1] + 1
      # New interval
      result << current
      current = interval
    else
      # Merge into current interval
      current[1] = [current[1], interval[1]].max
    end
  end
  result << current unless result.include?(current)
  result
end

def greater_than(interval, number)
  if interval[0] > number
    interval
  elsif interval[1] <= number
    nil
  else
    [number+1, interval[1]]
  end
end
raise "greater_than" unless greater_than([4, 7], 3) == [4, 7]
raise "greater_than" unless greater_than([4, 7], 4) == [5, 7]
raise "greater_than" unless greater_than([4, 7], 5) == [6, 7]
raise "greater_than" unless greater_than([4, 7], 6) == [7, 7]
raise "greater_than" unless greater_than([4, 7], 7) == nil

def less_than(interval, number)
  if interval[1] < number
    interval
  elsif interval[0] >= number
    nil
  else
    [interval[0], number - 1]
  end
end
raise "less_than" unless less_than([4, 7], 3) == nil
raise "less_than" unless less_than([4, 7], 4) == nil
raise "less_than" unless less_than([4, 7], 5) == [4, 4]
raise "less_than" unless less_than([4, 7], 6) == [4, 5]
raise "less_than" unless less_than([4, 7], 7) == [4, 6]
raise "less_than" unless less_than([4, 7], 8) == [4, 7]
raise "less_than" unless less_than([4, 7], 9) == [4, 7]

def greater_than_or_equal(interval, number)
  if interval[0] >= number
    interval
  elsif interval[1] < number
    nil
  else
    [number, interval[1]]
  end
end
raise "greater_than_or_equal" unless greater_than_or_equal([4, 7], 3) == [4, 7]
raise "greater_than_or_equal" unless greater_than_or_equal([4, 7], 4) == [4, 7]
raise "greater_than_or_equal" unless greater_than_or_equal([4, 7], 5) == [5, 7]
raise "greater_than_or_equal" unless greater_than_or_equal([4, 7], 6) == [6, 7]
raise "greater_than_or_equal" unless greater_than_or_equal([4, 7], 7) == [7, 7]
raise "greater_than_or_equal" unless greater_than_or_equal([4, 7], 8) == nil

def less_than_or_equal(interval, number)
  if interval[1] <= number
    interval
  elsif interval[0] > number
    nil
  else
    [interval[0], number]
  end
end
raise "less_than_or_equal" unless less_than_or_equal([4, 7], 3) == nil
raise "less_than_or_equal" unless less_than_or_equal([4, 7], 4) == [4, 4]
raise "less_than_or_equal" unless less_than_or_equal([4, 7], 5) == [4, 5]
raise "less_than_or_equal" unless less_than_or_equal([4, 7], 6) == [4, 6]
raise "less_than_or_equal" unless less_than_or_equal([4, 7], 7) == [4, 7]
raise "less_than_or_equal" unless less_than_or_equal([4, 7], 8) == [4, 7]
raise "less_than_or_equal" unless less_than_or_equal([4, 7], 9) == [4, 7]

intervals = [[2026, 2026]]
#lines[7..-1].reverse.each do |line|
lines.reverse.each_with_index do |line, index|
  tokens = line.split
  raise "Invalid line" unless tokens[0..1] == ['acc', '=']
  #puts "Points: #{points}"
  puts "#{index} Tokens: #{tokens}"
  puts "Number of points: #{numbers_in_intervals(intervals)}"
  puts "Number of intervals: #{intervals.length}"

  intervals = intervals.flat_map do |interval|
    new_intervals = []

    # Anything ruled out by the "if" just passes through
    if tokens[5] == 'if'
      #puts "We have an if"
      number = tokens[8].to_i
      if tokens[7] == '<'
        # Preserve all points >= the value
        i = greater_than_or_equal(interval, number)
        new_intervals << i if i
        #new_points << point if point >= number
      elsif tokens[7] == '>'
        # Preserve all points <= value
        i = less_than_or_equal(interval, number)
        new_intervals << i if i
        #new_points << point if point <= number
      else
        raise "Invalid comparator"
      end
    end

    shifted_interval = nil
    if tokens[2] == 'acc'
      # acc = acc + number
      # acc = acc - number
      number = tokens[4].to_i
      if tokens[3] == '-'
        shifted_interval = interval.map { _1 + number}
        #calculated_number = point + number
      elsif tokens[3] == '+'
        shifted_interval = interval.map { _1 - number}
        #calculated_number = point - number
      else
        raise "Invalid operator"
      end
    elsif tokens[4] == 'acc'
      # acc = number + acc
      # acc = number - acc
      number = tokens[2].to_i
      if tokens[3] == '-'
        shifted_interval = interval.map { number - _1 }.sort
        #calculated_number = number - point
      elsif tokens[3] == '+'
        shifted_interval = interval.map { _1 - number }
        #calculated_number = point - number
      else
        raise "Invalid operator"
      end
    else
      raise "Invalid line"
    end
    #puts "Calculated number: #{calculated_number}"

    # But the shifted interval is only valid if it isn't ruled out by the if
    if tokens[5] == 'if'
      number = tokens[8].to_i
      if tokens[7] == '<'
        shifted_interval = less_than(shifted_interval, number)
        #new_points << calculated_number if calculated_number < number
      elsif tokens[7] == '>'
        shifted_interval = greater_than(shifted_interval, number)
        #new_points << calculated_number if calculated_number > number
      else
        raise "Invalid comparator"
      end
    end
    new_intervals << shifted_interval if shifted_interval
    new_intervals
  end

  intervals = merged(intervals)
end

puts "Intervals: #{intervals.uniq.sort}"
puts "Part 2: #{numbers_in_intervals(intervals)}"