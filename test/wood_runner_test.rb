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
  def test_vertical_guides_and_bottom_thickness_plus_clearance_in_all_front_modes
    [true,false].product(%w[inset overlay],[6,12,18],[false,true],[false,true]).each do |frame,style,bottom,limited,thick_case|
      c,cabinet,parts=build('frame'=>frame,'style'=>style,'drawer_bottom'=>bottom,
        'frame_width'=>25,'panel'=>thick_case ? 36 : 18,
        'drawer_height_mode'=>limited ? 'limit' : 'fit','drawer_height_limit'=>60)
      opening=[c['frame'] ? c['frame_width'] : 0,c['panel']].max
      assert_equal style=='overlay' ? 6 : 8,parts.count { |p| p.name.match?(/fixed wood guide \d/) }
      refute parts.any? { |p| p.name.match?(/drawer \d+ front rail/) }
      (1..3).each do |j|
        front=find(parts,"Bay 1 drawer front #{j}")
        left=find(parts,"Bay 1 drawer #{j} left side")
        right=find(parts,"Bay 1 drawer #{j} right side")
        base=find(parts,"Bay 1 drawer #{j} bottom")
        back=find(parts,"Bay 1 drawer #{j} back rail")
        floor_seated=style=='overlay' && j==1
        rails=floor_seated ? [find(parts,'Bottom panel')] : %w[left right].map { |side| find(parts,"Bay 1 fixed wood guide #{j} #{side}") }
        lateral=%w[left right].map { |side| find(parts,"Bay 1 fixed wood guide #{j+1} #{side}") }
        assert_equal 4,parts.count { |p| p.name.start_with?("Bay 1 drawer #{j} ") }
        if j>1
          assert_in_delta front.bounds_mm[0][2],base.bounds_mm[0][2],0.001
        elsif floor_seated
          assert_in_delta c['toe']+c['panel'],base.bounds_mm[0][2],0.001
        else
          assert_operator base.bounds_mm[0][2],:>=,c['toe']+c['panel']+c['wood_runner_width']-0.001
        end
        assert_in_delta opening+1,base.bounds_mm[0][0],0.001
        assert_in_delta c['width']-opening-1,base.bounds_mm[1][0],0.001
        assert_in_delta 7,left.bounds_mm[0][0]-base.bounds_mm[0][0],0.001
        assert_in_delta 7,base.bounds_mm[1][0]-right.bounds_mm[1][0],0.001
        [left,right,base].each { |p| assert_in_delta front.bounds_mm[1][1],p.bounds_mm[0][1],0.001 }
        [left,right,back].each { |p| assert_in_delta base.bounds_mm[1][2],p.bounds_mm[0][2],0.001 }
        assert_in_delta opening,lateral[0].bounds_mm[0][0],0.001
        assert_in_delta c['width']-opening,lateral[1].bounds_mm[1][0],0.001
        assert_in_delta 2,left.bounds_mm[0][0]-lateral[0].bounds_mm[1][0],0.001
        assert_in_delta 2,lateral[1].bounds_mm[0][0]-right.bounds_mm[1][0],0.001
        rails.each do |rail|
          assert_in_delta base.bounds_mm[0][2],rail.bounds_mm[1][2],0.001
          next if floor_seated
          assert_in_delta 6,rail.bounds_mm[1][0]-rail.bounds_mm[0][0],0.001
          bearing=[base.bounds_mm[1][0],rail.bounds_mm[1][0]].min-[base.bounds_mm[0][0],rail.bounds_mm[0][0]].max
          assert_in_delta 5,bearing,0.001
          assert_equal '6 mm Sheet',rail.material.name
          parts.reject { |p| p.equal?(rail) }.each { |other| refute overlap?(rail,other),"#{rail.name} overlaps #{other.name}" }
        end
        above=find(parts,"Bay 1 fixed wood guide #{j+1} left")
        assert_in_delta bottom+2,above.bounds_mm[0][2]-rails[0].bounds_mm[1][2],0.001
        assert_in_delta 2,above.bounds_mm[0][2]-base.bounds_mm[1][2],0.001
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
  def test_flush_bottoms_recover_box_and_organizer_height_without_losing_support
    c,_cabinet,parts=build('frame'=>true,'style'=>'inset','frame_width'=>38)
    preview=KeroCabinet.generate_parts(nil,c,nil,preview:true)
    (1..3).each do |index|
      front=find(parts,"Bay 1 drawer front #{index}").bounds_mm
      bottom=find(parts,"Bay 1 drawer #{index} bottom").bounds_mm
      side=find(parts,"Bay 1 drawer #{index} left side").bounds_mm
      assert_in_delta front[0][2],bottom[0][2],0.001
      assert_in_delta side[1][2]-bottom[1][2],preview[index-1]['plan']['height'],0.001
      if index==2
        assert_in_delta front[1][2]-4,side[1][2],0.001
        old_box_bottom=front[0][2]+20
        assert_in_delta 20,old_box_bottom-bottom[0][2],0.001
      end
    end
    # A low overlay front cannot put the first bottom through the structural floor.
    c,_cabinet,parts=build('frame'=>false,'style'=>'overlay')
    first=find(parts,'Bay 1 drawer 1 bottom').bounds_mm
    floor=find(parts,'Bottom panel').bounds_mm
    assert_in_delta 0,first[0][2]-floor[1][2],0.001
    refute parts.any? { |p| p.name=='Bay 1 fixed wood guide 1 left' }
    guide=find(parts,'Bay 1 fixed wood guide 2 left').bounds_mm
    assert_in_delta first[1][2]+2,guide[0][2],0.001
    front=find(parts,'Bay 1 drawer front 1').bounds_mm
    assert_in_delta c['panel']-c['gap'],first[0][2]-front[0][2],0.001
    upper=find(parts,'Bay 1 drawer 2 bottom').bounds_mm
    front=find(parts,'Bay 1 drawer front 2').bounds_mm
    assert_in_delta front[0][2],upper[0][2],0.001
  end
  def test_overlay_floor_support_preserves_other_bays_and_clears_the_frame_when_open
    door={'kind'=>'door','weight'=>1,'doors'=>1,'drawers'=>1,'shelves'=>0}
    %w[between full].product(%w[full rails]).each do |bottom_mode,top_mode|
      c,cabinet,parts=build('style'=>'overlay','frame'=>true,'bottom_construction'=>bottom_mode,
        'top_construction'=>top_mode,'bays'=>[door,drawer(2)])
      floor=find(parts,'Bottom panel').bounds_mm
      base=find(parts,'Bay 2 drawer 1 bottom').bounds_mm
      front=find(parts,'Bay 2 drawer front 1').bounds_mm
      assert_in_delta floor[1][2],base[0][2],0.001
      assert_in_delta c['panel']-c['gap'],base[0][2]-front[0][2],0.001
      assert_in_delta c['frame_width'],find(parts,'Bay 1 bottom face frame rail').bounds_mm[1][2]-c['toe'],0.001
      assert_in_delta floor[1][2],find(parts,'Bay 2 bottom face frame rail').bounds_mm[1][2],0.001
      refute parts.any? { |part| part.name=='Bay 2 fixed wood guide 1 left' }
      original=parts.to_h { |part| [part.name,part.transformation.to_a] }
      KeroCabinet.set_interior_visibility(cabinet,1,true)
      moving=parts.select { |part| part.name=='Bay 2 drawer front 1' || part.name.start_with?('Bay 2 drawer 1 ') }
      moving.each do |part|
        parts.reject { |other| moving.include?(other) }.each { |fixed| refute overlap?(part,fixed),"#{part.name}/#{fixed.name}" }
      end
      KeroCabinet.set_interior_visibility(cabinet,'all',false)
      assert_equal original,parts.to_h { |part| [part.name,part.transformation.to_a] }
    end
  end

  def test_overlay_drawer_above_a_real_section_divider_rests_on_that_panel
    door={'kind'=>'door','weight'=>1,'doors'=>1,'drawers'=>1,'shelves'=>0}
    mixed={'kind'=>'stack','weight'=>1,'sections'=>[door,drawer(1)]}
    _c,_cabinet,parts=build('style'=>'overlay','frame'=>true,'bays'=>[mixed])
    divider=find(parts,'Bay 1 horizontal divider 1').bounds_mm
    base=find(parts,'Bay 1 section 2 drawer 1 bottom').bounds_mm
    rail=find(parts,'Bay 1 horizontal face frame rail 1').bounds_mm
    assert_in_delta divider[1][2],base[0][2],0.001
    assert_operator rail[1][2],:<=,base[0][2]+0.001
    refute parts.any? { |part| part.name=='Bay 1 section 2 fixed wood guide 1 left' }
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
      moving=parts.select { |p| p.name=='Bay 1 drawer front 1'||p.name.start_with?('Bay 1 drawer 1 ') }
      parts.select { |p| p.name.include?('fixed wood guide') }.each do |guide|
        moving.each { |part| refute overlap?(part,guide),"Open #{part.name} intersects #{guide.name}" }
      end
      KeroCabinet.set_interior_visibility(cabinet,0,false)
      assert_equal original,parts.to_h { |p| [p.name,p.transformation.to_a] }
    end
  end
  def test_mixed_bays_double_sided_opening_organizers_and_linked_regeneration
    organized=drawer(1).merge('organizers'=>[KeroCabinet.organizer_defaults.merge('type'=>'panels')])
    mixed={'kind'=>'stack','weight'=>1,'sections'=>[organized,{'kind'=>'door','weight'=>2,'doors'=>1,'drawers'=>1,'shelves'=>1}]}
    c,cabinet,parts=build('double_sided'=>true,'depth'=>1200,'bays'=>[mixed,drawer(2)],'rear_bays'=>[organized])
    assert_equal 14,parts.count { |p| p.name.match?(/fixed wood guide \d/) }
    rear=find(parts,'Rear Bay 1 drawer 1 left side')
    original=parts.to_h { |p| [p.name,p.transformation.to_a] }
    KeroCabinet.set_interior_visibility(cabinet,'all',true)
    assert_operator rear.transformation.origin[1],:>,original[rear.name][13]
    parts.select { |p| p.name.include?('fixed wood guide') }.each { |p| assert_equal original[p.name],p.transformation.to_a }
    KeroCabinet.set_interior_visibility(cabinet,'all',false)
    assert_equal original,parts.to_h { |p| [p.name,p.transformation.to_a] }
    linked=KeroCabinet.create_linked_copy(cabinet)
    KeroCabinet.build_cabinet(c.merge('wood_runner_thickness'=>9),linked)
    assert_same cabinet.definition,linked.definition
    assert_equal 'wood_runner',JSON.parse(KeroCabinet.cabinet_config_raw(cabinet))['drawer_slide']
    assert cabinet.definition.entities.instances.select { |p| p.name.match?(/fixed wood guide \d/) }.all? { |p| p.material.name=='9 mm Sheet' }
  end
  def test_legacy_overhang_is_recomputed_without_reducing_bearing
    [6,9,12].product([0.5,1,2],[1,2,4]).each do |thickness,edge_gap,box_gap|
      c,_cabinet,parts=build('wood_runner_thickness'=>thickness,'wood_side_gap'=>edge_gap,
        'wood_box_clearance'=>box_gap,'wood_bottom_overhang'=>10)
      left=find(parts,'Bay 1 drawer 1 left side');right=find(parts,'Bay 1 drawer 1 right side')
      guide_left=find(parts,'Bay 1 fixed wood guide 1 left');guide_right=find(parts,'Bay 1 fixed wood guide 1 right')
      base=find(parts,'Bay 1 drawer 1 bottom')
      assert_in_delta box_gap,left.bounds_mm[0][0]-guide_left.bounds_mm[1][0],0.001
      assert_in_delta box_gap,guide_right.bounds_mm[0][0]-right.bounds_mm[1][0],0.001
      assert_in_delta thickness-edge_gap,guide_left.bounds_mm[1][0]-base.bounds_mm[0][0],0.001
      assert_in_delta thickness+box_gap-edge_gap,c['wood_bottom_overhang'],0.001
    end
    legacy=KeroCabinet.clone_defaults.merge('drawer_slide'=>'wood_runner','wood_bottom_overhang'=>10)
    legacy.delete('wood_box_clearance')
    updated=KeroCabinet.validate_config(legacy)
    assert_equal 2,updated['wood_box_clearance']
    assert_equal 7,updated['wood_bottom_overhang']
  end
  def test_custom_settings_and_invalid_stock_or_support_fit
    c,_cabinet,parts=build('wood_runner_thickness'=>9,'wood_runner_width'=>24,'wood_bottom_overhang'=>12,'wood_side_gap'=>2,'wood_channel_clearance'=>1)
    base=find(parts,'Bay 1 drawer 1 bottom')
    assert_in_delta c['frame_width']+2,base.bounds_mm[0][0],0.001
    below=find(parts,'Bay 1 fixed wood guide 1 left')
    above=find(parts,'Bay 1 fixed wood guide 2 left')
    assert_in_delta 13,above.bounds_mm[0][2]-below.bounds_mm[1][2],0.001
    assert_in_delta 1,above.bounds_mm[0][2]-base.bounds_mm[1][2],0.001
    error=assert_raises(ArgumentError) { build('drawer_bottom'=>3) }
    assert_includes error.message,'at least 6 mm'
    assert_raises(ArgumentError) { build('wood_side_gap'=>0) }
    assert_raises(ArgumentError) { build('wood_runner_thickness'=>0) }
    assert_raises(ArgumentError) { build('wood_runner_thickness'=>18,'wood_runner_width'=>10) }
    assert_raises(ArgumentError) { build('wood_channel_clearance'=>0) }
    assert_raises(ArgumentError) { build('wood_channel_clearance'=>3) }
    assert_raises(ArgumentError) { build('wood_box_clearance'=>0.5) }
    assert_raises(ArgumentError) { build('wood_box_clearance'=>6) }
    # A dense narrow layout cannot accommodate the selected guide height.
    assert_raises(ArgumentError) { build('width'=>600,'bays'=>Array.new(6) { drawer(1) },'wood_runner_width'=>60) }
    assert_raises(ArgumentError) { build('height'=>120,'base_type'=>'none','frame'=>false,'drawer_bottom'=>24,'bays'=>[drawer(3)]) }
    legacy=KeroCabinet.clone_defaults.reject { |key,_| key.start_with?('wood_') }
    assert_equal 'side_48',KeroCabinet.validate_config(legacy)['drawer_slide']
  end
end
