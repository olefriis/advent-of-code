lines = File.readlines('11/input').map(&:strip)

part_1 = eval("acc = 2026\n" + lines.join("\n"))
puts "Part 1: #{part_1}"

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
  result << current unless result.last == current
  result
end

def greater_than(interval, number)
  return interval if interval[0] > number
  return nil if interval[1] <= number

  [number+1, interval[1]]
end

def less_than(interval, number)
  return interval if interval[1] < number
  return nil if interval[0] >= number

  [interval[0], number - 1]
end

intervals = [[2026, 2026]]
lines.reverse.each do |line|
  tokens = line.split
  raise "Invalid line" unless tokens[0..1] == ['acc', '=']

  intervals = intervals.flat_map do |interval|
    new_intervals = []

    # Anything _not_ matching the "if" just passes through
    passing_through = nil
    if tokens[5] == 'if'
      number = tokens[8].to_i
      if tokens[7] == '<'
        # Preserve all points >= the value
        passing_through = greater_than(interval, number - 1)
      elsif tokens[7] == '>'
        # Preserve all points <= value
        passing_through = less_than(interval, number + 1)
      else
        raise "Invalid comparator"
      end
    end
    new_intervals << passing_through if passing_through

    shifted_interval = nil
    if tokens[2] == 'acc'
      number = tokens[4].to_i
      if tokens[3] == '-'
        shifted_interval = interval.map { _1 + number}
      elsif tokens[3] == '+'
        shifted_interval = interval.map { _1 - number}
      else
        raise "Invalid operator"
      end
    elsif tokens[4] == 'acc'
      number = tokens[2].to_i
      if tokens[3] == '-'
        shifted_interval = interval.map { number - _1 }.reverse
      elsif tokens[3] == '+'
        shifted_interval = interval.map { _1 - number }
      else
        raise "Invalid operator"
      end
    else
      raise "Invalid line"
    end

    # But the shifted interval is only valid if it isn't ruled out by the if
    if tokens[5] == 'if'
      number = tokens[8].to_i
      if tokens[7] == '<'
        shifted_interval = less_than(shifted_interval, number)
      elsif tokens[7] == '>'
        shifted_interval = greater_than(shifted_interval, number)
      else
        raise "Invalid comparator"
      end
    end
    new_intervals << shifted_interval if shifted_interval

    new_intervals
  end

  intervals = merged(intervals)
end

puts "Part 2: #{intervals.map { _1[1] - _1[0] + 1 }.sum}"
