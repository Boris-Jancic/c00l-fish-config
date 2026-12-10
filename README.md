# c00l-fish-config

This repository contains my shell configuration. I use it each day.

The configuration is available for two shells:

- fish: `config.fish` and `fish_prompt.fish`
- zsh: `zsh/c00l.zsh`

The two configurations have the same aliases, functions, and prompt.

## Contents

| File | Purpose |
| --- | --- |
| `config.fish` | Aliases, functions, and tool setup for fish |
| `fish_prompt.fish` | The prompt for fish |
| `hardtime.fish` | Alias reminders for fish. Refer to [Hardtime](#hardtime). |
| `zsh/c00l.zsh` | Aliases, functions, tool setup, and the prompt for zsh |
| `zsh/hardtime.zsh` | Alias reminders for zsh. Refer to [Hardtime](#hardtime). |

## Requirements

You must have these items before you install the configuration:

- macOS with Homebrew
- A Nerd Font in your terminal. The prompt and the `eza` output use Nerd Font icons.
- These tools:

| Tool | Function |
| --- | --- |
| `thefuck` | Corrects the last command that you typed |
| `eza` | Shows directory contents with colors, icons, and Git status |
| `bat` | Shows file contents with syntax colors |
| `zoxide` | Moves to directories that you use frequently |
| `fzf` | Finds items in a list (fuzzy finder) |
| `kubecolor` | Adds colors to the `kubectl` output |
| `kubectl` | Controls Kubernetes clusters |
| `terraform` | Controls infrastructure as code |
| `nvim` | Text editor |

To install the tools, type this command:

```sh
brew install thefuck eza bat zoxide fzf kubecolor kubectl terraform neovim
```

## Installation

### Install the zsh configuration

1. Go to the root directory of this repository.
2. Make the configuration directory:

   ```sh
   mkdir -p ~/.config/c00l
   ```

3. Make a link to the configuration file:

   ```sh
   ln -sf "$PWD/zsh/c00l.zsh" ~/.config/c00l/c00l.zsh
   ```

4. Add the configuration file to the end of `~/.zshrc`:

   ```sh
   echo '[ -f "$HOME/.config/c00l/c00l.zsh" ] && source "$HOME/.config/c00l/c00l.zsh"' >> ~/.zshrc
   ```

5. Start a new shell:

   ```sh
   exec zsh
   ```

NOTE: The source line must be after the Oh My Zsh line in `~/.zshrc`. If it is not after that line, Oh My Zsh replaces some aliases and the prompt.

NOTE: The link connects your shell to this repository. When you change `zsh/c00l.zsh`, the change is in each new shell.

### Install the fish configuration

1. Install fish:

   ```sh
   brew install fish
   ```

2. Make the configuration directories:

   ```sh
   mkdir -p ~/.config/fish/functions
   ```

3. Make a link to the configuration file:

   ```sh
   ln -sf "$PWD/config.fish" ~/.config/fish/config.fish
   ```

4. Make a link to the prompt file:

   ```sh
   ln -sf "$PWD/fish_prompt.fish" ~/.config/fish/functions/fish_prompt.fish
   ```

5. Start fish:

   ```sh
   fish
   ```

CAUTION: Step 3 replaces your current `~/.config/fish/config.fish`. Make a copy of that file before you do step 3.

## Prompt

The prompt has two lines. The first line shows this data:

| Item | Description |
| --- | --- |
| User and host | Your user name and the name of the computer |
| Directory | The current directory. The names of the parent directories are short. |
| 🚢 Cluster | The current Kubernetes context |
| 🌿 Branch | The current Git branch. This item shows only in a Git repository. |
| Status | A green icon if the last command was correct. The exit code in red if the last command failed. |

The second line is the input line.

## Aliases

### Files and directories

| Alias | Command | Description |
| --- | --- | --- |
| `ls` | `eza --long --git --icons --tree --level=1` | Shows the directory contents as a list |
| `la` | `eza --long --all --git --icons` | Shows all files, also the hidden files |
| `lt` | `eza --tree --level=3 --git-ignore` | Shows a tree of three levels |
| `cat` | `bat --paging=never` | Shows a file with syntax colors |
| `cd` | `zoxide` | Moves to a directory. It also finds directories that you used before. |
| `z` | `cd` | Same as `cd` |
| `..` | `cd ..` | Moves up one directory |
| `...` | `cd ../..` | Moves up two directories |

NOTE: `cat` gives plain output when you send its output to a different command. To use the original `cat`, type `command cat`.

### Git

| Alias | Command |
| --- | --- |
| `gs` | `git status` |
| `ga` | `git add` |
| `gd` | `git diff` |
| `gds` | `git diff --staged` |
| `gcm` | `git commit -m` |
| `gcam` | `git commit -am` |
| `gca` | `git commit --amend --no-edit` |
| `gundo` | `git reset --soft HEAD~1` |
| `gp` | `git pull` |
| `gps` | `git push` |
| `gpf` | `git push --force-with-lease` |
| `gc` | `git checkout` |
| `gcb` | `git checkout -b` |
| `gsw` | `git switch` |
| `gb` | `git branch` |
| `gst` | `git stash` |
| `gstp` | `git stash pop` |
| `grb` | `git rebase` |
| `grbc` | `git rebase --continue` |
| `gl` | `git log --oneline -15` |
| `glo` | `git log --graph --oneline --decorate` |

NOTE: `gp` is `git pull`. It is not `git push`. Use `gps` to push.

CAUTION: `gpf` replaces the remote branch. Use it only on a branch that other persons do not use.

### Kubernetes

All Kubernetes aliases use `kubecolor`.

| Alias | Command |
| --- | --- |
| `kubectl` | `kubecolor` |
| `oc` | `kubecolor` for the OpenShift CLI |
| `k` | `kubectl` |
| `kgp` | `kubectl get pods` |
| `kgs` | `kubectl get svc` |
| `kgd` | `kubectl get deploy` |
| `kga` | `kubectl get all` |
| `kd` | `kubectl describe` |
| `kl` | `kubectl logs -f` |
| `kex` | `kubectl exec -it` |
| `kctx` | `kubectl config use-context` |
| `kns` | `kubectl config set-context --current --namespace` |

### Terraform

| Alias | Command |
| --- | --- |
| `tf` | `terraform` |
| `tfi` | `terraform init` |
| `tfv` | `terraform validate` |
| `tfmt` | `terraform fmt` |
| `tfp` | `terraform plan` |
| `tfa` | `terraform apply` |
| `tfaa` | `terraform apply -auto-approve` |
| `tfd` | `terraform destroy` |
| `tfo` | `terraform output` |
| `tfs` | `terraform state list` |

WARNING: `tfaa` changes the infrastructure immediately. It does not show the plan first. Do a check of the plan with `tfp` before you use `tfaa`.

### Other

| Alias | Command | Description |
| --- | --- | --- |
| `v` | `nvim` | Opens the text editor |
| `reload` | `exec zsh` or `exec fish` | Starts the shell again with the new configuration |
| `ports` | `lsof -i -P -n \| grep LISTEN` | Shows the ports that are open |
| `myip` | `curl -s ifconfig.me` | Shows your public IP address |
| `fuck` | `thefuck` | Corrects the last command |

## Functions

These functions use `fzf`. Type part of a name to find an item. Push Enter to select the item.

| Function | Description |
| --- | --- |
| `fcd [dir]` | Find a directory and move to it. The default start directory is the current directory. |
| `fbr` | Find a local or remote Git branch and switch to it |
| `fkill [signal]` | Find one or more processes and stop them. Push Tab to select more than one process. The default signal is 15. |
| `kpod` | Find a pod and show its logs |
| `kpod exec [shell]` | Find a pod and open a shell in it. The default shell is `sh`. |

## Hardtime

Hardtime helps you learn the aliases. It works like the hardtime.nvim plugin for Neovim.

When you type a full command that has an alias, hardtime shows the alias. Hardtime examines the command when you push Enter.

```text
$ git status -s
💡 hardtime: use `gs -s` instead of `git status`
```

Hardtime has two modes:

| Mode | Function |
| --- | --- |
| `hint` | Shows a hint. Then the command runs. This is the default mode. |
| `block` | Shows a hint for each alias a maximum of `HARDTIME_MAX_COUNT` times. After that, the command does not run. You must type the alias. |

To run a full command one time without hardtime, put `\` or `command` before it:

```sh
\git status
```

### Hardtime commands

| Command | Function |
| --- | --- |
| `hardtime` | Shows the current settings |
| `hardtime on` | Starts hardtime |
| `hardtime off` | Stops hardtime |
| `hardtime hint` | Sets the mode to `hint` |
| `hardtime block` | Sets the mode to `block` |
| `hardtime list` | Shows the aliases that hardtime examines |
| `hardtime report [n]` | Shows the aliases that you did not use most frequently. The default number of lines is 10. |
| `hardtime reset` | Removes the log and sets all counts to zero |

### Hardtime settings

Set these variables before your shell reads the configuration. For zsh, put them in `~/.zshrc` before the `c00l.zsh` line.

| Variable | Default | Description |
| --- | --- | --- |
| `HARDTIME_ENABLED` | `1` | `1` starts hardtime. `0` stops hardtime. |
| `HARDTIME_MODE` | `hint` | `hint` or `block` |
| `HARDTIME_MAX_COUNT` | `3` | The number of hints for each alias before `block` mode stops the command |
| `HARDTIME_IGNORE` | `z` | The aliases that hardtime does not examine |
| `HARDTIME_LOG` | `~/.local/state/c00l/hardtime.log` | The file that records each hint |

Example for zsh:

```sh
export HARDTIME_MODE=block
export HARDTIME_MAX_COUNT=5
```

NOTE: Hardtime examines only the aliases in this repository. It does not examine aliases that replace a command with the same name, for example `ls`, `cat`, and `kubectl`.

NOTE: In `block` mode, the counts start again in each new shell. The log keeps all hints.

## Key bindings

The command line uses the default (emacs) key bindings. The configuration does not use vi mode.

The editor is Neovim. The configuration sets `EDITOR` and `VISUAL` to `nvim`.

NOTE: If `EDITOR` contains `vi`, zsh starts in vi mode. To prevent this, `zsh/c00l.zsh` sets the emacs key bindings with `bindkey -e`. Do not remove this line.

`fzf` adds these key bindings:

| Key | Function |
| --- | --- |
| Ctrl+T | Find a file and add its path to the command line. A preview shows the file contents. |
| Ctrl+R | Find a command in the history |
| Alt+C | Find a directory and move to it |

In the Ctrl+T window, push Ctrl+/ to move or hide the preview.

## Removal

To remove the zsh configuration:

1. Open `~/.zshrc`.
2. Remove the line that contains `c00l.zsh`.
3. Remove the link:

   ```sh
   rm ~/.config/c00l/c00l.zsh
   ```

4. Start a new shell.

To remove the fish configuration, remove the two links in `~/.config/fish`.
