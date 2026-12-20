--!nonstrict

local CLUSTERS = {
  { name = "dev", context = "admin@talos-dev" },
  { name = "live", context = "admin@talos-live" },
}
local MAX_LISTED = 8

local results = {}
local running = {}

local function render()
  local labels = {}
  local tooltip = {}
  local loaded, healthy = true, true

  for _, c in CLUSTERS do
    local r = results[c.name]
    local text, color = "?", "on_surface_variant"
    if r == nil then
      loaded = false
    elseif r.error then
      healthy = false
      table.insert(tooltip, { c.name, r.error })
    else
      local faults = #r.faults
      local bad = faults > 0 or #r.notReady > 0
      healthy = healthy and not bad
      text = tostring(faults + #r.notReady)
      color = bad and "error" or "on_surface_variant"
      table.insert(tooltip, { c.name, `{faults} faulted pods, {#r.notReady}/{r.nodes} nodes NotReady` })
      for _, node in r.notReady do
        table.insert(tooltip, { "", `node {node}` })
      end
      for i, pod in r.faults do
        if i > MAX_LISTED then
          table.insert(tooltip, { "", `+{faults - MAX_LISTED} more` })
          break
        end
        table.insert(tooltip, { "", pod })
      end
    end
    if #labels > 0 then
      table.insert(labels, ui.label({ text = "·", color = "on_surface_variant" }))
    end
    table.insert(labels, ui.label({ text = text, fontWeight = "bold", color = color }))
  end

  local glyphColor = not loaded and "on_surface_variant" or healthy and "tertiary" or "error"
  local children = { ui.label({ text = utf8.char(0xF10FE), fontSize = 16, color = glyphColor }) }
  if loaded and not healthy then
    for _, label in labels do
      table.insert(children, label)
    end
  end

  local container = barWidget.isVertical() and ui.column or ui.row
  barWidget.render(container({ gap = 6, align = "center" }, children))
  barWidget.setTooltip(#tooltip > 0 and tooltip or "loading")
end

local function refresh()
  for _, c in CLUSTERS do
    if not running[c.name] then
      running[c.name] = true
      noctalia.runAsync({ "kube-faults", c.context }, function(result)
        running[c.name] = false
        local data = result.exitCode == 0 and noctalia.json.decode(result.stdout)
        if data then
          results[c.name] = data
        else
          local lines = string.split(string.gsub(result.stderr, "%s+$", ""), "\n")
          local reason = result.timedOut and "timed out" or lines[#lines]
          results[c.name] = { error = reason ~= "" and reason or `exit {result.exitCode}` }
        end
        render()
      end, 45000)
    end
  end
end

noctalia.setUpdateInterval(30000)
render()
refresh()

function update()
  refresh()
end

function onClick()
  noctalia.runAsync({ "rex-sofka" })
end

function onRightClick()
  refresh()
end
