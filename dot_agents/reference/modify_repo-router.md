{{- /* chezmoi:modify-template */ -}}
{{- /* Preserve only the local column, keyed by stable repo name. */ -}}
{{- $paths := dict -}}
{{- range $line := splitList "\n" .chezmoi.stdin -}}
  {{- $cells := splitList "|" $line -}}
  {{- if eq (len $cells) 7 -}}
    {{- $_ := set $paths (trim (index $cells 1)) (trim (index $cells 5)) -}}
  {{- end -}}
{{- end -}}
{{- $work := hasSuffix "work" .profile -}}
{{- $repos := list
  (list "Compute Farm" "Modal scheduling, batch game simulations and RL rollouts" "https://github.com/inkfin/compute-farm.git" "~/dev/Code/compute-farm")
  (ternary
    (list "WorkNotes" "Work memory and tasks" "git@git.woa.com:finkzhang/WorkNotes.git" "~/WorkNotes")
    (list "Personal WorkNotes" "Personal memory and logs" "git@github.com:inkfin/WorkNotes.git" "~/WorkNotes")
    $work)
  (list "Notes" "Learning notes" "git@github.com:inkfin/Notes.git" "~/Notes")
-}}
# Git repositories

Edit only **Actual path** on this machine. Leave it blank to use **Recommended path**.
Register repos in `~/.local/share/chezmoi/dot_agents/reference/modify_repo-router.md`.

| Repo | Need | Git remote | Recommended path | Actual path |
| --- | --- | --- | --- | --- |
{{- range $repo := $repos }}
| {{ index $repo 0 }} | {{ index $repo 1 }} | `{{ index $repo 2 }}` | `{{ index $repo 3 }}` | {{ get $paths (index $repo 0) }} |
{{- end }}

1. On first use, resolve the actual path or its default. Reuse the checkout
   if the remote host and repo path match (SSH or HTTPS).
2. If missing, clone the listed remote there. If the path is occupied by
   something else, preserve its contents and report the conflict.
3. Read the checkout's `AGENTS.md` and `README.md` if present.

**Learning notes are for study only.** Never put work code, internal URLs, or sensitive data there.
