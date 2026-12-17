#!/bin/bash
#
# Compositor-agnostic power menu.
# Gracefully closes every window via the wlr-foreign-toplevel-management
# protocol (wlrctl), waits for apps to exit, then hands off to systemd,
# which SIGTERMs (and eventually SIGKILLs) whatever is left.

# Seconds to wait for windows to close before aborting
WAIT_TIMEOUT=5

wait_for_windows() { # returns 0 once all windows are gone, 1 on timeout
    local deadline=$((SECONDS + WAIT_TIMEOUT))
    while ((SECONDS < deadline)); do
        wlrctl toplevel find >/dev/null 2>&1 || return 0
        sleep 0.5
    done
    wlrctl toplevel find >/dev/null 2>&1 && return 1
    return 0
}

# $1 = label shown to the user, rest = command to run after windows close
graceful() {
    local label=$1
    shift

    if ! wlrctl toplevel list >/dev/null 2>&1; then
        notify-send -a osd "$label" "Compositor doesn't support foreign-toplevel-management, skipping graceful close" >/dev/null 2>&1 &
        exec "$@"
    fi

    # backgrounded so a missing notification daemon can't stall the script
    notify-send -a osd "$label" "Closing apps..." >/dev/null 2>&1 &
    # Sent once only: repeating it would also close "save changes?" dialogs,
    # which usually means cancelling the quit.
    wlrctl toplevel find >/dev/null 2>&1 && wlrctl toplevel close

    if ! wait_for_windows; then
        local remaining
        remaining=$(wlrctl toplevel list 2>/dev/null)
        notify-send "$label" "$(printf 'Aborted, apps did not close:\n%s' "$remaining")" >/dev/null 2>&1 &
        exit 1
    fi

    exec "$@"
}

options="󰐥  shutdown\n  reboot\n󰍃  logout\n  UEFI\n  cleanup\n󰒲  suspend\n  lock"

choice=$(printf '%b\n' "$options" | rofi -dmenu -matching normal -p ' POWER MENU ')

case "$choice" in
    "󰐥  shutdown")
        graceful 'Shutting down...' systemctl poweroff
        ;;
    "  reboot")
        graceful 'Rebooting...' systemctl reboot
        ;;
    "󰍃  logout")
        graceful 'Logging out...' loginctl terminate-session ${XDG_SESSION_ID:+"$XDG_SESSION_ID"}
        ;;
    "  UEFI")
        graceful 'Rebooting to UEFI...' systemctl reboot --firmware-setup
        ;;
    "  cleanup")
        graceful 'Closing everything...'
        ;;
    "󰒲  suspend")
        systemctl suspend
        ;;
    "  lock")
        veila lock
        ;;
esac
