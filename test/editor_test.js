// Exercise the real embedded editor script without a browser or dependencies.
const fs = require('fs');
const path = require('path');
const vm = require('vm');
const assert = require('assert');
const {execFileSync} = require('child_process');
const root = path.resolve(__dirname, '..');
const source = fs.readFileSync(path.join(root, 'kero_cabinet/core.rb'), 'utf8');
const start = source.indexOf('  def dialog_html');
const core = source.slice(start,source.indexOf('  unless file_loaded?',start));
const output = execFileSync('ruby', ['-e', "require File.expand_path('./test/geometry_test.rb'); puts JSON.generate(KeroCabinet.clone_defaults)"], {cwd:root,encoding:'utf8'});
const initial = JSON.parse(output.trim().split('\n').pop());
let script = core.slice(core.indexOf('  def dialog_html')).match(/<script>([\s\S]*?)<\/script>/)[1].replace('/* INITIAL_CONFIG */ null', JSON.stringify(initial));
const elements = {}, listeners = {};
let submitted = null, focused = null;
const radios = ['sides_full','top_bottom_full'].map(value=>({value,checked:false}));
function attr(tag,key){const m=tag.match(new RegExp('(?:^|\\s)'+key+'="([^"]*)"'));return m?m[1]:null;}
const panelStarts = ['size','layout','build','base','worktop'].map(key=>[key,core.indexOf('id="panel-'+key+'"')]).sort((a,b)=>a[1]-b[1]);
for(const match of core.matchAll(/<(?:input|select|button|div|p|span|section|details|nav)[^>]*\bid="([\w-]+)"[^>]*>/g)){
 const id=match[1],tag=match[0];let value='';
 const panel=panelStarts.filter(([,offset])=>offset<match.index).pop();
 const attrs={};const parent=id==='frame_width'||id==='frame_depth'?{tagName:'DETAILS',open:false,parentElement:null}:{hidden:false,parentElement:null};
 elements[id]={id,type:attr(tag,'type'),hidden:/\bhidden\b/.test(tag),disabled:false,checked:false,min:attr(tag,'min')||'',max:attr(tag,'max')||'',dataset:{panel:attr(tag,'data-panel'),tab:attr(tag,'data-tab')},parentElement:parent,
  get value(){return value;},set value(v){value=String(v);},setAttribute(key,v){attrs[key]=v;},getAttribute(key){return attrs[key];},
  focus(){focused=id;},blur(){},scrollIntoView(){},closest(selector){if(selector==='[data-panel]'&&panel)return elements['panel-'+panel[0]];if(selector==='[data-tab]'&&this.dataset.tab)return this;return null;},
  checkValidity(){return value.trim()!==''&&Number.isFinite(Number(value))&&Number(value)>=Number(this.min)&&Number(value)<=Number(this.max);}};
}
const document={activeElement:null,getElementById(id){assert(elements[id],'Missing editor ID '+id);return elements[id];},
 addEventListener(event,handler){(listeners[event]||=[]).push(handler);},
 querySelector(selector){if(selector.startsWith('label')){const id=selector.match(/for="([^"]+)"/)[1];const m=core.match(new RegExp('<label for="'+id+'">([^<]*)'));return {textContent:m?m[1]:id};}if(selector.includes(':checked'))return radios.find(r=>r.checked);return radios.find(r=>selector.includes(r.value))||radios[0];},
 querySelectorAll(selector){return selector.includes('type=number')?Object.values(elements).filter(e=>e.type==='number'):radios;}};
const context=vm.createContext({document,window:{sketchup:{submit(raw){submitted=JSON.parse(raw);}}},console});
vm.runInContext(script,context);
assert(elements['editor-summary'].textContent.includes('1200 W'));
assert(elements['worktop-fields'].hidden);elements.worktop.checked=true;context.updateWorktop();assert(!elements['worktop-fields'].hidden);elements.worktop.checked=false;context.updateWorktop();
elements.toe_frame.checked=false;context.updateToeKick();assert(elements['timber-fields'].hidden);elements.toe_frame.checked=true;context.updateToeKick();assert(!elements['timber-fields'].hidden);
for(const key of ['size','layout','build','base','worktop']){context.showTab(key);assert(!elements['panel-'+key].hidden);assert.equal(elements['tab-'+key].getAttribute('aria-selected'),'true');}
context.showTab('size');
context.showError('Bay 1, top section is too short');assert(!elements['panel-layout'].hidden);
context.showError('Toe kick height is invalid');assert(!elements['panel-base'].hidden);
context.showTab('size');elements.panel.value='100';context.submitConfig();assert.equal(submitted,null);assert(!elements['panel-build'].hidden);assert.equal(focused,'panel');elements.panel.value='18';
context.showTab('size');context.revealInput(elements.frame_width);assert(!elements['panel-size'].hidden);assert(elements.frame_width.parentElement.open);
context.submitConfig();assert(submitted);for(const key of Object.keys(initial).filter(key=>!['worktop_material','torsion_bottom_material','torsion_web_material'].includes(key))){assert.deepStrictEqual(submitted[key],initial[key],'Setting lost or changed: '+key);}
context.layoutPreset(0,'three');assert(elements['editor-summary'].textContent.includes('2 bays'));assert(elements.bays.innerHTML.includes('Middle'));
context.addBay();assert(elements['editor-summary'].textContent.includes('3 bays'));
context.showTab('size');listeners.keydown[0]({target:elements['tab-size'],key:'ArrowRight',preventDefault(){}});assert(!elements['panel-layout'].hidden);assert.equal(focused,'tab-layout');
console.log('Editor tabs, keyboard navigation, hidden-field validation, advanced reveal, summaries and all saved defaults passed.');

elements.base_type.value='none';context.updateToeKick();assert(elements['timber-base'].hidden);assert(elements['caster-fields'].hidden);assert(elements.toe.disabled);
elements.base_type.value='casters';context.updateToeKick();assert(elements['timber-base'].hidden);assert(!elements['caster-fields'].hidden);assert(!elements.caster_height.disabled);elements.caster_height.value='120';elements.caster_diameter.value='80';context.submitConfig();assert.equal(submitted.base_type,'casters');assert.equal(submitted.caster_height,120);
context.showError('Worktop material is invalid');assert(!elements['panel-worktop'].hidden);context.showError('Caster plates do not fit');assert(!elements['panel-base'].hidden);console.log('Base modes, conditional fields, caster settings and separate Worktop tab passed.');

// Drawer-specific organizer edits, deep-copy behavior and saved settings.
context.changeBay(0,'kind','drawer');context.changeBay(0,'drawers','2');
assert(elements.bays.innerHTML.includes('Drawer organizers'));
assert(elements.bays.innerHTML.includes('Drawer 2'));
context.changeOrganizer(0,-1,0,'type','panels');
context.changeOrganizer(0,-1,0,'columns','1 2 1');
context.changeOrganizer(0,-1,0,'height','60');
context.copyOrganizer(0,-1,0);
context.changeOrganizer(0,-1,1,'columns','1 1');
assert.equal(context.organizerAt(0,-1,0).columns,'1 2 1');
assert.equal(context.organizerAt(0,-1,1).columns,'1 1');
context.changeOrganizer(0,-1,1,'type','gridfinity');
context.addOrganizerBin(0,-1,1);context.addOrganizerBin(0,-1,1);
context.changeOrganizerBin(0,-1,1,0,'w','2');
context.removeOrganizerBin(0,-1,1,1);
let previewRequest;
context.window.sketchup.organizer_preview=raw=>{previewRequest=JSON.parse(raw);};
context.requestOrganizerPreview();assert(previewRequest);
assert.equal(previewRequest.config.bays[0].organizers[0].height,60);
assert.equal(previewRequest.config.bays[0].organizers[1].bins[0].w,2);
const plan={type:'gridfinity',width:500,depth:400,height:100,columns:11,rows:9,origin:[19,11],grid_width:462,grid_depth:378,edge_gaps:[19,19,11,11],max_height_units:12,bins:[{px:19.25,py:11.25,width:83.5,depth:41.5}],pieces:[]};
context.receiveOrganizerPreview([{key:'0:-1:1',plan}],previewRequest.version);
assert(elements.bays.innerHTML.includes('11 x 9 cells'));
assert(elements.bays.innerHTML.includes('Organizer top view'));
context.changeOrganizer(0,-1,1,'align','front_left');
context.receiveOrganizerPreview([{key:'0:-1:1',plan}],previewRequest.version);
assert(!elements.bays.innerHTML.includes('11 x 9 cells'),'Stale preview was accepted');
context.submitConfig();assert.equal(submitted.bays[0].organizers[0].type,'panels');
assert.equal(submitted.bays[0].organizers[1].type,'gridfinity');
context.layoutPreset(0,'drawer');context.changeOrganizer(0,0,0,'type','panels');
context.submitConfig();assert.equal(submitted.bays[0].sections[0].organizers[0].type,'panels');
context.showError('Gridfinity bin 1 is outside the grid');assert(!elements['panel-layout'].hidden);
console.log('Per-drawer panel/Gridfinity settings, fit preview, stale-response rejection and stacked serialization passed.');

const interiorOutput=execFileSync('ruby',['-e',"require File.expand_path('./test/geometry_test.rb'); puts JSON.generate(KeroCabinet.interior_view_html([{'label'=>'Bay 1 - doors','fronts'=>['Bay 1 door 1','Bay 1 door 2']},{'label'=>'Bay 2 - drawer 1','fronts'=>['Bay 2 drawer front 1']}],[],false))"],{cwd:root,encoding:'utf8'});
const interiorHtml=JSON.parse(interiorOutput.trim().split('\n').pop());
const viewElements={groups:{innerHTML:''},error:{textContent:''}};
let viewRequest;
const viewContext=vm.createContext({document:{getElementById:id=>viewElements[id]},window:{sketchup:{interior:raw=>{viewRequest=JSON.parse(raw);}}}});
vm.runInContext(interiorHtml.match(/<script>([\s\S]*?)<\/script>/)[1],viewContext);
assert(viewElements.groups.innerHTML.includes('Bay 2 - drawer 1'));
viewContext.setInterior(1,true);assert.deepStrictEqual(viewRequest,{index:1,show:true});
viewContext.setAll(false);assert.deepStrictEqual(viewRequest,{index:'all',show:false});
viewContext.renderInterior({groups:[{label:'Bay 1',fronts:['a','b']}],hidden:['a','b']});assert(viewElements.groups.innerHTML.includes('checked'));
viewContext.interiorError('Unavailable');assert.equal(viewElements.error.textContent,'Unavailable');
console.log('Live interior switches, restore-all action and panel state rendering passed.');

elements.depth.value='2440';context.submitConfig();assert.equal(submitted.depth,2440);
elements.depth.value='5000';context.submitConfig();assert.equal(submitted.depth,5000);
console.log('Extended depth range accepted by the real editor.');

// Independent front/rear layouts survive face changes and serialization.
elements.double_sided.checked=true;context.updateAccess();
context.changeBay(0,'kind','drawer');context.changeBay(0,'drawers','2');
context.switchLayoutFace('rear');context.changeBay(0,'drawers','3');
context.changeOrganizer(0,-1,0,'type','panels');
elements.front_depth_share.value='60';context.submitConfig();
assert.equal(submitted.double_sided,true);assert.equal(submitted.front_depth_share,60);
assert.equal(submitted.bays[0].drawers,2);assert.equal(submitted.rear_bays[0].drawers,3);
assert.equal(submitted.rear_bays[0].organizers[0].type,'panels');
assert.equal(context.organizerKey(0,-1,0),'rear:0:-1:0');
context.switchLayoutFace('front');assert.equal(context.organizerKey(0,-1,0),'0:-1:0');
elements.height.value='100';context.submitConfig();assert.equal(submitted.height,100);
elements.double_sided.checked=false;context.updateAccess();context.submitConfig();
assert.equal(submitted.double_sided,false);assert.equal(submitted.rear_bays[0].drawers,3);
console.log('Independent front/rear layouts and 100 mm overall height are serialized correctly.');

// Moving bay cards moves their entire configuration on the active face only.
context.switchLayoutFace('front');
const beforeMove=context.collectConfig();
assert(beforeMove.bays.length>=2);
context.moveBay(0,1);const afterMove=context.collectConfig();
assert.deepStrictEqual(afterMove.bays[1],beforeMove.bays[0]);
assert.deepStrictEqual(afterMove.bays[0],beforeMove.bays[1]);
assert.deepStrictEqual(afterMove.rear_bays,beforeMove.rear_bays);
context.moveBay(1,-1);assert.deepStrictEqual(context.collectConfig().bays,beforeMove.bays);
context.moveBay(0,-1);assert.deepStrictEqual(context.collectConfig().bays,beforeMove.bays);
assert(elements.bays.innerHTML.includes('Move bay up / left'));
console.log('Bay Up/Down reorders complete layouts and preserves the other face.');

// Wood runners expose their own settings and retain them across system changes.
elements.drawer_slide.value='wood_runner';context.updateDrawerHardware();
assert(!elements['wood-runner-fields'].hidden);assert(elements.undermount_length.disabled);
assert(!elements.drawer_rear_gap.disabled);assert(!elements.wood_channel_clearance.disabled);
assert(elements.hardware_hint.textContent.includes('14 mm channel'));assert(!elements.wood_runner_thickness.disabled);
assert(elements.hardware_hint.textContent.includes('structural front wall'));
elements.wood_runner_thickness.value='6';elements.wood_box_clearance.value='2';
context.submitConfig();assert.equal(submitted.drawer_slide,'wood_runner');assert.equal(submitted.wood_box_clearance,2);assert(elements.wood_bottom_overhang.disabled);
assert.equal(submitted.wood_channel_clearance,2);assert.equal(submitted.wood_runner_thickness,6);assert.equal(submitted.wood_bottom_overhang,7);
elements.drawer_slide.value='side_48';context.updateDrawerHardware();assert(elements['wood-runner-fields'].hidden);
assert(elements.wood_runner_thickness.disabled);context.submitConfig();assert.equal(submitted.wood_bottom_overhang,7);
elements.drawer_slide.value='wood_runner';context.updateDrawerHardware();
elements.wood_channel_clearance.value='1';context.submitConfig();assert.equal(submitted.wood_channel_clearance,1);
elements.wood_side_gap.value='0';submitted=null;context.submitConfig();assert.equal(submitted,null);
assert.equal(focused,'wood_side_gap');assert(!elements['panel-build'].hidden);
console.log('Wood runner fields, one-front explanation, serialization, retained settings and validation passed.');

elements.wood_side_gap.value='1';elements.wood_runner_thickness.value='9';context.submitConfig();assert.equal(submitted.wood_bottom_overhang,10);assert.equal(submitted.wood_box_clearance,2);

elements.worktop.checked=true;elements.worktop_construction.value='torsion';elements.height.value='900';elements.torsion_height.value='100';context.updateWorktop();assert(elements['worktop-height-summary'].textContent.includes('800 mm'));context.submitConfig();assert.equal(submitted.worktop_construction,'torsion');assert.equal(submitted.torsion_height,100);assert.equal(submitted.torsion_top,18);

elements.cabinet_material.value='Plywood';context.submitConfig();assert.equal(submitted.cabinet_material,'Plywood');assert(!source.includes('id="worktop_material"'));assert(!source.includes("field('material','Divider material'"));

// Modular layouts retain a separate draft and reject invalid occupancy before submit.
const freeformDraft=JSON.stringify(context.collectConfig().bays);
elements.design_mode.value='modular';context.updateDesignMode();
assert(!elements['modular-editor'].hidden);assert(elements['freeform-tabs'].hidden);
for(const key of ['size','layout','build','base','worktop'])assert(elements['panel-'+key].hidden);
assert(elements['editor-summary'].textContent.includes('582 W x 552 D x 386 H'));
assert(elements['modular-preview'].innerHTML.includes('Levels 7&ndash;8'));
assert.equal((elements['modular-preview'].innerHTML.match(/class="modular-drawer-block"/g)||[]).length,4);
assert(elements['modular-preview'].innerHTML.includes('78 mm front'));
assert(!elements['modular-preview'].innerHTML.includes('2U'));
assert(elements['modular-preview'].innerHTML.indexOf('Drawer 4')<elements['modular-preview'].innerHTML.indexOf('Drawer 1'));
context.submitConfig();assert.equal(submitted.design_mode,'modular');assert.equal(submitted.modular_drawers.length,4);
assert.equal(elements['modular-capacity'].textContent,'8 / 9U used / 1U available');
assert(!elements['modular-add-drawer'].disabled);
const fullBefore=JSON.stringify(context.collectConfig().modular_drawers);
context.changeModularDrawer(0,'units','4');assert(elements.error.textContent.includes('10U'));
assert.equal(JSON.stringify(context.collectConfig().modular_drawers),fullBefore);
assert(elements['modular-rows'].innerHTML.includes('disabled>4U</option>'));
context.changeModularDrawer(0,'units','1');context.moveModularDrawer(0,1);
assert.equal(context.collectConfig().modular_drawers[0].start,3);
assert.equal(context.collectConfig().modular_drawers[1].start,1);
context.moveModularDrawer(0,1);assert.equal(context.collectConfig().modular_drawers[0].start,5);
context.moveModularDrawer(0,-1);assert.equal(context.collectConfig().modular_drawers[0].start,3);
assert.equal(context.collectConfig().modular_drawers[1].start,1);
assert(!elements['modular-rows'].innerHTML.includes('Starting level'));
assert.equal((elements['modular-rows'].innerHTML.match(/<select /g)||[]).length,4);
assert(elements['modular-rows'].innerHTML.includes('>2U</option>'));
assert(elements['modular-rows'].innerHTML.indexOf('Drawer 4')<elements['modular-rows'].innerHTML.indexOf('Drawer 1'));
context.removeModularDrawer(0);assert(elements['modular-preview'].innerHTML.includes('Empty space'));context.addModularDrawer();
assert.equal(context.collectConfig().modular_drawers.at(-1).start,3);
let benchRequest;context.window.sketchup.modular_bench=raw=>{benchRequest=JSON.parse(raw);};
elements['modular-bench-base'].value='casters';context.submitModularBench();assert.equal(benchRequest.base,'casters');assert.equal(benchRequest.config.design_mode,'modular');
for(const part of ['plinth','casters','worktop']){
 elements.modular_part.value=part;context.renderModular();assert(elements['modular-layout'].hidden);
 context.submitConfig();assert.equal(submitted.modular_part,part);
 assert(elements['editor-summary'].textContent.includes('98 H'));
}
elements.design_mode.value='freeform';context.updateDesignMode();
assert(elements['modular-editor'].hidden);assert(!elements['freeform-tabs'].hidden);
assert.equal(JSON.stringify(context.collectConfig().bays),freeformDraft);
const saved=Object.assign({},initial,{design_mode:'modular',modular_part:'module',name:'Saved module',modular_drawers:[{start:3,units:4}],_editing:true});
const reopened=vm.createContext({document,window:{sketchup:{submit(raw){submitted=JSON.parse(raw);}}},console});
vm.runInContext(script.replace(JSON.stringify(initial),JSON.stringify(saved)),reopened);
assert(!elements['modular-editor'].hidden);assert(elements['modular-bench-tools'].hidden);
reopened.submitConfig();assert.equal(submitted.name,'Saved module');assert.deepStrictEqual(submitted.modular_drawers,[{start:3,units:4}]);
console.log('Modular profile, mode switching, saved layouts, occupied channels, moves and separate bench assembly passed.');

// User regression: 4U + 2U + 1U + 1U fits without stale start positions.
elements.modular_part.value='module';reopened.renderModular();
reopened.changeModularDrawer(0,'units',4);
reopened.addModularDrawer();reopened.addModularDrawer();reopened.addModularDrawer();
reopened.changeModularDrawer(1,'units',2);
const packed=reopened.collectConfig().modular_drawers;
assert.equal(packed.reduce((sum,row)=>sum+row.units,0),8);
const occupied=packed.flatMap(row=>Array.from({length:row.units},(_,j)=>row.start+j));
assert.equal(new Set(occupied).size,8);
assert.equal(reopened.modularLayoutError(),'');
assert(!elements['modular-add-drawer'].disabled);
reopened.addModularDrawer();assert.equal(reopened.modularUsedUnits(),9);assert(elements['modular-add-drawer'].disabled);
for(const bad of [0,10,1.5,'bad']){const before=JSON.stringify(reopened.collectConfig().modular_drawers);reopened.changeModularDrawer(0,'units',bad);assert.equal(JSON.stringify(reopened.collectConfig().modular_drawers),before);}
console.log('8U capacity, rejected edits, resize reflow and 4+2+1+1 layout regression passed.');

// Recover the previously reported overlapping starts when heights total exactly 8U.
const overlapping=Object.assign({},initial,{design_mode:'modular',modular_part:'module',modular_drawers:[{start:1,units:4},{start:3,units:2},{start:5,units:1},{start:7,units:1}]});
const repaired=vm.createContext({document,window:{sketchup:{submit(raw){submitted=JSON.parse(raw);}}},console});
vm.runInContext(script.replace(JSON.stringify(initial),JSON.stringify(overlapping)),repaired);
assert.equal(repaired.modularLayoutError(),'');
assert.deepStrictEqual(JSON.parse(JSON.stringify(repaired.collectConfig().modular_drawers)),[{start:1,units:4},{start:5,units:2},{start:7,units:1},{start:8,units:1}]);
assert.equal((elements['modular-preview'].innerHTML.match(/class="modular-drawer-block"/g)||[]).length,4);
repaired.submitConfig();assert.equal(submitted.modular_drawers.length,4);
console.log('Older overlapping starts recover on opening without changing drawer heights or order.');

// Horizontal torsion grids serialize independently of the fixed case profile.
elements.modular_part.value='worktop';repaired.renderModular();
assert(!elements['modular-torsion-grid'].hidden);
elements.modular_columns.value='2';elements.modular_rows.value='3';repaired.renderModular();
assert(elements['modular-torsion-size'].textContent.includes('1164 W x 1656 D x 98 H'));
repaired.submitConfig();assert.equal(submitted.modular_columns,2);assert.equal(submitted.modular_rows,3);
elements.modular_rows.value='1.5';submitted=null;repaired.submitConfig();assert.equal(submitted,null);
elements.modular_rows.value='3';elements.modular_part.value='module';repaired.renderModular();
assert(elements['modular-torsion-grid'].hidden);assert(elements.modular_columns.disabled);
assert(elements['editor-summary'].textContent.includes('582 W x 552 D x 386 H'));
console.log('Horizontal torsion grid dimensions, validation, saved fields and fixed module size passed.');

// Toe kicks share the horizontal grid controls and dimension validation.
elements.design_mode.value='modular';elements.modular_part.value='plinth';elements.modular_columns.value='2';elements.modular_rows.value='3';repaired.renderModular();
assert(!elements['modular-torsion-grid'].hidden);
assert(elements['editor-summary'].textContent.includes('1164 W x 1656 D x 98 H'));
assert(elements['modular-torsion-size'].textContent.includes('toe kick'));
repaired.submitConfig();assert.equal(submitted.modular_part,'plinth');assert.equal(submitted.modular_rows,3);
elements.modular_rows.value='0';submitted=null;repaired.submitConfig();assert.equal(submitted,null);
console.log('Toe kick grid sizing, shared controls and invalid counts passed.');

// A single 9U drawer and nine 1U drawers both fit; a tenth step is rejected.
const nineInitial=Object.assign({},initial,{design_mode:'modular',modular_part:'module',modular_drawers:[{start:1,units:9}]});
const nine=vm.createContext({document,window:{sketchup:{submit(raw){submitted=JSON.parse(raw);}}},console});
vm.runInContext(script.replace(JSON.stringify(initial),JSON.stringify(nineInitial)),nine);
assert.equal(nine.modularLayoutError(),'');assert.equal(nine.modularUsedUnits(),9);
assert.equal(elements['modular-capacity'].textContent,'9 / 9U used / 0U available');
assert(elements['modular-preview'].innerHTML.includes('358 mm front'));
assert(elements['modular-add-drawer'].disabled);
nine.changeModularDrawer(0,'units',10);assert.equal(nine.collectConfig().modular_drawers[0].units,9);
nine.changeModularDrawer(0,'units',1);for(let i=0;i<8;i++)nine.addModularDrawer();
assert.equal(nine.collectConfig().modular_drawers.length,9);assert.equal(nine.modularLayoutError(),'');
nine.addModularDrawer();assert.equal(nine.collectConfig().modular_drawers.length,9);
console.log('9U capacity, full-height drawer, nine 1U drawers and tenth-step rejection passed.');

// Height guidance matches the existing Ruby Gridfinity fit planner.
const fitOutput=execFileSync('ruby',['-e',"require File.expand_path('./test/geometry_test.rb'); puts JSON.generate((1..9).map { |u| h=u*40-15; plan=KeroCabinet.organizer_plan(KeroCabinet.organizer_defaults.merge('type'=>'gridfinity'),506,506,h); {inside:h,item:h-2,gridfinity:plan['max_height_units']} })"],{cwd:root,encoding:'utf8'});
const fitExpected=JSON.parse(fitOutput.trim().split('\n').pop());
for(let u=1;u<=9;u++)assert.deepStrictEqual(JSON.parse(JSON.stringify(nine.modularDrawerFit(u))),fitExpected[u-1]);
assert.deepStrictEqual(JSON.parse(JSON.stringify(nine.modularDrawerFit(1))),{inside:25,item:23,gridfinity:2});
assert.deepStrictEqual(JSON.parse(JSON.stringify(nine.modularDrawerFit(2))),{inside:65,item:63,gridfinity:7});
assert(elements['modular-rows'].innerHTML.includes('Max item height below rim: <strong>23 mm</strong>'));
assert(elements['modular-rows'].innerHTML.includes('Gridfinity: up to <strong>2U</strong>'));
nine.removeModularDrawer(8);nine.changeModularDrawer(0,'units',2);
assert(elements['modular-rows'].innerHTML.includes('Max item height below rim: <strong>63 mm</strong>'));
assert(elements['modular-rows'].innerHTML.includes('Gridfinity: up to <strong>7U</strong>'));
console.log('Per-drawer item heights, Gridfinity height units, live updates and Ruby planner agreement passed.');
