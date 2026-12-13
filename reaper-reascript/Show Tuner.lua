fx = "VST3: bx_tuner (Plugin Alliance)"
fx_param_name = "Tuner Mode"

track = reaper.GetSelectedTrack(0, 0)
if track ~= nil then

  i = reaper.TrackFX_GetByName(track, fx, false)
  if i ~= 0 then
    i = reaper.TrackFX_AddByName(track, fx, false, -1000)
    reaper.TrackFX_SetEnabled(track, i, true)
    reaper.TrackFX_Show(track, i, 3)
  
  else
  
    if reaper.TrackFX_GetFloatingWindow(track, i) then
      reaper.TrackFX_SetEnabled(track, i, false)
      reaper.TrackFX_Show(track, i, 2)
    else 
      reaper.TrackFX_Show(track, i, 3)
      reaper.TrackFX_SetEnabled(track, i, true)
    end
  end
  
  num_params = reaper.TrackFX_GetNumParams(track, i)
  for j = 0, num_params do
    retval, param_name = reaper.TrackFX_GetParamName(track, i, j, "")
    if param_name == fx_param_name then
      retval = reaper.TrackFX_SetParam(track, 0, j, 1)
      if not retval then
        reaper.ShowConsoleMsg("Failed to toggle tuner mute.\n")
      end
      break
    end
  end

else 
  reaper.ShowConsoleMsg("Select the track where you want the Tuner.\n")
end

