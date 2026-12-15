-- Only affects selected track.

mx, my = reaper.GetMousePosition()
track = reaper.GetSelectedTrack(0, 0)

if track ~= nil then
  
  section_name = "ToggleRecordMode"
  section_key = "mode"
  
  mode = reaper.GetExtState(section_name, section_key)
  
  if mode == "Takes" or mode == nil then
    reaper.Main_OnCommand(40503, 0) -- midi overdub
    reaper.SetExtState(section_name, section_key, "Overdub", true)
    reaper.TrackCtl_SetToolTip("Record mode: Midi Overdub", mx + 16, my + 16, true)   
  else 
    reaper.Main_OnCommand(40496, 0) -- normal
    reaper.SetExtState(section_name, section_key, "Takes", true)
    reaper.TrackCtl_SetToolTip("Record mode: Takes", mx + 16, my + 16, true) 
  end

else 
  reaper.TrackCtl_SetToolTip("No Track Selected!", mx + 16, my + 16, true)
end
