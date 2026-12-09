-- Actions https://www.superlogical.com/rex/docs/reference/ios-actions

local TERMINAL = "com.superlogical.terminal"

local floating = require("floating")
local nav = require("editor-nav")
require("sessionizer")

-- tmux behavior: moving focus out of a zoomed pane unzooms it.
-- Rex zoom follows focus, so unzoom first, then move.
--
-- Separate from focus_pane so an editor can ask for the move without the
-- editor check handing the key straight back to it. This is what
-- nvim/after/plugin/herdr_nav.lua calls.
rex.action({
	name = "focus_pane_direct",
	title = "Focus Pane (ignoring the editor)",
	args = { direction = "string" },
	run = function(ctx, args)
		-- From inside a floating pane, left/right steps through the window's
		-- floating panes when it has several.
		if args.direction == "left" or args.direction == "right" then
			if floating.step_floating(ctx.block_id, args.direction == "right" and 1 or -1) then
				return true
			end
		end

		-- From inside a floating pane: hide it, then move as usual.
		floating.hide_floating(ctx.block_id)

		local zoomed = false
		local view = rex.session.view({})
		if view then
			for _, window in ipairs(view.windows or {}) do
				if window.window_id == view.active_window_id and window.zoomed_block_id then
					zoomed = true
				end
			end
		end
		if zoomed then
			rex.session.zoom_block({ zoom = false })
		end
		rex.session.focus_direction({ direction = args.direction })
		return true
	end,
})

-- What ctrl+h/j/k/l run. In an editor the key is typed into the pane instead,
-- so the editor moves its own window and calls focus_pane_direct back when it
-- has none left that way. See editor-nav.lua.
rex.action({
	name = "focus_pane",
	title = "Focus Pane",
	args = { direction = "string" },
	run = function(ctx, args)
		if nav.is_editor(ctx.block_id) then
			nav.send_ctrl(ctx.session_id, ctx.block_id, args.direction)
			return true
		end
		return rex.invoke("focus_pane_direct", { direction = args.direction })
	end,
})

-- FIXME: not working atm
-- rex.bind("ctrl+a", "client.mode.enter", { name = "tmux" })

-- Movements
rex.bind("ctrl+l", "focus_pane", { direction = "right" })
rex.bind("ctrl+h", "focus_pane", { direction = "left" })
rex.bind("ctrl+j", "focus_pane", { direction = "down" })
rex.bind("ctrl+k", "focus_pane", { direction = "up" })

-- Pane
rex.bind("ctrl+a>-", "pane.split.down")
rex.bind("ctrl+a>shift+\\", "pane.split.right")
rex.bind("ctrl+a>z", "pane.zoom")
rex.bind("ctrl+a>x", "pane.close")
rex.bind("ctrl+a>f", "floating_new")
rex.bind("ctrl+a>t", "session.close")
rex.bind("ctrl+a>s", "client.sidebar.toggle")
rex.bind("ctrl+a>v", "pane.copy_mode.enter")

-- New window: see new_window, below the sidebar walker it shares a helper with.

-- Minimize the open floating pane (a rex-helper pane), or bring back the last
-- minimized one. See floating.lua.
rex.bind("ctrl+o", "floating_toggle")

-- Agent board: every agent across sessions and windows, in Idle/Running/
-- Attention/Done columns. Needs agent-board=true in Renux's settings.
rex.bind("ctrl+;", "client.board.toggle")

-- Projects
rex.bind("ctrl+f", "sessionizer")

-- Scrolling. Neovim keeps its own half-page scrolls, same handoff as
-- focus_pane, except an editor never needs to hand these back.
rex.action({
	name = "scroll_page",
	title = "Scroll Page",
	args = { direction = "string" },
	run = function(ctx, args)
		if nav.is_editor(ctx.block_id) then
			return nav.send_ctrl(ctx.session_id, ctx.block_id, args.direction)
		end
		-- Claude Code, less…: no scrollback, so hand the program Page Up/Down.
		if nav.is_alt_screen(ctx.block_id) then
			return nav.send_key(ctx.session_id, ctx.block_id, args.direction, "", 0)
		end
		-- client.perform, not rex.client.queue: Renux ignores the client_actions
		-- that queue sends back, so the scroll never happened.
		rex.call("client.perform", {
			client_id = ctx.client_id,
			action = "client.scroll." .. args.direction,
			session_id = ctx.session_id,
		})
		return true
	end,
})

rex.bind("ctrl+u", "scroll_page", { direction = "page_up" })
rex.bind("ctrl+d", "scroll_page", { direction = "page_down" })

-- Ctrl+Tab walks the sidebar's whole list: every window, across sessions.
--
-- Renux has no action for that. client.tab.goto moves inside one session, and
-- an action carrying a session_id makes the client switch to that session
-- first -- which is what crosses a boundary, since session.next on its own
-- lands on whichever window that session last showed.

-- Show a window in the app. client.perform, not rex.client.queue: the session
-- has to travel beside the action, not inside its arguments, or the app keeps
-- the one the key came from -- which is what made this do nothing at all.
local function show_window(ctx, session_id, index)
	return rex.call("client.perform", {
		client_id = ctx.client_id,
		action = "client.tab.goto",
		session_id = session_id,
		args = { index = index },
	})
end

rex.action({
	name = "step_window",
	title = "Next/Previous Window",
	args = { direction = "string" },
	run = function(ctx, args)
		local forward = args.direction ~= "previous"
		local step = forward and 1 or -1
		local view = rex.session.view({}) or {}
		local wins = view.windows or {}
		local at
		for i, w in ipairs(wins) do
			if w.window_id == view.active_window_id then
				at = i
			end
		end
		if not at then
			return "no active window"
		end

		local to = at + step
		if to >= 1 and to <= #wins then
			show_window(ctx, ctx.session_id, to)
			return true
		end

		-- Off the end of this session: on to the next one's first window, or
		-- back to the previous one's last.
		local sessions = (rex.call("session.list", {}) or {}).sessions or {}
		-- Nowhere else to go, so wrap inside this session instead of staying put.
		if #sessions < 2 then
			show_window(ctx, ctx.session_id, forward and 1 or #wins)
			return true
		end
		local s_at
		for i, s in ipairs(sessions) do
			if s.session_id == ctx.session_id then
				s_at = i
			end
		end
		if not s_at then
			return "this session is not in session.list"
		end
		-- The neighbour's windows can't be counted from here, so coming back
		-- enters it at its first window and steps once more, which wraps
		-- around to its last.
		local sid = sessions[(s_at - 1 + step) % #sessions + 1].session_id
		show_window(ctx, sid, 1)
		if not forward then
			rex.call("client.perform", {
				client_id = ctx.client_id,
				action = "client.tab.previous",
				session_id = sid,
			})
		end
		return true
	end,
})

-- A new window opens on the focused pane's directory. It gets no label: fish
-- keeps the label up to date from there on, holding our path under the
-- session's directory at the prompt and clearing it while a program runs (see
-- rexLabel in modules/home/shells/fish/default.nix).
-- `command`, when given, runs instead of the shell, and the window closes with it.
local function open_window(ctx, command)
	-- The terminal reports it as file://HOST/path.
	local pwd = (rex.block.call(TERMINAL, "pwd", {}) or {}).pwd
	pwd = pwd and (pwd:gsub("^%a+://[^/]*", ""))
	local created, err = rex.session.new_window({
		layout = rex.layout.block({ flavor = TERMINAL .. ".shell", options = { cwd = pwd, command = command } }),
	})
	if not created then
		return "opening the window: " .. tostring(err)
	end
	-- The app has to be told to show it, by ID: client.tab.goto counts the
	-- app's own copy of the windows, which doesn't have this one yet.
	rex.call("client.perform", {
		client_id = ctx.client_id,
		action = "session.select",
		session_id = ctx.session_id,
		args = { window_id = created.window_id },
	})
	return true
end

rex.action({
	name = "new_window",
	title = "New Window",
	description = "Open a window on the focused pane's directory.",
	run = function(ctx)
		return open_window(ctx)
	end,
})

rex.action({
	name = "new_claude_window",
	title = "New Claude Window",
	description = "Open a window running Claude Code on the focused pane's directory.",
	run = function(ctx)
		return open_window(ctx, { "claude" })
	end,
})

rex.bind("ctrl+a>n", "new_window")
rex.bind("ctrl+a>c", "new_claude_window")

rex.bind("ctrl+tab", "step_window", { direction = "next" })
rex.bind("ctrl+shift+tab", "step_window", { direction = "previous" })
