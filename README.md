# s — list your scripts with a one-line description each, and cd into the chosen one

`s` is a zsh function. Type `s`, and it lists the tools in your scripts folder with what each one
does. Move with the arrow keys, press enter, and your shell is in that tool's folder.

```
↑/↓ select · enter open · q cancel
❯ backup    Copy the photo library to the external disk
  md2pdf    Convert Markdown to PDF
  newpost   Start a blog post from the template
```

When its output is not a terminal, for example `s | grep pdf`, it prints the list and stops.

## Install

`s` draws its list with the menu from [r](https://github.com/brynbeaudry/r), so install `r` first.

```sh
git clone https://github.com/brynbeaudry/s.git
cd s
./install.sh
```

`install.sh` adds one line to `~/.zshrc` that sources `s.zsh` from the folder you cloned into, so
`git pull` there updates `s`. Pass another startup file as the first argument if you keep yours
elsewhere. It also tells you if `r` is missing.

Needs zsh and `r`. Nothing else.

## What it lists

Everything directly inside `~/scripts`: each folder, each executable file, and each `.zsh` file.
`__pycache__` is left out.
Set `S_SCRIPTS_DIR` to list another folder.

## Where a description comes from

`s` takes the first of these that it finds:

| Source | Example |
|---|---|
| The tagline in the README title of the tool's folder | `# md2pdf — Convert Markdown to PDF` |
| The first sentence of that README | |
| The header comment or docstring of the tool's script | `# backup: copy the photo library to the external disk` |

In a script, the shebang, blank lines, a bare `#` and a docstring's opening quotes on a line of
their own may come before the description. The script's own name at the start
(`backup — copy …`, `backup: copy …`) is dropped.

A tool with none of these shows `—`.
