# ------------------- Env
# Somewhat expensive cause it calls the brew executable
#if [ -f /usr/local/bin/brew ]; then
#  eval "$(/usr/local/bin/brew shellenv)"
#fi
[ -x "$(command -v less)" ] && export PAGER='less'
[ -x "$(command -v less)" ] && export LESS="$LESS -RF"

# -------------------- Aliases
alias rand='date +%s | shasum -a 256 | base64 | head -c 32 ; echo'
alias random='openssl rand -base64 32'
alias l='ls -A'
alias ls='ls -A'
alias ll='ls -Alh'
# copy on write optimisation.
alias cp='cp -c'
# macos doesn't auto sort by CPU
alias top='top -o cpu'
alias e='emacs'
alias mv='mv -i'
alias vi='nvim'
alias nvimdiff='nvim -d'
alias vif='VIM_FAST=1 nvim'
alias viff='VIM_VERY_FAST=1 nvim'
alias nvr='nvr -s'
alias vis='vi -c OpenSession'
alias mvis='mvim -c OpenSession'
alias viallnotes='vi ~/Dropbox/Notes/*.md ~/Dropbox/Documents/twitter/notes.md ~/Dropbox/Documents/ambitus/notes.md'
alias cddropbox='cd ~/Library/CloudStorage/Dropbox'
alias goctave='\octave -q'
[ -x "$(command -v octave)" ] && alias octave='octave -W -q'
[ -x "$(command -v rg)" ] && [ -x "$(command -v ctags)" ] && alias maketags="rg --files | ctags --links=no --excmd=number -L-"
[ -x "$(command -v rg)" ] && alias rgweb="rg -g !__tests__ -g !__stories__ -g !__fixtures__"
[ -x "$(command -v rg)" ] && alias rg="rg --hidden --glob \"!tags\" --glob \"!.git\" -M 1000"
[ -x "$(command -v uv)" ] && alias uvp='uv run python'
alias cddot='~/ws/dotfiles'
alias cddep='~/ws/deps'
alias cdroot='cd "$(git root)"'
# Ideas:
# Find any file in indexed roots
# Find based on git
# Find based on project type (fastpass) - doable now (no other way to tell "project")

# Editing aliases
alias vivim='vi ~/.vimrc'
alias vitmux='vi ~/.tmux.conf'
alias vibash="vi ~/.bashrc*"
alias vizsh="vi ~/.zshrc*"
alias vigit="vi ~/.gitconfig*"
alias reindexspotlight='sudo mdutil -E /'
# https://vi.stackexchange.com/questions/4682/how-can-i-suppress-the-reading-from-stdin-message-from-within-vim
alias vpage="vim -c 'set ft=man ts=8 nomod nolist nonu noma' --not-a-term -"
alias nvpage="nvim -c 'set ft=man ts=8 nomod nolist nonu noma'"
# https://unix.stackexchange.com/questions/80151/show-path-in-a-human-readable-way
alias echopath='echo -e ${PATH//:/\\n}'
alias apple-enable='xattr -d com.apple.quarantine'
# for sharing clipboard: deprecated, can just use bin/pbcopy with escape codes - keeping around as it might be useful?
# alias sshpb='ssh -R 2324:localhost:2324 -R 2325:localhost:2325'
# exists pbcopy || alias pbcopy='nc -q0 localhost 2324'
# exists pbpaste || alias pbpaste='nc localhost 2325'
alias s='sgpt --role dev'

# aliases for fzf
alias cdw='cd'
alias cdws='cd'
alias cdg='cd'
alias clearall="clear && printf '\e[3J'"

alias ibazel='ibazel -run_output=false'
[ -x "$(command -v bazel-args)" ] && alias bazel='bazel-args'
[ -x "$(command -v ibazel-args)" ] && alias ibazel='ibazel-args'

# Rosetta prefix
# alias r="arch -arm64"
alias r="arch -x86_64"

# https://apple.stackexchange.com/questions/20547/how-do-i-find-my-ip-address-from-the-command-line
alias exip="curl ifconfig.me"
localip() {
  echo "show State:/Network/Interface/$(
    echo 'show State:/Network/Global/IPv4'\
    | scutil \
    | grep 'PrimaryInterface '\
    | sed 's/  PrimaryInterface : //'
  )/IPv4" \
    | scutil \
    | pcregrep -Mo1 " Addresses : <array> {\n    0 : ([0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3})"
}

# https://apple.stackexchange.com/questions/398952/how-to-identify-the-largest-files-in-a-directory-including-in-its-subdirectories
alias list-largest-files="find . -type f -exec stat -f '%z %N' {} + | sort -nr"

# -------------- Misc env vars
# https://superuser.com/questions/39751/add-directory-to-path-if-its-not-already-there
pathadd() {
  if [ -d "$1" ] && [[ ":$PATH:" != *":$1:"* ]]; then
    PATH="$1${PATH:+":$PATH"}"
  fi
}

pathremove() {
  PATH="${PATH//"$1"/}"
}
path-print() { echo "${1:-$PATH}" | tr ':' '\n' | nl; }

# /opt/homebrew/bin/brew shellenv
if [ -f /opt/homebrew/bin/brew ]; then
  export HOMEBREW_PREFIX="/opt/homebrew";
  export HOMEBREW_CELLAR="/opt/homebrew/Cellar";
  export HOMEBREW_REPOSITORY="/opt/homebrew";
  # use export path rather than pathadd to force start homebrew
  export PATH="/opt/homebrew/bin:/opt/homebrew/sbin${PATH+:$PATH}";
  # pathadd /opt/homebrew/bin
  # pathadd /opt/homebrew/sbin
  export MANPATH="/opt/homebrew/share/man${MANPATH+:$MANPATH}:";
  export INFOPATH="/opt/homebrew/share/info:${INFOPATH:-}";
fi

exists() {
  command -v "$1" >/dev/null 2>&1
}

[ -f /usr/local/opt/libffi/lib/pkgconfig ] && export PKG_CONFIG_PATH="/usr/local/opt/libffi/lib/pkgconfig"
[ -d /opt/homebrew/lib/pkgconfig ] && export PKG_CONFIG_PATH="/opt/homebrew/lib/pkgconfig:/opt/homebrew/opt/jpeg/lib/pkgconfig"
exists node && export NODE_OPTIONS=--max-old-space-size=8192
#exists brew && export HOMEBREW_NO_AUTO_UPDATE=1
#exists brew && export HOMEBREW_NO_INSTALLED_DEPENDENTS_CHECK=1

pathadd ~/.cargo/bin
pathadd ~/.poetry/bin
pathadd /usr/local/opt/mysql-client/bin
pathadd ~/.emacs.d/bin
pathadd ~/.local/bin
pathadd ~/bin
pathadd ~/.grok/bin
pathadd /usr/local/opt/make/libexec/gnubin
pathadd /opt/homebrew/opt/make/libexec/gnubin
pathadd /opt/homebrew/opt/python/libexec/bin
# qmk_firmware
pathadd "/opt/homebrew/opt/avr-gcc@8/bin"
pathadd "/opt/homebrew/opt/arm-gcc-bin@8/bin"
pathadd "/usr/local/anaconda3/bin"
# sgpt with pip
pathadd ~/Library/Python/3.9/bin

# android and java
[ -z ${JAVA_HOME+x} ] && [ -d /Applications/Android\ Studio.app/Contents/jbr/Contents/Home ] && export JAVA_HOME=/Applications/Android\ Studio.app/Contents/jbr/Contents/Home
# if [ -z ${ANDROID_HOME+x} ] && [ -d "$HOME/Library/Android/sdk" ]; then
if [ -d "$HOME/Library/Android/sdk" ]; then
  export ANDROID_HOME="$HOME/Library/Android/sdk"
  export ANDROID_NDK_HOME="$HOME/Library/Android/sdk/ndk/26.1.10909125"

  pathadd $ANDROID_HOME/platform-tools
  pathadd $ANDROID_HOME/emulator
fi

#
# Checkout bat --list-themes, Light themes: GitHub, Monokai Extended Light, OneHalfLight, ansi-light
exists bat && export BAT_THEME="GitHub"
export VISUAL='nvim'
export EDITOR="$VISUAL"
#export MANPAGER="col -b | nvim -c 'set ft=man ts=8 nomod nolist nonu noma' --headless -"
export MANPAGER="nvim -c 'Man!' -o -"

export GOPATH=~/ws/go
export GOBIN=~/ws/go/bin
pathadd $GOBIN

# ------------- Functions
# Useful for logs that output in a timestamp format: 23:14:49.394
# 2>&1 | grey-logs
alias grey-logs="awk '{ print (\$0 ~ /^[0-9]{2}:[0-9]{2}:[0-9]{2}\.[0-9]{3}/) ? \$0 : \"\033[2m\"\$0\"\033[0m\" }'"

sim() {
  # xcrun simctl list devices | grep "iPhone 17 Pro"
  xcrun simctl boot 4CDB2822-8BB1-4CD5-A532-8027361FF397
  open -a Simulator
  # Also useful:
  # xcrun simctl delete unavailable
}

setup-tmux-session() {
  local session="$1"
  local dir="${2:-$HOME/workspace/$session}"

  if [ ! -d "$dir" ]; then
    echo "skipping session $session: $dir does not exist" >&2
    return 0
  fi

  tmux has-session -t "$session" 2>/dev/null || tmux new-session -d -s "$session" -n "$session" -c "$dir"
}

setup-tmux-window() {
  local session="$1"
  local window="$2"
  local dir="${3:-$HOME/workspace/$window}"

  if [ ! -d "$dir" ]; then
    echo "skipping window $window: $dir does not exist" >&2
    return 0
  fi

  tmux list-windows -t "$session" -F '#{window_name}' | grep -qxF "$window" || tmux new-window -d -t "$session:" -n "$window" -c "$dir"
}

setup-tmux() {( set -e
  if ! exists tmux; then
    echo "tmux not found" >&2
    return 1
  fi

  setup-tmux-session config "$HOME/ws/dotfiles"
  setup-tmux-window config deps "$HOME/ws/deps"

  setup-tmux-session exodus
  setup-tmux-window exodus exodus-2
  setup-tmux-window exodus exodus-3

  setup-tmux-session source

  setup-tmux-session web
  setup-tmux-window web web-2
  setup-tmux-window web x-web "$HOME/ws/x-web"

  setup-tmux-session xai "$HOME/ws/xai"

  if [ -n "$TMUX" ]; then
    tmux switch-client -t exodus
  else
    tmux attach-session -t exodus
  fi
)}

tsv() { column -ts$'\t' "$@"; }

take() {
  mkdir -p -- "$1" &&
    cd -P -- "$1"
}

worktreeDelete() {
  local dir=$(dirname "$(git rev-parse --git-common-dir)")
  git worktree remove "$(git root)"
  cd "$dir"
}

pls() {
  local current=$(cd "$1"; pwd)

  while [[ $current != '/' ]]; do
    #ls -ld "$current"
    current=$(dirname "$current")
    echo "$current"
  done
}

createRamDisk() {
  # https://superuser.com/a/272148
  ramfs_size_mb=128
  mount_point=~/volatile

  ramfs_size_sectors=$((${ramfs_size_mb}*1024*1024/512))
  ramdisk_dev=`hdid -nomount ram://${ramfs_size_sectors}`
  newfs_hfs -v 'Volatile' ${ramdisk_dev}
  mkdir -p ${mount_point}
  mount -o noatime -t hfs ${ramdisk_dev} ${mount_point}

  echo "remove with:"
  echo "umount ${mount_point}"
  echo "diskutil eject ${ramdisk_dev}"
}

curltar() {
  curl -sfL "$1" | tar xzf -
}

encodeURIComponent(){
  node -e 'console.log(encodeURIComponent('"'$1'"'))'
}

hb(){
  PATH="/opt/homebrew/bin:$PATH" "$@"
}

stash(){
  git stash
  "$@"
  git stash pop
}
groot() {(set -e
  cd "$(git root)"
  "$@"
)}
nohooks(){
  HUSKY_SKIP_HOOKS=1 "$@"
}
export-nohooks(){
  export HUSKY_SKIP_HOOKS=1
}

copyDockerFile() {
  if [ "$#" -ne 3 ]; then
    echo "Usage: $0 <image-name> <docker-file-path> <output-path>" >&2
    exit 1
  fi
  id=$(docker create $1)
  docker cp $id:$2 - > $3
  docker rm -v $id
}

killport() {
  kill -9 $(lsof -ti "$@")
}

adddate() {
  while IFS= read -r line; do
    printf '%s %s\n' "$(date +"%H:%M:%S")" "$line";
  done
}

# \e[?25l / \e[?25h — Hide/show cursor.
# \e[A or \e[<N>A — Move cursor up N lines (cuu = cursor up).
# \e[K or \e[2K — Clear from cursor to end of line (or whole line).
# \r — Carriage return (start of current line).
-watch() {
  local out code dims rows line max
  dims="$LINES:$COLUMNS"
  # \e7 — Save cursor position (DECSC); this is the anchor the frame redraws from.
  printf '\e7'
  while true; do
    # a single argument is evaluated as shell, so pipes work: -watch 'cmd | head'
    if (( $# == 1 )); then
      out="$(eval "$1" 2>&1)"
    else
      out="$("$@" 2>&1)"
    fi
    code=$?
    max=$(( LINES - 3 ))
    # keep the frame within the screen: drop trailing lines once the wrapped row count
    # (colour codes excluded) would exceed the terminal height
    # out="$(awk -v c="$COLUMNS" -v max="$max" '
    #   { s = $0; gsub(/\033\[[0-9;]*m/, "", s)
    #     r = length(s) > c ? int((length(s) + c - 1) / c) : 1
    #     if (rows + r > max) exit
    #     rows += r; print }' <<< "$out")"
    # tail variant: keep the last lines that fit instead of the first
    out="$(awk -v c="$COLUMNS" -v max="$max" '
      { l[NR] = $0; s = $0; gsub(/\033\[[0-9;]*m/, "", s)
        h[NR] = length(s) > c ? int((length(s) + c - 1) / c) : 1 }
      END { for (i = NR; i > 0 && rows + h[i] <= max; i--) rows += h[i]
            for (i++; i <= NR; i++) print l[i] }' <<< "$out")"
    # simpler alternative: keep the first max lines and clip each at the terminal width
    # (truncates long lines and can split a colour code at the boundary)
    # out="$(head -n "$max" <<< "$out" | cut -c "1-$COLUMNS")"
    if (( code != 0 )); then
      out+=$'\n'"exit code $code"
    fi
    if [[ "$LINES:$COLUMNS" != "$dims" ]]; then
      dims="$LINES:$COLUMNS"
      # \e[2J — Clear entire screen.
      # \e[H  — Move cursor to top-left (row 1, col 1).
      # \e7   — Save that position as the new anchor (resize reflow invalidated the old one).
      printf '\e[2J\e[H\e7'
    fi
    # \e8  — Restore cursor to the saved anchor (DECRC).
    # \e[J — Clear from cursor to end of screen, then print the frame.
    printf '\e8\e[J%s\n' "$out"
    rows=0
    while IFS= read -r line; do
      (( rows += ${#line} > COLUMNS ? (${#line} + COLUMNS - 1) / COLUMNS : 1 ))
    # strip colour codes when counting number of rows and columns
    done < <(sed $'s/\e\\[[0-9;]*m//g' <<< "$out")
    # \e[<N>A — Move cursor up N rows to the top of the frame just drawn (after any scrolling).
    # \e7     — Save that as the anchor for the next redraw.
    # \e[<N>B — Move cursor back down N rows so Ctrl-C leaves the prompt below the frame.
    printf '\e[%dA\e7\e[%dB' "$rows" "$rows"
    sleep 2
  done
}
# fix for wrapping / overflow, but forces new screen, doesn't show in normal
# -watch() {
#   local out
#   tput smcup                      # switch to alternate screen
#   trap 'tput rmcup; return' INT   # restore main screen on Ctrl+C
#   while true; do
#     out="$("$@" 2>&1)"
#     printf '\e[H\e[J%s\n' "$out"  # home + clear, then draw
#     sleep 2
#   done
# }

regexReplace() {
  # Requires ripgrep: https://github.com/BurntSushi/ripgrep
  BEFORE="$1"
  BEFORE_ESCAPED="$(echo "$1" | sed 's/\//\\\//g')"
  AFTER="$(echo "$2" | sed 's/\//\\\//g')"
  FILEDIR="$3"
  if [ -f "$FILEDIR" ]; then
    perl -i -pe "BEGIN{undef $/;} s/$BEFORE_ESCAPED/$AFTER/gsm" "$FILEDIR"
  elif [ -d "$FILEDIR" ]; then
    rg --pcre2 "$BEFORE" --multiline --multiline-dotall --files-with-matches "$FILEDIR" | xargs perl -i -pe "BEGIN{undef $/;} s/$BEFORE_ESCAPED/$AFTER/gsm"
  fi
}

regexReplaceSingle() {
  # Requires ripgrep: https://github.com/BurntSushi/ripgrep
  BEFORE="$1"
  BEFORE_ESCAPED="$(echo "$1" | sed 's/\//\\\//g')"
  AFTER="$(echo "$2" | sed 's/\//\\\//g')"
  FILEDIR="$3"
  if [ -f "$FILEDIR" ]; then
    perl -i -pe "BEGIN{undef $/;} s/$BEFORE_ESCAPED/$AFTER/gsm" "$FILEDIR"
  elif [ -d "$FILEDIR" ]; then
    # perl: -i: inplace, -p: print each line, -e: execute perlscript
    rg --pcre2 "$BEFORE" --files-with-matches "$FILEDIR" | xargs perl -i -pe "s/$BEFORE_ESCAPED/$AFTER/g"
  fi
}
replace() {
  BEFORE="$1"
  BEFORE_ESCAPED="$(echo "$1" | sed 's/\//\\\//g')"
  AFTER="$(echo "$2" | sed 's/\//\\\//g')"
  FILEDIR="${3:-.}"
  # rg --files-with-matches -FU "$BEFORE" "$FILEDIR" | BEFORE="$1" AFTER="$2" xargs ruby -p -i -e "gsub(ENV['BEFORE'], ENV['AFTER'])"
  # IFS=$'\n' TEMP=( $(rg --files-with-matches "$BEFORE" "$FILEDIR") )
  # rg --files-with-matches -FU "$BEFORE" "$FILEDIR" | xargs AFTER="$2" echo "$AFTER"
  rg -FU "$BEFORE" --files-with-matches -g "**/__tests__/**" "$FILEDIR" | xargs perl -i -pe "BEGIN{undef $/;} s/\\Q$BEFORE_ESCAPED/$AFTER/gsm"
  # rg --files-with-matches -FU "$BEFORE" "$FILEDIR" | while read -r f
  # do
  #   echo "File" "$f"
  #   perl -i -pe "s/\\Q$BEFORE/$AFTER/g" "$f"
  #   # PREV="$BEFORE" AFT="$AFTER" ruby -p -i -e "gsub(ENV['PREV'], ENV['AFT'])" "$f"
  # done
}
#rgr() {
#  local TEMP
#  local TEMPFILE
#  # TEMP="$(rg --files-with-matches "$@")"
#  IFS=$'\n' TEMP=( $(rg --files-with-matches "$@") )
#  for file in "${TEMP[@]}"; do
#    echo "file $file"
#    TEMPFILE="$(rg --passthru "$@" "$file")"
#    echo "$TEMPFILE" > "$file"
#  done
#  # read -r TEMP < <(rg --files-with-matches "$@")
#
#  # rg --files-with-matches "$@" | while read -r f
#  # do
#  #   echo "File" "$f"
#  #   TEMPFILE="$(rg "$@")"
#  #   echo "$TEMPFILE" > "$f"
#  # done
#  # for f in "${TEMP[@]}"; do
#  #   echo "File" "$f"
#  #   #TEMPFILE=$(rg "$@")
#  #   #echo "$TEMPFILE" > "$f"
#  # done
#}
# files: rename 's/^/MyVacation2011_/g' *.jpg
# for f in *.jpg; do mv "$f" "$(echo "$f" | sed s/IMG/VACATION/)"; done

update-fdb() {
  local version # SC2155 preserving return code
  version="$(curl -s --fail "https://api.github.com/repos/FoundationDB/fdb-kubernetes-operator/releases/latest" \
    | jq -r '.tag_name // empty')"

  curl -LO https://github.com/FoundationDB/fdb-kubernetes-operator/releases/download/"$version"/kubectl-fdb_"$version"_darwin_arm64
  [ -f ~/bin/kubectl-fdb ] && rm ~/bin/kubectl-fdb
  mv kubectl-fdb_"$version"_darwin_arm64 ~/bin/kubectl-fdb
  chmod +x ~/bin/kubectl-fdb
}

# https://askubuntu.com/questions/113544/how-can-i-reduce-the-file-size-of-a-scanned-pdf-file (2nd answer)
shrinkpdf() {
  INPUT="$1"
  OUTPUT="${INPUT:r}-compressed.pdf"
  # -dQUIET
  gs -sDEVICE=pdfwrite -dCompatibilityLevel=1.4 -dPDFSETTINGS=/screen \
    -dNOPAUSE -dBATCH -sOutputFile="$OUTPUT" "$INPUT"
  ## Much faster
  # ps2pdf -dPDFSETTINGS=/ebook "$INPUT" "$OUTPUT"
  ## Also much faster:
  # gs -sDEVICE=pdfwrite -dCompatibilityLevel=1.4 -dDownsampleColorImages=true \
  #   -dColorImageResolution=150 -dNOPAUSE  -dBATCH -sOutputFile="$OUTPUT" "$INPUT"
}

# https://stackoverflow.com/questions/2507766/merge-convert-multiple-pdf-files-into-one-pdf
mergepdf() {
  gs -dBATCH -dNOPAUSE -q -sDEVICE=pdfwrite -sOutputFile="${@: -1}" "${@:1:-1}"
}
# Also consider using ocrmypdf if you want to search it
# https://unix.stackexchange.com/questions/301318/how-to-ocr-a-pdf-file-and-get-the-text-stored-within-the-pdf

# instead of fswatch, entr: just do:
# rg --files aoc_2023/day_23 -g '*.rs' | entr cargo build --release --bin day_23p2

videoToGif() {
  local filename="$1"
  local new_filename="${filename%.*}.gif"
  # https://engineering.giphy.com/how-to-make-gifs-with-ffmpeg/
  ffmpeg -i "$filename" -filter_complex "[0:v] fps=12,split [a][b];[a] palettegen [p];[b][p] paletteuse" "$new_filename"
}
videoToGif480() {
  local filename="$1"
  local new_filename="${filename%.*}.480.gif"
  # https://engineering.giphy.com/how-to-make-gifs-with-ffmpeg/
  ffmpeg -i "$filename" -filter_complex "[0:v] fps=12,scale=480:-1,split [a][b];[a] palettegen [p];[b][p] paletteuse" "$new_filename"
}
videoToGif480x4() {
  local filename="$1"
  local new_filename="${filename%.*}.480x4.gif"
  # https://engineering.giphy.com/how-to-make-gifs-with-ffmpeg/
  ffmpeg -i "$filename" -filter_complex "[0:v] fps=12,scale=480:-1,setpts=0.25*PTS,split [a][b];[a] palettegen [p];[b][p] paletteuse" "$new_filename"
}
videoToGif720() {
  local filename="$1"
  local new_filename="${filename%.*}.720.gif"
  # https://engineering.giphy.com/how-to-make-gifs-with-ffmpeg/
  ffmpeg -i "$filename" -filter_complex "[0:v] fps=6,scale=720:-1,split [a][b];[a] palettegen [p];[b][p] paletteuse" "$new_filename"
}
videoToGif1280() {
  local filename="$1"
  local new_filename="${filename%.*}.1280.gif"
  # https://engineering.giphy.com/how-to-make-gifs-with-ffmpeg/
  ffmpeg -i "$filename" -filter_complex "[0:v] fps=12,scale=1280:-1,split [a][b];[a] palettegen [p];[b][p] paletteuse" "$new_filename"
}
videoToGif1280x4() {
  local filename="$1"
  local new_filename="${filename%.*}.1280x4.gif"
  # https://engineering.giphy.com/how-to-make-gifs-with-ffmpeg/
  ffmpeg -i "$filename" -filter_complex "[0:v] fps=12,scale=1280:-1,setpts=0.25*PTS,split [a][b];[a] palettegen [p];[b][p] paletteuse" "$new_filename"
}
video-transcode-h265() {
  # https://unix.stackexchange.com/questions/28803/how-can-i-reduce-a-videos-size-with-ffmpeg
  local filename="$1"
  local new_filename="${filename%.*}.h265.mp4"
  ffmpeg -i "$filename" -vcodec libx265 -crf 28 "$new_filename"
  # ffmpeg -i "$filename" -c:v hevc_videotoolbox -q:v 55 "$new_filename"
}
video-transcode() {
  # https://unix.stackexchange.com/questions/28803/how-can-i-reduce-a-videos-size-with-ffmpeg
  local filename="$1"
  local new_filename="${filename%.*}.h264.mp4"
  ffmpeg  -hide_banner -loglevel warning -i "$filename" -vcodec libx264 -crf 20 "$new_filename"
  echo "created: $new_filename"
}
video-720p() {
  local filename="$1"
  local new_filename="${filename%.*}.h264.mp4"
  ffmpeg -i "$filename" -filter:v scale=-2:720 "$new_filename"
  # ffmpeg -i "$filename" -filter:v scale=-2:720 -c:v h264_videotoolbox "$new_filename"
}
video-1080p() {
  local filename="$1"
  local new_filename="${filename%.*}.h264.mp4"
  ffmpeg -i "$filename" -filter:v scale=-2:1080 "$new_filename"
  # ffmpeg -i "$filename" -filter:v scale=-2:1080 -c:v h264_videotoolbox "$new_filename"
}

swift-build-ios() {
  swift build --sdk $(xcrun --sdk iphonesimulator --show-sdk-path) -Xswiftc -target -Xswiftc arm64-apple-ios18.4-simulator
}

killport() {
  lsof -nti:"$1" | xargs kill -9
}

portscan() {
  local IP_ADDRESS="$1"
  local MIN_PORT="${2:-1}"
  local MAX_PORT="${3:-65536}"
  for PORT in {$MIN_PORT..$MAX_PORT}; do
    echo -ne "Scanning port: $PORT\r"
    timeout 1 bash -c "</dev/tcp/$IP_ADDRESS/$PORT &>/dev/null" &&  echo "port $PORT is open"
  done
}

setup-pythonpath() {( set -e
  source .venv/bin/activate
  # uses legacy distutils: https://stackoverflow.com/questions/4757178/how-do-you-set-your-pythonpath-in-an-already-created-virtualenv/47184788#47184788
  # with updated sysconfig: https://stackoverflow.com/questions/122327/how-do-i-find-the-location-of-my-python-site-packages-directory/52638888#52638888
  local current_path="$(pwd)"
  cd $(python -c "from sysconfig import get_path; print(get_path('purelib'))")
  echo "Writing '$current_path' to $(pwd)/pypath.pth"
  echo "$current_path" > pypath.pth
)}

tmpl-tool() {
  # https://stackoverflow.com/questions/2013547/assigning-default-values-to-shell-variables-with-a-single-command-in-bash
  : "${TMPL_HOME:=$HOME/ws/deps/code-templates}"

  if [ $# -lt 3 ]; then
    echo 'tmpl-tool <template-name> <component-name> <destination>'
    echo '  existing templates: '"$(ls "$TMPL_HOME")"
    return 1
  fi

  if [ -e "$TMPL_HOME/$1/build.ts" ]; then
    bun "$TMPL_HOME/$1/build.ts" "$2" "$3"
  else
    cp -a "$TMPL_HOME"/"$1"/* "$3"

    regexReplaceSingle __NAME__ "$2" "$3"
  fi
}

generate-favicons-svg() {
  if [ $# -ne 2 ]; then
    echo 'generate-favicons-svg <svg-file> <destination>'
    exit 1
  fi
  inkscape -w 128 -h 128 "$1" -o favicon.png
}

fsremove() {
  local fsname="$1"
  rg "$fsname" --files-with-matches -g '*.js' | xargs tools/code-mods/feature-switches/run.js --fsname "$1" --isTrue="$2"
  sed -i '' -e "/$fsname/d" src/app/featureSwitches.js
}

makedir() {
  local dir="$1"
  # remove first param from "$@"
  shift
  (cd "$dir" && gmake "$@")
}

cdgitroot() {
  cd "$(git root)" || return
}

llamachat() {
  (cd ~/ws/llama.cpp && ./main -m models/codellama-${1}b-instruct.Q5_K_M.gguf -e -c 5000 --temp 0.7 --color -p "$2" 2> /dev/null)
}
chat-basic() {
  local PROMPT="<s>[INST] <<SYS>>
Provide answers in TypeScript
<</SYS>>

$2 [/INST]"
  llamachat $1 "$PROMPT"
}
chat7() {
  chat-basic 7 "$1"
}
chat13() {
  chat-basic 13 "$1"
}
chat() {
  chat7 "$1"
}

llamainfill() {
  (cd ~/ws/llama.cpp && ./main -m models/codellama-${1}b.Q5_K_M.gguf -e -c 10000 --temp 0.7 --color -p "$2" 2> /dev/null)
}
infill-basic() {
  local PROMPT="<PRE> $2 <SUF>$3 <MID>"
  llamainfill $1 "$PROMPT"
}
infill7() {
  infill-basic 7 "$1"
}
infill13() {
  infill-basic 13 "$1"
}
infill() {
  infill7 "$1"
}

raw_hex() {
  perl -e 'print pack "H*", "'"$1"'"'
}

run-once-per-day() {
  local id="$1"
  local stamp_file="$HOME/.run-once-per-day-${id}"
  local today="$(date +%F)"

  if [[ -f "$stamp_file" && "$(cat "$stamp_file")" == "$today" ]]; then
    echo "$id already ran today ($today), skipping."
    return
  fi

  "$@"
  echo "$today" > "$stamp_file"
}
