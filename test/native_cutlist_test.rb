# frozen_string_literal: true
require_relative 'geometry_test'
require 'minitest/autorun'
require 'csv'

class MockEntities
  def to_a; instances.dup; end
end
class MockDef
  def bounds
    sizes = mesh_max.zip(mesh_min).map { |a,b| a-b }
    Struct.new(:width,:height,:depth).new(*sizes)
  end
end
module Sketchup
  ComponentInstance = MockInstance unless const_defined?(:ComponentInstance)
end

class NativeCutlistTest < Minitest::Test
  Model = Struct.new(:entities,:selection,:edit_transform)
  def setup
    @model = MockModel.new
    Sketchup.active_model = @model
    @parts = MockEntities.new
    KeroCabinet.box(@parts, 'Left side', {name:'18 mm Sheet',base:[1,1,18],type:'sheet'},0,0,0,18,500,800,{})
    KeroCabinet.box(@parts, 'Right side', {name:'18 mm Sheet',base:[1,1,18],type:'sheet'},100,0,0,18,500,800,{})
  end
  def wrap(parts, transform=Geom::Transformation.new)
    definition=MockDef.new('Assembly')
    definition.entities.instances.concat(parts)
    MockInstance.new(definition,transform)
  end
  def report(all,selected=all,edit=Geom::Transformation.new,scope=:all)
    KeroCabinet.cutlist_rows(scope,Model.new(all,selected,edit))
  end
  def test_modular_parts_report_actual_stock_and_matching_drawer_blanks
    configs=%w[module plinth worktop casters].map do |part|
      KeroCabinet.validate_config(KeroCabinet.clone_defaults.merge('design_mode'=>'modular','modular_part'=>part))
    end
    roots=configs.map do |c|
      entities=MockEntities.new
      KeroCabinet.generate_parts(entities,c,@model)
      wrap(entities.instances)
    end
    rows=report(roots)
    assert_equal [12.0],rows.map { |row| row[:thickness] }.uniq.sort
    assert_equal 56,rows.sum { |row| row[:quantity] } # 43 module + 4 plinth + 9 torsion parts.
    assert_equal 56,rows.select { |row| row[:thickness]==12 }.sum { |row| row[:quantity] }
    guides=rows.select { |row| row[:names].include?('Drawer Guide') }
    assert_equal 1,guides.length
    assert_equal [12.0,26.0,518.0,18],guides.first.values_at(:thickness,:width,:length,:quantity)
    bottom=rows.find { |row| row[:names].include?('Drawer Bottom') }
    assert_equal [12.0,518.0,554.0,4],bottom.values_at(:thickness,:width,:length,:quantity)
    refute rows.any? { |row| row[:material].include?('Hardware') }
  end
  def test_short_modular_labels_work_for_existing_geometry_and_csv_without_regeneration
    c=KeroCabinet.validate_config(KeroCabinet.clone_defaults.merge('design_mode'=>'modular',
      'modular_drawers'=>[{'start'=>1,'units'=>1},{'start'=>2,'units'=>2},{'start'=>4,'units'=>2},{'start'=>6,'units'=>3}]))
    entities=MockEntities.new
    KeroCabinet.generate_parts(entities,c,@model)
    root=wrap(entities.instances)
    root.definition.set_attribute(KeroCabinet::DICT,'config',JSON.generate(c))
    modern=report([root])
    names=modern.flat_map { |row| row[:names] }
    assert_includes names,'1U Drawer Side'
    assert_includes names,'2U Drawer Back'
    assert_includes names,'3U Drawer Front'
    assert_includes names,'Case Top/Bottom'
    assert_equal 1,names.count('Drawer Bottom')
    sides=modern.find { |row| row[:names]==['2U Drawer Side'] }
    assert_equal 4,sides[:quantity]
    guide_names=modern.select { |row| row[:names].include?('Drawer Guide') }.flat_map { |row| row[:names] }
    assert guide_names.all? { |name| name=='Drawer Guide' }
    original=entities.instances.map { |item| [item.name,item.transformation.to_a] }
    entities.instances.each { |item| item.set_attribute(KeroCabinet::DICT,'cutlist_name','') }
    legacy=report([root])
    assert_equal modern,legacy
    assert_equal original,entities.instances.map { |item| [item.name,item.transformation.to_a] }
    csv=KeroCabinet.cutlist_csv(legacy)
    assert_includes csv,'2U Drawer Side'
    refute_includes csv,'Modular fixed wood guide'
    refute_includes csv,'Modular drawer 1'
  end
  def test_groups_sizes_names_and_quantity_from_actual_scaled_stock
    rows=report(@parts.instances)
    assert_equal 1,rows.length
    assert_equal [18,500,800],rows[0].values_at(:thickness,:width,:length)
    assert_equal 2,rows[0][:quantity]
    assert_equal ['Left side','Right side'],rows[0][:names]
  end
  def test_selected_only_and_ignores_unowned_and_hardware
    manual=MockInstance.new(@parts.instances.first.definition,Geom::Transformation.new)
    KeroCabinet.box(@parts,'Caster',{name:'Caster Hardware',base:[1,1,1],type:'hardware'},0,0,0,50,50,100,{})
    assert_equal 2,report(@parts.instances+[manual]).sum { |r| r[:quantity] }
    assert_equal 1,report(@parts.instances,[@parts.instances.first],Geom::Transformation.new,:selected)[0][:quantity]
    assert_empty report([manual])
    assert_raises(ArgumentError) { report([],[],Geom::Transformation.new,:selected) }
  end
  def test_nested_linked_occurrences_not_deduplicated
    parent=wrap(@parts.instances)
    copy=MockInstance.new(parent.definition,Geom::Transformation.new([10,20,30]))
    assert_equal 4,report([parent,copy])[0][:quantity]
    # Nested wrappers sharing a definition must count for each physical path.
    assert_equal 8,report([wrap([parent,copy]),wrap([parent,copy])])[0][:quantity]
  end
  def test_rotation_mirror_and_parent_scaling_and_edit_context
    rotated=Geom::Transformation.rotation([0,0,0],Z_AXIS,0.7)
    rows=report([wrap(@parts.instances,rotated*Geom::Transformation.scaling(-2,2,2))])
    assert_equal [36,1000,1600],rows[0].values_at(:thickness,:width,:length)
    selected=report(@parts.instances,[@parts.instances.first],Geom::Transformation.scaling(2,2,2),:selected)
    assert_equal [36,1000,1600],selected[0].values_at(:thickness,:width,:length)
  end
  def test_skewed_scaling_is_rejected_instead_of_inventing_stock_sizes
    transform=Geom::Transformation.scaling(2,1,1)*Geom::Transformation.rotation([0,0,0],Z_AXIS,0.7)
    assert_raises(ArgumentError) { report([wrap(@parts.instances,transform)]) }
  end
  def test_independent_worktop_and_generated_cabinet_hardware_exclusion
    worktops=MockEntities.new
    KeroCabinet.box(worktops,'Bench top',{name:'30 mm MDF Worktop Sheet',base:[1,1,30],type:'sheet'},0,0,0,2400,800,30,{})
    assert_equal [30,800,2400],report(worktops.instances)[0].values_at(:thickness,:width,:length)
    c=KeroCabinet.validate_config(KeroCabinet.clone_defaults.merge('base_type'=>'casters'))
    generated=MockEntities.new
    KeroCabinet.generate_parts(generated,c,@model)
    rows=report([wrap(generated.instances)])
    assert_equal generated.instances.length-4,rows.sum { |r| r[:quantity] }
    refute rows.any? { |r| r[:material].include?('Hardware') }
  end
  def test_wood_runner_report_counts_fixed_ledges_and_one_front_per_drawer
    c=KeroCabinet.validate_config(KeroCabinet.clone_defaults.merge('drawer_slide'=>'wood_runner',
      'frame'=>false,'bays'=>[{'kind'=>'drawer','weight'=>1,'drawers'=>2,'doors'=>1,'shelves'=>0}]))
    generated=MockEntities.new
    KeroCabinet.generate_parts(generated,c,@model)
    rows=report([wrap(generated.instances)])
    assert_equal generated.instances.length,rows.sum { |r| r[:quantity] }
    runners=rows.select { |row| row[:names].any? { |name| name.match?(/fixed wood guide \d/) } }
    assert_equal 6,runners.sum { |row| row[:quantity] }
    runners.each { |row| assert_equal 6,row[:thickness];assert_operator row[:width],:>=,20 }
    names=rows.flat_map { |row| row[:names] }
    assert_equal 2,names.count { |name| name.include?('drawer front') }
    refute names.any? { |name| name.match?(/drawer \d+ front rail/) }
    base=generated.instances.find { |part| part.name=='Bay 1 drawer 1 bottom' }
    row=rows.find { |item| item[:names].include?(base.name) }
    expected=3.times.map { |axis| (base.bounds_mm[1][axis]-base.bounds_mm[0][axis]).round(3) }.sort
    assert_equal expected,row.values_at(:thickness,:width,:length)
  end
  def test_adjacent_drawer_sections_do_not_add_a_cutlist_divider
    section={'kind'=>'drawer','weight'=>1,'drawers'=>2,'doors'=>1,'shelves'=>0}
    c=KeroCabinet.validate_config(KeroCabinet.clone_defaults.merge('drawer_slide'=>'wood_runner','height'=>1400,
      'bays'=>[{'kind'=>'stack','weight'=>1,'sections'=>[section,section]}]))
    generated=MockEntities.new
    KeroCabinet.generate_parts(generated,c,@model)
    rows=report([wrap(generated.instances)])
    names=rows.flat_map { |row| row[:names] }
    refute names.any? { |name| name.include?('horizontal divider') || name.include?('horizontal face frame rail') }
    assert_equal 10,names.count { |name| name.match?(/fixed wood guide \d/) }
    assert_equal generated.instances.length,rows.sum { |row| row[:quantity] }
  end
  def test_floor_seated_overlay_omits_the_unneeded_lower_guide_pair
    section={'kind'=>'drawer','weight'=>1,'drawers'=>2,'doors'=>1,'shelves'=>0}
    c=KeroCabinet.validate_config(KeroCabinet.clone_defaults.merge('drawer_slide'=>'wood_runner','style'=>'overlay','bays'=>[section]))
    generated=MockEntities.new
    KeroCabinet.generate_parts(generated,c,@model)
    rows=report([wrap(generated.instances)])
    names=rows.flat_map { |row| row[:names] }
    assert_equal 4,names.count { |name| name.match?(/fixed wood guide \d/) }
    refute names.any? { |name| name.match?(/fixed wood guide 1 /) }
    assert_equal generated.instances.length,rows.sum { |row| row[:quantity] }
  end
  def test_legacy_mdf_worktop_and_case_share_stock_rows_without_regeneration
    KeroCabinet.box(@parts,'Cabinet worktop',{name:'18 mm MDF Worktop Sheet',base:[1,1,18],type:'sheet'},0,0,0,500,800,18,{})
    rows=report(@parts.instances)
    assert_equal 1,rows.length
    assert_equal '18 mm Sheet',rows[0][:material]
    assert_equal 3,rows[0][:quantity]
    assert_includes rows[0][:names],'Cabinet worktop'
    assert_includes rows[0][:names],'Left side'
    KeroCabinet.box(@parts,'Plywood worktop',{name:'18 mm Plywood Sheet',base:[1,1,18],type:'sheet'},0,0,0,500,800,18,{})
    assert_equal 2,report(@parts.instances).length
  end
  def test_sheet_toe_kick_panels_and_cross_supports_are_counted_as_case_stock
    c=KeroCabinet.validate_config(KeroCabinet.clone_defaults.merge('toe_frame'=>false,'width'=>1800))
    generated=MockEntities.new
    KeroCabinet.generate_parts(generated,c,@model)
    rows=report([wrap(generated.instances)])
    names=rows.flat_map { |row| row[:names] }
    ['Toe kick front','Toe kick rear panel','Toe kick left side','Toe kick right side'].each { |name| assert_includes names,name }
    assert names.any? { |name| name.start_with?('Toe kick cross support') }
    refute names.any? { |name| name.start_with?('Toe frame ') }
    assert_equal generated.instances.length,rows.sum { |row| row[:quantity] }
    rows.select { |row| row[:names].any? { |name| name.start_with?('Toe kick ') } }.each do |row|
      assert_equal '18 mm Sheet',row[:material]
      assert_equal 18,row[:thickness]
    end
  end
  def test_html_escaping_and_csv_formulas_and_print_controls
    rows=report(@parts.instances)
    rows[0][:names]=['<img src=x>', '=HYPERLINK("x")']
    rows[0][:material]='=1+2'
    html=KeroCabinet.cutlist_html(rows,:selected)
    assert_includes html,'&lt;img src=x&gt;'
    refute_includes html,'<img src=x>'
    assert_includes html,'window.sketchup.print_report()'
    csv=CSV.parse(KeroCabinet.cutlist_csv(rows).delete_prefix("\uFEFF"))
    assert_equal "'=1+2",csv[1][5]
    rows[0][:names]=['=SUM(1,2)']
    assert_equal "'=SUM(1,2)",CSV.parse(KeroCabinet.cutlist_csv(rows).delete_prefix("\uFEFF"))[1][0]
    assert_equal '800',KeroCabinet.cutlist_number(800.0)
  end
end
