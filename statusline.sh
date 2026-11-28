#!/bin/bash
# claude-usage-bar: Claude Code status line with subscription usage (5h + weekly) and reset times
input=$(cat)

j() { echo "$input" | jq -r "$1 // empty"; }

model=$(j '.model.display_name')
ctx=$(j '.context_window.used_percentage')
cost=$(j '.cost.total_cost_usd')
now=$(date +%s)

# ANSI color by usage level
color() {
  if [ "$1" -ge 90 ]; then printf '\033[31m'
  elif [ "$1" -ge 75 ]; then printf '\033[33m'
  else printf '\033[32m'; fi
}
reset_c=$'\033[0m'
dim=$'\033[2m'

bar() {
  local pct=$1 width=10 filled i out=""
  filled=$(( (pct * width + 50) / 100 ))
  [ "$filled" -gt "$width" ] && filled=$width
  for ((i = 0; i < width; i++)); do
    if [ "$i" -lt "$filled" ]; then out+="█"; else out+="░"; fi
  done
  printf '%s' "$out"
}

# "2h 10m" / "3d 4h" until reset
until_str() {
  local s=$(( $1 - now ))
  [ "$s" -le 0 ] && { printf 'ya'; return; }
  local d=$((s / 86400)) h=$(( (s % 86400) / 3600 )) m=$(( (s % 3600) / 60 ))
  if [ "$d" -gt 0 ]; then printf '%dd %dh' "$d" "$h"
  elif [ "$h" -gt 0 ]; then printf '%dh %dm' "$h" "$m"
  else printf '%dm' "$m"; fi
}

# window <label> <rate_limits key> <date format for reset time>
window() {
  local label=$1 key=$2 fmt=$3 pct at out
  pct=$(j ".rate_limits.$key.used_percentage")
  at=$(j ".rate_limits.$key.resets_at")
  [ -z "$pct" ] && return
  pct=$(printf '%.0f' "$pct")
  out="$label $(color "$pct")$(bar "$pct") ${pct}%${reset_c}"
  [ -n "$at" ] && out+=" ${dim}↻ $(until_str "$at") ($(fmt_time "$at" "$fmt"))${reset_c}"
  printf '%s' "$out"
}

# Epoch -> formatted local time (BSD/macOS date, then GNU date)
fmt_time() { date -r "$1" +"$2" 2>/dev/null || date -d "@$1" +"$2"; }

parts=("${model:-Claude}")
[ -n "$ctx" ] && parts+=("ctx $(printf '%.0f' "$ctx")%")
s=$(window "5h" five_hour "%H:%M"); [ -n "$s" ] && parts+=("$s")
w=$(window "7d" seven_day "%a %d %H:%M"); [ -n "$w" ] && parts+=("$w")
[ -n "$cost" ] && parts+=("$(printf '$%.2f' "$cost")")

out=""
for p in "${parts[@]}"; do out+="${out:+ | }$p"; done
printf '%s' "$out"
