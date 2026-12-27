-- Requires js_ReaScriptAPI and SWS Extension
local WM_KEYDOWN = 0x0100
local WM_KEYUP   = 0x0101
--local WM_CHAR    = 0x0102

-- Example: Virtual-Key codes (Windows)
local VK_RETURN = 0x0D
local VK_DOWN   = 0x28

if not reaper.APIExists("BR_Win32_GetMainHwnd") then
  reaper.ShowConsoleMsg("No SWS Extension found!\n")
end

local triggered = false

function main()
  local hwnd = reaper.BR_Win32_GetFocus()
  local currentInputEvent = {reaper.MIDI_GetRecentInputEvent(0)}
  local inputSuccess = currentInputEvent[1] > 0
  local isCC = currentInputEvent[2]:byte(1) & 0xF0 == 176
  local cc = currentInputEvent[2]:byte(2)
  local inputValue = currentInputEvent[2]:byte(3)

  if hwnd
  and not triggered
  and inputSuccess 
  and cc == 120 
  and inputValue == 127 then
    reaper.ShowConsoleMsg("Success, pressing down!\n")
    reaper.BR_Win32_SendMessage(hwnd, WM_KEYDOWN, VK_DOWN, 0)
    reaper.BR_Win32_SendMessage(hwnd, WM_KEYUP, VK_DOWN, 0)
    triggered = true
  elseif hwnd
  and triggered 
  and inputSuccess
  and cc == 120
  and inputValue == 0 then
    triggered = false
  end

  reaper.defer(main)
end

main()
