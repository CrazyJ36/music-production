local index = 0
local fx_table = {}

while true do
  local retval, name, ident = reaper.EnumInstalledFX(index)
  if not retval then
    break
  end
  table.insert(fx_table, name)
  index = index + 1
end

for i = 1, #fx_table do
  reaper.ShowConsoleMsg(fx_table[i].."\n")
end
