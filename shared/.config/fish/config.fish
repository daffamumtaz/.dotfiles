# ╭──────────────────────────────────────────────╮
# │ CachyOS · Fish · Ghostty · Starship        │
# ╰──────────────────────────────────────────────╯

# ── Interactive shell ──────────────────────────
if status is-interactive

    # Starship prompt
    if command -q starship
        starship init fish | source
    end

    # Direnv
    if command -q direnv
        direnv hook fish | source
    end

    # Zoxide (replace cd)
    if command -q zoxide
        zoxide init fish | source
    end

    # Atuin shell history
    if command -q atuin
        atuin init fish | source
    end

    # FZF integration
    if command -q fzf
        fzf --fish | source
    end

    # ── Modern CLI ──────────────────────────────

    if command -q eza
        alias ls='eza --icons --group-directories-first -1'
        abbr ll 'eza -lah --icons --group-directories-first'
        abbr la 'eza -a --icons'
        abbr lla 'eza -lah --icons'
    end

    if command -q bat
        alias cat='bat --paging=never'
        abbr catp bat
    end

    if command -q btop
        abbr top btop
        abbr bt btop
    end

    if command -q lazygit
        abbr lg lazygit
    end

    if command -q yazi
        abbr fm y
    end

    # ── General abbreviations ───────────────────

    abbr c clear
    abbr q exit
    abbr cls clear

    # ── Git ────────────────────────────────────

    abbr gd 'git diff'
    abbr ga 'git add .'
    abbr gc 'git commit -am'
    abbr gl 'git log'
    abbr gs 'git status'
    abbr gst 'git stash'
    abbr gsp 'git stash pop'
    abbr gp 'git push'
    abbr gpl 'git pull'
    abbr gsw 'git switch'
    abbr gsm 'git switch main'
    abbr gb 'git branch'
    abbr gbd 'git branch -d'
    abbr gco 'git checkout'
    abbr gsh 'git show'

    # ── CachyOS / Pacman ───────────────────────

    abbr up 'sudo pacman -Syu'
    abbr install 'sudo pacman -S'
    abbr remove 'sudo pacman -Rns'
    abbr search 'pacman -Ss'
    abbr installed 'pacman -Q'
    abbr cleanup 'sudo paccache -r'
    abbr aur 'yay -Sua'
    abbr sys fastfetch

    # ── Hyprland / DMS ────────────────────────

    abbr hyprreload 'hyprctl reload'
    abbr dmsreload 'dms ipc call reload'
    abbr dmslock 'dms ipc call lockscreen lock'

    # ── Development ────────────────────────────

    abbr dev 'cd ~/Projects'
    abbr croot 'cd ~/Projects'
    abbr dc 'docker compose'
    abbr dcu 'docker compose up -d'
    abbr dcd 'docker compose down'

    # ── FZF Command Palette ────────────────────

    function cpal --description "Terminal command palette"
        set -l commands \
            "System|fastfetch" \
            "Monitor|btop" \
            "Update System|sudo pacman -Syu" \
            "Update AUR|yay -Sua" \
            "Search Packages|pacman -Ss" \
            "Clean Cache|sudo paccache -r" \
            "Hyprland Reload|hyprctl reload" \
            "DMS Reload|dms ipc call reload" \
            "Git Status|git status" \
            "Git Diff|git diff" \
            "Lazygit|lazygit" \
            "Yazi|y" \
            "Projects|cd ~/Projects"

        set -l selected (
            printf '%s\n' $commands |
            fzf \
                --delimiter='|' \
                --with-nth=1 \
                --prompt='Command Palette > ' \
                --height=50% \
                --layout=reverse \
                --border=rounded
        )

        if test -n "$selected"
            set -l cmd (string split -m 1 '|' "$selected")[2]
            commandline -r -- "$cmd"
        end
    end

    # Ctrl+P → Command Palette
    bind \cp cpal

    # ── Catppuccin Mocha colors ─────────────────

    set -g fish_color_normal cdd6f4
    set -g fish_color_command 89b4fa --bold
    set -g fish_color_keyword cba6f7
    set -g fish_color_quote a6e3a1
    set -g fish_color_redirection f5c2e7
    set -g fish_color_end 89b4fa
    set -g fish_color_error f38ba8 --bold
    set -g fish_color_param cdd6f4
    set -g fish_color_comment 6c7086
    set -g fish_color_selection --background=45475a
    set -g fish_color_search_match --background=45475a
    set -g fish_color_operator 89dceb
    set -g fish_color_escape 89dceb
    set -g fish_color_autosuggestion 6c7086
    set -g fish_color_cancel f38ba8 --reverse
    set -g fish_color_cwd a6e3a1
    set -g fish_color_user 89dceb
    set -g fish_color_host 89b4fa

    # ── Completion pager ───────────────────────

    set -g fish_pager_color_progress cdd6f4 --background=89dceb
    set -g fish_pager_color_prefix 89dceb --underline
    set -g fish_pager_color_completion cdd6f4
    set -g fish_pager_color_description a6adc8
    set -g fish_pager_color_selected_background --background=45475a
    set -g fish_pager_color_selected_prefix 89dceb --underline
    set -g fish_pager_color_selected_completion cdd6f4
    set -g fish_pager_color_selected_description a6adc8
    set -g fish_pager_color_secondary_prefix 89dceb --underline
    set -g fish_pager_color_secondary_completion cdd6f4
    set -g fish_pager_color_secondary_description a6adc8

end

# ── Custom PATH ────────────────────────────────
fish_add_path "$HOME/.spicetify"

# ── Yazi wrapper ──────────────────────────────
function y --description "Yazi file manager with directory switching"
    set -l tmp (mktemp -t "yazi-cwd.XXXXXX")

    command yazi $argv --cwd-file="$tmp"

    if test -f "$tmp"
        set -l cwd (cat "$tmp")

        if test -n "$cwd" -a "$cwd" != "$PWD"
            cd -- "$cwd"
        end
    end

    rm -f "$tmp"
end

# opencode
fish_add_path /home/neuralia/.opencode/bin


# Added by Antigravity CLI installer
set -gx PATH "/home/neuralia/.local/bin" $PATH
