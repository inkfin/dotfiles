using namespace System.Management.Automation
using namespace System.Management.Automation.Language

# PSReadLine Customization

Set-PSReadLineOption -EditMode Emacs

# Searching for commands with up/down arrow is really handy.  The
# option "moves to end" is useful if you want the cursor at the end
# of the line while cycling through history like it does w/o searching,
# without that option, the cursor will remain at the position it was
# when you used up arrow, which can be useful if you forget the exact
# string you started the search on.
Set-PSReadLineOption -HistorySearchCursorMovesToEnd
Set-PSReadLineKeyHandler -Key UpArrow -Function HistorySearchBackward
Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward

## Usefule functions, check https://github.com/PowerShell/PSReadLine/blob/master/PSReadLine/SamplePSReadLineProfile.ps1 for more information
Set-PSReadLineKeyHandler -Chord '"',"'" `
                         -BriefDescription SmartInsertQuote `
                         -LongDescription "Insert paired quotes if not already on a quote" `
                         -ScriptBlock {
    param($key, $arg)

    $line = $null
    $cursor = $null
    [Microsoft.PowerShell.PSConsoleReadLine]::GetBufferState([ref]$line, [ref]$cursor)

    if ($line.Length -gt $cursor -and $line[$cursor] -eq $key.KeyChar) {
        # Just move the cursor
        [Microsoft.PowerShell.PSConsoleReadLine]::SetCursorPosition($cursor + 1)
    }
    else {
        # Insert matching quotes, move cursor to be in between the quotes
        [Microsoft.PowerShell.PSConsoleReadLine]::Insert("$($key.KeyChar)" * 2)
        [Microsoft.PowerShell.PSConsoleReadLine]::GetBufferState([ref]$line, [ref]$cursor)
        [Microsoft.PowerShell.PSConsoleReadLine]::SetCursorPosition($cursor - 1)
    }
}
# CaptureScreen is good for blog posts or email showing a transaction
# of what you did when asking for help or demonstrating a technique.
Set-PSReadLineKeyHandler -Chord 'Ctrl+d,Ctrl+c' -Function CaptureScreen

# The built-in word movement uses character delimiters, but token based word
# movement is also very useful - these are the bindings you'd use if you
# prefer the token based movements bound to the normal emacs word movement
# key bindings.
Set-PSReadLineKeyHandler -Key Alt+d -Function ShellKillWord
Set-PSReadLineKeyHandler -Key Alt+Backspace -Function ShellBackwardKillWord
Set-PSReadLineKeyHandler -Key Alt+b -Function ShellBackwardWord
Set-PSReadLineKeyHandler -Key Alt+f -Function ShellForwardWord
Set-PSReadLineKeyHandler -Key Alt+B -Function SelectShellBackwardWord
Set-PSReadLineKeyHandler -Key Alt+F -Function SelectShellForwardWord

# Sometimes you enter a command but realize you forgot to do something else first.
# This binding will let you save that command in the history so you can recall it,
# but it doesn't actually execute.  It also clears the line with RevertLine so the
# undo stack is reset - though redo will still reconstruct the command line.
Set-PSReadLineKeyHandler -Key Alt+w `
                         -BriefDescription SaveInHistory `
                         -LongDescription "Save current line in history but do not execute" `
                         -ScriptBlock {
    param($key, $arg)

    $line = $null
    $cursor = $null
    [Microsoft.PowerShell.PSConsoleReadLine]::GetBufferState([ref]$line, [ref]$cursor)
    [Microsoft.PowerShell.PSConsoleReadLine]::AddToHistory($line)
    [Microsoft.PowerShell.PSConsoleReadLine]::RevertLine()
}

# Insert text from the clipboard as a here string
Set-PSReadLineKeyHandler -Key Ctrl+V `
                         -BriefDescription PasteAsHereString `
                         -LongDescription "Paste the clipboard text as a here string" `
                         -ScriptBlock {
    param($key, $arg)

    Add-Type -Assembly PresentationCore
    if ([System.Windows.Clipboard]::ContainsText())
    {
        # Get clipboard text - remove trailing spaces, convert \r\n to \n, and remove the final \n.
        $text = ([System.Windows.Clipboard]::GetText() -replace "\p{Zs}*`r?`n","`n").TrimEnd()
        [Microsoft.PowerShell.PSConsoleReadLine]::Insert("@'`n$text`n'@")
    }
    else
    {
        [Microsoft.PowerShell.PSConsoleReadLine]::Ding()
    }
}

# F1 for help on the command line - naturally
Set-PSReadLineKeyHandler -Key F1 `
                         -BriefDescription CommandHelp `
                         -LongDescription "Open the help window for the current command" `
                         -ScriptBlock {
    param($key, $arg)

    $ast = $null
    $tokens = $null
    $errors = $null
    $cursor = $null
    [Microsoft.PowerShell.PSConsoleReadLine]::GetBufferState([ref]$ast, [ref]$tokens, [ref]$errors, [ref]$cursor)

    $commandAst = $ast.FindAll( {
        $node = $args[0]
        $node -is [CommandAst] -and
            $node.Extent.StartOffset -le $cursor -and
            $node.Extent.EndOffset -ge $cursor
        }, $true) | Select-Object -Last 1

    if ($commandAst -ne $null)
    {
        $commandName = $commandAst.GetCommandName()
        if ($commandName -ne $null)
        {
            $command = $ExecutionContext.InvokeCommand.GetCommand($commandName, 'All')
            if ($command -is [AliasInfo])
            {
                $commandName = $command.ResolvedCommandName
            }

            if ($commandName -ne $null)
            {
                Get-Help $commandName -ShowWindow
            }
        }
    }
}

# PSFzf integration (mirrors dot_config/fzf/fzf_config.zsh)

# Import PSFzf by absolute path. Get-Module -ListAvailable depends on
# PSModulePath, which can lack scoop\modules in consoles started before it was
# registered (then every Set-PSFzfOption below errors). Try known scoop paths
# first, then fall back to module discovery.
if (-not (Get-Command Set-PSFzfOption -ErrorAction SilentlyContinue)) {
    $psfzfCandidates = @(
        "$env:SCOOP_HOME\modules\PSFzf\PSFzf.psd1",
        "$HOME\scoop\modules\PSFzf\PSFzf.psd1"
    )
    foreach ($psfzfModule in $psfzfCandidates) {
        if ($psfzfModule -and (Test-Path -LiteralPath $psfzfModule)) {
            Import-Module -Name $psfzfModule -ErrorAction SilentlyContinue
            if (Get-Command Set-PSFzfOption -ErrorAction SilentlyContinue) { break }
        }
    }
    if (-not (Get-Command Set-PSFzfOption -ErrorAction SilentlyContinue)) {
        $psfzfFound = Get-Module -ListAvailable -Name PSFzf -ErrorAction SilentlyContinue |
            Sort-Object Version -Descending | Select-Object -First 1
        if ($psfzfFound) { Import-Module $psfzfFound.Path -ErrorAction SilentlyContinue }
    }
}
# No-op fallback: keep the profile quiet on machines without PSFzf instead of
# printing one "command not recognized" error per Set-PSFzfOption call.
if (-not (Get-Command Set-PSFzfOption -ErrorAction SilentlyContinue)) {
    function global:Set-PSFzfOption { param([Parameter(ValueFromRemainingArguments=$true)] $Rest) }
}

# Set-PSReadLineKeyHandler -Key Tab -ScriptBlock { Invoke-FzfTabCompletion }
Set-PSReadlineKeyHandler -Key Tab -Function MenuComplete

# psfzf aliases
# url: https://github.com/kelleyma49/PSFzf#helper-functions
$env:PSFZF_EDITOR_OPTIONS = "nvim"
Set-PSFzfOption -EnableAliasFuzzyEdit           # fe
Set-PSFzfOption -EnableAliasFuzzyZLocation      # fz
Set-PSFzfOption -EnableAliasFuzzyHistory        # fh
Set-PsFzfOption -EnableAliasFuzzyGitStatus      # fgs
Set-PsFzfOption -EnableAliasFuzzyKillProcess    # fkill
Set-PSFzfOption -EnableAliasFuzzySetLocation    # fd
Set-PSFzfOption -EnableAliasFuzzyScoop          # fs

# Use fd for fzf's file lists (mirror zsh FZF_DEFAULT_COMMAND)
if (Get-Command fd -ErrorAction SilentlyContinue) {
    Set-PSFzfOption -EnableFd
    $env:FZF_CTRL_T_COMMAND = 'fd --type f --hidden --follow --exclude .git'
}

# Default fzf opts: tomasr/molokai colors (mirror zsh FZF_DEFAULT_OPTS)
$env:FZF_DEFAULT_OPTS = '--color=bg+:#293739,bg:#1B1D1E,border:#808080,spinner:#E6DB74,hl:#7E8E91,fg:#F8F8F2,header:#7E8E91,info:#A6E22E,pointer:#A6E22E,marker:#F92672,fg+:#F8F8F2,prompt:#F92672,hl+:#F92672'

# Ctrl+t: fzf's standard file picker, including hidden files (mirror zsh FZF_CTRL_T_OPTS)
$env:FZF_CTRL_T_OPTS = @"
--reverse
--preview 'bat -n --color=always {}'
--bind 'ctrl-/:change-preview-window(down|hidden|)'
--header 'Press CTRL-/ to toggle preview'
--select-1 --exit-0
"@

# Ctrl+r: fzf's history picker. Ctrl-/ toggles the preview (mirror zsh FZF_CTRL_R_OPTS)
$env:FZF_CTRL_R_OPTS = @"
--reverse
--preview 'echo {}' --preview-window up:3:hidden:wrap
--bind 'ctrl-/:toggle-preview'
--color header:italic
--header 'Press CTRL-/ to toggle preview'
"@

# Alt+c: directory picker, cd into the selection (mirror zsh FZF_ALT_C_OPTS;
# lsd --tree replaces tree, which is unavailable on Windows)
$env:FZF_ALT_C_OPTS = "--preview 'lsd --tree {}'
  --reverse
  --select-1 --exit-0"

# Ctrl+f: file picker excluding hidden files. The selected path is inserted
# at the current cursor position (mirror zsh ^F `_fzf_file_no_hidden`).
if (Get-Command fd -ErrorAction SilentlyContinue) {
    Set-PSReadLineKeyHandler -Chord 'Ctrl+f' `
        -BriefDescription FzfFileNoHidden `
        -Description "Insert path of selected file, excluding hidden files" `
        -ScriptBlock {
        param($key, $arg)
        $result = fd --type f --follow --exclude .git 2>$null |
            Invoke-Fzf -Preview 'bat -n --color=always {}' -PreviewWindow 'right:60%:wrap'
        if ($result) {
            $result | ForEach-Object {
                [Microsoft.PowerShell.PSConsoleReadLine]::Insert($_)
            }
        }
        [Microsoft.PowerShell.PSConsoleReadLine]::InvokePrompt()
    }
}

# Press Ctrl+t to start PSFzf to select provider paths. PSFzf will parse the current token and use that as the starting path to search from. If current token is empty, or the token isn't a valid path, PSFzf will search below the current working directory.
Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+t'

# Press Ctrl+r to start PSFzf to select a command in the command history saved by PSReadline. PSFzf will insert the command into the current line, but it will not execute the command.
Set-PsFzfOption -PSReadlineChordReverseHistory 'Ctrl+r'

# Alt+c: cd into the selected directory. Passed explicitly so it overrides the
# default PSReadLine CapitalizeWord binding.
Set-PsFzfOption -PSReadlineChordSetLocation 'Alt+c'
