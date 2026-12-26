#!/usr/bin/env bash
# Diablo — hardened fork of AnLoMinus/Diablo (MIT)
# Upstream: https://github.com/AnLoMinus/Diablo
#
# Hardening changes vs. upstream:
#   1. Removed `. ../HacKingPro/.../HacKingPro-Planning` (untrusted cross-repo source).
#   2. Helper functions upstream referenced but never defined are implemented here.
#   3. Every user-supplied value is validated before it reaches a command or filename.
#   4. All variable expansions are quoted.
#   5. Reports are written only inside a dedicated, user-owned directory (chmod 700).
#   6. Each tool is existence-checked; missing tools are skipped, not fatal.
#   7. Optional per-tool timeout (DIABLO_TIMEOUT, default 300 s).
set -u

# ---------- colours ----------
RST=$'\033[0m'
BRed=$'\033[1;31m'; BGreen=$'\033[1;32m'; BYellow=$'\033[1;33m'
BBlue=$'\033[1;34m'; BCyan=$'\033[1;36m'; BWhite=$'\033[1;37m'
DGrey=$'\033[0;90m'; ORANGE=$'\033[0;33m'
LRed=$'\033[0;91m'; LGreen=$'\033[0;92m'; LGrey=$'\033[0;37m'
faintT=$'\033[2m'; resetT=$'\033[0m'; slowBlink=$'\033[5m'
Color_Off=$'\033[0m'
LogoGrey=$'\033[90m'   # dark grey — left half of the logo art

# ---------- state ----------
START_TIME=$(date -Is 2>/dev/null || date)
OUTDIR=${DIABLO_OUT:-"$PWD/diablo-reports"}
LOG=""
TARGET_NAME=""
TARGET_IP=""
TARGET_DNS=""
TARGET_URL=""
TARGET_EMAIL=""
TARGET_PHONE=""
CurrentDate=$(date +%F)
StartingTime=$(date +%T)
InternetStatus=""

have() { command -v -- "$1" >/dev/null 2>&1; }
HAVE_TIMEOUT=0
have timeout && HAVE_TIMEOUT=1

# ---------- validation ----------
valid_name() { [[ ${1:-} =~ ^[A-Za-z0-9][A-Za-z0-9._-]{0,63}$ ]]; }

valid_host() {
  local h=${1:-} o n
  [[ -n $h && $h != -* ]] || return 1
  if [[ $h =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]]; then
    IFS=. read -r -a o <<< "$h"
    for n in "${o[@]}"; do (( 10#$n <= 255 )) || return 1; done
    return 0
  fi
  [[ $h =~ ^([A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?\.)*[A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?$ ]]
}

valid_domain() { [[ -z ${1:-} ]] && return 0; valid_host "$1"; }

valid_url() {
  local u=${1:-}
  [[ -z $u ]] && return 0
  [[ $u =~ ^https?://[^[:space:]]+$ ]]
}

valid_email() { [[ -z ${1:-} ]] && return 0; [[ ${1:-} =~ ^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$ ]]; }
valid_phone() { [[ -z ${1:-} ]] && return 0; [[ ${1:-} =~ ^[0-9+()[:space:]-]{5,24}$ ]]; }

prompt_valid() {
  local prompt=$1 validator=$2 answer
  while :; do
    printf '%s' "$prompt"
    if ! read -r answer; then printf '\naborted.\n' >&2; exit 1; fi
    if "$validator" "$answer"; then REPLY=$answer; return 0; fi
    printf '  %sinvalid%s — try again (Ctrl-C to abort)\n' "$BRed" "$RST"
  done
}

press_enter() { printf '\n'; read -r -p "${BGreen}Press ENTER${RST}" _ || true; }

# ---------- logo / panel (from upstream, hardened) ----------
DiabloLogo1() {
  printf '%s\n' "${LogoGrey}                                                 ^${BBlue}:
${LogoGrey}                                                ^!${BBlue}^.
${LogoGrey}                  :.                 .         ^~!${BBlue}~:.                           .
${LogoGrey}               .::^.                .^.        :~~${BBlue}^^.        :.                 .:..:
${LogoGrey}           ....:^^:                .^^:  :.    :~!${BBlue}~^:   ..  .:^.                 .::::...
${LogoGrey}         .:...^^.             .    .^::::^.    ^~7${BBlue}!~:   .::.:.^:                   ......:.
${LogoGrey}      .....::^^           . .!!^^!^:::::::^:...^!?${BBlue}7~:. .:::::.::.:::^!~.             .:...:..
${LogoGrey}      ....:.::            .^^~:!!~~77^::^::^:::~!7${BBlue}7~~::^^:^:.:.:^!!!^:^:.             ......::
${LogoGrey}    .. ....:^           .:^^~~!!^::~!!~~^::^^^:~!7${BBlue}!^^:^^::::~!~!^:^^!!!!^.:.           :. .:.::
${LogoGrey}   ..  .. .:^         ........:?^.:~^~7??7!~^^^^~!${BBlue}~^^^~^!7777^!~::^?7::::...:.         ..  .....
${LogoGrey}    .     .::    ....:^~~^^^:. ::::~^:~!7?JJ7~~^^~${BBlue}^^^^~7YYJ7^:^~^.:!. .:^~~~~~^:.      ::  ....:
${LogoGrey}   ..       .^..::^^:::.:^^..   .:::^:^~~~~7Y?~^~!${BBlue}!~!7YJ!~^^^:^~::::   ..^!~::::::::. .:    ....
${LogoGrey}    .        ..:..:~::.          ::::^^~~7YJ?5JJ~7${BBlue}~~YYYJ5J~~~~~::::       .  :^~!^::^..       ..
${LogoGrey}     .  .          .            .::^~!7!7?P57!7~!J${BBlue}7~!!~?Y?7!~!~~^.:      .     .. ...         .
${LogoGrey}     .                          ^:^~!7777!!!!!7?J5${BBlue}YY7!!7!!77!77!^...     .                   .
${LogoGrey}      ..                        ^:.:^!7?J7~^77!!?P${BBlue}Y7~7?!~!?JJ~:....:    .                   .
${LogoGrey}                                 :::.:^!7?77?${BBlue}J?777~^^....               .  .   . .
${LogoGrey}                                      ^::.:~~!^~~?${BBlue}7~^~~^.:...:
${LogoGrey}                                     .::^:.~!G?5YY${BBlue}5YYP7^..::^^.
${LogoGrey}                                   :::^::::~^7!J?J${BBlue}J77?!~::::^:^:.
${LogoGrey}                                   .:!7^..:!??77??${BBlue}?7?!J7::.::7?!:
${LogoGrey}                                   ^^7J!:.:.~!!!7?${BBlue}77!!7^.:::~!7~~7.
${LogoGrey}                                  !B5^:::...:::~!7${BBlue}7!~^:....::::^PGY.
${LogoGrey}                                 :YP?: .  :.::^::^${BBlue}^:::::.:.. ...~5B7
${LogoGrey}                                 ~!.       :::~^!7${BBlue}?!^^^:..        ^!.
${LogoGrey}                                .           ::::~J${BBlue}J?~::::
${LogoGrey}                                            ...!Y#${BBlue}&#J^.:${BRed}
${LogoGrey}                                               ~5P${BBlue}#P?.
${LogoGrey}                                                7Y${BBlue}PY^
${LogoGrey}                                                .~${BBlue}7~
${LogoGrey}                                                 .${BBlue}:.
${LogoGrey}                                                  ${BBlue}.
${LogoGrey}                       ██████████    ███            █████     ████
${LogoGrey}                      ░░███░░░░███  ░░░            ░░███     ░░███
${LogoGrey}                       ░███   ░░███ ████   ██████   ░███████  ░███   ██████
${LogoGrey}                       ░███    ░███░░███  ░░░░░███  ░███░░███ ░███  ███░░███
${LogoGrey}                       ░███    ░███ ░███   ███████  ░███ ░███ ░███ ░███ ░███
${LogoGrey}                       ░███    ███  ░███  ███░░███  ░███ ░███ ░███ ░███ ░███
${LogoGrey}                       ██████████   █████░░████████ ████████  █████░░██████
${LRed}                      ░░░░░░░░░░   ░░░░░  ░░░░░░░░ ░░░░░░░░  ░░░░░  ░░░░░░
"

  printf '%s\n' "${DGrey}╰─ ${BRed}${RST} ${BWhite}Diablo${RST} ${DGrey}· ${BBlue}hardened${RST}"
}

TargetStatus() {
  printf '\n'
  printf '  %sTarget Status%s  name=%s  ip=%s  dns=%s  url=%s\n' \
    "$BBlue" "$RST" "$(FunTargetName)" "$(FunTargetIP)" "$(FunTargetDns)" "${TARGET_URL:-—}"
  printf '\n'
}

TargetStatusRun() {
  # Nerd Font (Font Awesome) glyphs: f0ae sitemap, f017 clock, f0ac globe, f233 server, f007 user
  local rule
  rule=$(printf '\u2500%.0s' $(seq 1 54))
  printf '\n'
  printf '  %s  Diablo%s %s· hardened%s   %s %s%s\n' \
    "$BRed" "$RST" "$DGrey" "$RST" "$DGrey" "$(date '+%Y-%m-%d %H:%M')" "$RST"
  printf '  %s%s%s\n' "$DGrey" "$rule" "$RST"
  printf '  %s  IP%s    %s\n'   "$BCyan" "$RST" "${TARGET_IP:-—}"
  printf '  %s  DNS%s   %s\n'   "$BCyan" "$RST" "${TARGET_DNS:-—}"
  printf '  %s  NAME%s  %s\n'   "$BCyan" "$RST" "${TARGET_NAME:-—}"
  printf '  %s%s%s\n' "$DGrey" "$rule" "$RST"
  printf '\n'
}

# ---------- report helpers ----------
log() { printf '%s\n' "$*" >> "$LOG"; }

run_tool() {
  local tool=$1 rc; shift
  local label
  label="$tool $*"
  log ""
  log "### \`$label\`"
  log ""
  log '```'
  if ! have "$tool"; then
    log "(skipped: $tool is not installed)"
    log '```'
    printf '  %s[!]%s %s not installed — skipped\n' "$BRed" "$RST" "$tool"
    return 0
  fi
  printf '  %s[>]%s %s\n' "$BCyan" "$RST" "$label"
  if (( HAVE_TIMEOUT )); then
    timeout "${DIABLO_TIMEOUT:-300}" "$tool" "$@" >> "$LOG" 2>&1
  else
    "$tool" "$@" >> "$LOG" 2>&1
  fi
  rc=$?
  log '```'
  (( rc != 0 )) && log "(exit code: $rc)"
  return 0
}

# ---------- helpers the upstream referenced but never defined ----------
FunTargetName()  { printf '%s' "${TARGET_NAME:-—}"; }
FunTargetIP()    { printf '%s' "${TARGET_IP:-—}"; }
FunTargetDns()   { printf '%s' "${TARGET_DNS:-—}"; }
FunTargetEmail() { printf '%s' "${TARGET_EMAIL:-—}"; }
FunTargetPhone() { printf '%s' "${TARGET_PHONE:-—}"; }

# ---------- planning ----------
plan_target() {
  prompt_valid "Project name (letters, digits, . _ -): " valid_name
  TARGET_NAME=$REPLY
  prompt_valid "Target IP / host: " valid_host
  TARGET_IP=$REPLY
  prompt_valid "Domain (optional, blank to skip): " valid_domain
  TARGET_DNS=$REPLY
  prompt_valid "URL (optional, blank to skip): " valid_url
  TARGET_URL=$REPLY
  prompt_valid "Email (optional, blank to skip): " valid_email
  TARGET_EMAIL=$REPLY
  prompt_valid "Phone (optional, blank to skip): " valid_phone
  TARGET_PHONE=$REPLY

  umask 077
  mkdir -p -m 700 -- "$OUTDIR" || { printf 'cannot create %s\n' "$OUTDIR" >&2; exit 1; }
  LOG="$OUTDIR/${TARGET_NAME}-Diablo-Log.md"

  if [[ -e $LOG ]]; then
    printf 'Report %s exists. [a]ppend / [o]verwrite / [c]ancel: ' "$LOG"
    read -r choice || exit 1
    case ${choice,,} in
      o|overwrite) : > "$LOG" ;;
      a|append)    ;;
      *) printf 'cancelled\n'; LOG=""; return 0 ;;
    esac
  fi

  {
    printf '\n%s\n\n' '---'
    printf ' AnLoMinus Diablo PenTest Report — %s \n' "$TARGET_NAME"
    printf '#### Date: %s\n' "$(date)"
    printf '\n%s\n\n' '---'
    printf '# [1] - Planning and Scoping\n\n'
    printf 'Start time: %s\n' "$START_TIME"
    printf 'Target IP: %s\n' "$TARGET_IP"
    printf 'Target DNS: %s\n' "${TARGET_DNS:-—}"
    printf 'Target URL: %s\n' "${TARGET_URL:-—}"
    printf 'Target Email: %s\n' "${TARGET_EMAIL:-—}"
    printf 'Target Phone: %s\n' "${TARGET_PHONE:-—}"
    printf '\n%s\n\n' '---'
  } >> "$LOG"

  printf '  %s[+]%s report: %s\n' "$BGreen" "$RST" "$LOG"
}

# ---------- reconnaissance ----------
recon() {
  if [[ -z ${LOG:-} || -z ${TARGET_IP:-} ]]; then
    printf '  %s[!]%s Run planning [p] first.\n' "$BRed" "$RST"
    return 0
  fi
  printf '%sActive scanning of %s. Authorised targets only.%s\n' "$BYellow" "$TARGET_IP" "$RST"
  printf 'Type YES to proceed: '
  read -r confirm || return 0
  [[ $confirm == YES ]] || { printf 'cancelled\n'; return 0; }

  log ""
  log "# [2] - Reconnaissance & Vulnerability Assessment"
  log ""

  run_tool masscan "$TARGET_IP" -p0-65535 --max-rate 1000
  run_tool enum4linux "$TARGET_IP"
  run_tool nikto -h "$TARGET_IP"
  run_tool arp -an
  run_tool traceroute "$TARGET_IP"
  run_tool ping -c4 "$TARGET_IP"
  run_tool dig "$TARGET_IP" all
  run_tool nslookup "$TARGET_IP"
  run_tool whois "$TARGET_IP"
  run_tool nmap -sV -sC -O -p- "$TARGET_IP"

  if [[ -n ${TARGET_DNS:-} ]]; then
    run_tool dnsenum "$TARGET_DNS"
    run_tool fierce --domain "$TARGET_DNS"
    run_tool dnsrecon -d "$TARGET_DNS"
    run_tool dirb "http://$TARGET_DNS"
  fi

  log ""
  log "---"
  printf '  %s[+]%s recon done — appended to %s\n' "$BGreen" "$RST" "$LOG"
  press_enter
}

# ---------- anonymity ----------
anon_menu() {
  local cmd
  while :; do
    printf '\n  %sAnonymity Surfing%s\n' "$BYellow" "$RST"
    printf '   1) status\n   2) start\n   3) stop\n   4) ifconfig -a\n   5) ip a\n   x) back\n'
    printf 'choice: '
    read -r cmd || return 0
    case $cmd in
      1|2|3)
        if ! have anonsurf; then printf '  anonsurf not installed\n'; continue; fi
        case $cmd in 1) anonsurf status ;; 2) anonsurf start ;; 3) anonsurf stop ;; esac
        ;;
      4) ifconfig -a; press_enter ;;
      5) ip a; press_enter ;;
      x|X) return 0 ;;
      *) ;;
    esac
  done
}

# ---------- menu ----------
banner() {
  TargetStatusRun
}

main_menu() {
  local cmd
  while :; do
    banner
    printf '  %s%s  %s[1]%s Planning and Scoping\n'            "$BCyan" "$RST" "$BRed" "$RST"
    printf '  %s%s  %s[2]%s Reconnaissance and Vulnerability Assessment\n' "$BCyan" "$RST" "$BRed" "$RST"
    printf '  %s%s  %s[a]%s Anonymity Surfing\n'            "$BCyan" "$RST" "$BRed" "$RST"
    printf '  %s%s  %s[3]%s Gaining Access\n'                "$BCyan" "$RST" "$BRed" "$RST"
    printf '  %s%s  %s[4]%s Covering Tracks\n'               "$BCyan" "$RST" "$BRed" "$RST"
    printf '  %s%s  %s[5]%s Analysis and Reporting\n'        "$BCyan" "$RST" "$BRed" "$RST"
    printf '  %s%s  %s[x]%s Exit\n'                          "$BCyan" "$RST" "$BRed" "$RST"
    printf '\n  %s%s  choice: ' "$BYellow" "$RST"
    read -r cmd || return 0
    case $cmd in
      p|P|plan|1) plan_target ;;
      a|A) anon_menu ;;
      2) recon ;;
      x|X|q|Q) printf 'bye\n'; return 0 ;;
      3|4|5) printf '  not implemented in upstream\n' ;;
      *) ;;
    esac
  done
}

main() {
  DiabloLogo1
  main_menu
}

if [[ ${BASH_SOURCE[0]} == "$0" ]]; then main "$@"; fi
