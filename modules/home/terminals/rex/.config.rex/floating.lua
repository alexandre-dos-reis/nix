-- Floating panes: rex-helper's panes and any shell opened with ctrl+a>f.
--
-- Hiding a pane minimizes its floating layer: the block keeps running and
-- stays in session.view, so Renux's sidebar still lists it.

local TERMINAL = "com.superlogical.terminal"
local POPUP = { 0.05, 0.05, 0.9, 0.9 } -- x, y, w, h as fractions of the window

-- The floating layer a block sits in, if any. Minimized layers stay in the
-- view with state == "minimized".
local function floating_layer(block_id)
  if not block_id then
    return nil
  end
  local view = rex.session.view{}
  for _, window in ipairs((view or {}).windows or {}) do
    for _, layer in ipairs(window.layers or {}) do
      if layer.kind == "floating" then
        for _, block in ipairs(layer.blocks or {}) do
          if block.block_id == block_id then
            return layer
          end
        end
      end
    end
  end
end

-- The server moves focus back to the layer used before (or the nearest
-- visible pane) on its own.
local function hide(layer)
  rex.session.set_layer_state{ layer_id = layer.layer_id, state = "minimized" }
  return true
end

local M = {}

-- Hide the focused block when it is an open floating pane, so a key bound to
-- something else (moving focus, say) can act on the panes underneath.
-- Returns true when a pane was hidden.
function M.hide_floating(block_id)
  local layer = floating_layer(block_id)
  if not layer or layer.state == "minimized" then
    return false
  end
  return hide(layer)
end

-- From the open floating pane, show the window's previous (step -1) or next
-- (step 1) floating pane instead, minimized ones included, wrapping around.
-- Returns true when there was another one to go to.
function M.step_floating(block_id, step)
  local open = floating_layer(block_id)
  if not open or open.state == "minimized" then
    return false
  end
  local ids = {}
  local view = rex.session.view{} or {}
  for _, window in ipairs(view.windows or {}) do
    local mine = false
    for _, layer in ipairs(window.layers or {}) do
      if layer.layer_id == open.layer_id then
        mine = true
      end
    end
    if mine then
      for _, layer in ipairs(window.layers) do
        if layer.kind == "floating" then
          ids[#ids + 1] = layer.layer_id
        end
      end
    end
  end
  if #ids < 2 then
    return false
  end
  -- Layer IDs grow with time: creation order, which raising a layer doesn't change.
  table.sort(ids)
  local at
  for i, id in ipairs(ids) do
    if id == open.layer_id then
      at = i
    end
  end
  hide(open)
  rex.session.set_layer_state{ layer_id = ids[(at - 1 + step) % #ids + 1], state = "normal", focus = true }
  return true
end

-- ctrl+a>f: a new shell in a floating pane, in the focused pane's directory,
-- which the terminal reports as file://HOST/path.
rex.action{
  name = "floating_new",
  title = "New Floating Pane",
  run = function()
    local pwd = rex.block.call(TERMINAL, "pwd", {})
    rex.session.new_layer{
      bounds = POPUP,
      focus = true,
      layout = rex.layout.block{
        flavor = TERMINAL .. ".shell",
        options = { cwd = pwd and pwd.pwd and (pwd.pwd:gsub("^%a+://[^/]*", "")) or nil },
      },
    }
    return true
  end,
}

-- ctrl+o: minimize the open floating pane, or bring back the one ctrl+o
-- minimized last (else the active window's last minimized one).
local last_minimized

rex.action{
  name = "floating_toggle",
  title = "Minimize or Restore Floating Pane",
  run = function(ctx)
    local open = floating_layer(ctx.block_id)
    if open and open.state ~= "minimized" then
      last_minimized = open.layer_id
      return hide(open)
    end

    local view = rex.session.view{} or {}
    local pick
    for _, window in ipairs(view.windows or {}) do
      if window.window_id == view.active_window_id then
        for _, layer in ipairs(window.layers or {}) do
          if layer.state == "minimized" then
            pick = layer.layer_id
            if pick == last_minimized then
              break
            end
          end
        end
      end
    end
    if not pick then
      return "no minimized pane"
    end
    rex.session.set_layer_state{ layer_id = pick, state = "normal", focus = true }
    return true
  end,
}

return M
