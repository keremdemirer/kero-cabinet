# frozen_string_literal: true
require_relative 'sheet_dialog_test'

class SheetPriceTest < Minitest::Test
  include SheetStoreTestIsolation
  def setup
    isolate_sheet_store
    Sketchup.instance_variable_set(:@sheet_saved,nil)
    Sketchup.instance_variable_set(:@price_saved,nil)
    Sketchup.instance_variable_set(:@preference_values,{})
    @rows=[{width:500,length:500,quantity:4,thickness:18,material:'18 mm Sheet',names:['Panel']},
      {width:500,length:500,quantity:1,thickness:18,material:'18 mm Plywood Sheet',names:['Other panel']}]
    @settings=KeroCabinet.sheet_defaults.merge('width'=>1000,'length'=>1000,'edge'=>0,'kerf'=>0)
    @key=KeroCabinet.sheet_price_profile('18 mm Sheet',18)
    @other=KeroCabinet.sheet_price_profile('18 mm Plywood Sheet',18)
  end
  def test_mdf_worktop_and_case_use_one_price_and_pack_together
    rows=[{material:'18 mm Sheet',thickness:18,width:500,length:1000,quantity:1,names:['Side']},
      {material:'18 mm MDF Worktop Sheet',thickness:18,width:500,length:1000,quantity:1,names:['Worktop']}]
    assert_equal 1,KeroCabinet.sheet_price_groups(rows).length
    settings=KeroCabinet.validate_sheet_settings(@settings.merge('prices'=>{@key=>'2850'}))
    plan=KeroCabinet.sheet_layout(rows,settings)
    assert_equal 1,plan[:groups].length
    assert_equal 1,plan[:groups][0][:sheets].length
    assert_equal 2,plan[:groups][0][:sheets][0][:pieces].length
    assert_equal 285000,KeroCabinet.sheet_group_cost(plan,plan[:groups][0])[:total_cents]
    html=KeroCabinet.sheet_layout_html(plan)
    assert_includes html,'Sheet 1 - 18 mm - 2 pieces'
    assert_equal [1,2],plan[:groups][0][:sheets][0][:pieces].map { |piece| piece[:row] }.sort
    custom=rows+[rows[1].merge(material:'18 mm Plywood Sheet')]
    assert_equal 2,KeroCabinet.sheet_price_groups(custom).length
  end

  def test_legacy_worktop_rates_are_reused_with_generic_sheet_rate_taking_priority
    generic=KeroCabinet.sheet_price_catalog_key('18 mm Sheet',18,@settings)
    parts=JSON.parse(generic);parts[0]='18 mm MDF Worktop Sheet';legacy=JSON.generate(parts)
    KeroCabinet.write_sheet_record('sheet_prices_v2',{legacy=>'2850.00'})
    assert_equal '2850.00',KeroCabinet.read_sheet_price_catalog[generic]
    KeroCabinet.write_sheet_record('sheet_prices_v2',{generic=>'3000.00',legacy=>'2850.00'})
    assert_equal '3000.00',KeroCabinet.read_sheet_price_catalog[generic]
    old_profile=JSON.generate(['18 mm MDF Worktop Sheet','18'])
    normalized=KeroCabinet.validate_sheet_settings(@settings.merge('prices'=>{@key=>'3000',old_profile=>'2850'}))
    assert_equal({@key=>'3000.00'},normalized['prices'])
  end

  def test_divider_mdf_alias_shares_sheet_count_and_saved_price
    key=KeroCabinet.sheet_price_profile('6 mm Sheet',6)
    rows=['6 mm MDF Sheet','6 mm Sheet'].map { |m| {material:m,thickness:6,width:500,length:1000,quantity:1,names:['Panel']} }
    assert_equal 1,KeroCabinet.sheet_price_groups(rows).length
    settings=KeroCabinet.validate_sheet_settings(@settings.merge('prices'=>{key=>'1200'}))
    plan=KeroCabinet.sheet_layout(rows,settings)
    assert_equal 1,plan[:groups].length
    assert_equal 1,plan[:groups][0][:sheets].length
    assert_equal 120000,KeroCabinet.sheet_group_cost(plan,plan[:groups][0])[:total_cents]
    generic=KeroCabinet.sheet_price_catalog_key('6 mm Sheet',6,@settings)
    parts=JSON.parse(generic);parts[0]='6 mm MDF Sheet'
    KeroCabinet.write_sheet_record('sheet_prices_v2',{JSON.generate(parts)=>'1200.00'})
    assert_equal '1200.00',KeroCabinet.read_sheet_price_catalog[generic]
    refute_equal key,KeroCabinet.sheet_price_profile('6 mm Plywood Sheet',6)
  end

  def test_decimal_prices_are_exact_and_invalid_values_are_rejected
    assert_equal 125075,KeroCabinet.sheet_price_cents('1250,75')
    assert_equal 10,KeroCabinet.sheet_price_cents('0.1')
    assert_equal 0,KeroCabinet.sheet_price_cents('0')
    assert_nil KeroCabinet.sheet_price_cents(' ')
    assert_equal '1,250.75',KeroCabinet.sheet_money(125075)
    %w[-1 NaN Infinity 1.234 1,000.00 =12].each { |value| assert_raises(ArgumentError) { KeroCabinet.sheet_price_cents(value) } }
  end
  def test_cost_uses_whole_sheets_and_sums_distinct_material_rates
    plan=KeroCabinet.sheet_layout(@rows,@settings.merge('prices'=>{@key=>'1250.25',@other=>'2000.10'}))
    costs=plan[:groups].map { |g| KeroCabinet.sheet_group_cost(plan,g) }
    assert_equal 325035,costs.sum { |c| c[:total_cents] }
    summary=KeroCabinet.sheet_usage_summary(plan).first
    assert_equal 2,summary[:sheets]
    assert_equal 325035,summary[:cost_cents]
    assert_equal 0,summary[:unpriced_sheets]
    html=KeroCabinet.cutlist_html(@rows,:all,plan)
    assert_includes html,'3,250.35'
    assert_includes html,'Unit price'
    assert_includes html,'Total sheet cost'
    refute_includes html,'Known subtotal - INCOMPLETE'
  end
  def test_blank_price_is_not_free_and_oversized_parts_keep_cost_partial
    plan=KeroCabinet.sheet_layout(@rows,@settings.merge('prices'=>{@key=>'0'}))
    summary=KeroCabinet.sheet_usage_summary(plan).first
    assert_equal 1,summary[:unpriced_sheets]
    assert_equal 0,summary[:cost_cents]
    assert_includes KeroCabinet.sheet_cost_html(plan),'1 sheets have no unit price'
    oversized=@rows+[ @rows[0].merge(width:1500,length:2000,quantity:1) ]
    plan=KeroCabinet.sheet_layout(oversized,@settings.merge('prices'=>{@key=>'10',@other=>'0'}))
    html=KeroCabinet.sheet_cost_html(plan)
    assert_includes html,'Known subtotal - INCOMPLETE'
    assert_includes html,'1 oversized parts are not fitted or costed'
    assert_equal 1000,KeroCabinet.sheet_usage_summary(plan).first[:cost_cents]
  end
  def test_catalog_preserves_other_sizes_currencies_and_pending_edits
    settings=KeroCabinet.validate_sheet_settings(@settings.merge('prices'=>{@key=>'1250,25',@other=>''}))
    old_key=KeroCabinet.sheet_price_catalog_key('18 mm Sheet',18,settings.merge('width'=>2100,'length'=>2800))
    usd_key=KeroCabinet.sheet_price_catalog_key('18 mm Sheet',18,settings.merge('currency'=>'USD'))
    catalog={old_key=>'2200.00'}
    KeroCabinet.write_sheet_record('sheet_prices_v2',catalog)
    KeroCabinet.save_sheet_price_catalog(@rows,settings,catalog,{usd_key=>'45.50'})
    saved=KeroCabinet.read_sheet_price_catalog
    assert_equal '2200.00',saved[old_key]
    assert_equal '45.50',saved[usd_key]
    key=KeroCabinet.sheet_price_catalog_key('18 mm Sheet',18,settings)
    assert_equal '1250.25',saved[key]
    assert_equal key,KeroCabinet.sheet_price_catalog_key('18 mm Sheet',18,settings.merge('width'=>settings['length'],'length'=>settings['width']))
    refute_equal key,KeroCabinet.sheet_price_catalog_key('18 mm Sheet',12,settings)
    refute_equal key,KeroCabinet.sheet_price_catalog_key('18 mm Plywood Sheet',18,settings)
    KeroCabinet.save_sheet_price_catalog(@rows,settings.merge('prices'=>{@key=>nil}),saved)
    refute KeroCabinet.read_sheet_price_catalog.key?(key)
    assert KeroCabinet.read_sheet_price_catalog.key?(usd_key)
    assert_raises(ArgumentError) { KeroCabinet.save_sheet_price_catalog(@rows,settings,saved,{'bogus'=>'1'}) }
  end
  def test_prompt_restores_saved_catalog_and_print_has_cost_totals
    key=KeroCabinet.sheet_price_catalog_key('18 mm Sheet',18,@settings)
    Sketchup.write_default('KeroCabinet','sheet_prices_v1',JSON.generate({key=>'100.00'}))
    Sketchup.write_default('KeroCabinet','sheet_settings',JSON.generate(@settings))
    KeroCabinet.show_sheet_setup(@rows,:all)
    prompt=UI::HtmlDialog.dialogs.last
    assert_includes prompt.html,'100.00'
    prompt.callbacks['generate_layout'].call(nil,JSON.generate(@settings.merge('prices'=>{@key=>'100',@other=>'200'})))
    report=UI::HtmlDialog.dialogs.last
    assert_includes report.html,'300.00'
    assert_includes report.html,'Sheet costs (TRY)'
    Dir.mktmpdir do |directory|
      Dir.stub(:tmpdir,directory) { report.callbacks['print_report'].call(nil) }
      html=File.read(URI::DEFAULT_PARSER.unescape(UI.opened_url.sub('file://','')))
      assert_includes html,'Sheet costs (TRY)'
      assert_includes html,'300.00'
    end
  end
  def test_quote_sensitive_native_preference_backend_round_trips_encoded_records
    storage={}
    writer=lambda { |_section,key,value| storage[key]=value;true }
    reader=lambda do |_section,key,fallback|
      storage.key?(key) ? eval('"'+storage[key]+'"') : fallback
    end
    Sketchup.stub(:write_default,writer) do
      Sketchup.stub(:read_default,reader) do
        storage['sheet_settings']=JSON.generate(@settings)
        assert_raises(SyntaxError) { Sketchup.read_default('KeroCabinet','sheet_settings','') }
        assert_nil KeroCabinet.read_sheet_record('sheet_settings_v2','sheet_settings')
        settings=KeroCabinet.validate_sheet_settings(@settings.merge('prices'=>{@key=>'1234.50'}))
        KeroCabinet.save_sheet_price_catalog(@rows,settings,{})
        KeroCabinet.write_sheet_record('sheet_settings_v2',settings)
        assert_equal settings,KeroCabinet.read_sheet_record('sheet_settings_v2')
        catalog=KeroCabinet.read_sheet_price_catalog
        key=KeroCabinet.sheet_price_catalog_key('18 mm Sheet',18,settings)
        assert_equal '1234.50',catalog[key]
        refute storage.key?('sheet_prices_v2')
        assert File.file?(KeroCabinet.sheet_preferences_path)
      end
    end
  end
  def test_autosave_survives_cancel_and_a_fresh_ruby_process_without_native_preferences
    require 'open3'
    require 'rbconfig'
    KeroCabinet.show_sheet_setup(@rows,:all)
    prompt=UI::HtmlDialog.dialogs.last
    count=UI::HtmlDialog.dialogs.length
    settings=@settings.merge('prices'=>{@key=>'1234.50',@other=>'2000'})
    Sketchup.stub(:write_default,false) do
      # Price saving must not depend on a successful packing/report operation.
      KeroCabinet.stub(:sheet_layout,lambda { |*_args| raise 'Packing must not run during autosave' }) do
        prompt.callbacks['save_prices'].call(nil,JSON.generate(settings.merge('request_id'=>1)))
      end
    end
    assert_includes prompt.scripts.last,'sheetPricesSaved(1)'
    assert_equal count,UI::HtmlDialog.dialogs.length
    prompt.callbacks['cancel_setup'].call(nil)
    Sketchup.instance_variable_set(:@preference_values,{})
    code=<<~CODE
      require File.expand_path('./test/geometry_test.rb')
      path=ARGV.fetch(0)
      KeroCabinet.define_singleton_method(:sheet_preferences_path) { path }
      Sketchup.define_singleton_method(:read_default) { |_section,_key,fallback| fallback }
      puts JSON.generate({'settings'=>KeroCabinet.read_sheet_record('sheet_settings_v2'),'catalog'=>KeroCabinet.read_sheet_price_catalog})
    CODE
    stdout,stderr,status=Open3.capture3(RbConfig.ruby,'-e',code,KeroCabinet.sheet_preferences_path,
      chdir:File.expand_path('..',__dir__))
    assert status.success?,stderr
    saved=JSON.parse(stdout.lines.last)
    assert_equal '1234.50',saved['settings']['prices'][@key]
    assert_equal 1000.0,saved['settings']['width']
    key=KeroCabinet.sheet_price_catalog_key('18 mm Sheet',18,@settings)
    assert_equal '1234.50',saved['catalog'][key]
    KeroCabinet.show_sheet_setup(@rows,:all)
    assert_includes UI::HtmlDialog.dialogs.last.html,'1234.50'
  end

  def test_stale_catalog_does_not_resurrect_deleted_or_overwrite_newer_profiles
    settings=KeroCabinet.validate_sheet_settings(@settings.merge('prices'=>{@key=>'10'}))
    KeroCabinet.save_sheet_price_catalog(@rows,settings)
    old=KeroCabinet.read_sheet_price_catalog
    key=KeroCabinet.sheet_price_catalog_key('18 mm Sheet',18,settings)
    KeroCabinet.save_sheet_price_catalog(@rows,settings.merge('prices'=>{@key=>nil}))
    KeroCabinet.save_sheet_price_catalog(@rows,settings.merge('currency'=>'USD'),old)
    refute KeroCabinet.read_sheet_price_catalog.key?(key)
    usd=KeroCabinet.sheet_price_catalog_key('18 mm Sheet',18,settings.merge('currency'=>'USD'))
    assert_equal '10.00',KeroCabinet.read_sheet_price_catalog[usd]
  end

  def test_corrupt_file_is_reported_and_never_replaced_with_an_empty_catalog
    path=KeroCabinet.sheet_preferences_path
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path,'broken JSON')
    assert_raises(ArgumentError) { KeroCabinet.read_sheet_price_catalog }
    assert_raises(ArgumentError) { KeroCabinet.write_sheet_record('sheet_prices_v2',{}) }
    assert_equal 'broken JSON',File.read(path)
  end

  def test_autosave_reports_write_failure_instead_of_claiming_success
    KeroCabinet.show_sheet_setup(@rows,:all)
    prompt=UI::HtmlDialog.dialogs.last
    File.stub(:rename,lambda { |*_args| raise Errno::EACCES,'Blocked test write' }) do
      prompt.callbacks['save_prices'].call(nil,JSON.generate(@settings.merge('prices'=>{@key=>'10'},'request_id'=>2)))
    end
    assert_includes prompt.scripts.last,'sheetError('
    refute_includes prompt.scripts.last,'sheetPricesSaved('
    refute File.exist?(KeroCabinet.sheet_preferences_path)
  end

  def test_failed_file_replacement_preserves_previous_saved_prices
    KeroCabinet.write_sheet_record('sheet_prices_v2',{'saved'=>'10.00'})
    before=File.binread(KeroCabinet.sheet_preferences_path)
    File.stub(:rename,lambda { |*_args| raise Errno::EACCES,'Blocked test write' }) do
      error=assert_raises(ArgumentError) { KeroCabinet.write_sheet_record('sheet_prices_v2',{'new'=>'20.00'}) }
      assert_includes error.message,'could not be saved'
    end
    assert_equal before,File.binread(KeroCabinet.sheet_preferences_path)
    assert_equal({'saved'=>'10.00'},KeroCabinet.read_sheet_record('sheet_prices_v2'))
  end

end
