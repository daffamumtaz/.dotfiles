function fish_greeting
    # Tunggu sebentar agar compositor selesai resize jendela sebelum membaca lebar kolom
    sleep 0.05
    set -l cols (tput cols 2>/dev/null; or echo 80)
    if test "$cols" -lt 70
        fastfetch --logo none
    else if test "$cols" -lt 92
        fastfetch --logo CachyOS_small --logo-width 0 --logo-height 0 --logo-padding-top 1 --logo-padding-left 1 --logo-padding-right 2
    else
        fastfetch
    end
end
