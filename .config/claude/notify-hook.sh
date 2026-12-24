#!/usr/bin/env bash
# notify-hook.sh — Claude Code Stop / Notification hook.
# Reads the hook event JSON on stdin and pops a desktop notification via
# ~/.local/bin/notify (platform-specific backend). Wired up from settings.json
# for both the Stop and Notification hooks.
#
# Claude Code's built-in notifications stay disabled (preferredNotifChannel):
# they put the reply text in an OSC 9 sequence, and terminals that treat byte
# 0x9C inside UTF-8 text as a terminator print the rest onto the screen.
set -u

input=$(cat)

# The Notification event carries a .message; the Stop event does not.
message=$(printf '%s' "$input" | jq -r '.message // ""')

# The idle "Claude is waiting for your input" notification fires while the Stop
# hook has already notified about the same pause, so drop it. Permission
# requests, which arrive as their own Notification event, still get through.
[[ "$message" == *"waiting for your input"* ]] && exit 0

# Notification title: "Claude Code: <cwd basename>".
dir=$(printf '%s' "$input" | jq -r '.cwd // ""' | xargs basename 2>/dev/null)

# Subtitle: the event message, or a fixed string for Stop. One script serves
# both hooks this way.
subtitle="${message:-Action required}"

# Body: the most recent genuine user prompt from the transcript (skipping the
# synthetic <command-*> / <local-command-*> entries), collapsed to one line.
transcript=$(printf '%s' "$input" | jq -r '.transcript_path // ""')
prompt=$(jq -rs '
  last(
    .[]
    | select(.type == "user")
    | .message.content
    | select(type == "string")
    | select(test("^<(command-|local-command-)") | not)
  ) // ""
  | gsub("[\n\r\t]+"; " ")
' "$transcript" 2>/dev/null)

notify -t "Claude Code: ${dir:-session}" -s "$subtitle" "${prompt:-no prompt}" > /dev/null 2>&1 || true
