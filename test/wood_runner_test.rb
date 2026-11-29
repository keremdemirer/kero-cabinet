# frozen_string_literal: true
require_relative 'linked_copy_test'

class WoodRunnerTest < Minitest::Test
  def drawer(count=3)
    {'kind'=>'drawer','weight'=>1,'drawers'=>count,'doors'=>1,'shelves'=>0}
  end
  def build(extra={})
    c=KeroCabinet.validate_config(KeroCabinet.clone_defaults.merge('drawer_slide'=>'wood_runner','bays'=>[drawer]).merge(extra))
    model=LinkedMock::Model.new
    Sketchup.active_model=model
    cabinet=KeroCabinet.build_cabinet(c,nil)
    [c,cabinet,cabinet.definition.entities.instances]
  end
  def find(parts,name); parts.find { |p| p.name==name } || flunk("Missing #{name}"); end
  def overlap?(a,b)
    lo,hi=a.bounds_mm; other_lo,other_hi=b.bounds_mm
    3.times.all? { |axis| [hi[axis],other_hi[axis]].min-[lo[axis],other_lo[axis]].max>0.001 }
  end
  def test_single_front_bottom_bearing_and_clearances_in_all_front_modes
    [true,false].product(%w[inset overlay],[6,12,18],[false,true],[false,true]).each do |frame,style,bottom,limited,thick_case|
      c,cabinet,parts=build('frame'=>frame,'style'=>style,'drawer_bottom'=>bottom,
        'frame_width'=>25,'panel'=>thick_case ? 36 : 18,
        'drawer_height_mode'=>limited ? 'limit' : 'fit','drawer_height_limit'=>60)
      opening=[c['frame'] ? c['frame_width'] : 0,c['panel']].max
      assert_equal 6,parts.count { |p| p.name.include?('fixed wood runner') }
      refute parts.any? { |p| p.name.match?(/drawer \d+ front rail/) }
      (1..3).each do |j|
        front=find(parts,"Bay 1 drawer front #{j}")
        left=find(parts,"Bay 1 drawer #{j} left side")
        right=find(parts,"Bay 1 drawer #{j} right side")
        base=find(parts,"Bay 1 drawer #{j} bottom")
        back=find(parts,"Bay 1 drawer #{j} back rail")
        rails=%w[left right].map { |side| find(parts,"Bay 1 fixed wood runner #{j} #{side}") }
        assert_equal 4,parts.count { |p| p.name.start_with?("Bay 1 drawer #{j} ") }
        assert_in_delta opening+1,base.bounds_mm[0][0],0.001
        assert_in_delta c['width']-opening-1,base.bounds_mm[1][0],0.001
        assert_in_delta 10,left.bounds_mm[0][0]-base.bounds_mm[0][0],0.001
        assert_in_delta 10,base.bounds_mm[1][0]-right.bounds_mm[1][0],0.001
        [left,right,base].each { |p| assert_in_delta front.bounds_mm[1][1],p.bounds_mm[0][1],0.001 }
        [left,right,back].each { |p| assert_in_delta base.bounds_mm[1][2],p.bounds_mm[0][2],0.001 }
        assert_in_delta c['panel'],rails[0].bounds_mm[0][0],0.001
        assert_in_delta c['width']-c['panel'],rails[1].bounds_mm[1][0],0.001
        rails.each do |rail|
          assert_in_delta 6,rail.bounds_mm[1][2]-rail.bounds_mm[0][2],0.001
          assert_in_delta base.bounds_mm[0][2],rail.bounds_mm[1][2],0.001
          bearing=[base.bounds_mm[1][0],rail.bounds_mm[1][0]].min-[base.bounds_mm[0][0],rail.bounds_mm[0][0]].max
          assert_in_delta 19,bearing,0.001
          assert_equal '6 mm Sheet',rail.material.name
          parts.reject { |p| p.equal?(rail) }.each { |other| refute overlap?(rail,other),"#{rail.name} overlaps #{other.name}" }
        end
        assert_in_delta c['drawer_rear_gap'],KeroCabinet.case_depth(c)-base.bounds_mm[1][1],0.001
        # The wider bottom must pass through the frame without colliding.
        assembly=parts.select { |p| p.name.start_with?("Bay 1 drawer #{j} ") }
        assembly.each { |p| parts.select { |q| q.name.include?('face frame') }.each { |q| refute overlap?(p,q) } }
      end
      preview=KeroCabinet.generate_parts(nil,c,nil,preview:true).first['plan']
      left=find(parts,'Bay 1 drawer 1 left side');right=find(parts,'Bay 1 drawer 1 right side');back=find(parts,'Bay 1 drawer 1 back rail')
      assert_in_delta right.bounds_mm[0][0]-left.bounds_mm[1][0],preview['width'],0.001
      assert_in_delta back.bounds_mm[0][1]-left.bounds_mm[0][1],preview['depth'],0.001
    end
  end
  def test_opening_keeps_rails_fixed_and_restores_drawer_exactly
    _c,cabinet,parts=build
    original=parts.to_h { |p| [p.name,p.transformation.to_a] }
    side=find(parts,'Bay 1 drawer 1 left side')
    travel=(side.bounds_mm[1][1]-side.bounds_mm[0][1])*0.45
    3.times do
      KeroCabinet.set_interior_visibility(cabinet,0,true)
      parts.each do |part|
        expected=original[part.name].dup
        expected[13]-=KeroCabinet.mm(travel) if part.name=='Bay 1 drawer front 1'||part.name.start_with?('Bay 1 drawer 1 ')
        expected.zip(part.transformation.to_a).each { |a,b| assert_in_delta a,b,1e-9,part.name }
      end
      KeroCabinet.set_interior_visibility(cabinet,0,false)
      assert_equal original,parts.to_h { |p| [p.name,p.transformation.to_a] }
    end
  end
  def test_mixed_bays_double_sided_opening_organizers_and_linked_regeneration
    organized=drawer(1).merge('organizers'=>[KeroCabinet.organizer_defaults.merge('type'=>'panels')])
    mixed={'kind'=>'stack','weight'=>1,'sections'=>[organized,{'kind'=>'door','weight'=>2,'doors'=>1,'drawers'=>1,'shelves'=>1}]}
    c,cabinet,parts=build('double_sided'=>true,'depth'=>1200,'bays'=>[mixed,drawer(2)],'rear_bays'=>[organized])
    assert_equal 8,parts.count { |p| p.name.include?('fixed wood runner') }
    rear=find(parts,'Rear Bay 1 drawer 1 left side')
    original=parts.to_h { |p| [p.name,p.transformation.to_a] }
    KeroCabinet.set_interior_visibility(cabinet,'all',true)
    assert_operator rear.transformation.origin[1],:>,original[rear.name][13]
    parts.select { |p| p.name.include?('fixed wood runner') }.each { |p| assert_equal original[p.name],p.transformation.to_a }
    KeroCabinet.set_interior_visibility(cabinet,'all',false)
    assert_equal original,parts.to_h { |p| [p.name,p.transformation.to_a] }
    linked=KeroCabinet.create_linked_copy(cabinet)
    KeroCabinet.build_cabinet(c.merge('wood_runner_thickness'=>9),linked)
    assert_same cabinet.definition,linked.definition
    assert_equal 'wood_runner',JSON.parse(KeroCabinet.cabinet_config_raw(cabinet))['drawer_slide']
    assert cabinet.definition.entities.instances.select { |p| p.name.include?('fixed wood runner') }.all? { |p| p.material.name=='9 mm Sheet' }
  end
  def test_custom_settings_and_invalid_stock_or_support_fit
    c,_cabinet,parts=build('wood_runner_thickness'=>9,'wood_runner_width'=>24,'wood_bottom_overhang'=>12,'wood_side_gap'=>2)
    base=find(parts,'Bay 1 drawer 1 bottom')
    assert_in_delta c['frame_width']+2,base.bounds_mm[0][0],0.001
    error=assert_raises(ArgumentError) { build('drawer_bottom'=>3) }
    assert_includes error.message,'at least 6 mm'
    assert_raises(ArgumentError) { build('wood_side_gap'=>0) }
    assert_raises(ArgumentError) { build('wood_runner_thickness'=>0) }
    assert_raises(ArgumentError) { build('wood_runner_thickness'=>18,'wood_runner_width'=>10) }
    # Six narrow bays cannot accommodate two 60 mm support ledges each.
    assert_raises(ArgumentError) { build('width'=>600,'bays'=>Array.new(6) { drawer(1) },'wood_runner_width'=>60) }
    assert_raises(ArgumentError) { build('height'=>120,'base_type'=>'none','frame'=>false,'drawer_bottom'=>24,'bays'=>[drawer(3)]) }
    legacy=KeroCabinet.clone_defaults.reject { |key,_| key.start_with?('wood_') }
    assert_equal 'side_48',KeroCabinet.validate_config(legacy)['drawer_slide']
  end
end
