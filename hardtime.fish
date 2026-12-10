# hardtime.fish: alias trainer, inspired by hardtime.nvim.
#
# When you type a command that has a shorter alias, hardtime tells you.
#   hint  mode: show a hint, then run the command.
#   block mode: show a hint HARDTIME_MAX_COUNT times per alias, then refuse the command.
# Prefix a command with \ (for example \git status) or `command` to bypass hardtime once.
#
# Settings (set them before config.fish sources this file):
#   HARDTIME_ENABLED=1|0  HARDTIME_MODE=hint|block  HARDTIME_MAX_COUNT=3
#   HARDTIME_IGNORE=z     HARDTIME_LOG=~/.local/state/c00l/hardtime.log
#
# Commands: hardtime [status|on|off|hint|block|list|report [n]|reset]

set -q HARDTIME_ENABLED; or set -g HARDTIME_ENABLED 1
set -q HARDTIME_MODE; or set -g HARDTIME_MODE hint
set -q HARDTIME_MAX_COUNT; or set -g HARDTIME_MAX_COUNT 3
set -q HARDTIME_IGNORE; or set -g HARDTIME_IGNORE z
if not set -q HARDTIME_LOG
    set -l state $HOME/.local/state
    set -q XDG_STATE_HOME; and set state $XDG_STATE_HOME
    set -g HARDTIME_LOG $state/c00l/hardtime.log
end

set -g _hardtime_names
set -g _hardtime_values
set -g _hardtime_pending ""

# _hardtime_build <alias names...>: register the aliases to watch
function _hardtime_build
    set -g _hardtime_names
    set -g _hardtime_values
    for line in (alias)
        set -l parts (string match -r '^alias (\S+) (.*)$' -- $line)
        or continue
        set -l name $parts[2]
        contains -- $name $argv; or continue
        contains -- $name $HARDTIME_IGNORE; and continue
        command -q -- $name; and continue   # replaces a real command (ls, cat, kubectl)
        set -l value (string join ' ' (string split -n ' ' -- (string unescape -- $parts[3])))
        test (string length -- $name) -lt (string length -- $value); or continue
        set -a _hardtime_names $name
        set -a _hardtime_values $value
    end
end

# _hardtime_check <command line>: prints alias, value and suggestion on a hit
function _hardtime_check
    for seg in (string replace -ar '&&|\|\||;' \n -- $argv[1])
        set -l words (string join ' ' (string split -n ' ' -- $seg))
        set words (string replace -r '^(and|or|not) ' '' -- $words)
        test -z "$words"; and continue
        string match -q -- '\\*' $words; and continue
        string match -q -- 'command *' $words; and continue

        set -l best 0
        set -l best_len 0
        for i in (seq (count $_hardtime_values))
            set -l v $_hardtime_values[$i]
            set -l len (string length -- $v)
            if test "$words" = "$v"; or test (string sub -l (math $len + 1) -- $words) = "$v "
                if test $len -gt $best_len
                    set best $i
                    set best_len $len
                end
            end
        end
        if test $best -gt 0
            echo $_hardtime_names[$best]
            echo $_hardtime_values[$best]
            echo $_hardtime_names[$best](string sub -s (math $best_len + 1) -- $words)
            return 0
        end
    end
    return 1
end

function _hardtime_execute
    set -g _hardtime_pending ""
    if test "$HARDTIME_ENABLED" = 1
        set -l hit (_hardtime_check (commandline | string collect))
        if set -q hit[3]
            set -l name $hit[1]
            set -l value $hit[2]
            set -l suggestion $hit[3]
            set -l var _hardtime_count_(string escape --style=var -- $name)
            set -q $var; or set -g $var 0
            set -g $var (math $$var + 1)
            set -l n $$var
            mkdir -p (path dirname $HARDTIME_LOG) 2>/dev/null
            printf '%s\t%s\n' $name $value >>$HARDTIME_LOG 2>/dev/null

            if test "$HARDTIME_MODE" = block; and test $n -gt $HARDTIME_MAX_COUNT
                echo
                set_color red
                echo "⛔ hardtime: type `$suggestion` instead of `$value`  (prefix with \\ to force)"
                set_color normal
                commandline -f repaint
                return
            end
            set -g _hardtime_pending "💡 hardtime: use `$suggestion` instead of `$value`"
            if test "$HARDTIME_MODE" = block
                set -g _hardtime_pending "$_hardtime_pending  ("(math $HARDTIME_MAX_COUNT - $n + 1)" left before it blocks)"
            end
        end
    end
    commandline -f execute
end

function _hardtime_preexec --on-event fish_preexec
    if test -n "$_hardtime_pending"
        set_color yellow
        echo $_hardtime_pending >&2
        set_color normal
    end
    set -g _hardtime_pending ""
end

bind \r _hardtime_execute

function hardtime
    set -l cmd status
    set -q argv[1]; and set cmd $argv[1]
    switch $cmd
        case on
            set -g HARDTIME_ENABLED 1
        case off
            set -g HARDTIME_ENABLED 0
        case hint block
            set -g HARDTIME_MODE $cmd
            set -g HARDTIME_ENABLED 1
        case list
            for i in (seq (count $_hardtime_names))
                printf '%-8s %s\n' $_hardtime_names[$i] $_hardtime_values[$i]
            end | sort
            return
        case report
            if not test -s $HARDTIME_LOG
                echo "hardtime: no missed aliases logged yet"
                return 0
            end
            set -l n 10
            set -q argv[2]; and set n $argv[2]
            echo "Most missed aliases:"
            awk -F'\t' '{ c[$1 FS $2]++ } END { for (k in c) { split(k, p, FS); printf "%6d  %-8s %s\n", c[k], p[1], p[2] } }' $HARDTIME_LOG | sort -rn | head -n $n
            return
        case reset
            printf '' >$HARDTIME_LOG 2>/dev/null
            for var in (set -n | string match '_hardtime_count_*')
                set -e $var
            end
            echo "hardtime: log and counters cleared"
            return
        case status
        case '*'
            echo "usage: hardtime [status|on|off|hint|block|list|report [n]|reset]"
            return 1
    end
    echo "hardtime: enabled=$HARDTIME_ENABLED mode=$HARDTIME_MODE max_count=$HARDTIME_MAX_COUNT watching="(count $_hardtime_names)" aliases"
end
