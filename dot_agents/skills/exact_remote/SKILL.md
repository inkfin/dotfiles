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

Local file and shell tools operate on this machine. Use the `remote` CLI
(`~/.local/scripts/remote`) or SSH/SCP for Unix and WSL hosts. Use native
Windows SSH for explicit administration. Do the remote work yourself.

## Execution mode routing (DevCloud controller + puppet hosts)

Pick the cheapest, lowest-friction mode for the task shape instead of defaulting
to hand-typed SSH loops:

| Mode | When to use | How |
|---|---|---|
| **1. Direct `remote run/get/put`** | Lightweight commands, cross-host state/file diffs, running an already-working script, fetching artifacts. **Hard stop:** if a single host enters **>2 edit → compile → read-log cycles**, stop hand-typing SSH glue and switch to Mode 2 or Mode 3. | `remote run` / `get` / `put` |
| **2. Controller + Puppet (`remote dispatch`)** | DevCloud stays the brain (design, cross-host comparison, final acceptance) while the target host's local agent does native file edits, spec-driven coding, batch patching/hashing, builds, test runs, and log triage. | `remote dispatch <host> --prompt-file ... --cwd ...` |
| **3. Direct on-host session** | Open-ended, deep single-host cross-stack debugging (engine internals + Windows graphics/session + local Docker stack) where root cause is unknown and compile cycles are 10+ min. Recommend moving the main session onto that host instead of burning blind remote retries. | User runs main agent directly on target host |

### Dispatch contract (anti-false-green guardrails)

When dispatching a puppet agent (`tclaude`, `tcodex`, `cursor-agent`), always
write a self-contained brief file and pass it via `remote dispatch`:

1. **Choose the model by task difficulty** (explicit `--model` required):
   - `claude-hy4flash[1m]` (default, **free internally**): clear spec, mechanical edits, patch/hash generation, build + test execution, log collection.
   - `claude-hy4[1m]`: independent local debugging of non-trivial C#/C++/build errors on `win-build`.
   - `cursor-grok-4.7` (`cursor-agent`, paid quota): workstation client/GPU tasks or when `tclaude` is insufficient.
2. **State hard prohibitions explicitly**: e.g. pristine SVN trunks (`D:\Kihan\trunk\KiHan`) that must never be modified, files not to delete.
3. **Require objective verification evidence, never a bare "success"**: tell the puppet to run concrete checks and include **raw command output** in its report (e.g. `ffprobe` + `blackdetect` for video, `svn status` for cleanliness, exact log lines for runtime markers). Exit code `0` alone is not proof (a black-screen MP4 still exits `0`).
4. **Add a stop-loss rule**: if 1 compile/run cycle does not resolve an unexpected error, **stop immediately** and return raw logs/diagnostics instead of looping blind guesses through 15-minute builds.

## Operating rules (user directive, 2026-12-02)

1. **No large files through SSH forwarding/pipes.** Never pipe file contents
   through `ssh` (`cat | ssh`, `ssh ... > file`) to transfer data. Use a direct
   channel instead: `sftp`/`scp` (once working), a SMB share, or a
   Windows-side copy tool (RoboCopy) launched on the machine itself.
2. **No long trial-and-error over SSH.** Do not iterate a dozen PowerShell
   one-liners over an SSH session to debug a machine-local problem (service
   config, SSH/SFTP, stdout pollution, profiles). Instead either:
   - **write a script** to the remote machine and run it once, or
   - **dispatch the machine-local agent** via `remote dispatch` (precedence:
     **tclaude** → **grok / cursor-agent** → **tcodex**). Always pass an
     explicit model; bare `hy4-flash` is rejected by the CLI.

### Agent precedence & model / cost rules

| Priority | Agent | Where | Model |
|---|---|---|---|
| 1 | **tclaude** | build machine (`win-build-*`) | `claude-hy4flash[1m]` (**free internally**) for spec-driven/mechanical work; `claude-hy4[1m]` for harder local debugging |
| 2 | **grok / cursor-agent** | workstation (`win-workstation-*`) | `cursor-grok-4.7` (**paid, quota available** — client/GPU side or when `tclaude` is not enough) |
| 3 | **tcodex** | build machine | `claude-hy4flash[1m]` — last resort |

- Prefer `remote dispatch` over hand-rolling SSH quoting:
  ```bash
  # Synchronous dispatch (auto-verifies WSL Windows token, stages prompt + run.ps1, saves report)
  remote dispatch win-build-wsl --cwd 'D:\Kihan\tmp\smoke-project' \
    --prompt-file /tmp/task.md --report /tmp/task-report.md

  # Harder debugging with stronger model
  remote dispatch win-build-wsl --model 'claude-hy4[1m]' --cwd 'D:\Kihan' \
    --prompt-file /tmp/debug.md

  # Long build/test task: launch detached (setsid), then watch LOG_PATH + DONE_FILE via Monitor
  remote dispatch win-build-wsl --detach --cwd 'D:\Kihan' --prompt-file /tmp/build.md
  ```
3. **SVN/Git checkouts run on the target machine**, never by copying through
   this Linux box. Fresh `svn checkout` / `git clone` from the target's own
   shell is the default; for huge working copies prefer copying from another
   Windows host with a direct copy tool, then `svn cleanup`/`svn update`.
4. **Config changes that affect SSH itself** (sshd_config, DefaultShell,
   profile) must be validated (`sshd -t`) before restarting sshd, and verified
   with a fresh connection from this machine.
5. **Windows jobs use the desktop owner's standard Windows token.** Use the
   `*-wsl` aliases for Windows commands and agents. Before running a Windows
   job, verify the token from that SSH session using `test-wsl-ssh-token.ps1`.
   Keep one install of each Windows tool in the owner's Windows profile. Use
   `*-admin` manually for operations that require elevation.

- **Headless builds:** prefer `win-build-wsl`.
- **Workstation tasks and client joint-debug:** prefer `win-workstation-wsl`.
- **Linux / Unix hosts:** use `remote` or SSH/SCP.

## Host inventory (single source of truth per host)

Each machine owns its own untracked `~/.agents/host.md` as the **single source
of truth** for that machine's facts (project roots, engine types, active
branches, tool paths, local services, build commands, and machine quirks). Do
**not** maintain a caller-side `~/.local/share/remote/hosts.md` duplicating
other hosts' facts — multi-machine access causes truth drift.

- **Read the target host's own `~/.agents/host.md` first** before guessing
  paths, engines, or branches:
  - Unix / WSL alias: `remote get <host> .agents/host.md`
  - Native Windows (`*-admin`): `ssh -T <host> 'type %USERPROFILE%\.agents\host.md'`
- **Update it on the target host** whenever you discover or change a project
  path, branch layout, installed tool, or host quirk.
- **Windows + WSL dual-environment hosts:** keep
  `C:\Users\<user>\.agents\host.md` as the canonical file and symlink WSL
  `~/.agents/host.md` → `/mnt/c/Users/<user>/.agents/host.md` so Windows and
  WSL agents share one file.
- **SSH routing** (aliases, IPs, ports, `ProxyJump`) lives in `~/.ssh/config`.
  Keep company/project paths, internal IPs, and machine-specific notes out of
  this skill file.

### Troubleshooting FAQs (read before debugging a recurring symptom)

Problems are grouped by **where the fix must be applied**, not by host name:

- [`references/windows.md`](references/windows.md) — Windows-side issues:
  SFTP "message too long" / stdout pollution, RedirectionGuard symlink
  warnings, SVN realm/DPAPI auth (`E215004`), TortoiseSVN CLI, PsExec/runas
  1385, agent install & model names, PowerShell script/quoting gotchas.
- [`references/linux.md`](references/linux.md) — Linux-side issues:
  non-interactive `!` shell cannot prompt, background-task timeouts,
  file-transfer rules, ssh config/alias changes, sub-agent dispatch.

Machine-specific facts (paths, IPs, versions, quirks) stay in each host's own
`~/.agents/host.md`; **problem → fix patterns** go in these reference files.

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

## Windows hosts over WSL SSH

| SSH alias | Port | Use for |
|---|---|---|
| `win-build-wsl` | `16010` | Headless builds, scripts, tclaude / tcodex |
| `win-workstation-wsl` | `16010` | Workstation scripts, files, client joint-debug, cursor-agent |
| `win-build-admin`, `win-workstation-admin` | `36000` | Native Windows SSH for explicit administration |

See [WSL SSH setup](references/wsl-ssh.md) for provisioning, token verification,
and migration. Look up SSH routing in `~/.ssh/config` and host-specific paths
in the target host's own `~/.agents/host.md`.

Run Linux commands and transfer files with `remote`. A Windows drive such as
`D:` usually appears at `/mnt/d`. Use `wslpath -w` to pass an absolute Windows
path to a Windows binary. Verify the actual Windows token, then stage the `.ps1`
on a Windows drive with SCP/SFTP and invoke it with `pwsh.exe -File` from WSL.
PowerShell may treat paths on the Linux filesystem as remote UNC paths under
`RemoteSigned`.

```bash
host=win-build-wsl
remote run "$host" -- bash -c '
  if ! test -S "${WSL_INTEROP:-}" ||
     ! ss -xlH | grep -F -- " $WSL_INTEROP " >/dev/null; then
    echo "WSL interop socket is not listening: ${WSL_INTEROP:-unset}" >&2
    exit 1
  fi
  exec "$CHEZMOI_WINDOWS_PWSH" -NoProfile -NonInteractive \
    -File "$CHEZMOI_WINDOWS_TOKEN_CHECK" -ExpectedSid "$CHEZMOI_WINDOWS_OWNER_SID"
'
remote put "$host" ./check.ps1 '/mnt/d/work/check.ps1'
remote run "$host" --cwd /mnt/d/work -- bash -c '
  script=$(wslpath -aw "$1") &&
  exec "$CHEZMOI_WINDOWS_PWSH" -NoProfile -NonInteractive -File "$script" "${@:2}"
' bash ./check.ps1 -Mode 'sample value'
```

Keep PowerShell logic and Windows CLI calls in the staged script. Pass Windows
arguments and return the tool's exit code explicitly from PowerShell. For long
builds, write output to a file on the Windows host and check process and
artifact state before retrying after an SSH disconnect.

Native Windows SSH on `36000` uses Windows OpenSSH's configured default shell.
Use direct `ssh -T` and SCP/SFTP for administration. The Unix `remote run` and
stdout-mode `remote get` expect Bash and `cat`.

## Joint-debug (联调) and Windows agents

Keep Linux servers and inference on their assigned host. Run Windows client,
editor, GPU, and player-log tasks on `win-workstation-wsl`. For Windows agent
work, stage a PowerShell script and a brief on the Windows host, read the
brief with `Get-Content -Raw`, and invoke the selected agent with the explicit
model. Check the user's requested model first, then follow the precedence
above. A successful headless SSH command does not establish that a tool can
launch a GUI or capture the desktop. Verify the required session for GUI work.

## Unix hosts (`remote` CLI)

The `remote` CLI (`~/.local/scripts/remote`) wraps SSH/SCP with `BatchMode=yes`,
ControlMaster reuse, and safe quoting for Unix hosts with `bash`. Host names
are OpenSSH targets; prefer aliases from `~/.ssh/config`.

```bash
remote run <host> -- <cmd...>
remote run <host> --cwd <dir> -- <cmd...>
remote get <host> <remote-path>                 # stdout (use relative .agents/host.md, not ~/)
remote get <host> <remote-path> -o <local-path>
remote put <host> <local-path> <remote-path>
remote dispatch <host> --prompt-file <file> [--cwd <dir>] [--agent tclaude|tcodex|cursor-agent] [--model <id>] [--report <local-file>] [--detach]
```

Examples:

```bash
remote run build-machine -- journalctl -u myapp -n 200 --no-pager
remote run build-machine --cwd /srv/app -- ls -lt
remote get build-machine /var/log/app/error.log
remote get build-machine .agents/host.md -o /tmp/host.md
remote put build-machine ./fix.sh /tmp/fix.sh
remote dispatch win-build-wsl --cwd 'D:\Kihan\tmp' --prompt-file /tmp/task.md --report /tmp/report.md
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

Use this prompt structure for routine Windows work. Fill in the exact alias,
paths, goal, constraints, and local output path:

```text
SSH alias: win-build-wsl or win-workstation-wsl (choose one explicitly)
Run under the desktop owner's standard Windows token. Verify the WSL interop
socket and token before Windows work. Use this WSL alias for file transfers,
package managers, scripts, builds, and agents. If the check fails, report it
and stop. An admin alias may be used only for a separately requested admin
operation that explicitly names it.
Remote paths and goal: …
Constraints: …
Write results on the calling host at: …
```
