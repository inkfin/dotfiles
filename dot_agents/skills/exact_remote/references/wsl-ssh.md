# Windows SSH through WSL

DevCloud connects to Windows TCP `16010`. Windows portproxy sends that connection
to `127.0.0.1:16011`, where WSL localhost forwarding reaches a dedicated
Ubuntu OpenSSH listener. Use the distro's Linux username and an authorized SSH
key. For Windows commands, WSL interop starts `pwsh.exe` from the desktop owner's
session. The launcher checks the owner's Windows SID and non-admin Medium token
before starting SSH, and pins SSH sessions to that launch's interop endpoint.

## Set up a Windows machine

1. Install WSL2 with Ubuntu and PowerShell 7. On a machine without a distro, use
   `wsl --install -d Ubuntu-24.04` from Windows, restart if prompted, then open
   Ubuntu in the owner's desktop session once to create its Linux user. Check the
   name and version with `wsl --list --verbose`.
2. Deploy `~/.wslconfig` and the scripts with `chezmoi apply` on the Windows side.
   The `work` profile uses NAT with `localhostForwarding = true`. If you changed
   WSL networking, stop WSL jobs and run `wsl --shutdown` to load the change.
3. Copy the calling machine's **public** key to Windows as the standard Windows
   user. Use a file containing one key per line if there are several authorized
   clients. From elevated PowerShell 7 under the Windows owner account, while the owner is signed in,
   run this command with the appropriate distro, key file and authorized source
   address. Use the IPv4 source address seen by Windows, including any source
   NAT or SSH jump host. IPv4 CIDRs can be passed as an array.

   ```powershell
   & "$HOME\.local\scripts\setup-wsl-ssh.ps1" -Distro Ubuntu-24.04 `
       -PublicKeyFile C:\path\devcloud.pub -AllowedRemoteAddress 192.0.2.25
   ```

   Setup prepares OpenSSH in Ubuntu and configures the Windows firewall,
   portproxy, and the `Chezmoi WSL SSH` login task. Add `-ListenAddress` to bind
   the Windows proxy to one local IPv4 address. The default binds all local IPv4
   interfaces with ingress restricted to the supplied sources. Setup gives
   ownership of its deployed scripts and state files to the Windows owner
   before starting the limited task. The input public-key file retains its
   original owner. Re-run setup to replace keys or update permitted sources.
   This restarts the managed listener.

4. Add a machine-local alias under `~/.ssh/config` **above** generic `Host *`
   entries. Keep real addresses, usernames and routing in the machine inventory.

   ```sshconfig
   Host win-build-wsl
     HostName windows-host.example
     Port 16010
     User your-linux-user
     IdentityFile ~/.ssh/id_ed25519
     IdentitiesOnly yes
   ```

5. Compare the SSH host key fingerprint with the one setup prints on Windows.
   After verifying it, check that this session's pinned interop socket is
   listening and test the Windows token from the actual SSH client:

   ```bash
   ssh -T -o BatchMode=yes win-build-wsl '
     if ! test -S "${WSL_INTEROP:-}" ||
        ! ss -xlH | grep -F -- " $WSL_INTEROP " >/dev/null; then
       echo "WSL interop socket is not listening: ${WSL_INTEROP:-unset}" >&2
       exit 1
     fi
     exec "$CHEZMOI_WINDOWS_PWSH" -NoProfile -NonInteractive \
       -File "$CHEZMOI_WINDOWS_TOKEN_CHECK" -ExpectedSid "$CHEZMOI_WINDOWS_OWNER_SID"
   '
   ```

   Expect `Windows standard token verified` for the desktop owner. Repeat from
   a fresh connection after restarting WSL or Windows. The task runs after the
   owner signs in. Shell access through this route has the Windows access of that
   user's standard token. The firewall source list and SSH public keys determine
   who can reach that shell.

## Migrate and troubleshoot

- Verify `16010` from the caller, including key authentication, SFTP and Windows
  token, before retiring native OpenSSH on `36001`. Preserve the `36000` admin
  listener. If both ports use one native `sshd`, back up `sshd_config`, remove
  `Port 36001` and the `Match LocalPort 36001` block, run that service binary's
  `sshd.exe -t`, then restart `sshd`. Verify a fresh `36000` connection before
  disabling inbound rules dedicated to `36001`. Update callers to `*-wsl`.
- On Windows, check `%LOCALAPPDATA%\chezmoi\wsl-ssh\sshd.log` and `Get-ScheduledTask
  -TaskName 'Chezmoi WSL SSH'`. If WSL was shut down during maintenance, start the
  task again from Windows. It also retries failed launches and starts at logon.
- If Windows can reach localhost port `16011` but the client cannot reach
  `16010`, check `netsh interface portproxy show all`, the source scope of
  `Chezmoi-WSL-SSH-16010`, and the upstream network ACL.
- If the pinned socket is missing or the health check fails, inspect the
  launcher log and restart the limited task from the owner's signed-in session.
  A fresh task launch pins its own verified socket. Other sockets in `/run/WSL`
  belong to other launches. Use the `*-admin` alias only for an explicitly
  requested administrative operation.
- On each Linux caller (DevCloud or an Ubuntu WSL distro), update its chezmoi
  checkout and apply `~/.local/scripts/remote` to deploy the current CLI. Verify
  with `chezmoi verify ~/.local/scripts/remote` on that caller.
- To remove this setup, disable the `Chezmoi-WSL-SSH-16010` firewall rule, delete
  the corresponding `16010` v4tov4 portproxy, and stop and unregister the
  `Chezmoi WSL SSH` task. Stop the Linux listener in that distro with
  `sudo start-stop-daemon --stop --oknodo --pidfile /run/chezmoi-wsl-sshd.pid --exec /usr/sbin/sshd`.
  The dedicated Ubuntu files are under `/etc/ssh/chezmoi-wsl/`.
