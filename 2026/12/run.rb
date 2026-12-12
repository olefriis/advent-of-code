lines = File.readlines('12/input').map(&:strip)

# Ruby doesn't have a MinHeap in the standard library...
class MinHeap
  def initialize
    @heap = []
  end

  def push(value)
    @heap << value
    bubble_up(@heap.size - 1)
    self
  end

  def peek
    @heap.first
  end

  def pop
    return nil if @heap.empty?
    return @heap.pop if @heap.size == 1

    top = @heap[0]
    @heap[0] = @heap.pop
    bubble_down(0)
    top
  end

  def empty?
    @heap.empty?
  end

  private

  def bubble_up(index)
    while index > 0
      parent = (index - 1) / 2
      break if (@heap[parent] <=> @heap[index]) <= 0

      @heap[parent], @heap[index] = @heap[index], @heap[parent]
      index = parent
    end
  end

  def bubble_down(index)
    size = @heap.size
    loop do
      smallest = index
      left = 2 * index + 1
      right = 2 * index + 2

      smallest = left if left < size && (@heap[left] <=> @heap[smallest]) == -1
      smallest = right if right < size && (@heap[right] <=> @heap[smallest]) == -1
      break if smallest == index

      @heap[index], @heap[smallest] = @heap[smallest], @heap[index]
      index = smallest
    end
  end
end

rooms = {}
chunks = []
current_chunk = []
lines.each do |line|
  if line.empty?
    chunks << current_chunk unless current_chunk.empty?
    current_chunk = []
  else
    current_chunk << line
  end
end
chunks << current_chunk

0.upto(chunks.length / 3 - 1) do |i|
  name, recursive, mundane = chunks[i*3], chunks[i*3 + 1], chunks[i*3 + 2]
  raise "Invalid name: #{name}" unless name[0] =~ /Room "(.*)":/
  rooms[$1] = [recursive, mundane]
end

def shortest_edge_connections(connections, edge_length)
  result = {}

  connections.keys.each do |start|
    next unless start[0] == 0 || start[0] == edge_length - 1 || start[1] == 0 || start[1] == edge_length - 1

    heap = MinHeap.new
    distances = { start => 0 }
    heap.push([0, start])

    until heap.empty?
      priority, position = heap.pop
      distance = distances[position]

      raise "Mismatch between priority and distance" if priority != distance # Can this happen?

      (connections[position] || []).each do |new_position, additional_distance|
        new_distance = distance + additional_distance

        if new_distance < distances.fetch(new_position, Float::INFINITY)
          distances[new_position] = new_distance
          heap.push([new_distance, new_position])
        end
      end
    end

    distances.each do |target, distance|
      next unless target[0] == 0 || target[0] == edge_length - 1 || target[1] == 0 || target[1] == edge_length - 1
      next if target == start

      result[start] ||= []
      result[start] << [target, distance]
    end
  end

  result
end

connections_on_levels = []
connections_on_levels[0] = {}
# First, feed in the shortest edge paths for the mundane cases
rooms.each do |name, content|
  mundane = content.last
  connections = {}
  0.upto(mundane.length - 1) do |y|
    0.upto(mundane.first.length - 1) do |x|
      position = [x, y]
      next if mundane[y][x] == '#'
      c = []
      c << [[x-1, y], 1] if x > 0 && mundane[y][x-1] == '.'
      c << [[x+1, y], 1] if x < mundane.first.length - 1 && mundane[y][x+1] == '.'
      c << [[x, y-1], 1] if y > 0 && mundane[y-1][x] == '.'
      c << [[x, y+1], 1] if y < mundane.length - 1 && mundane[y+1][x] == '.'
      connections[position] = c unless c.empty?
    end
  end

  connections_on_levels[0][name] = shortest_edge_connections(connections, mundane.length)
end

base_tile_width = rooms['T'].first.length
current_tile_width = base_tile_width

# Then handle the recursive cases, from the lowest level to the highest
1.upto(9) do |level|
  connections_on_levels[level] = {}

  rooms.each do |name, content|
    recursive = content.first

    connections = {}

    # Create connections based on the tiles in this recursive room, offset correctly
    0.upto(recursive.length - 1) do |y|
      0.upto(recursive.length - 1) do |x|
        offset_x, offset_y = x * current_tile_width, y * current_tile_width
        tile_name = recursive[y][x]
        offset_tile_connections = {}
        connections_on_levels[level - 1][tile_name].each do |from, targets_and_distances|
          offset_from = [from[0] + offset_x, from[1] + offset_y]
          connections[offset_from] = targets_and_distances.map do |target, distance|
            [[target[0] + offset_x, target[1] + offset_y], distance]
          end
        end
      end
    end

    # Add connections to neighboring tiles
    connections.keys.dup.each do |position|
      if position[0] > 0 && position[0] % current_tile_width == 0
        # A leftmost position in a tile
        connections[position] << [[position[0] - 1, position[1]], 1]
      end
      if position[0] < recursive.length * current_tile_width - 1 && position[0] % current_tile_width == current_tile_width - 1
        # A rightmost position in a tile
        connections[position] << [[position[0] + 1, position[1]], 1]
      end
      if position[1] > 0 && position[1] % current_tile_width == 0
        # A top position in a tile
        connections[position] << [[position[0], position[1] - 1], 1]
      end
      if position[1] < recursive.length * current_tile_width - 1 && position[1] % current_tile_width == current_tile_width - 1
        # A bottom position in a tile
        connections[position] << [[position[0], position[1] + 1], 1]
      end
    end

    connections_on_levels[level][name] = shortest_edge_connections(connections, current_tile_width * base_tile_width)
  end

  current_tile_width *= base_tile_width
end

part_1 = connections_on_levels[9]['T'].flat_map do |start, targets_and_distances|
  targets_and_distances.flat_map do |target, distance|
    if start[0] == 0 && target[0] == current_tile_width - 1
      [distance]
    else
      []
    end
  end
end.min
puts "Part 1: #{part_1}"
