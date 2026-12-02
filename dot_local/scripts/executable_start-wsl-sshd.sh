#!/usr/bin/env bash
set -euo pipefail

linux_user=$1
key_file=$2
pwsh=$3
windows_guard=$4
owner_sid=$5

# SSH sessions do not inherit the launcher environment. Use the interop endpoint
# of this foreground WSL launch, whose Windows identity we check before binding.
if ! [[ ${WSL_INTEROP:-} =~ ^/run/WSL/[0-9]+_interop$ && -S $WSL_INTEROP ]] ||
    ! ss -xlH | grep -F -- " $WSL_INTEROP " >/dev/null; then
    printf 'WSL interop socket is not listening: %s\n' "${WSL_INTEROP:-unset}" >&2
    exit 1
fi
"$pwsh" -NoProfile -NonInteractive -File "$windows_guard" -ExpectedSid "$owner_sid"

export DEBIAN_FRONTEND=noninteractive
if [[ $(dpkg-query -W -f='${Status}' openssh-server 2>/dev/null || true) != 'install ok installed' ]]; then
    # The package's default service is separate from this loopback listener.
    # Prevent maintainer scripts from starting it during package configuration.
    policy=/usr/sbin/policy-rc.d
    if (set -o noclobber; cat > "$policy" <<'EOF'
#!/bin/sh
case "$1" in ssh|sshd|ssh.service|ssh.socket) exit 101 ;; esac
exit 0
EOF
    ) 2>/dev/null; then
        trap 'rm -f "$policy"' EXIT
        chmod 0755 "$policy"
    fi
    apt-get update
    apt-get install -y openssh-server
    if [[ $(ps -p 1 -o comm=) == systemd ]]; then
        systemctl disable ssh.socket ssh.service
    fi
    if [[ -n $(trap -p EXIT) ]]; then
        rm -f "$policy"
        trap - EXIT
    fi
fi

ssh-keygen -lf "$key_file"
install -d -m 0755 /run/sshd /etc/ssh/chezmoi-wsl
install -m 0644 "$key_file" /etc/ssh/chezmoi-wsl/authorized_keys
ssh-keygen -A
config=/etc/ssh/chezmoi-wsl/sshd_config
pid_file=/run/chezmoi-wsl-sshd.pid
cat > "$config" <<EOF
Port 16011
ListenAddress 127.0.0.1
AllowUsers $linux_user
AuthorizedKeysFile /etc/ssh/chezmoi-wsl/authorized_keys
AuthenticationMethods publickey
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin no
UsePAM yes
DisableForwarding yes
PidFile $pid_file
SetEnv WSL_INTEROP=$WSL_INTEROP "CHEZMOI_WINDOWS_PWSH=$pwsh" "CHEZMOI_WINDOWS_TOKEN_CHECK=$windows_guard" CHEZMOI_WINDOWS_OWNER_SID=$owner_sid
Subsystem sftp internal-sftp
EOF
/usr/sbin/sshd -t -f "$config"
# Stopping the Windows task can leave its Linux process alive inside WSL.
start-stop-daemon --stop --oknodo --retry TERM/5 --pidfile "$pid_file" --exec /usr/sbin/sshd
for key in /etc/ssh/ssh_host_*_key.pub; do
    ssh-keygen -lf "$key"
done
exec /usr/sbin/sshd -D -e -f "$config"
