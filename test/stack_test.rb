# frozen_string_literal: true
require_relative 'geometry_test'
require 'minitest/autorun'

class StackTest < Minitest::Test
  def item(kind, weight = 1)
    { 'kind' => kind, 'weight' => weight, 'doors' => 1, 'drawers' => 1, 'shelves' => 1 }
  end

  def build(sections, overrides = {})
    source = KeroCabinet.clone_defaults.merge(overrides)
    source['bays'] = [item('stack').merge('sections' => sections), item('door')]
    c = KeroCabinet.validate_config(source)
    model = MockModel.new
    Sketchup.active_model = model
    entities = MockEntities.new
    KeroCabinet.generate_parts(entities, c, model)
    [c, entities.instances]
  end

  def overlap?(first, second)
    a, b = first.bounds_mm
    c, d = second.bounds_mm
    3.times.all? { |axis| [b[axis], d[axis]].min - [a[axis], c[axis]].max > 0.001 }
  end

  def test_bottom_drawer_upper_doors_with_all_construction_modes
    [true, false].product(%w[inset overlay], %w[full rails], %w[full rails], %w[between full]).each do |frame, style, top, back, bottom|
      c, parts = build([item('drawer'), item('door', 3)],
        'frame' => frame, 'style' => style, 'top_construction' => top,
        'back_construction' => back, 'bottom_construction' => bottom)
      names = parts.map(&:name)
      assert_equal names.uniq.length, names.length
      separator = parts.find { |p| p.name == 'Bay 1 horizontal divider 1' }
      assert separator
      drawer_front = parts.find { |p| p.name == 'Bay 1 section 1 drawer front 1' }
      door = parts.find { |p| p.name == 'Bay 1 section 2 door 1' }
      assert_operator drawer_front.bounds_mm[1][2], :<, door.bounds_mm[0][2]
      sections = parts.select { |p| p.name.start_with?('Bay 1 section') }
      sections.each { |p| refute overlap?(p, separator), "#{p.name} overlaps separator" }
      parts.select { |p| p.name.include?('horizontal face frame') }.each do |rail|
        sections.each { |p| refute overlap?(p, rail), "#{p.name} overlaps face rail" }
      end
      # The second bay must retain its full-height cavity after the stacked bay.
      other = parts.find { |p| p.name == 'Bay 2 door 1' }
      assert_operator other.bounds_mm[1][2] - other.bounds_mm[0][2], :>, 600
      parts.each do |p|
        assert_operator p.bounds_mm[0][2], :>=, -0.001
        assert_operator p.bounds_mm[1][2], :<=, c['height'] + 0.001
      end
    end
  end

  def test_overlay_bottom_drawer_aligns_with_equal_front_grid
    [true, false].product(%w[full rails], %w[between full], [1, 2, 6]).each do |frame, back, bottom, gap|
      source = KeroCabinet.clone_defaults.merge('style' => 'overlay', 'frame' => frame,
        'back_construction' => back, 'bottom_construction' => bottom, 'gap' => gap,
        'bays' => [item('stack').merge('sections' => [item('drawer', 1), item('door', 3)]),
          item('drawer').merge('drawers' => 4)])
      c = KeroCabinet.validate_config(source)
      model = MockModel.new
      Sketchup.active_model = model
      entities = MockEntities.new
      KeroCabinet.generate_parts(entities, c, model)
      parts = entities.instances.to_h { |p| [p.name, p] }
      left = parts.fetch('Bay 1 section 1 drawer front 1').bounds_mm
      right = parts.fetch('Bay 2 drawer front 1').bounds_mm
      assert_in_delta right[0][2], left[0][2], 0.001
      assert_in_delta right[1][2], left[1][2], 0.001
      divider = parts.fetch('Bay 1 horizontal divider 1').bounds_mm
      next_front = parts.fetch('Bay 2 drawer front 2').bounds_mm
      assert_in_delta (divider[0][2]+divider[1][2])/2, (right[1][2]+next_front[0][2])/2, 0.001
    end
  end

  def test_three_sections_reordering_and_no_duplicate_names
    _, parts = build([item('open'), item('door'), item('drawer')], 'height' => 1400)
    assert parts.any? { |p| p.name == 'Bay 1 section 1 open shelf 1' }
    assert parts.any? { |p| p.name == 'Bay 1 section 2 door 1' }
    assert parts.any? { |p| p.name == 'Bay 1 section 3 drawer front 1' }
    assert_equal 2, parts.count { |p| p.name.include?('horizontal divider') }
    dividers = parts.select { |p| p.name.include?('horizontal divider') }
    contents = parts.select { |p| p.name.start_with?('Bay 1 section') }
    dividers.each { |divider| contents.each { |part| refute overlap?(part, divider) } }
  end

  def test_adjacent_drawer_sections_have_no_dividers_or_frame_rails
    %w[wood_runner side_35 side_48 undermount_563h].product([true,false],%w[inset overlay],[2,3]).each do |slide,frame,style,count|
      c,parts=build(Array.new(count) { item('drawer').merge('shelves'=>0) },
        'drawer_slide'=>slide,'frame'=>frame,'style'=>style,'height'=>1200,'depth'=>800)
      refute parts.any? { |p| p.name.include?('horizontal divider') || p.name.include?('horizontal face frame rail') }
      count.times do |index|
        next if index.zero?
        below=parts.find { |p| p.name=="Bay 1 section #{index} drawer front 1" }.bounds_mm
        above=parts.find { |p| p.name=="Bay 1 section #{index+1} drawer front 1" }.bounds_mm
        assert_in_delta c['gap'],above[0][2]-below[1][2],0.001
        previous=parts.select { |p| p.name.start_with?("Bay 1 section #{index} drawer 1 ") }
        current=parts.select { |p| p.name.start_with?("Bay 1 section #{index+1} drawer 1 ") }
        previous.each { |a| current.each { |b| refute overlap?(a,b),"#{a.name}/#{b.name}" } }
      end
      if slide=='wood_runner'
        # A layout-only section boundary does not introduce bottom offset again.
        (2..count).each do |index|
          front=parts.find { |p| p.name=="Bay 1 section #{index} drawer front 1" }.bounds_mm
          bottom=parts.find { |p| p.name=="Bay 1 section #{index} drawer 1 bottom" }.bounds_mm
          assert_in_delta front[0][2],bottom[0][2],0.001
        end
        assert_equal (style=='overlay' ? count : count+1)*2,parts.count { |p| p.name.match?(/fixed wood guide \d/) }
        assert parts.select { |p| p.name.include?('fixed wood guide') }.all? { |p| p.name.start_with?('Bay 1 section 1 ') }
        # Each actual channel is still bottom stock plus 2 mm, including the section boundary.
        count.times do |j|
          low=style=='overlay' && j==0 ? parts.find { |p| p.name=='Bottom panel' }.bounds_mm : parts.find { |p| p.name=="Bay 1 section 1 fixed wood guide #{j+1} left" }.bounds_mm
          high=parts.find { |p| p.name=="Bay 1 section 1 fixed wood guide #{j+2} left" }.bounds_mm
          assert_in_delta c['drawer_bottom']+c['wood_channel_clearance'],high[0][2]-low[1][2],0.001
        end
      end
      frames=parts.select { |p| p.name.include?('face frame') }
      parts.select { |p| p.name.match?(/drawer \d+ /) }.each { |p| frames.each { |f| refute overlap?(p,f),"#{p.name}/#{f.name}" } }
      assert_equal count,KeroCabinet.generate_parts(nil,c,nil,preview:true).length
    end
  end

  def test_divider_remains_only_at_drawer_to_door_or_open_boundaries
    %w[door open].product([true,false]).each do |kind,frame|
      _c,parts=build([item('drawer'),item('drawer'),item(kind)],'frame'=>frame,'height'=>1400,'drawer_slide'=>'wood_runner')
      dividers=parts.select { |p| p.name.include?('horizontal divider') }
      assert_equal ['Bay 1 horizontal divider 2'],dividers.map(&:name)
      assert_equal frame ? 1 : 0,parts.count { |p| p.name.include?('horizontal face frame rail') }
      parts.select { |p| p.name.start_with?('Bay 1 section') }.each { |part| refute overlap?(part,dividers.first) }
    end
  end

  def test_invalid_sections_and_actionable_numeric_error
    assert_raises(ArgumentError) { build([item('drawer')]) }
    assert_raises(ArgumentError) { build([item('drawer'), item('stack')]) }
    assert_raises(ArgumentError) { build([item('door', 'abc'), item('drawer')]) }
    assert_raises(ArgumentError) { build([item('drawer', 0.2), item('door', 10)]) }
    error = assert_raises(ArgumentError) { build([item('drawer'), item('door')], 'toe' => 850) }
    assert_includes error.message, 'Toe kick height'
    assert_includes error.message, '850'
    assert_includes error.message, '250'
    assert_raises(ArgumentError) { build([item('drawer'), item('door')], 'timber_height' => 850) }
    assert_raises(ArgumentError) { build([item('drawer'), item('door')], 'timber_thickness' => 450) }
  end
end
