#!/bin/sh
# Runs playscope against fake gamescope/kscreen-doctor binaries and checks the command it would exec.
set -u
here=$(cd "$(dirname "$0")" && pwd)
script="$here/../playscope"
fail=0

bin=$(mktemp -d); trap 'rm -rf "$bin"' EXIT
export XDG_CONFIG_HOME="$bin/config"; mkdir -p "$XDG_CONFIG_HOME"
for b in gamemoderun game-performance; do printf '#!/bin/sh\nexec "$@"\n' > "$bin/$b"; done
printf '#!/bin/sh\necho "gamescope $* | HDR=${PROTON_ENABLE_HDR:-0}"\n' > "$bin/gamescope"
printf '#!/bin/sh\necho "game $*"\n' > "$bin/game"
chmod +x "$bin"/*
# Only the tools playscope needs, so the real kscreen-doctor/gamemoderun on this machine can't leak in.
tools="$bin/tools"; mkdir "$tools"
for t in sh sed awk grep cat; do ln -s "$(command -v $t)" "$tools/$t"; done

kscreen() { # $1 = HDR state, $2 = current mode of the primary screen
    cat > "$bin/kscreen-doctor" <<K
#!/bin/sh
printf '\033[01;32mOutput: \033[0m1 HDMI-A-1 x\n\tpriority 2\n\tModes: 1:1920x1080@60.00*\n\tHDR: disabled\n'
printf '\033[01;32mOutput: \033[0m2 DP-1 y\n\tpriority 1\n\tModes: 1:5120x1440@120.00 2:$2@120.00*\n\tHDR: $1\n'
K
    chmod +x "$bin/kscreen-doctor"
}

check() { # name, expected, args...
    name=$1 want=$2; shift 2
    got=$(PATH="$bin:$tools" "$script" "$@" 2>&1)
    if [ "$got" = "$want" ]; then echo "pass  $name"; else echo "FAIL  $name"; echo "   want: $want"; echo "   got:  $got"; fail=1; fi
}

kscreen enabled 7680x2160
check "HDR desktop -> HDR game, primary screen size" \
  "gamescope -f -W 7680 -H 2160 -w 7680 -h 2160 -S fit --hdr-enabled --force-grab-cursor -- game | HDR=1" game
check "--plain skips gamescope" "game x" --plain game x
check "--gamescope is accepted as a no-op" \
  "gamescope -f -W 7680 -H 2160 -w 7680 -h 2160 -S fit --hdr-enabled --force-grab-cursor -- game | HDR=1" --gamescope game

kscreen disabled 3840x2160
check "SDR desktop -> no HDR" "gamescope -f -W 3840 -H 2160 -w 3840 -h 2160 -S fit --force-grab-cursor -- game | HDR=0" game
check "--hdr forces HDR" "gamescope -f -W 3840 -H 2160 -w 3840 -h 2160 -S fit --hdr-enabled --force-grab-cursor -- game | HDR=1" --hdr game

echo GAME_RES=1920x1080 > "$XDG_CONFIG_HOME/playscope.conf"
check "GAME_RES renders smaller, centred" "gamescope -f -W 3840 -H 2160 -w 1920 -h 1080 -S fit --force-grab-cursor -- game | HDR=0" game

rm "$bin/kscreen-doctor"; rm "$XDG_CONFIG_HOME/playscope.conf"
check "no KDE, no config -> gamescope picks the size" "gamescope -f --force-grab-cursor -- game | HDR=0" game
echo SCREEN_RES=2560x1440 > "$XDG_CONFIG_HOME/playscope.conf"
check "no KDE, SCREEN_RES from config" "gamescope -f -W 2560 -H 1440 -w 2560 -h 1440 -S fit --force-grab-cursor -- game | HDR=0" game

rm "$bin/gamemoderun" "$bin/game-performance"
check "works without gamemode/game-performance" "game y" --plain game y

exit $fail
