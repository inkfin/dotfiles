---
name: remote
description: >-
  Work on remote machines over SSH/SCP: inspect and edit files, configure
  Windows environments, run scripts and headless builds, collect logs, transfer
  files, and joint-debug (联调) Windows game clients (Unity, UE, 客户端,
  StartClient, editor, GPU, player logs) from Linux/devcloud. Use when the user
  asks to operate on another host, including win-workstation and win-build. Do
  the work yourself via SSH or Windows cursor-agent; never paste commands for
  the user to run. Do not use for herdr --remote TUI attach.
---

# Remote

Local file and shell tools only operate on this machine. Use SSH/SCP directly
for Windows hosts, or the local `remote` CLI (`~/.local/scripts/remote`) for
Unix hosts with `bash`. Do the work yourself — do not hand the user commands
to copy and run.

## Operating rules (user directive, 2026-12-02)

1. **No large files through SSH forwarding/pipes.** Never pipe file contents
   through `ssh` (`cat | ssh`, `ssh ... > file`) to transfer data. Use a direct
   channel instead: `sftp`/`scp` (once working), a SMB share, or a
   Windows-side copy tool (RoboCopy) launched on the machine itself.
2. **No long trial-and-error over SSH.** Do not iterate a dozen PowerShell
   one-liners over an SSH session to debug a machine-local problem (service
   config, SSH/SFTP, stdout pollution, profiles). Instead either:
   - **write a script** to the remote machine and run it once (base64 write
     via `EncodedCommand` is fine), or
   - **dispatch the machine-local agent** (precedence matters, see
     "Agent precedence" below): **tclaude** first, **grok / cursor-agent**
     second, **tcodex** last. Always set the model explicitly (see below).
     For long prompts, write the prompt to a file on that machine and pass
     `tclaude -p (Get-Content prompt.txt -Raw)`.

### Agent precedence & model / cost rules

| Priority | Agent | Where | Model |
|---|---|---|---|
| 1 | **tclaude** | build machine (`win-build-*`) | `claude-hy4flash[1m]` (spoken "hy4-flash", **free internally**) for routine work; `claude-hy4[1m]` for harder work |
| 2 | **grok / cursor-agent** | workstation (`win-workstation-*`) | `cursor-grok-4.7` (slightly smarter; **paid, quota available** — use when tclaude's free tier is not enough or on the client/GPU side) |
| 3 | **tcodex** | build machine | `hy4-flash` equivalent (`claude-hy4flash[1m]`) — last resort |

- tclaude/tcodex **can use the internal free `hy4-flash`**; grok **cannot** —
  grok uses its own paid models (we have a quota). Prefer the free tier first.
- Hard task on the build machine → `tclaude --model 'claude-hy4[1m]'`.
- Mechanical / known-repro work → `tclaude --model 'claude-hy4flash[1m]'`.
- Example: `tclaude -p --model 'claude-hy4flash[1m]' '<prompt>'`.
- When dispatching, state the model explicitly in the command — bare
  `hy4-flash` is rejected by the CLI.
3. **SVN/Git checkouts run on the target machine**, never by copying through
   this Linux box. Fresh `svn checkout` / `git clone` from the target's own
   shell is the default; for huge working copies prefer copying from another
   Windows host with a direct copy tool, then `svn cleanup`/`svn update`.
4. **Config changes that affect SSH itself** (sshd_config, DefaultShell,
   profile) must be validated (`sshd -t`) before restarting sshd, and verified
   with a fresh connection from this machine.
5. **Agents run as the ordinary `finkzhang` login.** On the build machine use
   `win-build-builder` (36001, finkzhang via per-user keys) for all
   tclaude/tcodex work. Note: `win-build-admin` (36000) logs into the *same*
   Windows account `finkzhang` (only the auth key/privilege source differs),
   so both aliases share `C:\Users\finkzhang` — an agent installed under one
   is visible under the other. Keep **one** install, in finkzhang's profile;
   do not install a second agent copy under an admin-specific location. If a
   task genuinely needs elevation, do it **manually over `win-build-admin`
   SSH yourself** — do not run the agent with elevated privileges. Agent
   output must be finkzhang-owned so later steps can use 36001.

- **Windows headless builds:** prefer `win-build-builder` (older dedicated
  build machine) to avoid consuming `win-workstation` resources.
- **Windows workstation tasks / client joint-debug / env setup:** use
  `win-workstation-builder` by default, or `win-workstation-admin` when admin
  privileges, system configuration, `finkzhang`'s profile, or `cursor-agent`
  are needed.
- **Linux / Unix hosts:** use `~/.local/scripts/remote` (or plain `ssh`/`scp`).

## Machine-local inventory (untracked)

Host-specific and project-specific facts (project roots, engine types, active
branches, tool paths, machine quirks) live in:

```
~/.local/share/remote/hosts.md
```

This file is **machine-local and not tracked in dotfiles**:
- **Read it first** when starting work on a remote host so you don't guess
  project paths, engines, or branches.
- **Update it anytime** you discover or change a project path, branch layout,
  installed tool, or host quirk (create the file if missing).
- Keep company/project paths, internal IPs, and machine-specific notes in
  `~/.local/share/remote/hosts.md` — never put them in this skill file.

### Troubleshooting FAQs (read before debugging a recurring symptom)

Problems are grouped by **where the fix must be applied**, not by host name:

- [`references/windows.md`](references/windows.md) — Windows-side issues:
  SFTP "message too long" / stdout pollution, RedirectionGuard symlink
  warnings, SVN realm/DPAPI auth (`E215004`), TortoiseSVN CLI, PsExec/runas
  1385, agent install & model names, PowerShell script/quoting gotchas.
- [`references/linux.md`](references/linux.md) — Linux-side issues:
  non-interactive `!` shell cannot prompt, background-task timeouts,
  file-transfer rules, ssh config/alias changes, sub-agent dispatch.

Machine-specific facts (paths, IPs, versions, aliases) stay in `hosts.md`;
**problem → fix patterns** go in these reference files.

## When to use

- Inspect, configure, or operate on another machine (env setup, registry,
  services, logs, disk, processes).
- Run headless builds, tests, or scripts on `win-build` or `win-workstation`.
- Joint-debug (联调) a Windows game client (Unity, UE, editor, GPU, player
  logs) alongside a Linux/devcloud server or inference stack.
- Fetch or drop a file without opening an interactive SSH shell.
- Dispatch a remote coding subagent (`cursor-agent` on Windows) or gather
  remote evidence into a report on **this** machine.

Do **not** use this skill for:

- Interactive TUI attach with clipboard/image bridge → `herdr --remote <host>`
  (Windows: `wsl herdr --remote <host>`; native `herdr.exe` rejects remote mode).
  `herdr --remote` is attach-only and must not be used for automation.

## Windows hosts (SSH)

Two Windows machines are configured in `~/.ssh/config`, each with two native
Windows identities:

| SSH alias | Host | User / Port | Privilege | Use for |
|---|---|---|---|---|
| `win-build-builder` | `FINKZHANG-BUILDPC` | `builder` / `36001` | Standard user | **Default for headless builds / compilation** |
| `win-build-admin` | `FINKZHANG-BUILDPC` | `finkzhang` / `36000` | Admin (`finkzhang` profile) | Admin ops, env config, or `finkzhang`-owned paths on `win-build` |
| `win-workstation-builder` | `finkzhang-workstation` | `builder` / `36001` | Standard user | **Default for routine workstation commands** |
| `win-workstation-admin` | `finkzhang-workstation` | `finkzhang` / `36000` | Admin (`finkzhang` profile) | Admin ops, env config, `finkzhang`-owned paths, or `cursor-agent` |

Rules for picking a target:

1. **Offload headless builds to `win-build-*`** unless the task specifically
   requires files, GPU, or state that only live on `win-workstation`.
2. **Start with `*-builder`** (least privilege). Switch to `*-admin` when an
   operation needs administrator privileges, Windows environment/system config,
   access to `finkzhang`'s user profile/files, or `cursor-agent`.
3. **Do not use `win-workstation-wsl` or `win-build-wsl`** for now (known
   issues).

### Running commands and transferring files

Do **not** use `remote run` or stdout-mode `remote get` on native Windows: both
assume remote `bash`/`cat`. OpenSSH on both Windows hosts defaults to
PowerShell 7 (`pwsh.exe`). Use native `ssh -T` directly with PowerShell
commands, and `scp`/`sftp` for file transfers:

```bash
# Quick identity / connectivity check
ssh -T -o BatchMode=yes -o ConnectTimeout=10 win-build-builder 'whoami; hostname'

# Run a PowerShell 7 command with explicit working directory and exit code
ssh -T -o BatchMode=yes win-build-builder \
  "Set-Location 'D:\Code\project' -ErrorAction Stop; python .\scripts\check.py; exit \$LASTEXITCODE"

# Transfer files with scp
scp -o BatchMode=yes win-workstation-builder:C:/path/to/log.txt /tmp/log.txt
scp -o BatchMode=yes ./patch.diff win-build-builder:C:/Temp/patch.diff
```

Operational notes for Windows SSH:

- Use absolute Windows paths (e.g. `D:\Code\project`) and check
  `~/.local/share/remote/hosts.md` or list directories rather than guessing.
- Commands run in Session 0 (headless), not the interactive desktop session.
  GUI launch, screenshots, and desktop input require a desktop-session runner
  and are not available over plain SSH.
- For long-running builds, redirect output to a log file on the Windows host.
  After a disconnect or uncertain completion, inspect running processes, logs,
  and artifacts before retrying a build or mutating operation.
- Long-running GUI/client processes: start them and return; do not block the
  conversation forever unless the user asked to wait.

## Joint-debug (联调) & Windows `cursor-agent`

When joint-debugging a client/server setup across Linux and Windows:

| This Linux box | Windows (`win-workstation-*`) |
|---|---|
| Server, inference, tools that run here | Game client, editor, GPU, cooked/player build |
| Orchestrate SSH / Windows `cursor-agent` | Execute in the client tree |

- Do **not** spawn a Linux subagent against Windows paths — those files are not
  on this disk.
- Use direct SSH for file inspection, quick edits, log collection, scripts, and
  builds.
- Spawn **`cursor-agent` on Windows** as a remote subagent when the job needs a
  coding agent inside the Windows client tree (hunting a crash, multi-file
  client edits, scanning a Unity/UE project).

`cursor-agent` is installed under `finkzhang`'s user profile, so invoke it via
`win-workstation-admin`. Make the prompt self-contained: Goal, Location
(Windows path), Constraints, and what to write back. Pass through any
user-named model; otherwise pick by difficulty:

| Job | `--model` |
|---|---|
| Mechanical: logs, one file, known repro | `composer-2.5-fast` |
| Hard: multi-file, crash/shader, architecture | `cursor-grok-4.7` |

Unsure and it will edit → `cursor-grok-4.7` (paid quota, slightly smarter;
prefer **tclaude + hy4-flash** on the build machine first because it is free
internally). Read-only → `composer-2.5-fast` + `--mode plan` (and state
read-only in the prompt).

```bash
ssh -T -o BatchMode=yes win-workstation-admin \
  "Set-Location '<client>'; cursor-agent -p --trust --yolo --approve-mcps --workspace '<client>' --model composer-2.5-fast --output-format text '…self-contained prompt…'"
```

- `-p` (`--print`) makes it return over SSH. `--trust --yolo --approve-mcps`
  prevents it from blocking on an unclickable Windows permission UI.
- If the prompt is large, `scp` a brief onto Windows and tell `cursor-agent` to
  read that path. Capture stdout locally and summarize for the user.
- If `cursor-agent` stalls on an approval dialog, bring the question to the
  user; do not guess.

## Unix hosts (`remote` CLI)

The `remote` CLI (`~/.local/scripts/remote`) wraps SSH/SCP with `BatchMode=yes`,
ControlMaster reuse, and safe quoting for Unix hosts with `bash`. Host names
are OpenSSH targets; prefer aliases from `~/.ssh/config`.

```bash
remote run <host> -- <cmd...>
remote run <host> --cwd <dir> -- <cmd...>
remote get <host> <remote-path>                 # stdout
remote get <host> <remote-path> -o <local-path>
remote put <host> <local-path> <remote-path>
```

Examples:

```bash
remote run build-machine -- journalctl -u myapp -n 200 --no-pager
remote run build-machine --cwd /srv/app -- ls -lt
remote get build-machine /var/log/app/error.log
remote get build-machine ~/notes.md -o /tmp/notes.md
remote put build-machine ./fix.sh /tmp/fix.sh
```

`run` executes under remote `bash -lc` so login `PATH` matches an interactive
SSH session, and exit codes propagate from the remote command.

## Auth and failure modes

- Requires non-interactive SSH auth (`BatchMode=yes`). If a passphrase-protected
  key is needed, load it into `ssh-agent` first (`ssh-add`); do not expect a
  password prompt.
- If `ssh <host>` itself fails, fix plain SSH before debugging `remote`.
- Long-running `remote` commands rely on SSH keepalives and ControlMaster under
  `~/.cache/remote-ssh`.

| Symptom | Meaning |
|---|---|
| `Connection timed out` | Host asleep / VPN / ACL / `sshd` down |
| `Permission denied` | Key missing from remote `authorized_keys` |
| `cursor-agent` not logged in | User must run `cursor-agent login` once on Windows |

## Reporting

Capture command output or fetched files into the requested deliverable (the
report path named in the dispatch prompt, if any). Prefer summarizing on this
machine; remote paths are not local paths. Fetch artifacts when the deliverable
requires local files.

## Prompting a sub-agent

If you dispatch another agent, name the exact SSH alias (e.g.
`win-build-builder` vs `win-workstation-admin`), the remote paths, the goal,
constraints (e.g. read-only), and where to write the report on **this** host.
