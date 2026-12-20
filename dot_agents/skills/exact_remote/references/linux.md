# Linux-side host operations — FAQ & gotchas

Companion to `windows.md`. Covers problems on **this** Linux box when
orchestrating remote hosts (not the remote Windows hosts themselves).

## Shell / interactive input under `!`

- `!` commands run in a **non-interactive shell**. `read -s` / `read -rsp`
  returns empty (or zsh's `read -p` means "coprocess"). Never rely on `!` to
  prompt for a password. Instead:
  - log into the remote machine with a real console (`ssh <host>`, PsExec
    window) and let the remote tool prompt; or
  - write a helper script on the remote machine and run it there.
- `bash -lc` vs plain shell: the `remote` CLI runs remote commands under
  `bash -lc` so login PATH matches an interactive session; exit codes propagate.

## Background tasks & timeouts

- Long remote commands get moved to a background task by the harness after
  ~120s. The notification carries the output file path; read it on completion.
  Do not poll/sleep while waiting.
- A command that buffers its output (pipe into `tail`, `Out-String`) may show
  an empty output file until it finishes — that is not a hang.
- Wrap SSH calls that may hang (`Test-NetConnection`, password prompts) in
  `timeout N ssh ...`; `TaskStop` the background task if it goes nowhere.

## Transferring files

- **Never pipe file content through SSH** (`cat file | ssh`, `ssh ... > file`)
  to move data — slow, fragile, and explicitly disallowed by the user's
  operating rules. Use `sftp`/`scp` (direct channel), a SMB share, or a
  Windows-side copy tool (RoboCopy) launched on the machine itself.
- `sftp` to a Windows host uses the **non-default port** (36000 here):
  `printf 'pwd\nquit\n' | sftp -P 36000 -o BatchMode=yes <host>`.
- If `sftp` reports "Received message too long", see `windows.md` — the fault
  is on the Windows side, not here.

## SSH config hygiene

- Keep alias definitions in `~/.ssh/config` with `HostName`, `User`, `Port`,
  `IdentityFile`, and `ProxyJump` where needed. Prefer aliases over raw IP.
- Set WSL aliases to port `16010` and use the distro's Linux username. Verify
  the host key and Windows token using the [WSL SSH setup](wsl-ssh.md).

## Sub-agents / orchestration

- If `tclaude` prints `Cannot find module '@tencent/tclaude-linux-x64/tclaude'`
  in WSL, PATH is picking up the Windows npm shim from Scoop. Interactive
  shells drop every `*/scoop` PATH entry; non-interactive shells inherit it
  from WSL's Windows PATH, so call `~/.local/bin/tclaude` explicitly there.
  Windows-side `tclaude` works on its own.
- Do **not** spawn a Linux subagent against Windows paths — those files are
  not on this disk. Either operate over SSH or dispatch a Windows-local agent
  (`tclaude`, `tcodex`, `cursor-agent`) with an explicit model and a
  self-contained prompt (goal, Windows path, constraints, report destination).
- For long prompts, prefer `remote dispatch <host> --prompt-file <local-file> [--cwd <dir>] [--model <id>] [--report <local-out>] [--detach]`:
  it verifies the WSL Windows token automatically, stages `prompt.txt` and a
  `run.ps1` wrapper on Windows `%TEMP%`, avoids SSH/PowerShell quoting bugs,
  and supports `setsid` detachment for long builds.
- For `remote get`, never pass unquoted `~/...` (the local shell expands `~` to
  the caller's home) or quoted `'~/...'` (neither `cat` nor `scp` expands it).
  Use a home-relative path without `~/` (e.g. `remote get win-build-wsl .agents/host.md`).

## Reporting

- Always report what actually happened: failed checks, skipped steps, partial
  clones, empty `ExitCode`s. Verify artifacts (`svn info`, `git rev-parse`,
  file counts) rather than assuming a command succeeded because it exited 0.
