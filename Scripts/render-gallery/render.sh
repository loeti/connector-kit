#!/bin/bash
# Renders the README's gallery image from the Gallery preview:
#
#   swift run Previews --model "Previews/Gallery"
#   Scripts/render-gallery/render.sh [Models/Previews/Gallery.3mf] [Images/kit.png] [width] [samples]
#
# Uses the Blender in $BLENDER if set, otherwise Blender 4.2 in a Docker container (linux/amd64,
# downloaded once into the volume "blender-cache").
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
source=$(realpath "${1:-$root/Models/Previews/Gallery.3mf}")
output=$(realpath -m "${2:-$root/Images/kit.png}")
width=${3:-1600}
samples=${4:-96}

if [ -n "${BLENDER:-}" ]; then
    "$BLENDER" -b --factory-startup --python "$here/render_gallery.py" -- "$source" "$output" "$width" "$samples"
    exit
fi

blender_url=https://download.blender.org/release/Blender4.2/blender-4.2.3-linux-x64.tar.xz
docker run --rm --platform linux/amd64 \
    -v blender-cache:/opt \
    -v "$here:$here:ro" -v "$(dirname "$source"):$(dirname "$source"):ro" -v "$(dirname "$output"):$(dirname "$output")" \
    debian:bookworm-slim bash -c "
        set -e
        apt-get update -qq >/dev/null
        apt-get install -y -qq curl xz-utils libxi6 libxxf86vm1 libxfixes3 libxrender1 libgl1 libxkbcommon0 libsm6 libice6 libegl1 >/dev/null 2>&1
        if [ ! -x /opt/blender/blender ]; then
            mkdir -p /opt/blender
            curl -fsSL '$blender_url' | tar -xJ -C /opt/blender --strip-components=1
        fi
        /opt/blender/blender -b --factory-startup --python '$here/render_gallery.py' -- '$source' '$output' '$width' '$samples' 2>&1 \
            | grep -E 'Error|Traceback|Rendered|line [0-9]'
    "
