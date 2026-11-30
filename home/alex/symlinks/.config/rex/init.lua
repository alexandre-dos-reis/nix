-- Actions https://www.superlogical.com/rex/docs/reference/ios-actions

local claude = require("claude-toggle")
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
		-- From inside a floating popup: hide it, then move as usual.
		claude.hide_floating(ctx.block_id)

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
rex.bind("ctrl+a>t", "session.close")
rex.bind("ctrl+a>s", "client.sidebar.toggle")

-- Claude
rex.bind("ctrl+o", "claude_toggle")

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
		rex.client.queue("client.scroll." .. args.direction)
		return true
	end,
})

rex.bind("ctrl+u", "scroll_page", { direction = "page_up" })
rex.bind("ctrl+d", "scroll_page", { direction = "page_down" })
