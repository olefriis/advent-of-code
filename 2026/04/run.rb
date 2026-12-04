lines = File.readlines('04/input').map(&:strip)

$all_colors = "roygbv".chars

def works?(barcode, prefix, slots)
  0.upto(barcode.length - 1) do |i|
    char = barcode[i]
    if char != '?'
      slot = slots[i % slots.length]
      if slot
        return false unless slot.include?(char)
        # Pin this for future checks
        slots[i % slots.length] = [char]
      else
        return false unless char == prefix[i % prefix.length]
      end
    end
  end
  true
end

def solve(barcode)
  0.upto(barcode.length - 1) do |i|
    prefix = barcode[0..i]
    slots = []
    0.upto(prefix.length - 1) do |j|
      if prefix[j] == '?'
        slots << $all_colors
      else
        slots << nil
      end
    end
    return i + 1 if works?(barcode, prefix, slots)
  end
end

part_1 = 0
lines.each do |line|
  r = solve(line)
  part_1 += r
end

puts "Part 1: #{part_1}"
puts "Part 2: #{solve(lines.join)}"
