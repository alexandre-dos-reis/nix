-- Editor-aware keys.
--
-- ctrl+h/j/k/l move between Rex panes and ctrl+u/ctrl+d scroll it, but they are
-- also Neovim's window movements and half-page scrolls. When the focused pane
-- runs an editor, the binding hands the key to it instead: Neovim moves its own window, and once it is
-- against a wall it runs `rex do focus_pane_direct` to cross the pane border.
-- Same handoff as tmux's send-keys, and the editor half lives in
-- nvim/after/plugin/herdr_nav.lua.
--
-- Renux has no client.key.forward, so a key bound to a Lua function never
-- reaches the server. That rules out the tidier way of doing this, where the
-- binding declines the key and Rex passes it on by itself.

local TERMINAL = "com.superlogical.terminal"

-- Programs that take these keys for their own windows and scrolling.
local EDITORS = {
	vim = true,
	nvim = true,
	["nvim.bin"] = true,
}

-- The ctrl+key each binding stands for, named as Rex names physical keys, with
-- the codepoint it types on a US layout. Rex needs both to encode the key for
-- the terminal.
local KEYS = {
	left = { key = "key_h", codepoint = 104 },
	down = { key = "key_j", codepoint = 106 },
	up = { key = "key_k", codepoint = 107 },
	right = { key = "key_l", codepoint = 108 },
	page_up = { key = "key_u", codepoint = 117 },
	page_down = { key = "key_d", codepoint = 100 },
}

local M = {}

local function basename(path)
	return path and path:match("([^/\\]+)$")
end

-- Whether a pane's foreground program wants these keys for itself. Only the
-- foreground program counts, as in tmux: if the editor shelled out to
-- something else, that program owns the keyboard.
function M.is_editor(block_id)
	local info = rex.block.call(TERMINAL, "process", { block_id = block_id })
	local fg = info and info.foreground
	if not fg then
		return false
	end
	-- Rex labels a process by the first of script, argv0 and name it has; any
	-- of them naming an editor is good enough, and argv0 can be a full path.
	return EDITORS[basename(fg.script)] == true or EDITORS[basename(fg.argv0)] == true or EDITORS[fg.name] == true
end

-- Type one of the KEYS above, with ctrl, into a pane. The event goes straight
-- to the block, so the binding that got us here doesn't see it again.
function M.send_ctrl(session_id, block_id, name)
	local key = KEYS[name]
	if not key then
		return false
	end
	return M.send_key(session_id, block_id, key.key, "ctrl", key.codepoint)
end

-- Whether the pane's program is on the alternate screen (Claude Code, less…):
-- there is no scrollback for the app to scroll, the program scrolls itself.
function M.is_alt_screen(block_id)
	local modes = rex.block.call(TERMINAL, "modes", { block_id = block_id })
	return modes ~= nil and modes.screen == "alternate"
end

-- Type a key (a Rex key name such as page_up) into a pane, press then release.
function M.send_key(session_id, block_id, name, mods, codepoint)
	for _, action in ipairs({ "press", "release" }) do
		local ok, err = rex.call("block.event", {
			session_id = session_id,
			block_id = block_id,
			event = {
				type = "key",
				payload = {
					key = name,
					mods = mods,
					consumed_mods = "",
					text = "",
					unshifted_codepoint = codepoint,
					composing = false,
					action = action,
				},
			},
		})
		if not ok then
			rex.log("warn", "editor-nav: " .. tostring(err))
			return false
		end
	end
	return true
end

return M
