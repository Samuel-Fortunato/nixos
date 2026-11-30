#!/usr/bin/env bash
# Keep esp32.nvim's clang database separate from the GCC firmware build.
set -euo pipefail

args=("$@")
build_dir=
build_index=
project_dir=
toolchain=
set_target=false

for ((i = 0; i < ${#args[@]}; i++)); do
    case "${args[i]}" in
        -B)
            build_index=$((i + 1))
            build_dir="${args[build_index]}"
            i=$build_index
            ;;
        -C)
            project_dir="${args[++i]}"
            ;;
        -D)
            case "${args[++i]}" in
                IDF_TOOLCHAIN=*) toolchain="${args[i]#*=}" ;;
            esac
            ;;
        set-target) set_target=true ;;
    esac
done

# Commands without a build directory (e.g. --list-targets) pass through.
if [[ "$build_dir" != build.clang && "$build_dir" != */build.clang ]]; then
    exec idf.py "${args[@]}"
fi

firmware_dir="${build_dir%build.clang}build"

# ESPReconfigure and ESPSetTarget explicitly request Clang.
if [[ "$toolchain" == clang ]]; then
    if "$set_target"; then
        idf.py "${args[@]}"

        # set-target changes sdkconfig and cleans only the clang build.
        # Remove stale GCC CMake output using ESP-IDF's own safe cleanup.
        clean_args=(-B "$firmware_dir")
        if [[ -n "$project_dir" ]]; then
            clean_args=(-C "$project_dir" "${clean_args[@]}")
        fi
        exec idf.py "${clean_args[@]}" fullclean
    fi
    exec idf.py "${args[@]}"
fi

# All normal firmware operations use the GCC build directory.
args[build_index]="$firmware_dir"
exec idf.py -D IDF_TOOLCHAIN=gcc "${args[@]}"
