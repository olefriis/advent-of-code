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

chunks, current_chunk = [], []
lines.each do |line|
  if line.empty?
    chunks << current_chunk unless current_chunk.empty?
    current_chunk = []
  else
    current_chunk << line
  end
end
chunks << current_chunk

rooms = chunks.each_slice(3).map do |name, recursive, mundane|
  raise "Invalid name: #{name}" unless name[0] =~ /Room "(.*)":/
  [$1, [recursive, mundane]]
end.to_h

def shortest_edge_connections(connections, edge_length)
  result = {}

  edge_nodes = connections.keys.select { ([_1[0], _1[1]] & [0, edge_length - 1]).any? }
  edge_nodes.each do |start|
    heap, distances = MinHeap.new, { start => 0 }
    heap.push([0, start])

    until heap.empty?
      priority, position = heap.pop
      next unless connections[position]
      distance = distances[position]

      raise "Mismatch between priority and distance" if priority != distance # Can this happen?

      connections[position].each do |new_position, additional_distance|
        new_distance = distance + additional_distance

        if new_distance < distances.fetch(new_position, Float::INFINITY)
          distances[new_position] = new_distance
          heap.push([new_distance, new_position])
        end
      end
    end

    distances.each do |target, distance|
      next if target == start
      next if ([target[0], target[1]] & [0, edge_length - 1]).empty?

      result[start] ||= []
      result[start] << [target, distance]
    end
  end

  result
end

base_tile_width = rooms['T'].first.length
connections_on_previous_level = {}
# First, feed in the shortest edge paths for the mundane cases
rooms.each do |name, content|
  mundane = content.last
  connections = {}
  base_tile_width.times do |y|
    base_tile_width.times do |x|
      position = [x, y]
      next if mundane[y][x] == '#'
      c = []
      c << [[x-1, y], 1] if x > 0 && mundane[y][x-1] == '.'
      c << [[x+1, y], 1] if x < base_tile_width - 1 && mundane[y][x+1] == '.'
      c << [[x, y-1], 1] if y > 0 && mundane[y-1][x] == '.'
      c << [[x, y+1], 1] if y < base_tile_width - 1 && mundane[y+1][x] == '.'
      connections[position] = c
    end
  end

  connections_on_previous_level[name] = shortest_edge_connections(connections, mundane.length)
end


# Then handle the recursive cases, from the lowest level to the highest
current_tile_width = base_tile_width
9.times do
  connections_on_next_level = {}

  rooms.each do |name, content|
    recursive = content.first
    connections = {}

    # Create connections based on the tiles in this recursive room, offset correctly
    base_tile_width.times do |y|
      base_tile_width.times do |x|
        offset_x, offset_y = x * current_tile_width, y * current_tile_width
        tile_name = recursive[y][x]
        connections_on_previous_level[tile_name].each do |from, targets_and_distances|
          offset_from = [from[0] + offset_x, from[1] + offset_y]
          connections[offset_from] = targets_and_distances.map do |target, distance|
            [[target[0] + offset_x, target[1] + offset_y], distance]
          end
        end
      end
    end

    # Add connections to neighboring tiles
    connections.keys.dup.each do |position|
      connections[position] << [[position[0] - 1, position[1]], 1] if position[0] > 0 && position[0] % current_tile_width == 0
      connections[position] << [[position[0] + 1, position[1]], 1] if position[0] < recursive.length * current_tile_width - 1 && position[0] % current_tile_width == current_tile_width - 1
      connections[position] << [[position[0], position[1] - 1], 1] if position[1] > 0 && position[1] % current_tile_width == 0
      connections[position] << [[position[0], position[1] + 1], 1] if position[1] < recursive.length * current_tile_width - 1 && position[1] % current_tile_width == current_tile_width - 1
    end

    connections_on_next_level[name] = shortest_edge_connections(connections, current_tile_width * base_tile_width)
  end

  connections_on_previous_level = connections_on_next_level
  current_tile_width *= base_tile_width
end

part_1 = connections_on_previous_level['T'].flat_map do |start, targets_and_distances|
  targets_and_distances.flat_map do |target, distance|
    if start[0] == 0 && target[0] == current_tile_width - 1
      [distance]
    else
      []
    end
  end
end.min
puts "Part 1: #{part_1}"
