vim.api.nvim_create_autocmd("VimLeavePre", {
	callback = function ()
		if vim.fn.filereadable("Session.vim") == 1 then
			vim.cmd(":mksession! Session.vim")
		end
	end
})
