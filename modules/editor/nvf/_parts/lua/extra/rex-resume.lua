-- Rex session resume (OSC 7577). Rex drops the record once nvim exits, so the
-- session is saved periodically while it runs, not at VimLeavePre.

local token = vim.env.OSC7577_TOKEN
vim.env.OSC7577_TOKEN = nil

if not token then
	return
end

local dir = vim.fn.stdpath("state") .. "/sessions"
-- This process is nvim's server; the terminal runs its parent, the TUI
local pid = vim.uv.os_getppid()
local file = ("%s/%d.vim"):format(dir, pid)

local function report(fields)
	local body = ("pid=%d:time=%d:%s"):format(pid, os.time(), fields)
	io.stderr:write("\27]7577;", body, ":mac=", vim.fn.sha256(body .. ":" .. token), "\27\\")
end

local function save_session()
	vim.fn.mkdir(dir, "p", 448)
	vim.cmd("mksession! " .. vim.fn.fnameescape(file))
end

for name, type in vim.fs.dir(dir) do
	local stat = type == "file" and vim.uv.fs_stat(dir .. "/" .. name)
	if stat and os.time() - stat.mtime.sec > 30 * 86400 then
		os.remove(dir .. "/" .. name)
	end
end

vim.api.nvim_create_autocmd("SessionWritePost", {
	callback = function()
		local argv = { "nvim", "-S", vim.v.this_session }
		for i, arg in ipairs(argv) do
			argv[i] = vim.base64.encode(arg)
		end
		report("argv=" .. table.concat(argv, ","))
	end,
})

vim.api.nvim_create_autocmd("SessionLoadPost", {
	callback = function()
		vim.schedule(save_session)
	end,
})

-- When Rex kills the TUI, the server exits with v:dying 0 but no UI attached;
-- the record must survive that
vim.api.nvim_create_autocmd("VimLeavePre", {
	callback = function()
		if vim.v.dying == 0 and #vim.api.nvim_list_uis() > 0 then
			report("clear=1")
			os.remove(file)
		end
	end,
})

local last_save = 0
vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
	callback = function()
		if os.time() - last_save < 15 then
			return
		end
		last_save = os.time()
		vim.schedule(function()
			local ok, err = pcall(save_session)
			if not ok then
				vim.notify("session save failed: " .. err, vim.log.levels.WARN)
			end
		end)
	end,
})
