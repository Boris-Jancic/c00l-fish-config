# hardtime.zsh: alias trainer, inspired by hardtime.nvim.
#
# When you type a command that has a shorter alias, hardtime tells you.
#   hint  mode: show a hint, then run the command.
#   block mode: show a hint HARDTIME_MAX_COUNT times per alias, then refuse the command.
# Prefix a command with \ (for example \git status) to bypass hardtime once.
#
# Settings (set them in ~/.zshrc before c00l.zsh is sourced):
#   HARDTIME_ENABLED=1|0  HARDTIME_MODE=hint|block  HARDTIME_MAX_COUNT=3
#   HARDTIME_IGNORE=(z)   HARDTIME_LOG=~/.local/state/c00l/hardtime.log
#
# Commands: hardtime [status|on|off|hint|block|list|report [n]|reset]

typeset -g  HARDTIME_ENABLED=${HARDTIME_ENABLED:-1}
typeset -g  HARDTIME_MODE=${HARDTIME_MODE:-hint}
typeset -gi HARDTIME_MAX_COUNT=${HARDTIME_MAX_COUNT:-3}
(( ${+HARDTIME_IGNORE} )) || typeset -ga HARDTIME_IGNORE=(z)
typeset -g  HARDTIME_LOG=${HARDTIME_LOG:-${XDG_STATE_HOME:-$HOME/.local/state}/c00l/hardtime.log}

typeset -gA _hardtime_map      # normalized alias value -> alias name
typeset -gA _hardtime_count    # alias name -> hints shown in this session
typeset -g  _hardtime_pending  # hint to print just before the command runs

# _hardtime_build <alias names...>: register the aliases to watch
_hardtime_build() {
    _hardtime_map=()
    local name value
    for name in "$@"; do
        value=${aliases[$name]}
        [[ -z $value ]] && continue
        (( ${HARDTIME_IGNORE[(Ie)$name]} )) && continue
        [[ -n ${commands[$name]} ]] && continue   # replaces a real command (ls, cat, kubectl)
        (( ${#name} < ${#value} )) || continue    # only aliases that save typing
        _hardtime_map[${(j: :)${(z)value}}]=$name
    done
}

# _hardtime_check <command line>: sets reply=(alias value suggestion) on a hit
_hardtime_check() {
    local line=$1 seg words value best=""
    line=${line//&&/$'\n'}
    line=${line//\|\|/$'\n'}
    line=${line//;/$'\n'}
    for seg in "${(@f)line}"; do
        words=${(j: :)${(z)seg}}
        [[ -z $words || $words == \\* || $words == "command "* ]] && continue
        best=""
        for value in ${(k)_hardtime_map}; do
            if [[ $words == "$value" || $words == "$value "* ]] && (( ${#value} > ${#best} )); then
                best=$value
            fi
        done
        if [[ -n $best ]]; then
            reply=("${_hardtime_map[$best]}" "$best" "${_hardtime_map[$best]}${words#"$best"}")
            return 0
        fi
    done
    return 1
}

_hardtime_accept_line() {
    _hardtime_pending=""
    if [[ $HARDTIME_ENABLED == 1 ]] && _hardtime_check "$BUFFER"; then
        local name=$reply[1] value=$reply[2] suggestion=$reply[3] n
        n=$(( ${_hardtime_count[$name]:-0} + 1 ))
        _hardtime_count[$name]=$n
        mkdir -p "${HARDTIME_LOG:h}" 2>/dev/null
        print -r -- "$name"$'\t'"$value" >> "$HARDTIME_LOG" 2>/dev/null

        if [[ $HARDTIME_MODE == block ]] && (( n > HARDTIME_MAX_COUNT )); then
            zle -M "⛔ hardtime: type \`$suggestion\` instead of \`$value\`  (prefix with \\ to force)"
            return 0
        fi
        _hardtime_pending="💡 hardtime: use \`$suggestion\` instead of \`$value\`"
        if [[ $HARDTIME_MODE == block ]]; then
            _hardtime_pending+="  ($(( HARDTIME_MAX_COUNT - n + 1 )) left before it blocks)"
        fi
    fi
    zle .accept-line
}
zle -N accept-line _hardtime_accept_line

_hardtime_preexec() {
    # print -r (not -P): with PROMPT_SUBST on, -P would execute the backticks in the hint
    [[ -n $_hardtime_pending ]] && print -r -- $'\e[33m'"$_hardtime_pending"$'\e[0m' >&2
    _hardtime_pending=""
}
autoload -Uz add-zsh-hook
add-zsh-hook preexec _hardtime_preexec

hardtime() {
    case ${1:-status} in
        on)         HARDTIME_ENABLED=1 ;;
        off)        HARDTIME_ENABLED=0 ;;
        hint|block) HARDTIME_MODE=$1; HARDTIME_ENABLED=1 ;;
        list)
            local v
            for v in ${(k)_hardtime_map}; do printf '%-8s %s\n' "${_hardtime_map[$v]}" "$v"; done | sort
            return ;;
        report)
            [[ -s $HARDTIME_LOG ]] || { echo "hardtime: no missed aliases logged yet"; return 0 }
            echo "Most missed aliases:"
            awk -F'\t' '{ c[$1 FS $2]++ } END { for (k in c) { split(k, p, FS); printf "%6d  %-8s %s\n", c[k], p[1], p[2] } }' \
                "$HARDTIME_LOG" | sort -rn | head -n "${2:-10}"
            return ;;
        reset)      : >| "$HARDTIME_LOG" 2>/dev/null; _hardtime_count=(); echo "hardtime: log and counters cleared"; return ;;
        status)     ;;
        *)          echo "usage: hardtime [status|on|off|hint|block|list|report [n]|reset]"; return 1 ;;
    esac
    echo "hardtime: enabled=$HARDTIME_ENABLED mode=$HARDTIME_MODE max_count=$HARDTIME_MAX_COUNT watching=${#_hardtime_map} aliases"
}
