#!/bin/bash
# ClaudeBar: Claude Code status line with subscription usage (5h + weekly) and reset times
input=$(cat)

j() { echo "$input" | jq -r "$1 // empty"; }

model=$(j '.model.display_name')
ctx=$(j '.context_window.used_percentage')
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

# window <label> <rate_limits key>
window() {
  local label=$1 key=$2 pct at out
  pct=$(j ".rate_limits.$key.used_percentage")
  at=$(j ".rate_limits.$key.resets_at")
  [ -z "$pct" ] && return
  pct=$(printf '%.0f' "$pct")
  out="$label $(color "$pct")${pct}% $(bar "$pct")${reset_c}"
  [ -n "$at" ] && out+=" ${dim}↻ $(until_str "$at")${reset_c}"
  printf '%s' "$out"
}

# Terminal width: status line has no tty, so find the nearest ancestor that has one
term_cols() {
  local pid=$PPID t cols
  while [ -n "$pid" ] && [ "$pid" -gt 1 ]; do
    t=$(ps -o tty= -p "$pid" 2>/dev/null | tr -d ' ')
    if [ -n "$t" ] && [ "$t" != "??" ]; then
      cols=$(stty -f "/dev/$t" size 2>/dev/null || stty -F "/dev/$t" size 2>/dev/null)
      cols=${cols#* }
      [ -n "$cols" ] && { echo "$cols"; return; }
    fi
    pid=$(ps -o ppid= -p "$pid" 2>/dev/null | tr -d ' ')
  done
}

left="${model:-Claude}"
[ -n "$ctx" ] && left+=" | ctx $(printf '%.0f' "$ctx")%"

usage=""
s=$(window "5h" five_hour); [ -n "$s" ] && usage+="$s"
w=$(window "7d" seven_day); [ -n "$w" ] && usage+="${usage:+ | }$w"

# Visible length: strip ANSI codes, count UTF-8 chars
vlen() { local v; v=$(printf '%s' "$1" | sed $'s/\033\[[0-9;]*m//g'); printf '%s' "${#v}"; }

margin=4  # Claude Code pads the status line; keep text from wrapping
cols=$(term_cols)
if [ -n "$usage" ] && [ -n "$cols" ]; then
  pad=$(( cols - margin - $(LC_ALL=en_US.UTF-8 vlen "$left") - $(LC_ALL=en_US.UTF-8 vlen "$usage") ))
  [ "$pad" -lt 3 ] && pad=3
  printf '%s%*s%s' "$left" "$pad" "" "$usage"
else
  printf '%s' "$left${usage:+ | $usage}"
fi
