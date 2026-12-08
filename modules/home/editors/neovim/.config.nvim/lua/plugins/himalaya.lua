-- Visual `d`: delete every selected email with one `himalaya message delete` call
-- (the plugin only deletes one).
-- shortcut: reads the plugin's state to map lines to ids, recheck after plugin updates.
local function delete_selection()
  local state = require("himalaya.state")
  local from, to = vim.fn.line("v"), vim.fn.line(".")
  if from > to then
    from, to = to, from
  end
  vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "n", false)

  local ids, selected = {}, {}
  for lnum = from, to do
    local env = (state.current_envelopes or {})[lnum]
    if env then
      selected[env.id] = true
      table.insert(ids, tostring(env.id))
    end
  end
  if #ids == 0 then
    return
  end

  vim.ui.input({ prompt = ("Delete %d emails? (y/N): "):format(#ids) }, function(input)
    if not (input and input:lower() == "y") then
      return
    end
    local cmd = { "himalaya", "message", "delete", "--mailbox", state.current_folder }
    if state.current_account then
      vim.list_extend(cmd, { "--account", state.current_account })
    end
    vim.system(vim.list_extend(cmd, ids), { text = true }, vim.schedule_wrap(function(res)
      if res.code ~= 0 then
        vim.notify("Failed to delete emails: " .. res.stderr, vim.log.levels.ERROR)
        return
      end
      state.current_envelopes = vim.tbl_filter(function(env)
        return not selected[env.id]
      end, state.current_envelopes or {})
      require("himalaya.ui.envelope_list").render(state.main, state.current_envelopes)
      vim.notify(("Deleted %d emails"):format(#ids))
    end))
  end)
end

-- Mail client UI on top of the himalaya CLI v2 (configured in modules/home/shells/email.nix)
return {
  "knownasnaffy/himalaya.nvim",
  dependencies = { "MunifTanjim/nui.nvim" },
  cmd = { "Himalaya", "HimalayaWrite", "HimalayaSearch" },
  opts = {
    icons_enabled = true,
    wrap_folder_navigation = true,
  },
  init = function()
    vim.api.nvim_create_autocmd("FileType", {
      pattern = "himalaya-envelope-listing",
      callback = function(ev)
        vim.keymap.set("x", "d", delete_selection, { buffer = ev.buf, desc = "Delete selected emails" })
      end,
    })
  end,
  keys = {
    { "<leader>oh", "<Cmd>Himalaya<CR>", desc = "[O]pen [H]imalaya" },
  },
}
