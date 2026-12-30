--[[ TPAM Universal Knob v0.3 (optimized)
     Original concept and code: Fernando Matias / The Pentagon Audio Manufacturers
     Requires REAPER and ReaImGui 0.10+
     Maintains extstate section UniversalKnobV90 for existing saved knobs.
]]
if not reaper.ImGui_GetBuiltinPath then reaper.MB('Install ReaImGui first.', 'TPAM - Universal Knob', 0) return end
package.path = reaper.ImGui_GetBuiltinPath() .. '/?.lua;' .. package.path
local ImGui = require 'imgui' '0.10'
local PI, sin, cos, abs, floor, min, max = math.pi, math.sin, math.cos, math.abs, math.floor, math.min, math.max
local CFG = {section='UniversalKnobV90',default_name='Universal Knob',body=0x353A42FF,border=0x16191EFF,
  track=0x606873FF,accent=0x42B8EFFF,white=0xFFFFFFFF,body_factor=.34,arc_factor=.43,
  thickness_factor=.025,segments=64,start_angle=PI*.75,end_angle=PI*2.25,wheel=.01,drag=200,fine_drag=2000}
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
-- Trigonometry is computed once rather than 128 sin/cos calls per knob per frame.
local points={}
for i=0,CFG.segments do
  local a=CFG.start_angle+(CFG.end_angle-CFG.start_angle)*i/CFG.segments
  points[i]={cos(a),sin(a)}
end
local fields={'name','track_mode','track_guid','target_kind','fx_guid','param','send_category','send_index','track_field','accent','brightness','reset_value','reset_valid'}
local knobs,ids={},{}
local next_id=tonumber(read('next_id','1')) or 1
local function save_knob(c) for _,f in ipairs(fields) do store(prefix(c.id)..f,c[f]) end end
local function save_registry() store('ids',table.concat(ids,','));store('next_id',next_id) end
local function load_knob(id)
  local p=prefix(id);local function g(k,d) return read(p..k,d) end
  local c={id=id,name=clean_name(g('name',id==1 and CFG.default_name or CFG.default_name..' '..id)),
    track_mode=g('track_mode','master'),track_guid=g('track_guid',''),target_kind=g('target_kind','none'),
    fx_guid=g('fx_guid',''),param=tonumber(g('param','0')) or 0,send_category=tonumber(g('send_category','0')) or 0,
    send_index=tonumber(g('send_index','0')) or 0,track_field=g('track_field','volume'),
    accent=tonumber(g('accent',tostring(CFG.accent))) or CFG.accent,
    brightness=tonumber(g('brightness','100')) or 100,reset_value=tonumber(g('reset_value','.5')) or .5,
    reset_valid=g('reset_valid','false')=='true',open=true,settings_open=false,text_popup=false,text_buf=''}
  c.name_edit=c.name;c.title=c.name;c.ctx=ImGui.CreateContext(c.name)
  c.win_x=tonumber(g('win_x',''));c.win_y=tonumber(g('win_y',''))
  c.win_w=tonumber(g('win_w',''));c.win_h=tonumber(g('win_h',''))
  return c
end
for s in read('ids',''):gmatch('%d+') do local id=tonumber(s);ids[#ids+1]=id;knobs[#knobs+1]=load_knob(id);next_id=max(next_id,id+1) end
if #ids==0 then ids[1]=1;knobs[1]=load_knob(1);next_id=2;save_knob(knobs[1]);save_registry() end
local function add_knob() local id=next_id;next_id=id+1;ids[#ids+1]=id;local c=load_knob(id);knobs[#knobs+1]=c;save_knob(c);save_registry() end
local function invalidate(c) c.cached_target=nil;c.cached_track=nil;c.cached_fx=nil;c.cache_check=0 end
local function disconnect(c)
  c.target_kind='none';c.fx_guid='';c.param=0;c.send_category=0;c.send_index=0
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
local SCRIPT_FILE_NAME='TPAM - Universal Knob v0.3.lua'
local STARTUP_FILE_NAME='__startup.lua'
local START_HEADER='-- Start script: Universal Knob (TPAM)'
local STARTUP_MARKER='pcall(dofile, [['
local function folder()
  local r=reaper.GetResourcePath();if not r or r=='' then return nil end
  local sep=package.config:sub(1,1);return r..sep..'Scripts',sep
end
local function script_path()
  local _,p=reaper.get_action_context();if p and p~='' then return p end
  local f,s=folder();return f and (f..s..SCRIPT_FILE_NAME) or nil
end
local function read_file(path)
  local f=io.open(path,'rb');if not f then return nil end
  local data=f:read('*a');f:close();return data or ''
end
local function write_file(path,data)
  local f=io.open(path,'wb');if not f then return false end
  local ok=f:write(data);f:close();return ok~=nil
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
  local f,s=folder();if not f then return nil,"REAPER resource path unavailable." end
  local src=script_path();if not src then return nil,'Cannot determine script path.' end
  local dst=f..s..SCRIPT_FILE_NAME;local data=read_file(src)
  if not data then return nil,'Cannot read '..src end
  -- Avoid truncating the source when it is already in the destination folder.
  if src~=dst and not write_file(dst,data) then return nil,'Cannot write '..dst end
  return dst
end
local function set_startup_hook(enabled)
  local f,s=folder();if not f then return false,'Resource path unavailable.' end
  local path=f..s..STARTUP_FILE_NAME
  if enabled then
    local dst,err=install_copy();if not dst then return false,err end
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
local function full_reset()
  for _,id in ipairs(ids) do erase(id) end
  for _,k in ipairs({'ids','next_id','startup_installed'}) do reaper.DeleteExtState(CFG.section,k,true) end
  local ok,msg=set_startup_hook(false)
  for _,c in ipairs(knobs) do c.open=false;c.settings_open=false end
  return ok,msg
end
local function uninstall()
  local hook_ok,hook_err=full_reset()
  local f,s=folder()
  if not f then return false,hook_err or 'REAPER resource path unavailable.' end
  local path=f..s..SCRIPT_FILE_NAME
  local _,_,section_id=reaper.get_action_context()
  section_id=tonumber(section_id) or 0
  if section_id<0 then section_id=0 end
  reaper.AddRemoveReaScript(false,section_id,path,true)
  if section_id~=0 then reaper.AddRemoveReaScript(false,0,path,true) end
  local removed,remove_err=os.remove(path)
  if not removed then
    local message='Cannot delete '..path..': '..tostring(remove_err)
    if not hook_ok then message=message..'\n'..tostring(hook_err) end
    return false,message
  end
  if not hook_ok then return false,tostring(hook_err) end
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
local function resolve(c)
  if c.target_kind=='none' then return nil end
  local t=get_track(c);if not t then return nil end
  if c.target_kind=='track' then return {kind='track',track=t,field=c.track_field} end
  if c.target_kind=='send' then
    if c.send_index>=0 and c.send_index<reaper.GetTrackNumSends(t,c.send_category) then
      return {kind='send',track=t,category=c.send_category,index=c.send_index,field=c.track_field}
    end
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
local function parse(t,s)
  s=(s or ''):lower():gsub(',','.'):gsub('%s+','')
  local n=tonumber(s:match('[-+]?%d*%.?%d+'));if not n then return nil end
  if t.kind~='fx' and t.field=='pan' then
    local sign=s:find('l') and -1 or 1
    if not s:find('[lr]') and n>=-1 and n<=1 then return (n+1)/2 end
    return clamp((sign*n/100+1)/2,0,1)
  end
  if t.kind~='fx' then return clamp((n+60)/72,0,1) end
  if s:find('%%') then return clamp(n/100,0,1) end
  if n<0 or n>1 or s:find('[a-z]') then return n,true end
  return clamp(n,0,1)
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
local function separator(ctx) ImGui.Spacing(ctx);ImGui.Separator(ctx);ImGui.Spacing(ctx) end
local function geometry(x,y,w,h)
  local top=CFG.arc_factor+CFG.thickness_factor/2;local bottom=CFG.body_factor
  local size=max(1,min(w/(2*top),h/(top+bottom)))
  return {cx=x+w/2,cy=y+h/2+(size*top-size*bottom)/2,size=size,
    radius=size*CFG.body_factor,arc=size*CFG.arc_factor,thickness=max(1,size*CFG.thickness_factor)}
end
local function draw_knob(c,g,value,text)
  local ctx=c.ctx;local dl=ImGui.GetWindowDrawList(ctx)
  ImGui.DrawList_AddCircleFilled(dl,g.cx,g.cy,g.radius,CFG.body,64)
  ImGui.DrawList_AddCircle(dl,g.cx,g.cy,g.radius,CFG.border,64,max(1,g.size*.012))
  for i=0,CFG.segments-1 do
    local a,b=points[i],points[i+1]
    ImGui.DrawList_AddLine(dl,g.cx+a[1]*g.arc,g.cy+a[2]*g.arc,
      g.cx+b[1]*g.arc,g.cy+b[2]*g.arc,i/CFG.segments<=value and c.accent or CFG.track,g.thickness)
  end
  local angle=CFG.start_angle+value*(CFG.end_angle-CFG.start_angle)
  local dx,dy=cos(angle),sin(angle)
  ImGui.DrawList_AddLine(dl,g.cx+dx*g.radius*.65,g.cy+dy*g.radius*.65,
    g.cx+dx*g.radius*.92,g.cy+dy*g.radius*.92,CFG.white,max(1,g.size*.025))
  local tw,th=ImGui.CalcTextSize(ctx,text)
  ImGui.DrawList_AddText(dl,g.cx-tw/2,g.cy-th/2,CFG.white,text)
end
local function interact(c,g,value,w,h)
  local ctx=c.ctx;local size=max(1,min(g.size,w,h))
  ImGui.SetCursorScreenPos(ctx,g.cx-size/2,g.cy-size/2)
  ImGui.InvisibleButton(ctx,'##rotary',size,size)
  local hovered=ImGui.IsItemHovered(ctx);local active=ImGui.IsItemActive(ctx)
  local fine=(ImGui.GetKeyMods(ctx)&ImGui.Mod_Ctrl)~=0
  local v=value
  if hovered and ImGui.IsMouseDoubleClicked(ctx,0) and c.reset_valid then
    c.drag_y=nil;c.drag_value=nil;return true,clamp(c.reset_value,0,1)
  end
  if hovered and ImGui.IsMouseClicked(ctx,1) then
    local t=resolve(c);if t then c.text_buf=display(t);c.text_popup=true end
  end
  if active then
    local _,my=ImGui.GetMousePos(ctx)
    if c.drag_y==nil then c.drag_y=my;c.drag_value=value end
    v=clamp(c.drag_value+(c.drag_y-my)/(fine and CFG.fine_drag or CFG.drag),0,1)
  else c.drag_y=nil;c.drag_value=nil end
  if hovered then local wheel=ImGui.GetMouseWheel(ctx);if wheel~=0 then v=clamp(v+wheel*CFG.wheel,0,1) end end
  return abs(v-value)>0.000001,v
end
local function popup(c,t)
  local ctx=c.ctx
  if c.text_popup then ImGui.OpenPopup(ctx,'Enter value');c.text_popup=false end
  if ImGui.BeginPopupModal(ctx,'Enter value',true,ImGui.WindowFlags_AlwaysAutoResize) then
    ImGui.Text(ctx,'Value (normalized, %, dB, L/R):');ImGui.SetNextItemWidth(ctx,220)
    local enter,text=ImGui.InputText(ctx,'##value',c.text_buf,ImGui.InputTextFlags_EnterReturnsTrue)
    c.text_buf=text
    local apply=ImGui.Button(ctx,'Apply')
    ImGui.SameLine(ctx);local cancel=ImGui.Button(ctx,'Cancel')
    if enter or apply then
      local v,raw=parse(t,c.text_buf)
      if v~=nil then
        if raw and t.kind=='fx' then
          local _,min_value,max_value=reaper.TrackFX_GetParamEx(t.track,t.fx,t.param)
          if min_value~=nil and max_value~=nil then v=clamp(v,min_value,max_value) end
          reaper.TrackFX_SetParam(t.track,t.fx,t.param,v)
        else set_value(t,v) end
      end
      ImGui.CloseCurrentPopup(ctx)
    elseif cancel then ImGui.CloseCurrentPopup(ctx) end
    ImGui.EndPopup(ctx)
  end
end
local function settings(c)
  local ctx=c.ctx;ImGui.Text(ctx,'Universal Knob Settings');separator(ctx)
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
  if pick~=selected and tracks[pick] then
    c.track_mode=tracks[pick].mode;c.track_guid=tracks[pick].guid or '';disconnect(c)
  end
  ImGui.Spacing(ctx);ImGui.Text(ctx,'Target')
  local kinds={{name='Disconnected',value='none'},{name='Plugin parameter',value='fx'},
    {name='Track volume / pan',value='track'},{name='Send / hardware output',value='send'}}
  selected=1;for i,item in ipairs(kinds) do if item.value==c.target_kind then selected=i;break end end
  pick=combo(ctx,'##kind',kinds[selected].name,kinds,selected)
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
      if pick~=selected and plugins[pick] then c.fx_guid=plugins[pick].guid;c.param=0;c.reset_valid=false;invalidate(c);save_knob(c) end
    else ImGui.TextDisabled(ctx,'No FX available.') end
    ImGui.Spacing(ctx);ImGui.Text(ctx,'Parameter')
    local target=resolve(c)
    if target then
      local parameters={};local count=reaper.TrackFX_GetNumParams(target.track,target.fx)
      for i=0,count-1 do local _,name=reaper.TrackFX_GetParamName(target.track,target.fx,i,'');parameters[#parameters+1]={name=name} end
      selected=c.param+1
      pick=combo(ctx,'##param',parameters[selected] and parameters[selected].name or 'Select parameter',parameters,selected)
      if pick~=selected and parameters[pick] then c.param=pick-1;c.reset_valid=false;save_knob(c) end
    else ImGui.TextDisabled(ctx,'No parameter available.') end
  elseif c.target_kind=='send' then
    ImGui.Spacing(ctx);ImGui.Text(ctx,'Send / Hardware Output');local sends={}
    if t then
      for _,category in ipairs({0,1}) do
        for i=0,reaper.GetTrackNumSends(t,category)-1 do
          local _,name=reaper.GetTrackSendName(t,i,'')
          sends[#sends+1]={name=(category==1 and 'HW: ' or 'Send: ')..(name~='' and name or (category==1 and 'Output '..(i+1) or tostring(i+1))),category=category,index=i}
        end
      end
    end
    selected=0
    for i,item in ipairs(sends) do if item.category==c.send_category and item.index==c.send_index then selected=i;break end end
    if #sends>0 then
      pick=combo(ctx,'##send',sends[selected] and sends[selected].name or 'Select output',sends,selected)
      if pick~=selected and sends[pick] then c.send_category=sends[pick].category;c.send_index=sends[pick].index;c.reset_valid=false;save_knob(c) end
    else ImGui.TextDisabled(ctx,'No sends or hardware outputs.') end
  end
  if c.target_kind=='track' or c.target_kind=='send' then
    ImGui.Spacing(ctx);ImGui.Text(ctx,c.target_kind=='track' and 'Track parameter' or 'Parameter')
    local params={{name='Volume',value='volume'},{name='Pan',value='pan'}}
    selected=c.track_field=='pan' and 2 or 1
    pick=combo(ctx,c.target_kind=='track' and '##trackfield' or '##sendfield',params[selected].name,params,selected)
    if pick~=selected then c.track_field=params[pick].value;c.reset_valid=false;save_knob(c) end
  end
  ImGui.Spacing(ctx)
  if ImGui.Button(ctx,'Capture Current Value') then
    local target=resolve(c);if target then c.reset_value=target_value(target);c.reset_valid=true;save_knob(c) end
  end
  ImGui.SameLine(ctx)
  if ImGui.Button(ctx,'Reset This Knob') then disconnect(c) end
  ImGui.TextDisabled(ctx,c.reset_valid and string.format('Double-click restores %.3f',c.reset_value) or 'Capture a value for double-click restore.')
  separator(ctx);ImGui.Text(ctx,'Accent Color')
  if ImGui.Button(ctx,'Pick Color') then
    local accepted,color=reaper.GR_SelectColor(nil,native(c.accent))
    if accepted~=0 then c.accent=rgba(color);save_knob(c) end
  end
  ImGui.SameLine(ctx)
  if ImGui.Button(ctx,'Original Color') then c.accent=CFG.accent;save_knob(c) end
  ImGui.SameLine(ctx);ImGui.ColorButton(ctx,'##swatch',c.accent,0,28,20)
  ImGui.Spacing(ctx);ImGui.Text(ctx,'Background Brightness (%)');ImGui.SetNextItemWidth(ctx,-1)
  local changed,b=ImGui.SliderInt(ctx,'##brightness',c.brightness,50,120)
  if changed then c.brightness=b;save_knob(c) end
  separator(ctx);ImGui.Text(ctx,'Window Name');ImGui.SetNextItemWidth(ctx,-1)
  local name_changed,name=ImGui.InputText(ctx,'##name',c.name_edit)
  if name_changed then c.name_edit=name end
  if ImGui.IsItemDeactivatedAfterEdit(ctx) then c.name=clean_name(c.name_edit);c.name_edit=c.name;save_knob(c) end
  ImGui.TextDisabled(ctx,'Name changes apply next launch.')
  separator(ctx);ImGui.Text(ctx,'Startup')
  local hooked=startup_hook_installed()
  if ImGui.Checkbox(ctx,'Run on REAPER startup',hooked) then
    local ok,msg=set_startup_hook(not hooked)
    if not ok then reaper.MB(msg,'TPAM - Universal Knob',0) end
    hooked=startup_hook_installed()
  end
  ImGui.TextDisabled(ctx,hooked and 'Hook installed in __startup.lua.' or 'Not installed. Tick the box to add it.')
  separator(ctx)
  if ImGui.Button(ctx,'Add Another Knob') then add_knob() end
  ImGui.SameLine(ctx)
  if ImGui.Button(ctx,'Terminate This Knob') then terminate(c);return end
  if ImGui.Button(ctx,'FULL RESET SCRIPT') then
    if reaper.MB('Delete all knobs and all saved settings?','TPAM - Universal Knob',4)==6 then full_reset();return end
  end
  if ImGui.Button(ctx,'UNINSTALL') then
    if reaper.MB('Delete all knobs and saved settings, remove the startup hook and Action List entry, and delete the script from REAPER/Scripts?','TPAM - Universal Knob',4)==6 then
      local ok,msg=uninstall()
      if not ok then reaper.MB(msg,'TPAM - Universal Knob',0) end
      return
    end
  end
  separator(ctx);ImGui.PushStyleColor(ctx,ImGui.Col_Text,c.accent)
  ImGui.Text(ctx,'TPAM - Universal Knob v0.3')
  ImGui.Text(ctx,'Vibe coded by Fernando Matias')
  ImGui.Text(ctx,'The Pentagon Audio Manufacturers')
  ImGui.Text(ctx,'Always use AI for good :)')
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
  local changed,new_value=interact(c,g,value,w,h)
  if changed then set_value(t,new_value) end
  draw_knob(c,g,changed and target_value(t) or value,display(t))
  if ImGui.IsWindowHovered(ctx) and ImGui.IsMouseClicked(ctx,1) and not ImGui.IsItemHovered(ctx) then c.settings_open=true end
  popup(c,t)
end
local function save_geometry(c,x,y,w,h)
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
    local sf=ImGui.WindowFlags_NoDocking|ImGui.WindowFlags_NoCollapse|
      ImGui.WindowFlags_NoScrollbar|ImGui.WindowFlags_NoScrollWithMouse|ImGui.WindowFlags_AlwaysAutoResize
    local shown,settings_open=ImGui.Begin(ctx,'Settings - '..c.name..'###UniversalKnobSettings_'..c.id,true,sf)
    if shown then settings(c);ImGui.End(ctx) end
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
reaper.defer(loop)
