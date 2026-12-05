function cmdmanager --description "Manage saved terminal commands"
    if not command -q gum; or not command -q jq
        echo "Install dependencies: sudo pacman -S gum jq"
        return 1
    end
    set -l db "$HOME/.config/command-manager/commands.json"
    while true
        set -l action (gum choose --header "COMMAND MANAGER" "＋ Add command" "✎ Edit command" "⌫ Delete command" "★ Toggle favorite" "☷ List commands" "Exit")
        or return
        switch "$action"
            case "＋ Add command"
                set -l name (gum input --prompt "Name: ")
                or continue
                set -l cat (gum input --prompt "Category: " --placeholder "System / Git / Projects")
                or continue
                set -l command_text (gum input --prompt "Command: ")
                or continue
                test -n "$name"; and test -n "$cat"; and test -n "$command_text"; or begin
                    echo "All fields required."; continue
                end
                set -l fav false
                gum confirm "Add to Favorites?" && set fav true
                set -l tmp (mktemp)
                jq --arg n "$name" --arg c "$cat" --arg cmd "$command_text" --argjson f "$fav" \
                  '. + [{"name":$n,"category":$c,"command":$cmd,"favorite":$f}]' "$db" > "$tmp"
                and mv "$tmp" "$db"
                or rm -f "$tmp"
                echo "Added: $name"
            case "✎ Edit command"
                set -l row (jq -r 'to_entries[] | "\(.key)\t\(.value.name) — \(.value.category) — \(.value.command)"' "$db" | gum filter --placeholder "Choose command to edit")
                or continue
                set -l idx (string split \t "$row")[1]
                set idx (math "$idx + 1")
                set -l oldname (jq -r ".[$idx-1].name" "$db")
                set -l oldcat (jq -r ".[$idx-1].category" "$db")
                set -l oldcmd (jq -r ".[$idx-1].command" "$db")
                set -l name (gum input --value "$oldname" --prompt "Name: ")
                or continue
                set -l cat (gum input --value "$oldcat" --prompt "Category: ")
                or continue
                set -l cmd (gum input --value "$oldcmd" --prompt "Command: ")
                or continue
                set -l tmp (mktemp)
                jq --arg n "$name" --arg c "$cat" --arg cmd "$cmd" --argjson i "$idx" \
                  '.[$i-1].name=$n | .[$i-1].category=$c | .[$i-1].command=$cmd' "$db" > "$tmp"
                and mv "$tmp" "$db"
                or rm -f "$tmp"
                echo "Updated."
            case "⌫ Delete command"
                set -l row (jq -r 'to_entries[] | "\(.key)\t\(.value.name) — \(.value.category)"' "$db" | gum filter --placeholder "Choose command to delete")
                or continue
                set -l idx (string split \t "$row")[1]
                set -l name (jq -r ".[$idx].name" "$db")
                gum confirm "Delete '$name' permanently?" || continue
                set -l tmp (mktemp)
                jq --argjson i "$idx" 'del(.[$i])' "$db" > "$tmp"
                and mv "$tmp" "$db"
                or rm -f "$tmp"
                echo "Deleted."
            case "★ Toggle favorite"
                set -l row (jq -r 'to_entries[] | "\(.key)\t\(.value.name) [favorite: \(.value.favorite // false)]"' "$db" | gum filter --placeholder "Choose command")
                or continue
                set -l idx (string split \t "$row")[1]
                set -l tmp (mktemp)
                jq --argjson i "$idx" '.[ $i ].favorite = ((.[ $i ].favorite // false) | not)' "$db" > "$tmp"
                and mv "$tmp" "$db"
                or rm -f "$tmp"
                echo "Favorite toggled."
            case "☷ List commands"
                jq -r '.[] | "★ \(.favorite // false) | \(.category) | \(.name)\n    \(.command)\n"' "$db" | gum pager
            case "*"
                return
        end
    end
end
