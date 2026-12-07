rules = File.readlines('07/input').map(&:strip)

# Ripped from https://www.reddit.com/r/adventofcode/s/uZGxtHhi9C (very dense Python code)

# All positions and distances are two-element vectors: [x, y].
def add_vectors(a, b)
  [a[0] + b[0], a[1] + b[1]]
end

def subtract_vectors(a, b)
  [a[0] - b[0], a[1] - b[1]]
end

def scale_vector(vector, factor)
  [vector[0] * factor, vector[1] * factor]
end

def midpoint(a, b)
  scale_vector(add_vectors(a, b), 0.5)
end

# If midpoint is between a and b, then the other endpoint is 2 * midpoint - a.
def other_endpoint(midpoint, a)
  subtract_vectors(scale_vector(midpoint, 2), a)
end

# A weighted union-find: each component has a root, and every item has a
# relative offset from that root:
#
#   position(item) = position(root) + offset(item)
#
# Knowing the position of any item therefore tells us the position of its
# entire component.
class RelativePositions
  def initialize
    @parent = {}
    @offset = {}
    @root_positions = {}
  end

  # Return the item's component root and the item's offset from that root.
  def find(item)
    @parent[item] ||= item
    @offset[item] ||= [0, 0]

    return [item, @offset[item]] if @parent[item] == item

    root, parent_offset = find(@parent[item])
    @offset[item] = add_vectors(@offset[item], parent_offset)
    @parent[item] = root

    [root, @offset[item]]
  end

  # Record position(a) - position(b) = delta.
  # Return true when this merges two previously separate components.
  def link(a, b, delta)
    root_a, offset_a = find(a)
    root_b, offset_b = find(b)
    return false if root_a == root_b

    @parent[root_a] = root_b
    @offset[root_a] = subtract_vectors(add_vectors(delta, offset_b), offset_a)
    true
  end

  def set_position(item, position)
    root, offset = find(item)
    @root_positions[root] = subtract_vectors(position, offset)
  end

  def position(item)
    root, offset = find(item)
    root_position = @root_positions[root]
    root_position && add_vectors(root_position, offset)
  end
end

absolute_rules = []
relative_rules = []
between_rules = []

rules.each do |rule|
  if rule =~ /(.+) is at (.+),(.+)/
    absolute_rules << [$1, [$2.to_i, $3.to_i]]
  elsif rule =~ /(.+) is (.+),(.+) from (.+)/
    relative_rules << [$1, $4, [$2.to_i, $3.to_i]]
  elsif rule =~ /(.+) is between (.+) and (.+)/
    between_rules << [$1, $2, $3]
  else
    raise "Invalid rule: #{rule}"
  end
end

positions = RelativePositions.new

# Start with all the directly stated relative positions.
relative_rules.each do |item, other_item, delta|
  positions.link(item, other_item, delta)
end

# Infer more relative positions by comparing between rules. We compare
# component roots rather than item names, so differently named items can match
# once their relative positions have been connected.
loop do
  changed = false
  rules_by_endpoint_roots = {}
  rules_by_midpoint_and_endpoint_roots = {}

  between_rules.each do |item, other_item_1, other_item_2|
    item_root, item_offset = positions.find(item)
    other_root_1, other_offset_1 = positions.find(other_item_1)
    other_root_2, other_offset_2 = positions.find(other_item_2)

    # If two between rules have endpoints in the same two components, their
    # midpoints can be linked. The offsets account for differently named
    # endpoints within those components.
    endpoint_key = [other_root_1, other_root_2].sort
    endpoint_offset_sum = add_vectors(other_offset_1, other_offset_2)

    if (previous = rules_by_endpoint_roots[endpoint_key])
      previous_item, previous_offset_sum = previous
      delta = scale_vector(subtract_vectors(endpoint_offset_sum, previous_offset_sum), 0.5)
      changed |= positions.link(item, previous_item, delta)
    else
      rules_by_endpoint_roots[endpoint_key] = [item, endpoint_offset_sum]
    end

    # If two between rules have the same midpoint component and share an
    # endpoint component, their opposite endpoints can be linked.
    [
      [other_root_1, other_offset_1, other_item_2],
      [other_root_2, other_offset_2, other_item_1],
    ].each do |endpoint_root, endpoint_offset, opposite_endpoint|
      key = [item_root, endpoint_root]

      if (previous = rules_by_midpoint_and_endpoint_roots[key])
        previous_opposite, previous_item_offset, previous_endpoint_offset = previous

        midpoint_difference = subtract_vectors(item_offset, previous_item_offset)
        endpoint_difference = subtract_vectors(endpoint_offset, previous_endpoint_offset)
        delta = subtract_vectors(scale_vector(midpoint_difference, 2), endpoint_difference)

        changed |= positions.link(opposite_endpoint, previous_opposite, delta)
      else
        rules_by_midpoint_and_endpoint_roots[key] = [opposite_endpoint, item_offset, endpoint_offset]
      end
    end
  end

  break unless changed
end

# Anchor each component for which we have an absolute position.
absolute_rules.each do |item, position|
  positions.set_position(item, position)
end

# Propagate absolute positions through the between rules until nothing changes.
loop do
  changed = false

  between_rules.each do |item, other_item_1, other_item_2|
    item_position = positions.position(item)
    other_position_1 = positions.position(other_item_1)
    other_position_2 = positions.position(other_item_2)

    if !item_position && other_position_1 && other_position_2
      positions.set_position(item, midpoint(other_position_1, other_position_2))
      changed = true
    end

    if !other_position_1 && item_position && other_position_2
      positions.set_position(other_item_1, other_endpoint(item_position, other_position_2))
      changed = true
    end

    if !other_position_2 && item_position && other_position_1
      positions.set_position(other_item_2, other_endpoint(item_position, other_position_1))
      changed = true
    end
  end

  break unless changed
end

def format(position)
  position.map(&:to_i).join(',')
end

puts "Part 1: #{format(positions.position('SHOVEL'))}"
puts "Part 2: #{format(positions.position('X'))}"
