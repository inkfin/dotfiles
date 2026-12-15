# Windows hosts — FAQ & gotchas

Machine-specific paths/versions live in each host's own `~/.agents/host.md`
(on Windows: `%USERPROFILE%\.agents\host.md`, symlinked into WSL `~/.agents/host.md`).
This file holds **recurring problem → fix** patterns seen across Windows hosts.

## SSH / SFTP

### `scp`/`sftp` fails with `Received message too long 1127898204`
- Means **stdout pollution in the SFTP binary channel**. The number is the
  first 4 bytes interpreted as a length: `0x4332324C` = ASCII `L22C`.
- Usual cause: OpenSSH `DefaultShell` = `C:\Program Files\PowerShell\7\pwsh.exe`
  and a PowerShell profile writes something (starship/zoxide/banner) in a
  non-interactive session. `sftp-server.exe` itself is usually clean.
- Checks: `sshd_config` `Subsystem sftp` line (must be an **absolute path**
  like `C:\Program Files\OpenSSH\sftp-server.exe`, not bare `sftp-server.exe`),
  `HKLM:\SOFTWARE\OpenSSH\DefaultShell`, all profile levels (including
  `AllUsersAllHosts`), and parent process of the pwsh that sshd spawns.
- **Best fix (verified 2026-12-02):** set
  `HKLM\SOFTWARE\OpenSSH\DefaultShell` to
  `C:\Windows\System32\cmd.exe`. cmd does not load PowerShell profiles,
  so the SFTP channel stays clean. No sshd restart is needed (new sessions
  pick it up immediately). Side effect: interactive SSH now starts in cmd;
  `ssh host 'pwsh -NoProfile -Command "..."'` still works, so use that when
  PowerShell syntax is needed.
- Narrower alternative: guard **all** PowerShell profile levels
  (`CurrentUserCurrentHost`, `CurrentUserAllHosts`, `AllUsersAllHosts`) with
  an early return when the parent process is `sshd`/`sftp-server`. Easy to
  miss one level — this is what happened here (guarding only
  `Microsoft.PowerShell_profile.ps1` left `profile.ps1` unguarded).
- Validate with `sshd -t` before restarting sshd if sshd_config was touched.
- Verify from Linux with the **right port** (these hosts use 36000,
  never 22): `printf 'pwd\nquit\n' | sftp -P 36000 -o BatchMode=yes <host>`.
  An agent run locally on the Windows box must be told the ports explicitly —
  otherwise it will test `localhost:22` and report a false failure.

### `ssh <alias>` times out but the host is up
- Check `~/.ssh/config` for a required `ProxyJump`. Workstation → build needs
  `ProxyJump finkzhang@ink.devcloud.woa.com:36000`; a bare
  `ssh user@30.30.46.94:36000` from the workstation times out. Always use the
  alias from ssh config, which carries the jump host and `IdentityFile`.

### `runas /user:... powershell.exe` → error 1385 "logon type not granted"
- The account (often a build/service account like `builder`) is denied
  interactive logon. `runas` and Shift+右键「以其他用户身份运行」will both fail.
- Use PsExec (`scoop install sysinternals`) with `-i`:
  `psexec.exe -i -u HOST\user powershell.exe`. It logs on as a batch job and
  places a real interactive window on the current desktop, so password
  prompts work.
- Alternative if privileges don't matter: just use the admin/finkzhang
  session — SVN/Git server auth is per-account anyway.

### `STATUS_UNTRUSTED_MOUNT_POINT` / "untrusted mount point" profile warning
- Windows **RedirectionGuard**: sshd opts in, so SSH sessions refuse to cross
  symlinks created non-elevated (Level 1). PowerShell profile symlinks under
  `Documents\{PowerShell,WindowsPowerShell}` are the usual victim.
- Fix: **recreate the symlinks from an elevated token** (admin SSH alias works)
  so Windows stamps them Level 2 trusted. Do NOT disable sshd's
  RedirectionGuard (security rollback). Non-elevated chezmoi apply re-creates
  them as Level 1 → warning returns.

## SVN

### `E215004: password wrong` even with the right password
- Realms are **per scheme+host+port**. `http://tc-svn.tencent.com:80` and
  `https://tc-svn.tencent.com:443` are *different* credentials; a server-side
  http→https redirect can cache only one. Check `svn auth` for the exact realm
  string and authenticate the exact URL form you will checkout from.
- Auth cache is DPAPI-encrypted per Windows user + machine — cannot be copied
  between hosts. Use the machine-local agent or the GUI/PsExec terminal for
  interactive `svn info <url>` so SVN writes the cache itself.
- `svn info --password-from-stdin` fed by a PowerShell pipe
  (`$p | svn ... --password-from-stdin`) appends CRLF to the password →
  E215004. Use `svn info --username U --password "$p"` instead (no stdin).
  Beware: `--password` may not populate the cache; verify with a subsequent
  `svn info --non-interactive` before assuming auth is saved.
- `svn auth --remove` then `--password` can leave a stale/bad cached entry;
  prefer a clean interactive login via a real console.

### TortoiseSVN install without CLI
- TortoiseSVN installs GUI only unless "command line client tools" was
  selected. If `svn.exe` is missing, check `C:\Program Files\TortoiseSVN\bin\`.
  User installs CLI svn themselves; do not silently install a second client.
- Full install (1.16.3+) puts `svn.exe` on PATH.

### SVN has no `git worktree` equivalent
- One working copy ↔ one branch. Alternatives: multiple full working copies
  (standard), `svn switch` (one branch at a time), or copy an existing WC and
  switch it. For huge WCs, copy from another Windows host with RoboCopy then
  `svn cleanup`/`svn update` — **never pipe the WC over SSH**.
- Watch for `svn:externals` (`X` in `svn status`) when copying a WC.

## Agents on Windows

- **Precedence: tclaude → grok/cursor-agent → tcodex.** tclaude/tcodex can use
  the internal free `hy4-flash`; grok cannot (paid, quota available).
- Installed via npm with the internal registry:
  `npm config set '@tencent:registry' https://mirrors.tencent.com/npm` then
  `npm install -g @tencent/tclaude @tencent/tcodex`. Public npm returns E404.
- `tclaude -p --model 'claude-hy4flash[1m]' '<prompt>'` — `hy4-flash` is the
  spoken name; the bare string `hy4-flash` is rejected (agent prints the
  available model list). `claude-hy4[1m]` is the higher-effort variant.
- Long prompts: write them to a file **on that machine**, then
  `tclaude -p (Get-Content prompt.txt -Raw)`. Avoids nested-quote bugs from
  `ssh ... 'tclaude -p "..."'` (e.g. PowerShell parsing `sshd` as a command).
- Agents may be sandboxed to a working directory (e.g. `C:\Users\finkzhang`);
  they cannot read `C:\ProgramData\ssh\sshd_config` or the registry without
  `--dangerously-skip-permissions` / approval. Tell them plainly what to
  change and what verification to run, including non-default ports.
- `cursor-agent` (workstation): `-p --trust --yolo --approve-mcps --workspace
  <path> --model <model> --output-format text '<prompt>'`.
- **`tclaude` fails with `daemon: gateway bind failed ... (os error 10013)`:**
  Windows/Hyper-V/WSL NAT dynamically reserves TCP port ranges
  (`netsh interface ipv4 show excludedportrange protocol=tcp`). If the cached
  port in `%USERPROFILE%\.tclaude\tcli\daemon\port` falls inside an excluded
  range after reboot, remove `%USERPROFILE%\.tclaude\tcli\daemon\port` and
  `metadata.json` so `tclaude` binds a fresh port.

## Misc

- PowerShell remote one-liners: prefer writing a `.ps1` via base64
  `EncodedCommand` over nested quotes; `sed` path substitution eats Windows
  backslashes (`D:\Kihan` → `D:Kihan`, `\b` → backspace). Build scripts with
  literal paths, never sed-replaced.
- `Start-Process -PassThru` may report an empty `ExitCode` if the process
  object isn't refreshed — call `$p.Refresh()` or verify via logs/artifacts.
- `Test-NetConnection` / `net view` can hang on filtered ports; use a raw
  TcpClient with a short timeout or `cmd /c net view`, and wrap with `timeout`.
- `Read-Host -AsSecureString` + `[Marshal]::PtrToStringAuto` works for prompts
  in a real console; `read -s` under `!` (non-interactive shell) reads empty.
- **Detached background jobs over WSL SSH:** PowerShell `Start-Process` spawned
  from a non-interactive WSL SSH session gets torn down when SSH exits. Launch
  long jobs from WSL with `setsid "$CHEZMOI_WINDOWS_PWSH" -NoProfile -NonInteractive -File ... </dev/null >... 2>&1 &`
  (or use `remote dispatch --detach`).
- **Watching Windows logs from WSL without file locks:** `tail -F` running in
  WSL holds an open handle that can block Windows writers or deletion. Use a
  lock-free loop (`wc -l` + `tail -n +N` every few seconds) inside `Monitor`.
- **Disconnected Windows desktop sessions & black captures:** When `query session`
  shows the user session as `Disc`, DWM stops compositing and both `gdigrab`
  and swapchain backbuffer `ReadPixels` produce solid black frames (while still
  exiting `0`). For headless Unity/DX11 video capture, render cameras explicitly
  to an offscreen `RenderTexture` and pipe RGB24 frames to `ffmpeg`, and always
  verify with `ffmpeg -vf blackdetect`.
- **WSL `DOCKER_HOST` pointing at Colima:** If `docker ps` in WSL fails trying
  to dial `~/.colima/default/docker.sock`, override with
  `DOCKER_HOST=unix:///var/run/docker.sock` (or `env -u DOCKER_HOST`).
