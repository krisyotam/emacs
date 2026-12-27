# Kris's Emacs Config

I use Doom Emacs primarily for my Zettelkasten. I write and link notes in Markdown and Org, usually with a few notes open side by side. I do my coding in [Neovim](https://github.com/krisyotam/nvim).

## Working with panes

In normal mode, `SPC` means the space bar. Start with `SPC n f` to find a note. Press `SPC p n` to find or create a related note in a new pane on the right. Use `SPC p h` to return to the first note, then `SPC n i` to insert a link to the second.

| Keys | Action |
| --- | --- |
| `SPC p n` | Open the note picker in a new pane on the right. Cancel to restore the previous layout. |
| `SPC p o` | Split to the right with the same buffer in both panes. Focus stays on the left. |
| `SPC p h` / `SPC p l` | Move left / right. |
| `SPC p j` / `SPC p k` | Move down / up. |
| `SPC p g` / `SPC p s` | Widen / narrow the current pane. |
| `SPC p b` | Balance the pane sizes. |
| `SPC p c` | Close the current pane. On the last pane, Doom may close the workspace. |
| `SPC p r` | Keep the current pane and close all the others. |
| `SPC n b` | Toggle the Org-roam buffer to see backlinks. |
| `SPC m p` | Preview the current note as HTML in a pane on the right. |

Horizontal scrolling also cycles through panes. Hold Shift and scroll left or up for the previous pane, right or down for the next. With one pane open, Olivetti centers the text. Splitting the window gives each note the full width of its pane.

## Writing Light and Writing Dark

The [Writing themes](themes/) share [Neovim’s palette](https://github.com/krisyotam/nvim/blob/main/lua/config/theme.lua). On X11, Doom reads `_SRS_APPEARANCE` at startup and uses `xprop` to follow desktop changes. `SPC t d` switches themes until the next desktop change.

### Writing Light

![Writing Light dashboard](screenshots/writing-light.png)

### Writing Dark

![Writing Dark dashboard](screenshots/writing-dark.png)
