function cpal --description "Command Palette"
    if not command -q gum; or not command -q jq
        echo "Install dependencies: sudo pacman -S gum jq"; return 1
    end
    set -l db "$HOME/.config/command-manager/commands.json"
    while true
        set -l mode (gum choose --header "COMMAND PALETTE" "★ Favorites" "All commands / Search" "By category" "⚙ Command Manager" "Exit")
        or return
        if test "$mode" = "⚙ Command Manager"
            cmdmanager
            continue
        else if test "$mode" = "Exit"
            return
        end
        set -l rows
        if test "$mode" = "★ Favorites"
            set rows (jq -r 'to_entries[] | select(.value.favorite == true) | "\(.key)\t\(.value.name) — \(.value.category) — \(.value.command)"' "$db")
        else if test "$mode" = "By category"
            set -l category (jq -r '[.[].category] | unique | .[]' "$db" | gum choose --header "CATEGORY")
            or continue
            set rows (jq -r --arg c "$category" 'to_entries[] | select(.value.category == $c) | "\(.key)\t\(.value.name) — \(.value.command)"' "$db")
        else
            set rows (jq -r 'to_entries[] | "\(.key)\t\(.value.name) — \(.value.category) — \(.value.command)"' "$db")
        end
        if test (count $rows) -eq 0
            echo "No commands found."; continue
        end
        set -l selected (printf '%s\n' $rows | gum filter --placeholder "Search and select command...")
        or continue
        set -l fields (string split \t "$selected")
        set -l idx "$fields[1]"
        set -l cmd (jq -r ".[$idx].command" "$db")
        commandline -r -- "$cmd"
        commandline -f repaint
        return
    end
end
