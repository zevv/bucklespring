#!/usr/bin/env bash
set -eu

project_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
choice=${1-}
background=false

if [[ $# -eq 0 && -t 0 ]]; then
    printf '选择键盘音效：\n  1) Keychron Q2（默认）\n  2) IBM Model M（原版）\n'
    while true; do
        read -r -p '请选择 [1/2]：' choice || exit 0
        case "$choice" in
            ''|1|2) break ;;
            *) printf '请输入 1 或 2。\n' ;;
        esac
    done

    while true; do
        read -r -p '音量 [0–100，默认 100]：' gain || exit 0
        gain=${gain:-100}
        if [[ "$gain" =~ ^[0-9]{1,3}$ ]] && (( 10#$gain <= 100 )); then
            break
        fi
        printf '请输入 0 到 100 之间的整数。\n'
    done

    while true; do
        read -r -p '后台运行？[y/N]：' mode || exit 0
        case "$mode" in
            y|Y) background=true; break ;;
            ''|n|N) break ;;
            *) printf '请输入 y 或 n。\n' ;;
        esac
    done
    set -- -g "$((10#$gain))"
elif [[ $# -gt 0 ]]; then
    shift
    if [[ ${1-} == --background ]]; then
        background=true
        shift
    fi
fi

case "$choice" in
    ''|1|q2) sound_dir=wav-keychron-q2 ;;
    2|original) sound_dir=wav ;;
    -h|--help)
        printf '用法：%s [q2|original] [--background] [buckle 参数…]\n' "$0"
        exit 0
        ;;
    *)
        printf '无效音效选项：%s。请使用 q2 或 original。\n' "$choice" >&2
        exit 2
        ;;
esac

launch=(env -u BUCKLESPRING_WAV_DIR "$project_dir/buckle" -p "$project_dir/$sound_dir" "$@")
if "$background"; then
    log_file="$project_dir/buckle.log"
    : >> "$log_file"
    nohup "${launch[@]}" >> "$log_file" 2>&1 < /dev/null &
    printf '已发起后台启动，PID：%s（停止：kill %s）\n日志：%s\n' "$!" "$!" "$log_file"
else
    exec "${launch[@]}"
fi
