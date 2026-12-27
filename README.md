# My dot files

As in the Linux tradition, here are my dot files. I use Hyprland and I work from the terminal.

![Screen Shot One](https://raw.githubusercontent.com/astridlyre/dotfiles/master/ss1.jpg)

![Screen Shot Two](https://raw.githubusercontent.com/astridlyre/dotfiles/master/ss2.jpg)

## Install

This repo is the source of truth: files in `$HOME` are links to the ones in here.

```bash
git clone https://github.com/astridlyre/dotfiles && cd dotfiles

./packages.sh install   # install the packages listed in ./installed
./INSTALL -n full       # preview
./INSTALL full          # link everything
```

Nothing is overwritten. Files that are in the way move to
`~/.local/state/dotfiles-backup`.

| Command                   | What it does                                       |
| ------------------------- | -------------------------------------------------- |
| `./INSTALL full`          | link everything                                    |
| `./INSTALL server`        | link only the shell and Neovim config              |
| `./INSTALL adopt PATH...` | move a config into the repo and link it back       |
| `./INSTALL status`        | show files that aren't linked                      |
| `./INSTALL etc`           | copy system files to `/etc`, asking about each one |
| `./packages.sh save`      | update the package list                            |

Some programs replace a link with a real file when they save their settings.
`./INSTALL status` shows when that has happened, and `adopt` fixes it.

## Look and feel

Everything uses the same light theme, Deepwhite: dark text on `#FAF2EB`, with
tints for state and orange for the current item. No blur. Only There are two
animations: tiled windows glide to their new place, and pop-ups fade in and out.

## Keys

`SUPER` with:

| Key               | Action                                                        |
| ----------------- | ------------------------------------------------------------- |
| `h` `j` `k` `l`   | focus a window (`SHIFT` swaps, `CTRL` resizes)                |
| `1` to `6`, `0`   | go to a workspace (`SHIFT` moves the window there)            |
| `Return`          | terminal                                                      |
| `r` / `d` / `Tab` | run a command / open an app / find a window                   |
| `b` / `i` / `m`   | go to Firefox / Signal / Beekeeper, or start it               |
| `s`               | go to sqlit (databases), or start it                          |
| `e` / `n`         | files / network (`SHIFT`+`n` for the VPN)                     |
| `` ` ``           | scratch terminal                                              |
| `a` / `v` / `u`   | mail / audio / Bluetooth                                      |
| `o` / `w`         | tasks / logged hours                                          |
| `g`               | system monitor                                                |
| `,` / `.`         | dismiss / recall a notification (`SHIFT`+`.` goes to its app) |
| `Space`           | dictate: start, then stop and type (`SHIFT` throws it away)   |
| `c`               | make a login, saved to Bitwarden (`SHIFT` blocks an alias)    |
| `/`               | list of all keys                                              |
| `p`               | screenshot of an area (`SHIFT` copies it)                     |

In foot, `CTRL+SHIFT+h` opens the scrollback in Neovim, and `CTRL+SHIFT+g` opens
the output of the last command.

## About me

I am a senior software consultant at [flat9.dev](https://flat9.dev), with a
parallel career as a bassist. I also play guitar as a hobby, and I am learning
piano.

## Some of the applications I am using

- [Hyprland](https://hypr.land/) window manager, with hypridle and hyprlock
- [Waybar](https://github.com/Alexays/Waybar) bar
- [foot](https://codeberg.org/dnkl/foot) terminal emulator
- bash
- [Neovim](https://neovim.io/) text editor
- [rofi](https://github.com/davatorium/rofi) window switcher / program launcher
- [dunst](https://dunst-project.org/) notifications
- [yazi](https://yazi-rs.github.io/) file manager, also used as the file picker
- [aerc](https://aerc-mail.org/) mail
- [wiremix](https://github.com/tsowell/wiremix) and [bluetui](https://github.com/pythops/bluetui) audio and Bluetooth
- [Taskwarrior](https://taskwarrior.org/) and [hledger](https://hledger.org/) tasks and hours
- [zathura](https://github.com/pwmt/zathura) document reader
- [mpv](https://mpv.io/) and [imv](https://sr.ht/~exec64/imv/) video and images
- [Firefox](https://firefox.com/) web browser

## Contact

I am always looking for new programming friends to learn from and share ideas
with. My website is [flat9.dev](https://flat9.dev).
