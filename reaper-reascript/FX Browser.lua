--[[ FX Browser for Windows by CrazyJ36 ]]
-- FX Chains are added to list by reaper.

help_text = "If A track is not selected, will load FX on new track.\n"
fx_chains_dir = os.getenv("APPDATA") .. "\\REAPER\\FXChains\\" -- change this if you're on Linux or Mac.

item_height = 20
fx_list_start_y = 80

function getFxChains()
  fx_chains = {}
  local dir_line_index = 0
  local next_item_top = fx_list_start_y
  local dir = io.popen('dir "' .. fx_chains_dir .. '" /b')
  for line in dir:lines() do
    dir_line_index = dir_line_index + 1
    fx_chains[dir_line_index] = {
      file = line, 
      friendly_name = line:gsub("%.%w+$", ""),
      top = next_item_top,
      bottom = next_item_top + item_height
    }
    next_item_top = fx_chains[dir_line_index].bottom
  end
  dir:close()
end
getFxChains()

function startFxLoad(selected_fx)

  track = reaper.GetSelectedTrack2(0, 0, true)
  if track == nil then
    reaper.Main_OnCommand(40702, 0) -- add track at end then we'll select it.
    track = reaper.GetTrack(0, reaper.GetNumTracks() - 1)   
  end
  
  local old_chunk = select(2, reaper.GetTrackStateChunk(track, "", false))
  
  local fx_chain_block_start = "<FXCHAIN\n"
  local blocks_end = ">\n"
  
  local file = fx_chains_dir .. fx_chains[selected_fx].file
  local file_loader = io.open(file, 'r')
  local file_text = file_loader:read('*a')
  file_loader:close()
  
  local new_chunk = nil
  if old_chunk:find(fx_chain_block_start) ~= nil then
    new_chunk = old_chunk:gsub(blocks_end .. blocks_end, "") .. 
      file_text .. blocks_end .. blocks_end
  else
    new_chunk = old_chunk:sub(1, - 3) .. fx_chain_block_start .. 
      file_text .. blocks_end .. blocks_end
  end
  reaper.SetTrackStateChunk(track, new_chunk, true)
end

window_height = 200
gfx.init("FX Browser", 500, window_height)
gfx.setfont(1, "Arial", 16)
button_height = 24
button_width = 64
button_radius = 15
button_start_y = 22
refresh_button_graph = {0, button_start_y, button_width, button_height, button_radius}
total_sleep_time = os.clock() + 4
scroll_y = 0
selected_fx = 1

function mainLoop()
  
  -- window closed
  local char = gfx.getchar()
  if char == -1 then
    return
  end

  if #fx_chains == 0 then
    local remaining_time = total_sleep_time - os.clock()
    local seconds = math.floor(string.format("%.4f", remaining_time))
    if seconds == 0 then
      return
    end
    gfx.x = 0
    gfx.y = 0
    gfx.drawstr("No FX Chains... " .. seconds, 1 | 4, gfx.w, gfx.h)
  else
    
    offset = 0
    if gfx.h ~= window_height then
      offset = gfx.h - window_height
      --reaper.ShowConsoleMsg("resized, offset: "..offset.."\n")
    end
  
    gfx.y = 0
    gfx.x = 0
    gfx.drawstr(help_text)
    -- draw button
    gfx.roundrect(
      refresh_button_graph[1],
      refresh_button_graph[2],
      refresh_button_graph[3],
      refresh_button_graph[4],
      refresh_button_graph[5]
    )
    gfx.x = refresh_button_graph[1] + 10
    gfx.y = refresh_button_graph[2] + 4
    gfx.drawstr("Refresh")
    
    -- catch mouse
    mouse_state = gfx.mouse_cap & 1 == 1
    if mouse_state and not last_mouse_state then
      mx = gfx.mouse_x
      my = gfx.mouse_y
      if mx < refresh_button_graph[3] and
      mx > refresh_button_graph[1] and
      my > refresh_button_graph[2] + scroll_y and
      my < refresh_button_graph[4] + refresh_button_graph[2] then
        getFxChains()
      end
    end
    last_mouse_state = mouse_state
    
    gfx.line(0, fx_list_start_y, gfx.w, fx_list_start_y)
    
    -- draw lines around fx selection
    current_fx_bottom = fx_chains[selected_fx].bottom + scroll_y
    gfx.line(
      0, 
      current_fx_bottom,
      gfx.measurestr(fx_chains[selected_fx].friendly_name),
      current_fx_bottom
    ) -- bottom
    gfx.line(
      0,
      fx_chains[selected_fx].top + scroll_y,
      0,
      current_fx_bottom    ) -- side
    
    -- draw fx chains names.
    for i = 1, #fx_chains, 1 do
      gfx.x = 1
      gfx.y = fx_chains[i].top + scroll_y
      gfx.drawstr(fx_chains[i].friendly_name)
    end
    
    --content_height = fx_chains[#fx_chains].bottom
    -- scroll down
    if char == 1685026670 then
      if fx_chains[selected_fx + 1] ~= nil then
        selected_fx = selected_fx + 1
        if fx_chains[selected_fx].bottom > gfx.h then
          reaper.ShowConsoleMsg("moving down by: "..math.abs((-fx_chains[selected_fx].bottom + gfx.h) - scroll_y).."\n")
          scroll_y = -fx_chains[selected_fx].bottom + gfx.h
        end
      else 
        selected_fx = 1
        scroll_y = 0
      end
      --reaper.ShowConsoleMsg("down, gfx.h: "..gfx.h..", scrollY: "..scroll_y.."\n")
      
    -- scroll up
    elseif char == 30064 then
      if fx_chains[selected_fx - 1] ~= nil then
        selected_fx = selected_fx - 1
     
        if scroll_y < 0 then
          local diff = (-fx_chains[selected_fx].bottom + gfx.h) - scroll_y
          --scroll_y = scroll_y + math.floor(diff / item_height + 0.5) * item_height --scroll_y + diff
          scroll_y = scroll_y + diff --(math.floor(((scroll_y + diff) / item_height) + 0.5) * item_height)
          if scroll_y > -item_height then
            scroll_y = 0
          end
          reaper.ShowConsoleMsg("moving up by: "..diff..", scroll_y: "..scroll_y.."\n")
        end
        
      else
        selected_fx = #fx_chains
        scroll_y = -(fx_chains[#fx_chains].bottom - gfx.h)
      end
      
    -- select
    elseif char == 13 then
      startFxLoad(selected_fx)
      return
    -- exit on back
    elseif char == 8 then
      atExit()
      return
    end
    
    if fx_chains[#fx_chains].bottom > gfx.h then
      --[[content_height = fx_chains[#fx_chains].bottom
      thumb_h = math.max(20, (gfx.h / content_height) * gfx.h) or gfx.h
      track_space = gfx.h - thumb_h
      max_scroll = math.max(0, content_height - gfx.h)
      scroll_ratio = (max_scroll > 0) and (scroll_y / max_scroll) or 0
      thumb_y = math.abs(scroll_ratio * track_space)
      gfx.rect(gfx.w - 8, thumb_y, 8, thumb_h)]]
    end
  end

  reaper.defer(mainLoop)
end
mainLoop()
 
function atExit()
  gfx.quit()
end
reaper.atexit(atExit)
