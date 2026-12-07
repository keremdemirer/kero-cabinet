# frozen_string_literal: true
require_relative 'linked_copy_test'

class ModularTest < Minitest::Test
  def config(extra={})
    KeroCabinet.validate_config(KeroCabinet.clone_defaults.merge('design_mode'=>'modular').merge(extra))
  end
  def build(extra={})
    c=config(extra)
    model=LinkedMock::Model.new
    Sketchup.active_model=model
    instance=KeroCabinet.build_cabinet(c,nil)
    [c,instance,instance.definition.entities.instances]
  end
  def find(parts,name)
    parts.find { |part| part.name==name } || flunk("Missing #{name}")
  end
  def overlap?(a,b)
    low,high=a.bounds_mm; other_low,other_high=b.bounds_mm
    3.times.all? { |axis| [high[axis],other_high[axis]].min-[low[axis],other_low[axis]].max>0.001 }
  end
  def test_fixed_profile_overrides_freeform_settings_without_mutating_them
    source=KeroCabinet.clone_defaults.merge('design_mode'=>'modular','double_sided'=>true,'width'=>1800,'frame'=>true,'style'=>'overlay','worktop'=>true)
    before=JSON.generate(source)
    c=KeroCabinet.validate_config(source)
    assert_equal before,JSON.generate(source)
    assert_equal [582,552,386],c.values_at('width','depth','height')
    assert_equal [12,12,12,12,12,12],c.values_at('panel','back','front','drawer_thickness','drawer_bottom','wood_runner_thickness')
    assert_equal ['inset',false,false,'none',false,'wood_runner'],c.values_at('style','frame','double_sided','base_type','worktop','drawer_slide')
    assert_equal c,KeroCabinet.validate_config(JSON.parse(JSON.generate(c)))
    assert_equal 'freeform',KeroCabinet.validate_config(KeroCabinet.clone_defaults)['design_mode']
  end
  def test_full_width_top_and_bottom_capture_shorter_sides
    c,_instance,parts=build
    assert_equal ['top_bottom_full','full'],c.values_at('construction','bottom_construction')
    top=find(parts,'Top panel').bounds_mm
    bottom=find(parts,'Bottom panel').bounds_mm
    assert_equal [0.0,582.0], [top[0][0],top[1][0]].map { |v| v.round(5) }
    assert_equal [0.0,582.0], [bottom[0][0],bottom[1][0]].map { |v| v.round(5) }
    %w[Left\ side Right\ side].each do |name|
      low,high=find(parts,name).bounds_mm
      assert_in_delta bottom[1][2],low[2],0.001
      assert_in_delta top[0][2],high[2],0.001
      assert_in_delta 362,high[2]-low[2],0.001
    end
    assert_in_delta 552,top[1][1]-top[0][1],0.001
    assert_in_delta 552,bottom[1][1]-bottom[0][1],0.001
    back=find(parts,'Back panel').bounds_mm
    [12,540,12].zip(back[0]).each { |expected,actual| assert_in_delta expected,actual,0.001 }
    [570,552,374].zip(back[1]).each { |expected,actual| assert_in_delta expected,actual,0.001 }
    assert_in_delta 506,find(parts,'Modular drawer 1 back rail').bounds_mm[1][0]-find(parts,'Modular drawer 1 back rail').bounds_mm[0][0],0.001
  end
  def test_shell_and_every_drawer_fit_without_intersections
    layouts=[[],[{'start'=>1,'units'=>6}],Array.new(6) { |i| {'start'=>i+1,'units'=>1} },[{'start'=>2,'units'=>3},{'start'=>6,'units'=>1}]]
    layouts.each do |layout|
      c,instance,parts=build('modular_drawers'=>layout)
      assert_equal [0,0,0],3.times.map { |axis| parts.map { |part| part.bounds_mm[0][axis] }.min.round(6) }
      assert_equal [582,552,386],3.times.map { |axis| parts.map { |part| part.bounds_mm[1][axis] }.max.round(6) }
      assert_equal ['12 mm Sheet'],parts.map { |p| p.material.name }.uniq
      assert_equal 12,parts.count { |p| p.name.include?('fixed wood guide') }
      assert_equal 5*layout.length,parts.count { |p| p.name.start_with?('Modular drawer') }
      parts.combination(2) { |a,b| refute overlap?(a,b),"#{a.name} intersects #{b.name}" }
      assert_equal layout.length,KeroCabinet.interior_groups(instance).length
      assert_equal [],KeroCabinet.generate_parts(nil,c,nil,preview:true)
    end
  end
  def test_all_drawer_units_fit_at_every_valid_channel_with_identical_cut_sizes
    (1..6).each do |units|
      reference=nil
      (1..7-units).each do |start|
        c,_instance,parts=build('modular_drawers'=>[{'start'=>start,'units'=>units}])
        drawer=parts.select { |part| part.name.start_with?('Modular drawer') }
        sizes=drawer.map { |part| low,high=part.bounds_mm;high.zip(low).map { |a,b| (a-b).round(5) } }
        reference ||= sizes
        assert_equal reference,sizes
        left=find(parts,'Modular drawer 1 left side').bounds_mm
        right=find(parts,'Modular drawer 1 right side').bounds_mm
        back=find(parts,'Modular drawer 1 back rail').bounds_mm
        bottom=find(parts,'Modular drawer 1 bottom').bounds_mm
        assert_in_delta 506,right[0][0]-left[1][0],0.001
        assert_in_delta 506,back[0][1]-left[0][1],0.001
        assert_in_delta 12+(start-1)*60,bottom[0][2],0.001
        plan=KeroCabinet.organizer_plan(KeroCabinet.organizer_defaults.merge('type'=>'gridfinity'),506,506,units*60-15)
        assert_equal [12,12],plan.values_at('columns','rows')
        assert_equal [1,1,1,1],plan['edge_gaps']
        parts.combination(2) { |a,b| refute overlap?(a,b),"#{units}U at #{start}: #{a.name}/#{b.name}" }
      end
    end
  end
  def test_all_12_mm_guides_preserve_side_clearance_and_bottom_bearing
    c,_instance,parts=build
    guide=find(parts,'Modular fixed wood guide 2 left').bounds_mm
    side=find(parts,'Modular drawer 2 left side').bounds_mm
    bottom=find(parts,'Modular drawer 2 bottom').bounds_mm
    assert_in_delta 12,guide[1][0]-guide[0][0],0.001
    assert_in_delta 2,side[0][0]-guide[1][0],0.001
    assert_in_delta 10,guide[1][0]-bottom[0][0],0.001
    legacy=c.merge('width'=>570,'wood_runner_thickness'=>6,'modular_profile'=>'gridfinity12x12-570x552-12mm-40pitch-v1')
    updated=KeroCabinet.validate_config(legacy)
    assert_equal [582,12],updated.values_at('width','wood_runner_thickness')
    assert_equal c['modular_drawers'],updated['modular_drawers']
    assert_equal 'gridfinity12x12-582x552-all12mm-60pitch-6u-v5',updated['modular_profile']
  end
  def test_guides_do_not_depend_on_drawer_contents_or_empty_channels
    _c,_instance,empty=build('modular_drawers'=>[])
    _c,_instance,full=build
    signature=lambda { |parts| parts.select { |p| p.name.include?('fixed wood guide') }.map { |p| [p.name,p.bounds_mm] } }
    assert_equal signature.call(empty),signature.call(full)
    left=full.select { |p| p.name.include?('fixed wood guide') && p.name.end_with?('left') }
    assert_in_delta 26,left.first.bounds_mm[0][2],0.001
    left.each_cons(2) { |a,b| assert_in_delta 14,b.bounds_mm[0][2]-a.bounds_mm[1][2],0.001 }
    assert_in_delta 372,left.last.bounds_mm[1][2],0.001
    left.each { |part| assert_in_delta 46,part.bounds_mm[1][2]-part.bounds_mm[0][2],0.001 }
    top=find(full,'Top panel').bounds_mm
    assert_in_delta 2,top[0][2]-left.last.bounds_mm[1][2],0.001
  end
  def test_drawer_moves_open_and_closed_without_moving_guides_or_case
    _c,instance,parts=build
    original=parts.to_h { |p| [p.name,p.transformation.to_a] }
    3.times do
      KeroCabinet.set_interior_visibility(instance,'all',true)
      parts.each do |part|
        if part.name.start_with?('Modular drawer')
          assert_in_delta original[part.name][13]-KeroCabinet.mm(518*0.45),part.transformation.to_a[13],1e-8
        else
          assert_equal original[part.name],part.transformation.to_a
        end
      end
      parts.combination(2) { |a,b| refute overlap?(a,b),"Open #{a.name}/#{b.name}" }
      KeroCabinet.set_interior_visibility(instance,'all',false)
      assert_equal original,parts.to_h { |p| [p.name,p.transformation.to_a] }
    end
  end
  def test_separate_base_and_worktop_dimensions_and_non_overlapping_sheet_parts
    %w[plinth casters worktop].each do |part|
      c,instance,parts=build('modular_part'=>part)
      assert_empty KeroCabinet.interior_groups(instance)
      expected=98
      assert_equal expected,c['height']
      assert_in_delta 0,parts.map { |p| p.bounds_mm[0][2] }.min,0.001
      assert_in_delta expected,parts.map { |p| p.bounds_mm[1][2] }.max,0.001
      if part=='casters'
        assert_equal 4,parts.length
        assert_equal [65.0,65.0,25.0],KeroCabinet.caster_dimensions(c).values_at(:plate_length,:plate_width,:wheel_width)
        assert parts.all? { |p| p.material.name=='Caster Hardware' }
      else
        parts.combination(2) { |a,b| refute overlap?(a,b),"#{a.name}/#{b.name}" }
        assert parts.all? { |p| [12].any? { |t| p.material.name.start_with?("#{t} mm") } }
      end
      assert_equal c,KeroCabinet.validate_config(JSON.parse(JSON.generate(c)))
    end
  end
  def test_torsion_grid_spans_horizontal_modules_without_resizing_cases
    c,_instance,parts=build('modular_part'=>'worktop','modular_columns'=>2,'modular_rows'=>3)
    assert_equal [1164,1656,98],c.values_at('width','depth','height')
    assert_equal [1164,1656,98],3.times.map { |axis| parts.map { |p| p.bounds_mm[1][axis] }.max.round }
    assert_equal ['12 mm Sheet'],parts.map { |p| p.material.name }.uniq
    parts.combination(2) { |a,b| refute overlap?(a,b),"#{a.name}/#{b.name}" }
    assert_equal c,KeroCabinet.validate_config(JSON.parse(JSON.generate(c)))
    assert_equal [582,552,386],config('modular_columns'=>2,'modular_rows'=>3).values_at('width','depth','height')
    [0,9,1.5,'bad'].each { |value| assert_raises(ArgumentError) { config('modular_part'=>'worktop','modular_columns'=>value) } }
  end
  def test_toe_kick_grid_has_non_overlapping_supports_in_both_directions
    c,_instance,parts=build('modular_part'=>'plinth','modular_columns'=>2,'modular_rows'=>3)
    assert_equal [1164,1656,98],c.values_at('width','depth','height')
    assert_equal [1164,1656,98],3.times.map { |axis| parts.map { |p| p.bounds_mm[1][axis] }.max.round }
    assert_equal 9,parts.length
    assert_equal ['12 mm Sheet'],parts.map { |p| p.material.name }.uniq
    parts.combination(2) { |x,y| refute overlap?(x,y),"#{x.name}/#{y.name}" }
    longitudinal=parts.select { |p| p.name.match?(/left side|right side|cross support/) }
    centers=longitudinal.map { |p| (p.bounds_mm[0][0]+p.bounds_mm[1][0])/2 }.sort
    centers.each_cons(2) { |left,right| assert_operator right-left,:<=,600 }
    y_centers=parts.select { |p| p.name.match?(/Toe kick front|rear panel|transverse support/) }.map { |p| (p.bounds_mm[0][1]+p.bounds_mm[1][1])/2 }.uniq.sort
    y_centers.each_cons(2) { |front,rear| assert_operator rear-front,:<=,600 }
    assert_equal c,KeroCabinet.validate_config(JSON.parse(JSON.generate(c)))
  end
  def test_quick_stack_keeps_fixed_modules_and_does_not_add_a_worktop
    %w[plinth casters].each do |base|
      model=LinkedMock::Model.new
      Sketchup.active_model=model
      objects=KeroCabinet.create_modular_bench(config,base)
      assert_equal 3,objects.length
      assert_equal 3,objects.map(&:definition).uniq.length
      assert_equal [0,98,484],objects.map { |p| (p.transformation.origin[2]*25.4).round }
      assert_equal [base,'module','module'],objects.map { |p| JSON.parse(KeroCabinet.cabinet_config_raw(p))['modular_part'] }
      assert_in_delta 870,objects.last.transformation.origin[2]*25.4+386,0.001
      KeroCabinet.build_cabinet(config('modular_drawers'=>[]),objects[1])
      assert_equal 4,JSON.parse(KeroCabinet.cabinet_config_raw(objects[2]))['modular_drawers'].length
    end
  end
  def test_linked_edits_and_migration_validation_preserve_profile_and_positions
    c,instance,_parts=build
    linked=KeroCabinet.create_linked_copy(instance)
    position=linked.transformation.to_a
    updated=config('modular_drawers'=>[{'start'=>3,'units'=>4}])
    KeroCabinet.build_cabinet(updated,linked)
    assert_same instance.definition,linked.definition
    assert_equal position,linked.transformation.to_a
    stored=JSON.parse(KeroCabinet.cabinet_config_raw(instance))
    assert_equal updated,KeroCabinet.validate_config(stored)
    assert_equal [{'start'=>3,'units'=>4}],stored['modular_drawers']
  end
  def test_legacy_8u_configuration_keeps_drawer_sizes_and_levels_when_adopting_9u
    legacy=config.merge('height'=>346,'modular_profile'=>'gridfinity12x12-582x552-all12mm-40pitch-v2')
    rows=JSON.parse(JSON.generate(legacy['modular_drawers']))
    updated=KeroCabinet.validate_config(legacy)
    assert_equal 386,updated['height']
    assert_equal rows,updated['modular_drawers']
    assert_equal 'gridfinity12x12-582x552-all12mm-60pitch-6u-v5',updated['modular_profile']
    assert_equal [582,552],updated.values_at('width','depth')
  end
  def test_legacy_upgrade_prunes_whole_drawers_without_mutating_source_or_repacking
    old=config.merge('height'=>386,'modular_profile'=>'gridfinity12x12-582x552-all12mm-40pitch-9u-v3',
      'modular_drawers'=>[{'start'=>8,'units'=>2},{'start'=>2,'units'=>2},{'start'=>4,'units'=>3}])
    original=JSON.generate(old)
    upgrade=KeroCabinet.modular_upgrade(old)
    assert_equal original,JSON.generate(old)
    assert_equal [0],upgrade[:removed]
    assert_equal [1,2],upgrade[:kept_indices]
    assert_equal [{'start'=>2,'units'=>2},{'start'=>4,'units'=>3}],KeroCabinet.validate_config(old)['modular_drawers']
    empty=old.merge('modular_drawers'=>[{'start'=>1,'units'=>9}])
    assert_empty KeroCabinet.validate_config(empty)['modular_drawers']
    assert_raises(ArgumentError) { config('modular_drawers'=>[{'start'=>6,'units'=>2}]) }
  end
  def test_50_mm_7u_profile_is_upgraded_and_only_overflow_drawers_are_removed
    legacy=config.merge('height'=>376,'modular_profile'=>'gridfinity12x12-582x552-all12mm-50pitch-7u-v4',
      'modular_drawers'=>[{'start'=>7,'units'=>1},{'start'=>1,'units'=>2},{'start'=>3,'units'=>4}])
    upgrade=KeroCabinet.modular_upgrade(legacy)
    assert_equal [0],upgrade[:removed]
    assert_equal [1,2],upgrade[:kept_indices]
    migrated=KeroCabinet.validate_config(legacy)
    assert_equal 386,migrated['height']
    assert_equal [{'start'=>1,'units'=>2},{'start'=>3,'units'=>4}],migrated['modular_drawers']
    assert_equal 'gridfinity12x12-582x552-all12mm-60pitch-6u-v5',migrated['modular_profile']
    assert_equal 0,KeroCabinet.modular_upgrade(migrated)[:removed].length
  end
  def test_invalid_layouts_rejected_before_geometry_creation
    invalid=[nil,{},Array.new(7) { {'start'=>1,'units'=>1} },[nil],[{'start'=>1.9,'units'=>1}],
      [{'start'=>1,'units'=>2.2}],[{'start'=>0,'units'=>1}],[{'start'=>6,'units'=>2}],
      [{'start'=>1,'units'=>2},{'start'=>2,'units'=>1}],[{'start'=>1,'units'=>0}]]
    invalid.each { |rows| assert_raises(ArgumentError) { config('modular_drawers'=>rows) } }
    assert_raises(ArgumentError) { config('modular_part'=>'unknown') }
    assert_raises(ArgumentError) { config('design_mode'=>'unknown') }
    assert_raises(ArgumentError) { config('cabinet_material'=>'hardware') }
    assert_raises(ArgumentError) { KeroCabinet.create_modular_bench(config,'unknown') }
  end
end
