--[[ TPAM Universal Knob v0.4.5 (optimized)
     Original concept and code: Fernando Matias / The Pentagon Audio Manufacturers
     Requires REAPER and ReaImGui 0.10+
     Maintains extstate section UniversalKnobV90 for existing saved knobs.
]]
if not reaper.ImGui_GetBuiltinPath then reaper.MB('Install ReaImGui first.', 'TPAM - Universal Knob', 0) return end
package.path = reaper.ImGui_GetBuiltinPath() .. '/?.lua;' .. package.path
local ImGui = require 'imgui' '0.10'
local PI, sin, cos, abs, floor, min, max = math.pi, math.sin, math.cos, math.abs, math.floor, math.min, math.max
local SEND_RETRY_INTERVAL=.5
local CFG = {section='UniversalKnobV90',default_name='Universal Knob',body=0x353A42FF,border=0x16191EFF,
  track=0x606873FF,accent=0x42B8EFFF,white=0xFFFFFFFF,body_factor=.34,arc_factor=.43,
  thickness_factor=.025,segments=64,start_angle=PI*.75,end_angle=PI*2.25,wheel=.01,
  settings_width=250,settings_height=600,
  drag=200,fine_drag=2000,extra_fine_drag=20000}
local SKINS={
  {name='Classic',value='classic'},
  {name='Studio Black',value='black'},
  {name='Brushed Aluminum',value='aluminum'},
  {name='Vintage Cream',value='cream'}
}
local valid_skin={}
for _,skin in ipairs(SKINS) do valid_skin[skin.value]=true end
local instance_key='instance_running'
if reaper.GetExtState(CFG.section,instance_key)~='' then
  reaper.MB('TPAM - Universal Knob is already running. Close the existing instance before starting it again.',
    'TPAM - Universal Knob',0)
  return
end
local instance_token=tostring(reaper.time_precise())
reaper.SetExtState(CFG.section,instance_key,instance_token,false)
reaper.atexit(function()
  if reaper.GetExtState(CFG.section,instance_key)==instance_token then
    reaper.DeleteExtState(CFG.section,instance_key,false)
  end
end)
local function clamp(x,a,b) return max(a,min(b,x)) end
local function read(k,d) local v=reaper.GetExtState(CFG.section,k);return v~='' and v or d end
local function store(k,v) reaper.SetExtState(CFG.section,k,tostring(v),true) end
local function prefix(id) return 'knob_'..id..'_' end
local function clean_name(s) s=(s or ''):gsub('^%s+',''):gsub('%s+$',''):gsub('###',' ');return s~='' and s or CFG.default_name end
local function track_guid(t) return t and (reaper.GetTrackGUID(t) or '') or '' end
local function rgba(native) local r,g,b=reaper.ColorFromNative(native);return (r<<24)|(g<<16)|(b<<8)|255 end
local function native(c) return reaper.ColorToNative((c>>24)&255,(c>>16)&255,(c>>8)&255) end
local dock_keys={'dock_bg','docker_bg','col_dock_bg','toolbar_bg','col_toolbar_bg','main_bg','col_main_bg','col_main_bg2'}
local theme_native,theme_time=nil,-1
local function dock_color()
  local now=reaper.time_precise()
  if theme_native and now-theme_time<2 then return theme_native end
  theme_time=now
  for _,key in ipairs(dock_keys) do
    local ok,v=pcall(reaper.GetThemeColor,key,0)
    if ok and v and v~=-1 then theme_native=v;return v end
  end
  theme_native=reaper.ColorToNative(32,32,32);return theme_native
end
local function background(brightness)
  local r,g,b=reaper.ColorFromNative(dock_color());local factor=clamp(brightness/100,0,2)
  local function ch(v) return floor(clamp(v*factor,0,255)+.5) end
  return (ch(r)<<24)|(ch(g)<<16)|(ch(b)<<8)|255
end
-- Cache arc segment coordinates instead of recomputing them on every frame.
local points={}
for i=0,CFG.segments do
  local a=CFG.start_angle+(CFG.end_angle-CFG.start_angle)*i/CFG.segments
  points[i]={cos(a),sin(a)}
end
local fields={'name','track_mode','track_guid','target_kind','fx_guid','param','send_category','send_index',
  'send_identity_valid','send_dest_guid','send_src_chan','send_dst_chan','send_mode','send_midi_flags',
  'track_field','open_fx_gui','show_tooltips','accent','brightness','skin','reset_value','reset_valid'}
local knobs,ids={},{}
local next_id=tonumber(read('next_id','1')) or 1
local function save_knob(c) for _,f in ipairs(fields) do store(prefix(c.id)..f,c[f]) end end
local function save_registry() store('ids',table.concat(ids,','));store('next_id',next_id) end
local function load_knob(id)
  local p=prefix(id);local function g(k,d) return read(p..k,d) end
  local skin=g('skin','classic')
  local c={id=id,name=clean_name(g('name',id==1 and CFG.default_name or CFG.default_name..' '..id)),
    track_mode=g('track_mode','master'),track_guid=g('track_guid',''),target_kind=g('target_kind','none'),
    fx_guid=g('fx_guid',''),param=tonumber(g('param','0')) or 0,send_category=tonumber(g('send_category','0')) or 0,
    send_index=tonumber(g('send_index','0')) or 0,track_field=g('track_field','volume'),
    send_identity_valid=g('send_identity_valid','false')=='true',send_dest_guid=g('send_dest_guid',''),
    send_src_chan=g('send_src_chan',''),send_dst_chan=g('send_dst_chan',''),
    send_mode=g('send_mode',''),send_midi_flags=g('send_midi_flags',''),
    open_fx_gui=g('open_fx_gui','false')=='true',
    show_tooltips=g('show_tooltips','true')=='true',
    accent=tonumber(g('accent',tostring(CFG.accent))) or CFG.accent,
    skin=valid_skin[skin] and skin or 'classic',
    brightness=tonumber(g('brightness','100')) or 100,reset_value=tonumber(g('reset_value','.5')) or .5,
    reset_valid=g('reset_valid','false')=='true',open=true,settings_open=false}
  c.name_edit=c.name;c.title=c.name;c.ctx=ImGui.CreateContext(c.name)
  c.win_x=tonumber(g('win_x',''));c.win_y=tonumber(g('win_y',''))
  c.win_w=tonumber(g('win_w',''));c.win_h=tonumber(g('win_h',''))
  return c
end
for s in read('ids',''):gmatch('%d+') do local id=tonumber(s);ids[#ids+1]=id;knobs[#knobs+1]=load_knob(id);next_id=max(next_id,id+1) end
if #ids==0 then ids[1]=1;knobs[1]=load_knob(1);next_id=2;save_knob(knobs[1]);save_registry() end
local function add_knob(source)
  local id=next_id;next_id=id+1;ids[#ids+1]=id
  local c=load_knob(id)
  if source.win_x and source.win_y then c.win_x=source.win_x+32;c.win_y=source.win_y+32 end
  c.settings_open=true
  source.settings_open=false
  knobs[#knobs+1]=c;save_knob(c);save_registry()
end
local function invalidate(c) c.cached_track=nil;c.cached_fx=nil end
local function disconnect(c)
  c.target_kind='none';c.fx_guid='';c.param=0;c.send_category=0;c.send_index=0
  c.send_identity_valid=false;c.send_dest_guid='';c.send_src_chan='';c.send_dst_chan=''
  c.send_mode='';c.send_midi_flags='';c.send_retry_at=nil
  c.track_field='volume';c.reset_valid=false;c.reset_value=.5;c.accent=CFG.accent
  c.drag_y=nil;c.drag_value=nil;invalidate(c);save_knob(c)
end
local function erase(id)
  for _,f in ipairs(fields) do reaper.DeleteExtState(CFG.section,prefix(id)..f,true) end
  for _,f in ipairs({'win_x','win_y','win_w','win_h'}) do reaper.DeleteExtState(CFG.section,prefix(id)..f,true) end
end
local function terminate(c)
  erase(c.id)
  for i,id in ipairs(ids) do if id==c.id then table.remove(ids,i);break end end
  save_registry();c.open=false;c.settings_open=false
end
local SCRIPT_FILE_NAME='TPAM - Universal Knob v0.4.5.lua'
local SKIN_FILES={'black.png','aluminum.png','cream.png'}
local INSTALL_FOLDER='TPAM - Universal Knob'
local SKIN_FOLDER='knob_skins'
local LEGACY_SKIN_FOLDER='Universal Knob Skins'
local PREVIOUS_SCRIPT_VERSIONS={'v0.4.4','v0.4.3','v0.4.2','v0.4.1','v0.4'}
local STARTUP_FILE_NAME='__startup.lua'
local START_HEADER='-- Start script: Universal Knob (TPAM)'
local STARTUP_MARKER='pcall(dofile, [['
local function folder()
  local r=reaper.GetResourcePath();if not r or r=='' then return nil end
  local sep=package.config:sub(1,1);return r..sep..'Scripts',sep
end
local function install_directory()
  local scripts,sep=folder()
  return scripts and (scripts..sep..INSTALL_FOLDER) or nil,sep
end
local function source_script_context()
  local _,path,section_id=reaper.get_action_context()
  if path and path:match('([^/\\]+)$')==SCRIPT_FILE_NAME then return path,section_id end
  return nil,section_id
end
local function script_path()
  local p=source_script_context()
  if p then return p end
  local f,s=install_directory();return f and (f..s..SCRIPT_FILE_NAME) or nil
end
local function read_file(path)
  local f=io.open(path,'rb');if not f then return nil end
  local data=f:read('*a');f:close();return data or ''
end
local function write_file(path,data)
  local f=io.open(path,'wb');if not f then return false end
  local ok=f:write(data);f:close();return ok~=nil
end
local function remove_file_if_present(path)
  local removed,err=os.remove(path)
  if not removed and read_file(path) then return false,'Cannot delete '..path..': '..tostring(err) end
  return true,removed==true
end
local function remove_directory(path)
  if os.remove(path) then return true end
  local quote
  if package.config:sub(1,1)=='\\' then
    quote='"'..path..'"'
  else
    quote="'"..path:gsub("'", "'\\''").."'"
  end
  local command=package.config:sub(1,1)=='\\' and ('rmdir '..quote) or ('rmdir -- '..quote)
  local ok,reason,code=os.execute(command)
  if ok==true or ok==0 then return true end
  return false,'Cannot delete directory '..path..': '..tostring(reason)..' '..tostring(code)
end
local function remove_legacy_files(scripts,sep)
  local errors={}
  for _,version in ipairs(PREVIOUS_SCRIPT_VERSIONS) do
    local path=scripts..sep..'TPAM - Universal Knob '..version..'.lua'
    local ok,err=remove_file_if_present(path)
    if not ok then errors[#errors+1]=err end
  end
  local legacy_skin_dir=scripts..sep..LEGACY_SKIN_FOLDER
  local removed_any=false
  for _,filename in ipairs(SKIN_FILES) do
    local ok,removed_or_err=remove_file_if_present(legacy_skin_dir..sep..filename)
    if not ok then errors[#errors+1]=removed_or_err end
    local removed=ok and removed_or_err
    removed_any=removed_any or removed
  end
  if removed_any then
    local ok,err=remove_directory(legacy_skin_dir)
    if not ok then errors[#errors+1]=err end
  end
  return errors
end
local function script_directory(path) return path and path:match('^(.*)[/\\][^/\\]+$') or nil end
local function ensure_skin_assets()
  local destination_root,sep=install_directory()
  local source=script_directory(script_path())
  if not destination_root or not source then return false,'Cannot determine script asset paths.' end
  if not reaper.RecursiveCreateDirectory(destination_root,0) then
    return false,'Cannot create '..destination_root
  end
  local destination=destination_root..sep..SKIN_FOLDER
  if not reaper.RecursiveCreateDirectory(destination,0) then
    return false,'Cannot create '..destination
  end
  local asset_source=source..sep..'knob_skins'
  if not read_file(asset_source..sep..SKIN_FILES[1]) then
    asset_source=destination
  end
  for _,filename in ipairs(SKIN_FILES) do
    local data=read_file(asset_source..sep..filename)
    if not data then return false,'Cannot read knob skin asset '..filename end
    local installed=destination..sep..filename
    if asset_source~=destination and read_file(installed)~=data then
      if not write_file(installed,data) then return false,'Cannot write '..installed end
    end
  end
  return true
end
local function strip_hook(data)
  local lines={};local skipping=false
  for line in (data..'\n'):gmatch('([^\n]*)\n') do
    if line:find(START_HEADER,1,true) then skipping=true
    elseif skipping and line:find(STARTUP_MARKER,1,true) then
    else skipping=false;lines[#lines+1]=line end
  end
  return table.concat(lines,'\n')
end
local function install_copy()
  local f,s=install_directory();if not f then return nil,"REAPER resource path unavailable." end
  local src=script_path();if not src then return nil,'Cannot determine script path.' end
  if not reaper.RecursiveCreateDirectory(f,0) then return nil,'Cannot create '..f end
  local dst=f..s..SCRIPT_FILE_NAME;local data=read_file(src)
  if not data then return nil,'Cannot read '..src end
  -- Avoid truncating the source when it is already in the destination folder.
  if src~=dst and not write_file(dst,data) then return nil,'Cannot write '..dst end
  local assets_ok,assets_err=ensure_skin_assets()
  if not assets_ok then return nil,assets_err end
  return dst
end
local function set_startup_hook(enabled,installed_path)
  local f,s=folder();if not f then return false,'Resource path unavailable.' end
  local path=f..s..STARTUP_FILE_NAME
  if enabled then
    local dst=installed_path
    if not dst then
      local err
      dst,err=install_copy()
      if not dst then return false,err end
    end
    local existing=strip_hook(read_file(path) or ''):gsub('^\n+','')
    local block='\n'..START_HEADER..'\n'..'pcall(dofile, [['..dst..']])\n\n'
    if not write_file(path,block..existing) then return false,'Cannot write '..path end
  else
    local data=read_file(path)
    if data and not write_file(path,strip_hook(data)) then return false,'Cannot write '..path end
  end
  store('startup_installed',enabled and 'true' or 'false');return true
end
local function startup_hook_installed()
  local f,s=folder();if not f then return false end
  local data=read_file(f..s..STARTUP_FILE_NAME)
  return data~=nil and data:find(START_HEADER,1,true)~=nil
end
local function first_run_setup()
  if read('first_run_setup_v045','false')=='true' then
    local ok,err=ensure_skin_assets()
    if not ok then reaper.MB(err,'TPAM - Universal Knob',0) end
    return
  end
  local source_path,section_id=source_script_context()
  local scripts_folder,sep=folder()
  local dst,err=install_copy()
  if not dst then reaper.MB(err,'TPAM - Universal Knob',0);return end
  local ok,msg=set_startup_hook(true,dst)
  if not ok then reaper.MB(msg,'TPAM - Universal Knob',0);return end
  section_id=tonumber(section_id) or 0
  if section_id<0 then section_id=0 end
  local command_id=reaper.AddRemoveReaScript(true,section_id,dst,true)
  if not command_id or command_id==0 then
    reaper.MB('Could not add '..dst..' to the Action List. The original entry was kept.','TPAM - Universal Knob',0)
    return
  end
  if source_path and source_path~=dst then
    reaper.AddRemoveReaScript(false,section_id,source_path,true)
    if section_id~=0 then reaper.AddRemoveReaScript(false,0,source_path,true) end
  end
  for _,version in ipairs(PREVIOUS_SCRIPT_VERSIONS) do
    local previous_path=scripts_folder..sep..'TPAM - Universal Knob '..version..'.lua'
    if previous_path~=dst then
      reaper.AddRemoveReaScript(false,section_id,previous_path,true)
      if section_id~=0 then reaper.AddRemoveReaScript(false,0,previous_path,true) end
    end
  end
  local cleanup_errors=remove_legacy_files(scripts_folder,sep)
  store('first_run_setup_v045','true')
  if #cleanup_errors>0 then reaper.MB(table.concat(cleanup_errors,'\n'),'TPAM - Universal Knob',0) end
end
local function full_reset()
  local ok,msg=set_startup_hook(false)
  for _,id in ipairs(ids) do erase(id) end
  for _,k in ipairs({'ids','next_id','startup_installed'}) do reaper.DeleteExtState(CFG.section,k,true) end
  for _,c in ipairs(knobs) do c.open=false;c.settings_open=false end
  return ok,msg
end
local function uninstall()
  local hook_ok,hook_err=full_reset()
  local f,s=install_directory()
  if not f then return false,hook_err or 'REAPER resource path unavailable.' end
  local path=f..s..SCRIPT_FILE_NAME
  local _,source_path,section_id=reaper.get_action_context()
  section_id=tonumber(section_id) or 0
  if section_id<0 then section_id=0 end
  local scripts,sep=folder()
  local paths={path}
  if source_path and source_path~='' and source_path~=path then paths[#paths+1]=source_path end
  for _,version in ipairs(PREVIOUS_SCRIPT_VERSIONS) do
    paths[#paths+1]=scripts..sep..'TPAM - Universal Knob '..version..'.lua'
  end
  for _,action_path in ipairs(paths) do
    reaper.AddRemoveReaScript(false,section_id,action_path,true)
    if section_id~=0 then reaper.AddRemoveReaScript(false,0,action_path,true) end
  end
  local skin_dir=f..s..SKIN_FOLDER
  for _,filename in ipairs(SKIN_FILES) do
    local skin_path=skin_dir..s..filename
    local skin_removed,skin_err=os.remove(skin_path)
    if not skin_removed and read_file(skin_path) then
      local message='Cannot delete '..skin_path..': '..tostring(skin_err)
      if not hook_ok then message=message..'\n'..tostring(hook_err) end
      return false,message
    end
  end
  local removed,remove_err=os.remove(path)
  if not removed then
    local message='Cannot delete '..path..': '..tostring(remove_err)
    if not hook_ok then message=message..'\n'..tostring(hook_err) end
    return false,message
  end
  reaper.DeleteExtState(CFG.section,'first_run_setup_v043',true)
  reaper.DeleteExtState(CFG.section,'first_run_setup_v044',true)
  reaper.DeleteExtState(CFG.section,'first_run_setup_v045',true)
  local cleanup_errors=remove_legacy_files(scripts,sep)
  local skin_dir_removed,skin_dir_err=remove_directory(skin_dir)
  if not skin_dir_removed then cleanup_errors[#cleanup_errors+1]=skin_dir_err end
  local install_dir_removed,install_dir_err=remove_directory(f)
  if not install_dir_removed then cleanup_errors[#cleanup_errors+1]=install_dir_err end
  if not hook_ok then cleanup_errors[#cleanup_errors+1]=tostring(hook_err) end
  if #cleanup_errors>0 then return false,table.concat(cleanup_errors,'\n') end
  return true
end
local function get_track(c)
  if c.track_mode=='master' or c.track_mode=='monitor' then return reaper.GetMasterTrack(0) end
  if c.cached_track and reaper.ValidatePtr2(0,c.cached_track,'MediaTrack*') and track_guid(c.cached_track)==c.track_guid then return c.cached_track end
  for i=0,reaper.CountTracks(0)-1 do
    local t=reaper.GetTrack(0,i)
    if track_guid(t)==c.track_guid then c.cached_track=t;return t end
  end
  c.cached_track=nil;return nil
end
local function send_identity(t,category,index)
  local dest=reaper.GetTrackSendInfo_Value(t,category,index,'P_DESTTRACK')
  return {
    send_dest_guid=type(dest)=='userdata' and reaper.ValidatePtr2(0,dest,'MediaTrack*') and track_guid(dest) or '',
    send_src_chan=tostring(reaper.GetTrackSendInfo_Value(t,category,index,'I_SRCCHAN')),
    send_dst_chan=tostring(reaper.GetTrackSendInfo_Value(t,category,index,'I_DSTCHAN')),
    send_mode=tostring(reaper.GetTrackSendInfo_Value(t,category,index,'I_SENDMODE')),
    send_midi_flags=tostring(reaper.GetTrackSendInfo_Value(t,category,index,'I_MIDIFLAGS'))
  }
end
local function send_identity_matches(c,identity)
  return c.send_dest_guid==identity.send_dest_guid and c.send_src_chan==identity.send_src_chan and
    c.send_dst_chan==identity.send_dst_chan and
    c.send_mode==identity.send_mode and c.send_midi_flags==identity.send_midi_flags
end
local function capture_send_identity(c,t,category,index)
  local identity=send_identity(t,category,index)
  for key,value in pairs(identity) do c[key]=value end
  c.send_identity_valid=true;c.send_retry_at=nil
end
local function resolve_send_index(c,t)
  local count=reaper.GetTrackNumSends(t,c.send_category)
  local now=reaper.time_precise()
  if c.send_retry_at and now<c.send_retry_at then return nil end
  if not c.send_identity_valid then
    -- Older saved targets only have an index, so capture their current entry once.
    if c.send_index>=0 and c.send_index<count then
      capture_send_identity(c,t,c.send_category,c.send_index)
      save_knob(c)
      return c.send_index
    end
    return nil
  end
  if c.send_index>=0 and c.send_index<count and
    send_identity_matches(c,send_identity(t,c.send_category,c.send_index)) then
    return c.send_index
  end
  local match
  for i=0,count-1 do
    if send_identity_matches(c,send_identity(t,c.send_category,i)) then
      if match~=nil then c.send_retry_at=now+SEND_RETRY_INTERVAL;return nil end
      match=i
    end
  end
  if match~=nil then
    c.send_index=match
    c.send_retry_at=nil
    save_knob(c)
  else
    c.send_retry_at=now+SEND_RETRY_INTERVAL
  end
  return match
end
local function resolve(c)
  if c.target_kind=='none' then return nil end
  local t=get_track(c);if not t then return nil end
  if c.target_kind=='track' then return {kind='track',track=t,field=c.track_field} end
  if c.target_kind=='send' then
    local index=resolve_send_index(c,t)
    if index~=nil then return {kind='send',track=t,category=c.send_category,index=index,field=c.track_field} end
    return nil
  end
  if c.target_kind=='fx' then
    local rec=c.track_mode=='monitor'
    local count=rec and reaper.TrackFX_GetRecCount(t) or reaper.TrackFX_GetCount(t)
    local offset=rec and 0x1000000 or 0
    -- Fast path: validate cached index against GUID and current parameter count.
    local idx=c.cached_fx
    if idx and idx<count and reaper.TrackFX_GetFXGUID(t,offset+idx)==c.fx_guid then
      if c.param>=0 and c.param<reaper.TrackFX_GetNumParams(t,offset+idx) then
        return {kind='fx',track=t,fx=offset+idx,param=c.param}
      end
    end
    for i=0,count-1 do
      if reaper.TrackFX_GetFXGUID(t,offset+i)==c.fx_guid then
        c.cached_fx=i
        if c.param>=0 and c.param<reaper.TrackFX_GetNumParams(t,offset+i) then
          return {kind='fx',track=t,fx=offset+i,param=c.param}
        end
        return nil
      end
    end
    c.cached_fx=nil
  end
  return nil
end
local function amp_to_norm(v)
  if v<=.001 then return 0 end
  return clamp((20*math.log(v,10)+60)/72,0,1)
end
local function norm_to_amp(v) return 10^((-60+72*clamp(v,0,1))/20) end
local function target_value(t)
  if t.kind=='fx' then return reaper.TrackFX_GetParamNormalized(t.track,t.fx,t.param) end
  local key=t.field=='pan' and 'D_PAN' or 'D_VOL'
  local v=t.kind=='track' and reaper.GetMediaTrackInfo_Value(t.track,key) or
    reaper.GetTrackSendInfo_Value(t.track,t.category,t.index,key)
  return t.field=='pan' and (v+1)/2 or amp_to_norm(v)
end
local function set_value(t,v)
  v=clamp(v,0,1)
  if t.kind=='fx' then reaper.TrackFX_SetParamNormalized(t.track,t.fx,t.param,v);return end
  local pan=t.field=='pan';local key=pan and 'D_PAN' or 'D_VOL'
  local raw=pan and (v*2-1) or norm_to_amp(v)
  if t.kind=='track' then
    reaper.SetMediaTrackInfo_Value(t.track,key,raw);reaper.TrackList_AdjustWindows(false)
  else reaper.SetTrackSendInfo_Value(t.track,t.category,t.index,key,raw) end
end
local function display(t)
  if t.kind=='fx' then local _,s=reaper.TrackFX_GetFormattedParamValue(t.track,t.fx,t.param,'');return s or '' end
  local v=target_value(t)
  if t.field=='pan' then
    local p=v*2-1;if abs(p)<.005 then return 'C' end
    return string.format('%d%%%s',floor(abs(p)*100+.5),p<0 and 'L' or 'R')
  end
  local db=-60+72*v;return db<=-59.95 and '-inf dB' or string.format('%.1f dB',db)
end
local function combo(ctx,label,preview,items,selected)
  ImGui.SetNextItemWidth(ctx,-1);local result=selected
  if ImGui.BeginCombo(ctx,label,preview) then
    for i,item in ipairs(items) do
      if ImGui.Selectable(ctx,item.name..'##'..i,i==selected) then result=i end
    end
    ImGui.EndCombo(ctx)
  end
  return result
end
local function item_tooltip(c,key,text)
  if not c.show_tooltips or not ImGui.IsItemHovered(c.ctx) then return end
  c.tooltip_seen=true
  local x,y=ImGui.GetMousePos(c.ctx);local now=reaper.time_precise()
  local hover=c.tooltip_hover
  if not hover or hover.key~=key or abs(x-hover.x)>1.5 or abs(y-hover.y)>1.5 then
    c.tooltip_hover={key=key,x=x,y=y,since=now}
    return
  end
  if now-hover.since>=1 then
    ImGui.SetNextWindowSize(c.ctx,340,0,ImGui.Cond_Always)
    ImGui.BeginTooltip(c.ctx)
    ImGui.PushTextWrapPos(c.ctx,320)
    ImGui.TextWrapped(c.ctx,text)
    ImGui.PopTextWrapPos(c.ctx)
    ImGui.EndTooltip(c.ctx)
  end
end
local function open_routing_window(track)
  if track==reaper.GetMasterTrack(0) then
    reaper.Main_OnCommand(42235,0)
  else
    local selected={}
    for i=0,reaper.CountSelectedTracks(0)-1 do
      selected[#selected+1]=reaper.GetSelectedTrack(0,i)
    end
    reaper.SetOnlyTrackSelected(track)
    reaper.Main_OnCommand(40914,0)
    reaper.Main_OnCommand(40293,0)
    reaper.SetTrackSelected(track,false)
    for _,selected_track in ipairs(selected) do reaper.SetTrackSelected(selected_track,true) end
  end
end
local function toggle_target_window(target)
  if target.kind=='fx' then
    local open=reaper.TrackFX_GetOpen(target.track,target.fx)
    reaper.TrackFX_Show(target.track,target.fx,open and 2 or 3)
  else
    open_routing_window(target.track)
  end
end
local function separator(ctx) ImGui.Spacing(ctx);ImGui.Separator(ctx);ImGui.Spacing(ctx) end
local function geometry(x,y,w,h)
  local top=CFG.arc_factor+CFG.thickness_factor/2;local bottom=CFG.body_factor
  local size=max(1,min(w/(2*top),h/(top+bottom)))
  return {cx=x+w/2,cy=y+h/2+(size*top-size*bottom)/2,size=size,
    radius=size*CFG.body_factor,arc=size*CFG.arc_factor,thickness=max(1,size*CFG.thickness_factor)}
end
local skin_images={}
local function get_skin_image(c)
  if c.skin=='classic' then return nil end
  local image=skin_images[c.skin]
  if not ImGui.ValidatePtr(image,'ImGui_Image*') then
    local install_dir,sep=install_directory()
    image=ImGui.CreateImage(install_dir..sep..SKIN_FOLDER..sep..c.skin..'.png')
    skin_images[c.skin]=image
  end
  c.attached_skin_images=c.attached_skin_images or {}
  if c.attached_skin_images[c.skin]~=image then
    ImGui.Attach(c.ctx,image)
    c.attached_skin_images[c.skin]=image
  end
  return image
end
local function draw_knob(c,g,value,text)
  local ctx=c.ctx;local dl=ImGui.GetWindowDrawList(ctx)
  local image=get_skin_image(c)
  if image then
    ImGui.DrawList_AddImage(dl,image,g.cx-g.radius,g.cy-g.radius,g.cx+g.radius,g.cy+g.radius)
  else
    ImGui.DrawList_AddCircleFilled(dl,g.cx,g.cy,g.radius,CFG.body,64)
    ImGui.DrawList_AddCircle(dl,g.cx,g.cy,g.radius,CFG.border,64,max(1,g.size*.012))
  end
  for i=0,CFG.segments-1 do
    local a,b=points[i],points[i+1]
    ImGui.DrawList_AddLine(dl,g.cx+a[1]*g.arc,g.cy+a[2]*g.arc,
      g.cx+b[1]*g.arc,g.cy+b[2]*g.arc,i/CFG.segments<=value and c.accent or CFG.track,g.thickness)
  end
  local angle=CFG.start_angle+value*(CFG.end_angle-CFG.start_angle)
  local dx,dy=cos(angle),sin(angle)
  local dark_face=c.skin=='cream' or c.skin=='aluminum'
  local foreground=dark_face and CFG.border or CFG.white
  ImGui.DrawList_AddLine(dl,g.cx+dx*g.radius*.65,g.cy+dy*g.radius*.65,
    g.cx+dx*g.radius*.92,g.cy+dy*g.radius*.92,foreground,max(1,g.size*.025))
  local tw,th=ImGui.CalcTextSize(ctx,text)
  ImGui.DrawList_AddText(dl,g.cx-tw/2,g.cy-th/2,foreground,text)
end
local function interact(c,g,value,w,h)
  local ctx=c.ctx;local size=max(1,min(g.size,w,h))
  ImGui.SetCursorScreenPos(ctx,g.cx-size/2,g.cy-size/2)
  ImGui.InvisibleButton(ctx,'##rotary',size,size)
  local hovered=ImGui.IsItemHovered(ctx);local active=ImGui.IsItemActive(ctx)
  local mods=ImGui.GetKeyMods(ctx)
  local drag_scale=(mods&ImGui.Mod_Shift)~=0 and CFG.extra_fine_drag or
    ((mods&ImGui.Mod_Ctrl)~=0 and CFG.fine_drag or CFG.drag)
  local v=value
  if hovered and ImGui.IsMouseDoubleClicked(ctx,0) and c.reset_valid then
    c.drag_y=nil;c.drag_value=nil;return true,clamp(c.reset_value,0,1)
  end
  local right_clicked=hovered and ImGui.IsMouseClicked(ctx,1)
  if active then
    local _,my=ImGui.GetMousePos(ctx)
    if c.drag_y==nil then c.drag_y=my;c.drag_value=value end
    c.drag_value=clamp(c.drag_value+(c.drag_y-my)/drag_scale,0,1)
    c.drag_y=my
    v=c.drag_value
  else c.drag_y=nil;c.drag_value=nil end
  if hovered then local wheel=ImGui.GetMouseWheel(ctx);if wheel~=0 then v=clamp(v+wheel*CFG.wheel,0,1) end end
  return abs(v-value)>0.000001,v,right_clicked
end
local function settings(c)
  local ctx=c.ctx;ImGui.Text(ctx,'Universal Knob Settings');separator(ctx)
  if ImGui.BeginTabBar(ctx,'##settings_tabs') then
    if ImGui.BeginTabItem(ctx,'Target') then
      ImGui.Text(ctx,'Track / Bus')
      local tracks={{name='Monitoring FX',mode='monitor'},{name='Master Bus',mode='master'}}
      for i=0,reaper.CountTracks(0)-1 do
        local t=reaper.GetTrack(0,i);local _,name=reaper.GetTrackName(t,'')
        tracks[#tracks+1]={name=(i+1)..': '..(name~='' and name or 'Track '..(i+1)),mode='track',guid=track_guid(t)}
      end
      local selected=0
      for i,item in ipairs(tracks) do
        if item.mode==c.track_mode and (item.mode~='track' or item.guid==c.track_guid) then selected=i;break end
      end
      local pick=combo(ctx,'##track',tracks[selected] and tracks[selected].name or 'Missing track',tracks,selected)
      item_tooltip(c,'track','Choose the track or bus whose FX, volume, pan, or sends this knob controls.')
      if pick~=selected and tracks[pick] then
        c.track_mode=tracks[pick].mode;c.track_guid=tracks[pick].guid or '';disconnect(c)
      end
      ImGui.Spacing(ctx);ImGui.Text(ctx,'Target')
      local kinds={{name='Disconnected',value='none'},{name='Plugin parameter',value='fx'},
        {name='Track volume / pan',value='track'},{name='Send / hardware output',value='send'}}
      selected=1;for i,item in ipairs(kinds) do if item.value==c.target_kind then selected=i;break end end
      pick=combo(ctx,'##kind',kinds[selected].name,kinds,selected)
      item_tooltip(c,'target_kind','Choose whether this knob controls a plugin parameter, track volume or pan, a send, or nothing.')
      if pick~=selected then c.target_kind=kinds[pick].value;c.fx_guid='';c.param=0;c.reset_valid=false;invalidate(c);save_knob(c) end
      local t=get_track(c)
      if c.target_kind=='fx' then
        ImGui.Spacing(ctx);ImGui.Text(ctx,'Plugin');local plugins={}
        if t then
          local rec=c.track_mode=='monitor';local count=rec and reaper.TrackFX_GetRecCount(t) or reaper.TrackFX_GetCount(t)
          for i=0,count-1 do
            local fx=(rec and 0x1000000 or 0)+i;local _,name=reaper.TrackFX_GetFXName(t,fx,'')
            plugins[#plugins+1]={name=name,guid=reaper.TrackFX_GetFXGUID(t,fx) or ''}
          end
        end
        selected=0;for i,item in ipairs(plugins) do if item.guid==c.fx_guid then selected=i;break end end
        if #plugins>0 then
          pick=combo(ctx,'##fx',plugins[selected] and plugins[selected].name or 'Select plugin',plugins,selected)
          item_tooltip(c,'plugin','Choose a plugin on the selected track or bus.')
          if pick~=selected and plugins[pick] then
            c.fx_guid=plugins[pick].guid;c.param=0;c.reset_valid=false;invalidate(c);save_knob(c)
            if c.open_fx_gui then
              local target=resolve(c)
              if target then reaper.TrackFX_Show(target.track,target.fx,3) end
            end
          end
        else ImGui.TextDisabled(ctx,'No FX available.') end
        ImGui.Spacing(ctx);ImGui.Text(ctx,'Parameter')
        local target=resolve(c)
        if target then
          local parameters={};local count=reaper.TrackFX_GetNumParams(target.track,target.fx)
          for i=0,count-1 do local _,name=reaper.TrackFX_GetParamName(target.track,target.fx,i,'');parameters[#parameters+1]={name=name} end
          selected=c.param+1
          pick=combo(ctx,'##param',parameters[selected] and parameters[selected].name or 'Select parameter',parameters,selected)
          item_tooltip(c,'plugin_parameter','Choose which parameter of the selected plugin this knob adjusts.')
          if pick~=selected and parameters[pick] then c.param=pick-1;c.reset_valid=false;save_knob(c) end
        else ImGui.TextDisabled(ctx,'No parameter available.') end
      elseif c.target_kind=='send' then
        ImGui.Spacing(ctx);ImGui.Text(ctx,'Send / Hardware Output');local sends={}
        if t then
          for _,category in ipairs({0,1}) do
            for i=0,reaper.GetTrackNumSends(t,category)-1 do
              local _,name=reaper.GetTrackSendName(t,i,'')
              sends[#sends+1]={name=(category==1 and 'HW: ' or 'Send: ')..
                (name~='' and name or (category==1 and 'Output '..(i+1) or tostring(i+1))),
                category=category,index=i}
            end
          end
        end
        local resolved_index=t and resolve_send_index(c,t)
        selected=0
        for i,item in ipairs(sends) do
          if item.category==c.send_category and item.index==resolved_index then selected=i;break end
        end
        if #sends>0 then
          pick=combo(ctx,'##send',sends[selected] and sends[selected].name or 'Select output',sends,selected)
          item_tooltip(c,'send','Choose a track send or hardware output to control.')
          if resolved_index==nil then
            ImGui.TextDisabled(ctx,'Saved send missing or ambiguous; select it again.')
          end
          if pick~=selected and sends[pick] then
            c.send_category=sends[pick].category;c.send_index=sends[pick].index;c.reset_valid=false
            capture_send_identity(c,t,c.send_category,c.send_index);save_knob(c)
          end
        else ImGui.TextDisabled(ctx,'No sends or hardware outputs.') end
      end
      if c.target_kind=='track' or c.target_kind=='send' then
        ImGui.Spacing(ctx);ImGui.Text(ctx,c.target_kind=='track' and 'Track parameter' or 'Parameter')
        local params={{name='Volume',value='volume'},{name='Pan',value='pan'}}
        selected=c.track_field=='pan' and 2 or 1
        pick=combo(ctx,c.target_kind=='track' and '##trackfield' or '##sendfield',params[selected].name,params,selected)
        item_tooltip(c,'track_parameter','Choose whether this knob controls volume or pan.')
        if pick~=selected then c.track_field=params[pick].value;c.reset_valid=false;save_knob(c) end
      end
      ImGui.Spacing(ctx)
      local selected_target=resolve(c)
      local is_plugin=selected_target and selected_target.kind=='fx'
      local button_label=selected_target and not is_plugin and 'Routing' or 'GUI'
      local button_tooltip
      if not selected_target then
        button_tooltip='Choose a valid target to open its window.'
      elseif is_plugin then
        button_tooltip='Open or close the selected plugin GUI.'
      else
        button_tooltip='Show the selected track routing window. Click outside it to close.'
      end
      ImGui.BeginDisabled(ctx,not selected_target)
      if ImGui.Button(ctx,button_label) and selected_target then
        toggle_target_window(selected_target)
      end
      ImGui.EndDisabled(ctx)
      item_tooltip(c,'open_target',button_tooltip)
      ImGui.Spacing(ctx)
      separator(ctx)
      if ImGui.Button(ctx,'Capture Current Value') then
        local target=resolve(c);if target then c.reset_value=target_value(target);c.reset_valid=true;save_knob(c) end
      end
      item_tooltip(c,'capture_value','Save the current target value for restoring with a double-click on the knob.')
      ImGui.TextDisabled(ctx,c.reset_valid and string.format('Double-click restores %.3f',c.reset_value) or
        'Capture a value for double-click restore.')
      separator(ctx)
      if ImGui.Button(ctx,'Reset This Knob') then disconnect(c) end
      item_tooltip(c,'reset_knob','Disconnect this knob from its current target and restore its default settings.')
      ImGui.EndTabItem(ctx)
    end
    if ImGui.BeginTabItem(ctx,'Appearance') then
      ImGui.Text(ctx,'Window Name');ImGui.SetNextItemWidth(ctx,-1)
      local name_changed,name=ImGui.InputText(ctx,'##name',c.name_edit)
      if name_changed then c.name_edit=name end
      local name_finished=ImGui.IsItemDeactivatedAfterEdit(ctx)
      item_tooltip(c,'window_name','Set the title shown on this knob window. The new title applies next launch.')
      if name_finished then c.name=clean_name(c.name_edit);c.name_edit=c.name;save_knob(c) end
      ImGui.TextDisabled(ctx,'Name changes apply next launch.')
      separator(ctx);ImGui.Text(ctx,'Hardware Style')
      local selected=1
      for i,skin in ipairs(SKINS) do if c.skin==skin.value then selected=i;break end end
      local style=combo(ctx,'##hardware_style',SKINS[selected].name,SKINS,selected)
      item_tooltip(c,'hardware_style','Choose a generic hardware finish. Image-based styles include Studio Black, Brushed Aluminum and Vintage Cream.')
      if style~=selected then c.skin=SKINS[style].value;save_knob(c) end
      separator(ctx);ImGui.Text(ctx,'Accent Color')
      if ImGui.Button(ctx,'Pick Color') then
        local accepted,color=reaper.GR_SelectColor(nil,native(c.accent))
        if accepted~=0 then c.accent=rgba(color);save_knob(c) end
      end
      item_tooltip(c,'pick_color','Choose a custom color for this knob.')
      ImGui.SameLine(ctx)
      if ImGui.Button(ctx,'Original Color') then c.accent=CFG.accent;save_knob(c) end
      item_tooltip(c,'original_color','Restore the default accent color.')
      ImGui.SameLine(ctx);ImGui.ColorButton(ctx,'##swatch',c.accent,0,28,20)
      item_tooltip(c,'color_preview','Preview the current accent color.')
      separator(ctx);ImGui.Text(ctx,'Background Brightness (%)');ImGui.SetNextItemWidth(ctx,-1)
      local changed,b=ImGui.SliderInt(ctx,'##brightness',c.brightness,50,120)
      if changed then c.brightness=b;save_knob(c) end
      item_tooltip(c,'brightness','Adjust the brightness of this knob window background.')
      ImGui.EndTabItem(ctx)
    end
    if ImGui.BeginTabItem(ctx,'Behavior') then
      ImGui.Spacing(ctx)
      local tooltip_changed,show_tooltips=ImGui.Checkbox(ctx,'Show tooltips',c.show_tooltips)
      if tooltip_changed then c.show_tooltips=show_tooltips;save_knob(c) end
      item_tooltip(c,'show_tooltips','Show short descriptions after the pointer rests on a setting for at least one second.')
      local changed,open_fx_gui=ImGui.Checkbox(ctx,'Auto open plugin when selected',c.open_fx_gui)
      if changed then c.open_fx_gui=open_fx_gui;save_knob(c) end
      item_tooltip(c,'auto_open','Automatically open the selected plugin GUI when you choose a plugin.')
      local hooked=startup_hook_installed()
      if ImGui.Checkbox(ctx,'Run on REAPER startup',hooked) then
        local ok,msg=set_startup_hook(not hooked)
        if not ok then reaper.MB(msg,'TPAM - Universal Knob',0) end
        hooked=startup_hook_installed()
      end
      item_tooltip(c,'startup','Run this script automatically when REAPER starts.')
      ImGui.TextDisabled(ctx,hooked and 'Hook installed in __startup.lua.' or 'Not installed. Tick the box to add it.')
      ImGui.EndTabItem(ctx)
    end
    if ImGui.BeginTabItem(ctx,'Manage') then
      ImGui.Spacing(ctx)
      if ImGui.Button(ctx,'Add Another Knob') then add_knob(c) end
      item_tooltip(c,'add_knob','Create another independent knob and open its settings.')
      if ImGui.Button(ctx,'Terminate This Knob') then
        terminate(c);c.close_settings_frame=true
      end
      if not c.close_settings_frame then
        item_tooltip(c,'terminate_knob','Close and remove this knob and its saved settings.')
        separator(ctx)
        if ImGui.Button(ctx,'FULL RESET SCRIPT') then
          if reaper.MB('Delete all knobs and all saved settings?','TPAM - Universal Knob',4)==6 then
            full_reset();c.close_settings_frame=true
          end
        end
        item_tooltip(c,'full_reset','Delete all knobs and saved settings and remove the startup hook.')
        if ImGui.Button(ctx,'UNINSTALL') then
          if reaper.MB('Delete all knobs and saved settings, remove the startup hook and Action List entry, and delete the script from REAPER/Scripts?','TPAM - Universal Knob',4)==6 then
            local ok,msg=uninstall()
            if not ok then reaper.MB(msg,'TPAM - Universal Knob',0) end
            c.close_settings_frame=true
          end
        end
        item_tooltip(c,'uninstall','Remove the installed script, Action List entry, startup hook, and saved settings.')
      end
      ImGui.EndTabItem(ctx)
    end
    ImGui.EndTabBar(ctx)
  end
  if c.close_settings_frame then c.close_settings_frame=nil;return end
  local x,y=ImGui.GetWindowPos(ctx)
  local _,h=ImGui.GetWindowSize(ctx)
  ImGui.SetCursorScreenPos(ctx,x+12,y+h-116)
  ImGui.Separator(ctx)
  local credit_y=y+h-106
  local function credit_line(text)
    ImGui.SetCursorScreenPos(ctx,x+12,credit_y)
    ImGui.Text(ctx,text)
    local _,next_y=ImGui.GetCursorScreenPos(ctx)
    credit_y=next_y
  end
  ImGui.PushStyleColor(ctx,ImGui.Col_Text,c.accent)
  credit_line('TPAM - Universal Knob v0.4.5')
  credit_line('Build date: Jan-01-2027')
  credit_line('Vibe coded by Fernando Matias')
  credit_line('The Pentagon Audio Manufacturers')
  credit_line('Always use AI for good :)')
  ImGui.PopStyleColor(ctx)
end
local function main_page(c)
  local ctx=c.ctx;local x,y=ImGui.GetCursorScreenPos(ctx);local w,h=ImGui.GetContentRegionAvail(ctx)
  local t=resolve(c)
  if not t then
    ImGui.Text(ctx,'Right-click the window and open Settings.')
    if ImGui.IsWindowHovered(ctx) and ImGui.IsMouseClicked(ctx,1) then c.settings_open=true end
    return
  end
  local value=target_value(t);local g=geometry(x,y,w,h)
  local changed,new_value,right_clicked=interact(c,g,value,w,h)
  if changed then set_value(t,new_value) end
  if right_clicked then toggle_target_window(t) end
  draw_knob(c,g,changed and target_value(t) or value,display(t))
end
local function save_geometry(c,x,y,w,h)
  c.win_x,c.win_y=x,y
  if c.last_x==x and c.last_y==y and c.last_w==w and c.last_h==h then return end
  c.last_x,c.last_y,c.last_w,c.last_h=x,y,w,h
  -- Debounce disk-backed extstate writes during continuous dragging/resizing.
  c.pending_geometry=true;c.geometry_changed_at=reaper.time_precise()
end
local function flush_geometry(c,force)
  if not c.pending_geometry then return end
  if not force and reaper.time_precise()-c.geometry_changed_at<.4 then return end
  local p=prefix(c.id)
  store(p..'win_x',c.last_x);store(p..'win_y',c.last_y)
  store(p..'win_w',c.last_w);store(p..'win_h',c.last_h)
  c.pending_geometry=false
end
local function controller_frame(c)
  local ctx=c.ctx
  ImGui.PushStyleColor(ctx,ImGui.Col_WindowBg,background(c.brightness))
  ImGui.SetNextWindowSizeConstraints(ctx,100,100,1000,1000)
  ImGui.SetNextWindowSize(ctx,c.win_w or 280,c.win_h or 280,ImGui.Cond_FirstUseEver)
  if c.win_x and c.win_y then ImGui.SetNextWindowPos(ctx,c.win_x,c.win_y,ImGui.Cond_FirstUseEver) end
  local flags=ImGui.WindowFlags_NoScrollbar|ImGui.WindowFlags_NoScrollWithMouse
  local visible,open=ImGui.Begin(ctx,c.title..'###UniversalKnob_'..c.id,true,flags)
  if visible then
    main_page(c)
    if ImGui.IsWindowHovered(ctx) and ImGui.IsMouseClicked(ctx,1) and not ImGui.IsAnyItemHovered(ctx) then c.settings_open=true end
    local x,y=ImGui.GetWindowPos(ctx);local w,h=ImGui.GetWindowSize(ctx)
    save_geometry(c,floor(x+.5),floor(y+.5),floor(w+.5),floor(h+.5))
    ImGui.End(ctx)
  end
  c.open=open
  if c.settings_open and c.open then
    ImGui.SetNextWindowSize(ctx,CFG.settings_width,CFG.settings_height,ImGui.Cond_Always)
    local sf=ImGui.WindowFlags_NoDocking|ImGui.WindowFlags_NoCollapse|ImGui.WindowFlags_NoResize|
      ImGui.WindowFlags_NoScrollbar|ImGui.WindowFlags_NoScrollWithMouse
    local shown,settings_open=ImGui.Begin(ctx,'Settings - '..c.name..'###UniversalKnobSettings_'..c.id,true,sf)
    if shown then
      c.tooltip_seen=false
      settings(c)
      if not c.tooltip_seen then c.tooltip_hover=nil end
      ImGui.End(ctx)
    end
    if settings_open==false then c.settings_open=false end
  end
  ImGui.PopStyleColor(ctx)
  flush_geometry(c,false)
end
local function loop()
  local any=false
  local n=#knobs
  for i=1,n do
    local c=knobs[i]
    if c.open then controller_frame(c) end
    if c.open then any=true else flush_geometry(c,true) end
  end
  if any then reaper.defer(loop) end
end
first_run_setup()
reaper.defer(loop)
