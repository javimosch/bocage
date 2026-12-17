#!/bin/sh
# ./build.sh          builds ./bocage
# ./build.sh --static the release binary
set -e
cd "$(dirname "$0")"
machin encode telemetry.src update.src geom.src glb.src gen.src main.src > bocage.mfl
machin build bocage.mfl -o bocage $1
