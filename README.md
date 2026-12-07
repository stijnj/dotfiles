# dotfiles

Single source of truth for my machine config, managed with
[chezmoi](https://chezmoi.io). Works across the Cegeka work Mac and the
personal Mac; everything that differs between them differs by template
variable, not by having two copies of a file.

## New machine

```bash
# 1. Homebrew, if it isn't there yet
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# 2. chezmoi + this repo. Asks three questions, then does everything else.
brew install chezmoi
chezmoi init --source ~/dotfiles --apply https://github.com/stijnj/dotfiles.git
```

The three questions:

| Prompt | Meaning |
|---|---|
| Is this a work machine (Cegeka) | Gates Cegeka packages, Teams/Outlook/Jira bindings, the mysql-client PATH |
| Work git email | Used for repos with a `gitlab.cegeka.*` remote |
| Personal git email | Used for everything else |

Then:

```bash
dotfiles-doctor      # pass/fail on everything a script can check
```

## Keeping both Macs in sync

The repo is the only thing that travels between the work and the personal Mac.

```bash
# On the machine where you changed something
cd ~/dotfiles && git add -A && git commit && git push

# On the other machine
dotfiles-update            # git pull + chezmoi apply + dotfiles-doctor
dotfiles-update --upgrade  # same, and `brew upgrade` everything
```

- **New app or CLI?** Install it with brew, then add it to
  `.chezmoitemplates/Brewfile` — in the common part, or inside the `.work` /
  personal block. `dotfiles-doctor` prints everything that is installed but not
  recorded, so forgetting shows up the next time it runs.
- **Changed a setting in an app's UI** (VS Code, Karabiner)? `chezmoi re-add`
  copies the live file back into the repo.
- **Apps that are not in the Brewfile on purpose** — they come from Company
  Portal on the Cegeka Mac: Edge, Office, Teams, OneDrive, Defender, BIG-IP
  Edge Client. Installers that need sudo and a reboot are also left out:
  DisplayLink Manager, Logi Options+.

## Browsers and font

| | Work (Cegeka) | Personal |
|---|---|---|
| Browser | Microsoft Edge (Company Portal) for work, Zen for personal browsing | Zen |

Arc is retired on both; `dotfiles-doctor` fails while it is still installed.

Every monospace slot uses [OpenMono](https://openmono.com): `OpenMono` in the
VS Code editor, `OpenMono Nerd` (same face plus Nerd Font icons, which the
starship prompt needs) in Rex and the VS Code terminal. It has no Homebrew
cask yet, so `.chezmoiscripts/run_onchange_before_15-openmono.sh` downloads the
pinned release from GitHub, checks its SHA-256 and copies it into
`~/Library/Fonts/OpenMono`. To upgrade, bump the version and checksums there.

## Manual steps

Nothing below can be scripted. `dotfiles-doctor` reports each one.

- [ ] **Karabiner-Elements** — `brew install --cask karabiner-elements` needs an
      interactive sudo, so it can fail during an unattended `chezmoi apply`.
      Run it by hand, then open the app once and approve the driver extension:
      **System Settings › General › Login Items & Extensions › Driver Extensions**.
      The Caps Lock → Super rule is already in `karabiner.json` — you do *not*
      need to add it from the UI.
- [ ] **Mission Control spaces** *(optional, not set up)* — there are no
      workspaces any more; macOS tiling has no such concept. If you want
      something like them: **System Settings › Keyboard › Keyboard Shortcuts ›
      Mission Control** to bind `⌃1`..`⌃9`, then **Dock › right-click an app ›
      Options › Assign To** to pin apps to a space. Undecided — the old
      assignments are recorded in `docs/rejected/`.
- [ ] **Default browser** — **System Settings › Desktop & Dock › Default web
      browser**: Edge on the work Mac (Zen is there too, for personal browsing),
      Zen on the personal one. macOS insists
      on a confirmation dialog, so it cannot be scripted. Sign in to the
      browser's own sync to get bookmarks and extensions back.
- [ ] **Rex font** — Rex (cask `rex-app`) keeps appearance in its own
      Settings, not in `~/.config/rex/init.lua` (that file only holds keybinds,
      and there are none to carry over). Set the font to **OpenMono Nerd**
      at 14pt.
      Ghostty's old settings are in `docs/rejected/ghostty.md`.
- [ ] **Raycast hotkeys** — main hotkey to Caps+Space (`⌘⌃⌥Space`), clipboard
      history to Caps+V. Leave `⌘Space` on Spotlight so corporate search still
      works.
- [ ] **Raycast Window Management** — the whole window keymap. Raycast stores
      hotkeys in its own database with no supported export, so this cannot be
      scripted or committed and must be redone on every machine. Raycast
      Settings › Extensions › Window Management, then record each hotkey:

      | Command | Hotkey |
      |---|---|
      | Left Half / Right Half | `Super ←` / `Super →` |
      | Top Half / Bottom Half | `Super ↑` / `Super ↓` |
      | Previous Display / Next Display | `Super ⇧ ←` / `Super ⇧ →` |
      | Maximize | `Super F` |
      | Center | `Super C` |
      | Restore | `Super R` |

      Karabiner must not bind these — `dotfiles-doctor` fails if it does.
- [ ] **Reduce Motion** — **System Settings › Accessibility › Display › Reduce
      Motion: OFF**. It was only ever on to hide AeroSpace's workspace-switch
      animation. The apply script attempts to turn it off, but the domain is
      TCC-protected and the write can fail silently.
- [ ] **npm tokens** — create the 1Password item that `~/.npmrc` reads:
      ```
      op item create --category="API Credential" --vault=Employee \
        --title="npm-registry-tokens" \
        "npmjs_token[password]=<token>" "fontawesome_token[password]=<token>"
      ```

## Layout

| Path | What |
|---|---|
| `.chezmoi.toml.tmpl` | The three init prompts, and `sourceDir` — this repo lives at `~/dotfiles`, not chezmoi's default `~/.local/share/chezmoi` |
| `.chezmoitemplates/Brewfile` | Package list, rendered inline by the brew script — never written to `$HOME` |
| `.chezmoiscripts/` | Homebrew, the OpenMono font, macOS defaults, VS Code extensions, the manual checklist |
| `dot_zshrc.tmpl` | plain zsh (no framework) + autosuggestions + starship |
| `dot_gitconfig.tmpl` | Identity split by remote URL |
| `private_dot_config/` | karabiner (Caps Lock → Super, nothing else), starship, git |
| `docs/rejected/` | Things deliberately removed, kept as a record — not config |
| `dot_claude/` | Claude Code settings, statusline, skills |
| `dot_local/bin/` | `dotfiles-doctor`, `dotfiles-update` |

## Decisions

- **Prompt is starship, not powerlevel10k.** Omarchy's `starship.toml` is used
  unchanged. This drops the kubecontext/Azure/gcloud/exit-code indicators p10k
  showed on demand — a deliberate trade. If they turn out to be missed, add
  starship's own `kubernetes`/`azure`/`gcloud`/`cmd_duration` modules rather
  than going back to p10k.
- **Git identity by remote, not path.** `~/Developer` is a flat mix of Cegeka
  GitLab and GitHub checkouts. Three `hasconfig` patterns are needed because
  the remotes come in three URL shapes.
- **No window manager; Raycast does the window keys.** AeroSpace was removed:
  the tree model didn't match how I think about windows and there was too much
  vocabulary to learn. Raycast was already installed, and its positioning is
  fractional ("left half of whatever screen this is"), so layouts survive
  docking and undocking where saved pixel coordinates do not.
  Cost, stated plainly: **the window keymap is no longer in this repo.** Raycast
  keeps hotkeys in an internal database with no supported export, so it is a
  manual step per machine — the one place this repo stops being the single
  source of truth. Karabiner forwarding to macOS's own `⌃ globe` tiling
  shortcuts was built and reverted (`8939b76`) rather than tested; if the
  Raycast hotkeys ever become tiresome to re-enter, that commit is the way back.
  What is simply gone — workspaces, auto-placement, `close`, resize keys — is
  written down in `docs/rejected/`, not replaced.
- **The Karabiner rule is inlined into `karabiner.json`**, not dropped into
  `assets/complex_modifications/`. The latter only makes a rule *available* and
  still needs enabling by hand on every machine. Caps Lock → Super is now the
  only rule; the app launchers and the terminal paste shim were removed
  (`docs/rejected/karabiner-super-rules.md`), which emptied the `.work`
  conditional, so this is plain JSON rather than a template. Cost: Karabiner
  rewrites this file when you change settings in its UI, so `chezmoi diff` will
  occasionally show drift — but `chezmoi re-add` now absorbs it, which it
  refused to do while the file was a template.
- **No mise, no colima**, though Omarchy ships both — they would collide with
  pyenv/fnm and Docker Desktop. Listed commented-out in the Brewfile.
- **`.macos` was discarded, not migrated.** 150 of its 175 keys read UNSET on
  the work Mac: it had never been applied. The replacement script encodes the
  9 settings actually in use plus 15 added deliberately.

## Secrets

Nothing sensitive is committed. `~/.npmrc` is the only file with credentials
and it is templated through `onepasswordRead`. Verified with `git log -S` over
every commit patch, not just the tree.
