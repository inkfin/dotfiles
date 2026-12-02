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
- `sftp` to a Windows host uses the **non-default port** (36000/36001 here):
  `printf 'pwd\nquit\n' | sftp -P 36000 -o BatchMode=yes <host>`.
- If `sftp` reports "Received message too long", see `windows.md` — the fault
  is on the Windows side, not here.

## SSH config hygiene

- Keep alias definitions in `~/.ssh/config` with `HostName`, `User`, `Port`,
  `IdentityFile`, and `ProxyJump` where needed. Prefer aliases over raw IP.
- When a host's 36001 user changes (builder → finkzhang), update **both** the
  remote `sshd_config` (`Match LocalPort 36001` → `AllowUsers` +
  `AuthorizedKeysFile`) and the local alias; verify with
  `ssh -T -o BatchMode=yes <alias> 'whoami; hostname'`.
- Ensure our public key is in the target user's `authorized_keys` before
  flipping the user in sshd_config, or the new alias will fail auth.

## Sub-agents / orchestration

- Do **not** spawn a Linux subagent against Windows paths — those files are
  not on this disk. Either operate over SSH or dispatch a Windows-local agent
  (`tclaude`, `tcodex`, `cursor-agent`) with an explicit model and a
  self-contained prompt (goal, Windows path, constraints, report destination).
- For long prompts, scp/write a brief file to the remote machine and have the
  agent read it — avoids quoting hell through SSH.

## Reporting

- Always report what actually happened: failed checks, skipped steps, partial
  clones, empty `ExitCode`s. Verify artifacts (`svn info`, `git rev-parse`,
  file counts) rather than assuming a command succeeded because it exited 0.
