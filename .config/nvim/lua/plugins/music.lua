return {

	{
		'martineausimon/nvim-lilypond-suite',
		config = function()
			require('nvls').setup({
				lilypond = {
					mappings = {
						player = "<F3>",
						compile = "<F5>",
						open_pdf = "<F6>",
						switch_buffers = "<A-Space>",
						insert_version = "<F4>",
						hyphenation = "<F12>",
						hyphenation_change_lang = "<F11>",
						insert_hyphen = "<leader>ih",
						add_hyphen = "<leader>ah",
						del_next_hyphen = "<leader>dh",
						del_prev_hyphen = "<leader>dH",
					},
					options = {
						pitches_language = "default",
						hyphenation_language = "en_DEFAULT",
						output = "pdf",
						backend = nil,
						main_file = "main.ly",
						main_folder = "%:p:h",
						include_dir = nil,
						pdf_viewer = nil,
						errors = {
							diagnostics = true,
							quickfix = "external",
							filtered_lines = {
								"compilation successfully completed",
								"search path"
							}
						},
					},
				},
				latex = {
					mappings = {
						compile = "<F5>",
						open_pdf = "<F6>",
						lilypond_syntax = "<F3>"
					},
					options = {
						lilypond_book_flags = nil,
						clean_logs = false,
						main_file = "main.tex",
						main_folder = "%:p:h",
						include_dir = nil,
						lilypond_syntax_au = "BufEnter",
						pdf_viewer = nil,
						errors = {
							diagnostics = true,
							quickfix = "external",
							filtered_lines = {
								"Missing character",
								"LaTeX manual or LaTeX Companion",
								"for immediate help.",
								"Overfull \\hbox",
								"^%s%.%.%.",
								"%s+%(.*%)"
							}
						},
					},
				},
				texinfo = {
					mappings = {
						compile = "<F5>",
						open_pdf = "<F6>",
						lilypond_syntax = "<F3>"
					},
					options = {
						lilypond_book_flags = "--pdf",
						clean_logs = false,
						main_file = "main.texi",
						main_folder = "%:p:h",
						lilypond_syntax_au = "BufEnter",
						pdf_viewer = nil,
						errors = {
							diagnostics = true,
							quickfix = "external",
							filtered_lines = {
								"Missing character",
								"LaTeX manual or LaTeX Companion",
								"for immediate help.",
								"Overfull \\hbox",
								"^%s%.%.%.",
								"%s+%(.*%)"
							}
						},
					},
				},
				player = {
					mappings = {
						quit = "q",
						play_pause = "p",
						loop = "<A-l>",
						backward = "h",
						small_backward = "<S-h>",
						forward = "l",
						small_forward = "<S-l>",
						decrease_speed = "j",
						increase_speed = "k",
						halve_speed = "<S-j>",
						double_speed = "<S-k>"
					},
					options = {
						row = 1,
						col = "99%",
						width = "37",
						height = "1",
						border_style = "single",
						winhighlight = "Normal:Normal,FloatBorder:Normal,FloatTitle:Normal",
						midi_synth = "fluidsynth",
						fluidsynth_flags = nil,
						timidity_flags = nil,
						ffmpeg_flags = nil,
						audio_format = "mp3",
						mpv_flags = {
							"--msg-level=cplayer=no,ffmpeg=no,alsa=no",
							"--loop",
							"--config-dir=/dev/null",
							"--no-video"
						}
					},
				},
			})
		end,
	},
	-- {
	-- 	"https://codeberg.org/MrReason/tidal.nvim",
	-- 	opts = {
	-- 		--- Configure TidalLaunch command
	-- 		boot = {
	-- 			tidal = {
	-- 				--- Command to launch ghci with tidal installation
	-- 				cmd = "ghci",
	-- 				args = {
	-- 					"-v0",
	-- 				},
	-- 				--- Tidal boot file path
	-- 				file = "/home/ml/.local/share/nvim/lazy/tidal.nvim/bootfiles/BootTidal.hs",
	-- 				enabled = true,
	-- 				highlight = {
	-- 					styles = {
	-- 						osc = {
	-- 							ip = "127.0.0.1",
	-- 							port = 3335,
	-- 						},
	-- 						-- [Tidal ID] -> hl style
	-- 						custom = {
	-- 							["drums"] = { bg = "#e7b9ed", foreground = "#000000" },
	-- 							["2"] = { bg = "#b9edc7", foreground = "#000000" },
	-- 						},
	-- 						global = { baseName = "CodeHighlight", style = { bg = "#7eaefc", foreground = "#000000" } },
	-- 					},
	-- 					events = {
	-- 						osc = {
	-- 							ip = "127.0.0.1",
	-- 							port = 6013,
	-- 						},
	-- 					},
	-- 					fps = 30,
	-- 				},
	-- 			},
	-- 			split = "v",
	-- 		},
	-- 		--- Default keymaps
	-- 		--- Set to false to disable all default mappings
	-- 		--- @type table | nil
	-- 		mappings = {
	-- 			send_line = { mode = { "i", "n" }, key = "<localleader>sl" },
	-- 			send_visual = { mode = { "x" }, key = "<localleader>sv" },
	-- 			send_block = { mode = { "i", "n", "x" }, key = "<localleader>sb" },
	-- 			send_node = { mode = "n", key = "<localleader>sn" },
	-- 			send_silence = { mode = "n", key = "<localleader>ss" },
	-- 			send_hush = { mode = "n", key = "<localleader>sh" },
	-- 		},
	-- 		---- Configure highlight applied to selections sent to tidal interpreter
	-- 		selection_highlight = {
	-- 			--- Highlight definition table
	-- 			--- see ':h nvim_set_hl' for details
	-- 			--- @type vim.api.keyset.highlight
	-- 			highlight = { link = "IncSearch" },
	-- 			--- Duration to apply the highlight for
	-- 			timeout = 150,
	-- 		},
	-- 	},
	-- 	-- Recommended: Install TreeSitter parsers for Haskell
	-- 	dependencies = {
	-- 		"nvim-treesitter/nvim-treesitter",
	-- 		opts = { ensure_installed = { "haskell" } },
	-- 	},
	-- }
}
