--[[ Load FX Chain (nav with querty) for Windows by CrazyJ36 ]]

help_text = "If A track is not selected, will load FX chain on new track.\n"
fx_chains_dir = os.getenv("APPDATA") .. "\\REAPER\\FXChains\\" -- change this if you're on Linux or Mac.

function getFxChains()
  fx_chains = {}
  local dir_line_index = 0
  local next_item_top = 4
  local item_height = 18
  local dir = io.popen('dir "' .. fx_chains_dir .. '" /b')
  for line in dir:lines() do
    dir_line_index = dir_line_index + 1
    next_item_top = next_item_top + item_height
    fx_chains[dir_line_index] = {
      file = line, 
      friendly_name = line:sub(1, -10),
      top = next_item_top,
      bottom = next_item_top + item_height
    }
  end
  dir:close()
end
getFxChains()

function startFxLoad(selected_fx)

  track = reaper.GetSelectedTrack2(0, 0, true)
  if track == nil then
    reaper.Main_OnCommand(40702, 0) -- add track at end than it will be selected.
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
  if old_chunk:find(fx_chain_block_start) ~= nill then
    new_chunk = old_chunk:gsub(blocks_end .. blocks_end, "") .. 
      file_text .. blocks_end .. blocks_end
  else
    new_chunk = old_chunk:sub(1, - 3) .. fx_chain_block_start .. 
      file_text .. blocks_end .. blocks_end
  end
  reaper.SetTrackStateChunk(track, new_chunk, true)
end

button_height = 24
button_width = 64
button_radius = 15
button_start_y = 16
gfx.init("Load FX Chain", 500, 200)
window_height = gfx.h
gfx.setfont(1, "Arial", 16)
fx_list_start_y = 28
refresh_button_graph = {0, button_start_y, button_width, button_height, button_radius}
total_sleep_time = os.clock() + 4
selected_fx = 1
button_pressed = false
scroll_y = 0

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
  
    gfx.y = scroll_y
    gfx.x = 0
    gfx.drawstr(help_text)
    -- draw button
    gfx.roundrect(
      refresh_button_graph[1],
      refresh_button_graph[2] + scroll_y,
      refresh_button_graph[3],
      refresh_button_graph[4],
      refresh_button_graph[5]
    )
    gfx.x = refresh_button_graph[1] + 10
    gfx.y = refresh_button_graph[2] + 4 + scroll_y
    gfx.drawstr("Refresh")
    
    content_height = fx_chains[#fx_chains].bottom + fx_list_start_y
      
    -- draw lines around fx selection
    current_fx_bottom = fx_chains[selected_fx].bottom + fx_list_start_y + scroll_y
    gfx.line(
      0, 
      current_fx_bottom,
      gfx.measurestr(fx_chains[selected_fx].friendly_name),
      current_fx_bottom
    ) -- bottom
    gfx.line(
      0,
      fx_chains[selected_fx].top + fx_list_start_y+ scroll_y,
      0,
      current_fx_bottom
    ) -- side

    -- catch mouse
    mouse_state = gfx.mouse_cap & 1 == 1
    for i = 1, #fx_chains, 1 do
      gfx.x = 1
      gfx.y = fx_chains[i].top + fx_list_start_y + scroll_y
      gfx.drawstr(fx_chains[i].friendly_name)
      
      -- left mouse button clicks.
      if mouse_state and not last_mouse_state then
        mx = gfx.mouse_x
        my = gfx.mouse_y
        
        -- refresh clicked
        if mx < refresh_button_graph[3] and
        mx > refresh_button_graph[1] and
        my > refresh_button_graph[2] + scroll_y and
        my < refresh_button_graph[4] + refresh_button_graph[2] then
          getFxChains()
          break
        end
      end -- end checking mouse state
    end
    last_mouse_state = mouse_state
    
    -- scroll down
    if char == 1685026670 then
      if fx_chains[selected_fx + 1] ~= nil then
        selected_fx = selected_fx + 1
        fx_height_difference = math.abs(fx_chains[selected_fx].bottom - fx_chains[selected_fx].top)
        if fx_chains[selected_fx].bottom + fx_list_start_y > gfx.h then
          scroll_y = scroll_y - fx_height_difference
        end
      else
        -- scroll to top.
        selected_fx = 1
        scroll_y = 0
      end
      reaper.ShowConsoleMsg("scrollY: "..scroll_y.."\n")
    -- scroll up
    elseif char == 30064 then
      if fx_chains[selected_fx - 1] ~= nil then
        selected_fx = selected_fx - 1
        fx_height_difference = math.abs(fx_chains[selected_fx].top - fx_chains[selected_fx].bottom)
        if scroll_y < 0 then
          scroll_y = scroll_y + fx_height_difference
        end
      else
        selected_fx = #fx_chains
        fx_height_difference = math.abs(fx_chains[#fx_chains].bottom - fx_chains[#fx_chains].top)
        scroll_y = -content_height + gfx.h - fx_height_difference
      end
      reaper.ShowConsoleMsg("scrollY: "..scroll_y.."\n")
    end

    scrollbar_height = (gfx.h / content_height) * gfx.h
    scrollbar_height = math.max(64, scrollbar_height)
    
    max_scroll_y = content_height - gfx.h
    max_scrollbar_y = gfx.h - scrollbar_height
    
    scrollbar_y = (math.abs(scroll_y) / max_scroll_y) * max_scrollbar_y
    scrollbar_y = math.max(0, math.min(scrollbar_y, max_scrollbar_y))
  
    if content_height > gfx.h then
      gfx.rect(gfx.w - 8, scrollbar_y, 8, scrollbar_height)
    end
  end

  reaper.defer(mainLoop)
end
mainLoop()
 
function atExit()
  
  gfx.quit()
end
reaper.atexit(atExit)
