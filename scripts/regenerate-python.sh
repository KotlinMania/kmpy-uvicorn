#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "$0")/.." && pwd)
cli=${PYTHON_KOTLIN_ANTLR:-"$root/../python-kotlin-antlr/build/local-python-proof/python-kotlin-antlr.kexe"}
source_root="$root/tmp/uvicorn-0.55.0/uvicorn"
output_root="$root/src/common/commonMain/kotlin"
provenance_prefix="upstream-python: uvicorn v0.55.0 uvicorn-0.55.0/uvicorn/"
modules=(
    __init__.py
    __main__.py
    _ansi.py
    _compat.py
    _subprocess.py
    _types.py
    _version.py
    config.py
    importer.py
    lifespan/__init__.py
    lifespan/off.py
    lifespan/on.py
    logging.py
    loops/__init__.py
    loops/asyncio.py
    loops/auto.py
    loops/uvloop.py
    loops/zuvloop.py
    main.py
    middleware/__init__.py
    middleware/asgi2.py
    middleware/message_logger.py
    middleware/proxy_headers.py
    middleware/wsgi.py
    protocols/__init__.py
    protocols/http/__init__.py
    protocols/http/auto.py
    protocols/http/auto_zttp_impl.py
    protocols/http/flow_control.py
    protocols/http/h11_impl.py
    protocols/http/httptools_impl.py
    protocols/http/zttp_h2_impl.py
    protocols/http/zttp_impl.py
    protocols/utils.py
    protocols/websockets/__init__.py
    protocols/websockets/auto.py
    protocols/websockets/websockets_impl.py
    protocols/websockets/websockets_sansio_impl.py
    protocols/websockets/wsproto_impl.py
    server.py
    supervisors/__init__.py
    supervisors/basereload.py
    supervisors/multiprocess.py
    supervisors/statreload.py
    supervisors/watchfilesreload.py
    workers.py
)
module=
check=false
while (($#)); do
    case $1 in
        --check) check=true; shift ;;
        --module)
            if [[ -z ${2:-} ]]; then
                echo 'Usage: regenerate-python.sh [--check] [--module <Python module>]' >&2
                exit 2
            fi
            found=false
            for m in "${modules[@]}"; do
                if [[ $m == "$2" ]]; then found=true; break; fi
            done
            $found || { echo "Unknown uvicorn module: $2" >&2; exit 2; }
            module=$2; shift 2 ;;
        *) echo 'Usage: regenerate-python.sh [--check] [--module <Python module>]' >&2; exit 2 ;;
    esac
done
mkdir -p "$root/build"
scratch=$(mktemp -d "$root/build/regenerate-python.XXXXXXXX")
trap 'rm -rf -- "$scratch"' EXIT
"$cli" plan-modules io.github.kotlinmania.uvicorn "${modules[@]}" > "$scratch/layout"
selected_outputs=()
while IFS=$'\t' read -r input package output kind; do
    [[ "$kind" == source ]] || { echo "Stub emission is not supported: $input" >&2; exit 2; }
    mkdir -p "$scratch/${output%/*}"
    if [[ -z $module || $module == "$input" ]]; then
        selected_outputs+=("$input"$'\t'"$output")
    fi
done < "$scratch/layout"
(("${#selected_outputs[@]}" > 0))
"$cli" translate-batch \
    --package-prefix io.github.kotlinmania.uvicorn \
    --source-root "$source_root" \
    --external-root "click:io.github.kotlinmania.click=$root/../kmpy-click/tmp/click-8.5.1/src/click" \
    --external-root "h11:io.github.kotlinmania.h11=$root/../kmpy-h11/tmp/h11-0.16.0/h11" \
    --output-root "$scratch" \
    --provenance-prefix "$provenance_prefix" \
    "${modules[@]}"
for entry in "${selected_outputs[@]}"; do
    input=${entry%%$'\t'*}
    output=${entry#*$'\t'}
    dest="$output_root/$output"
    provenance="// $provenance_prefix$input"
    if [[ -e $dest || -L $dest ]]; then
        if [[ ! -f $dest || -L $dest ]] || [[ $(head -n 1 -- "$dest") != "$provenance" ]]; then
            echo "Refusing to replace a file without matching provenance: $dest" >&2
            exit 2
        fi
    fi
    if $check; then
        cmp "$scratch/$output" "$dest"
    else
        mkdir -p "$output_root/${output%/*}"
        mv -f -- "$scratch/$output" "$dest"
    fi
done
