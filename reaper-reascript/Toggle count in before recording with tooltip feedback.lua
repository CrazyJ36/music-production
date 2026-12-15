section_name = "ToggleCountInBeforeRecording"
section_key = "toggle"
toggle = reaper.GetExtState(section_name, section_key)

mx, my = reaper.GetMousePosition()

if toggle == "Off" or toggle == nil then
  command = reaper.NamedCommandLookup("_SWS_AWCOUNTRECON")
  reaper.Main_OnCommand(command, 0)
  reaper.SetExtState(section_name, section_key, "On", true)  
else 
  command = reaper.NamedCommandLookup("_SWS_AWCOUNTRECOFF")
  reaper.Main_OnCommand(command, 0)
  reaper.SetExtState(section_name, section_key, "Off", true)
end

toggle = reaper.GetExtState(section_name, section_key)
reaper.TrackCtl_SetToolTip("Count In: "..toggle, mx + 16, my + 16, true)
