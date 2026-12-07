# frozen_string_literal: true
require_relative 'linked_copy_test'

module LinkedMock
  class Instance
    attr_accessor :locked, :parent_entities
    def locked?; !!locked; end
    def definition=(value)
      @definition.instances.delete(self)
      @definition=value
      value.instances << self
    end
    def erase!
      parent_entities.instances.delete(self)
      definition.instances.delete(self)
      @erased=true
    end
    def valid?; !@erased; end
  end
  class Entities
    alias_method :original_migration_add_instance, :add_instance
    def add_instance(definition,transform)
      original_migration_add_instance(definition,transform).tap { |part| part.parent_entities=self }
    end
  end
  class Selection
    def add(items);items.is_a?(Array) ? concat(items) : self << items;end
  end
  class Model
    attr_reader :operations
    def entities; active_entities; end
    def start_operation(*args); (@operations||=[]) << [:start,args.first]; end
    def commit_operation; (@operations||=[]) << [:commit]; end
    def abort_operation; (@operations||=[]) << [:abort]; end
  end
end

class MigrationTest < Minitest::Test
  def setup
    @model=LinkedMock::Model.new
    Sketchup.active_model=@model
    @c=KeroCabinet.validate_config(KeroCabinet.clone_defaults)
  end
  def cabinet
    KeroCabinet.build_cabinet(@c,nil).tap { |part| part.set_attribute(KeroCabinet::DICT,'version','0.5.0') }
  end
  def pose(part)
    part.definition.entities.instances.to_h { |p| [p.name,p.transformation.to_a] }
  end
  def test_modular_bench_migration_preserves_independent_roots_and_open_drawers
    objects=KeroCabinet.create_modular_bench(@c,'casters')
    positions=objects.map { |p| p.transformation.to_a }
    KeroCabinet.set_interior_visibility(objects[1],0,true)
    original=objects.map { |part| pose(part) }
    plan=KeroCabinet.prepare_migration(@model)
    assert_equal 3,plan[:jobs].length
    KeroCabinet.migrate_all(@model,plan)
    assert_equal positions,objects.map { |p| p.transformation.to_a }
    assert_equal original,objects.map { |part| pose(part) }
    assert_equal 3,@model.selection.length
    assert_equal 3,objects.map(&:definition).uniq.length
    assert_equal %w[casters module module],objects.map { |p| JSON.parse(KeroCabinet.cabinet_config_raw(p))['modular_part'] }
  end
  def legacy_modular_fixture
    raw=KeroCabinet.clone_defaults.merge('design_mode'=>'modular','modular_part'=>'module',
      'height'=>386,'modular_profile'=>'gridfinity12x12-582x552-all12mm-40pitch-9u-v3',
      'modular_drawers'=>[{'start'=>8,'units'=>2},{'start'=>1,'units'=>2},{'start'=>3,'units'=>3},{'start'=>6,'units'=>1}])
    item=KeroCabinet.build_cabinet(KeroCabinet.validate_config(raw),nil)
    item.definition.set_attribute(KeroCabinet::DICT,'config',JSON.generate(raw))
    item.set_attribute(KeroCabinet::DICT,'config',JSON.generate(raw))
    item.definition.set_attribute(KeroCabinet::DICT,'interior_open_fronts',JSON.generate(['Modular drawer front 1','Modular drawer front 2']))
    item
  end
  def test_legacy_modular_migration_drops_out_of_range_drawers_and_remaps_open_state
    first=legacy_modular_fixture
    linked=KeroCabinet.create_linked_copy(first)
    ordinary=legacy_modular_fixture
    targets=[first,linked,ordinary]
    before=targets.map { |p| [KeroCabinet.cabinet_config_raw(p),p.transformation.to_a] }
    plan=KeroCabinet.prepare_migration(@model)
    assert_equal 3,plan[:removed_drawers]
    assert_equal 2,plan[:jobs].length
    assert_equal before,targets.map { |p| [KeroCabinet.cabinet_config_raw(p),p.transformation.to_a] }
    KeroCabinet.migrate_all(@model,plan)
    targets.each_with_index do |item,index|
      c=JSON.parse(KeroCabinet.cabinet_config_raw(item))
      assert_equal 386,c['height']
      assert_equal [{'start'=>1,'units'=>2},{'start'=>3,'units'=>3},{'start'=>6,'units'=>1}],c['modular_drawers']
      assert_equal before[index][1],item.transformation.to_a
      assert_equal ['Modular drawer front 1'],KeroCabinet.interior_hidden_fronts(item.definition)
      parts=item.definition.entities.instances
      assert_equal 3,parts.count { |p| p.name.match?(/Modular drawer front/) }
      assert_equal 12,parts.count { |p| p.name.include?('fixed wood guide') }
    end
    assert_same first.definition,linked.definition
    refute_same first.definition,ordinary.definition
    again=KeroCabinet.prepare_migration(@model)
    assert_equal 0,again[:removed_drawers]
    configs=targets.map { |p| KeroCabinet.cabinet_config_raw(p) }
    KeroCabinet.migrate_all(@model,again)
    assert_equal configs,targets.map { |p| KeroCabinet.cabinet_config_raw(p) }
  end
  def test_corrupt_legacy_layout_is_not_silently_deleted
    item=legacy_modular_fixture
    raw=JSON.parse(KeroCabinet.cabinet_config_raw(item))
    raw['modular_drawers'][1]['start']=8
    item.definition.set_attribute(KeroCabinet::DICT,'config',JSON.generate(raw))
    item.set_attribute(KeroCabinet::DICT,'config',JSON.generate(raw))
    before=pose(item)
    error=assert_raises(ArgumentError) { KeroCabinet.prepare_migration(@model) }
    assert_includes error.message,'overlapping'
    assert_equal before,pose(item)
  end
  def test_all_cabinets_keep_transforms_open_pose_selection_and_linked_family
    first=cabinet
    linked=KeroCabinet.create_linked_copy(first)
    ordinary=cabinet
    KeroCabinet.set_interior_visibility(first,1,true)
    original_pose=pose(first)
    first.transformation=Geom::Transformation.new([23,45,6])*Geom::Transformation.rotation([0,0,0],Z_AXIS,0.4)
    positions=[first,linked,ordinary].map { |p| p.transformation.to_a }
    @model.selection.clear
    @model.selection.add([first,ordinary])
    plan=KeroCabinet.prepare_migration(@model)
    assert_equal 3,plan[:cabinets]
    assert_equal 2,plan[:jobs].length
    before=@model.operations.length
    KeroCabinet.migrate_all(@model,plan)
    assert_equal [[:start,"Migrate all Kero Cabinets to #{KeroCabinet::VERSION}"],[:commit]],@model.operations[before..-1]
    assert_same first.definition,linked.definition
    assert_equal positions,[first,linked,ordinary].map { |p| p.transformation.to_a }
    assert_equal original_pose,pose(first)
    assert_equal [first,ordinary],@model.selection
    [first,linked,ordinary].each { |part| assert_equal KeroCabinet::VERSION,part.get_attribute(KeroCabinet::DICT,'version') }
    KeroCabinet.migrate_all(@model)
    assert_equal original_pose,pose(first)
  end
  def test_wood_runner_migration_preserves_one_front_and_fixed_support_poses
    @c=KeroCabinet.validate_config(@c.merge('drawer_slide'=>'wood_runner'))
    first=cabinet
    KeroCabinet.set_interior_visibility(first,1,true)
    before=pose(first)
    KeroCabinet.migrate_all(@model)
    assert_equal before,pose(first)
    parts=first.definition.entities.instances
    assert_equal 10,parts.count { |part| part.name.match?(/fixed wood guide \d/) }
    refute parts.any? { |part| part.name.match?(/drawer \d+ front rail/) }
    assert_equal 'wood_runner',JSON.parse(KeroCabinet.cabinet_config_raw(first))['drawer_slide']
  end
  def test_nested_shared_containers_are_scanned_once_and_unused_definitions_ignored
    container=@model.definitions.add('Container')
    nested=cabinet
    @model.entities.instances.delete(nested)
    container.entities.instances << nested
    nested.parent_entities=container.entities
    2.times { @model.entities.add_instance(container,Geom::Transformation.new) }
    unused=@model.definitions.add('Unused container')
    unused.entities.add_instance(nested.definition,Geom::Transformation.new).set_attribute(KeroCabinet::DICT,'config',JSON.generate(@c))
    plan=KeroCabinet.prepare_migration(@model)
    assert_equal 1,plan[:cabinets]
    assert_equal nested,plan[:jobs].first[:instance]
    KeroCabinet.migrate_all(@model,plan)
    assert_equal KeroCabinet::VERSION,nested.get_attribute(KeroCabinet::DICT,'version')
    @model.entities.instances.find { |part| part.definition==container }.locked=true
    error=assert_raises(ArgumentError) { KeroCabinet.prepare_migration(@model) }
    assert_match(/containing group is locked/,error.message)
  end
  def test_locked_shared_parent_and_invalid_config_stop_before_changes
    part=cabinet
    original=pose(part)
    part.locked=true
    before=@model.operations.length
    error=assert_raises(ArgumentError) { KeroCabinet.migrate_all(@model) }
    assert_match(/locked/,error.message)
    assert_equal before,@model.operations.length
    assert_equal original,pose(part)
    part.locked=false
    part.set_attribute(KeroCabinet::DICT,'config','broken json')
    assert_raises(ArgumentError) { KeroCabinet.migrate_all(@model) }
    assert_equal before,@model.operations.length
    assert_equal original,pose(part)
  end
  def test_worktop_preserves_placement_and_is_updated_in_place
    config=KeroCabinet.validate_worktop('name'=>'Top','material'=>'MDF','thickness'=>30,'x'=>0,'y'=>0,'z'=>850,'width'=>1200,'depth'=>600,
      'front_overhang'=>0,'rear_overhang'=>0,'left_overhang'=>0,'right_overhang'=>0)
    geometry=KeroCabinet.worktop_geometry(config)
    top=KeroCabinet.box(@model.entities,'Top',geometry[:stock],*geometry[:origin],*geometry[:size],{})
    top.set_attribute(KeroCabinet::DICT,'worktop_config',JSON.generate(config))
    top.transformation=Geom::Transformation.new([10,20,30])*top.transformation
    transform=top.transformation.to_a
    definition=top.definition
    @model.selection.clear
    @model.selection.add(top)
    plan=KeroCabinet.migrate_all(@model)
    assert_equal 1,plan[:worktops]
    assert_equal [top],@model.entities.instances
    assert top.valid?
    assert_equal transform,top.transformation.to_a
    assert_same definition,top.definition
    assert_equal [top],@model.selection
    assert_equal KeroCabinet::VERSION,top.get_attribute(KeroCabinet::DICT,'version')
  end
  def test_runtime_failure_uses_one_abort_without_nested_operations
    part=cabinet
    plan=KeroCabinet.prepare_migration(@model)
    part.define_singleton_method(:make_unique) { raise 'Injected failure' }
    before=@model.operations.length
    assert_raises(RuntimeError) { KeroCabinet.migrate_all(@model,plan) }
    assert_equal [[:start,"Migrate all Kero Cabinets to #{KeroCabinet::VERSION}"],[:abort]],@model.operations[before..-1]
  end
end
