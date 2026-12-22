" Turns the buffer into a throwaway view of terminal output: q quits, nothing is saved
call delete(expand('%:p'))
setlocal buftype=nofile noundofile nomodifiable
setlocal nolist nonumber norelativenumber signcolumn=no
nnoremap <buffer> <nowait> q <Cmd>qa!<CR>

if g:scrollback_pos ==# 'bottom'
	" Last line with text, at the bottom of the window
	normal! G$
	call search('\S', 'bcW')
	normal! 0zb
endif
