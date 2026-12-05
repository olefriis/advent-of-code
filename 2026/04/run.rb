lines = File.readlines('04/input').map(&:strip)

def works?(barcode, prefix)
  0.upto(barcode.length - 1) do |i|
    barcode_char, prefix_char = barcode[i], prefix[i % prefix.length]
    if barcode_char == '?'
      # No problem, the prefix can be anything
    elsif prefix_char == '?'
      # The value of the prefix '?' is now determined, so "pin" it!
      prefix[i % prefix.length] = barcode_char
    elsif barcode_char != prefix_char
      return false
    end
  end
  true
end

def solve(barcode)
  0.upto(barcode.length - 1).find { works?(barcode, barcode[0.._1]) } + 1
end

puts "Part 1: #{lines.sum { solve(_1) }}"
puts "Part 2: #{solve(lines.join)}"
