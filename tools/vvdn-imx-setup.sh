#!/bin/bash
#
# VVDN i.MX SOM BSP setup and build
#
# Source it from the top of the repo workspace:
#
#   . ./vvdn-imx-setup.sh
#
# It asks for the VVDN SOM model and the image, sets up the build
# directory with the NXP i.MX BSP setup script, adds the meta-vvdn-imx
# layer and starts the build.
#
# To add a new SOM model, add one line to VVDN_MODELS below.

# ------------------------------------------------------------------
# Supported VVDN SOM models:  "<MACHINE>|<description>"
# ------------------------------------------------------------------
VVDN_MODELS=(
    "imx95-vvdn-som|VVDN i.MX95 SMARC SOM, 8 GB LPDDR5"
)

# Images offered to the user:  "<image recipe>|<description>"
# The first entry is the default.
VVDN_IMAGES=(
    "core-image-minimal|Minimal console image"
    "imx-image-core|Core image: basic graphics"
    "imx-image-multimedia|Multimedia image: graphics and multimedia, no Qt6"
    "imx-image-full|Full image: graphics, multimedia, Qt6, machine learning"
)

VVDN_DISTRO="${DISTRO:-fsl-imx-xwayland}"
VVDN_LAYER="meta-vvdn-imx"

# ------------------------------------------------------------------
# Must be sourced from bash
# ------------------------------------------------------------------
if [ -z "${BASH_VERSION:-}" ]; then
    echo "ERROR: run with bash:  . ./vvdn-imx-setup.sh"
    return 1 2>/dev/null || exit 1
fi
if ! (return 0 2>/dev/null); then
    echo "ERROR: this script must be sourced:  . ./$(basename "$0")"
    exit 1
fi

_vvdn_main() {
    local root i n choice model desc image build_dir
    root="$PWD"

    if [ ! -f "$root/setup-environment" ] || \
       [ ! -f "$root/sources/meta-imx/tools/imx-setup-release.sh" ] || \
       [ ! -d "$root/sources/$VVDN_LAYER" ]; then
        echo "ERROR: run this script from the top of the BSP workspace"
        echo "       (the directory that contains setup-environment and sources/)."
        return 1
    fi

    echo
    echo "=================================================="
    echo "         VVDN i.MX SOM BSP setup and build"
    echo "=================================================="

    # ---- SOM model ----
    echo
    echo "Select the VVDN SOM model:"
    n=${#VVDN_MODELS[@]}
    for ((i = 0; i < n; i++)); do
        printf '  %d) %s  (%s)\n' $((i + 1)) "${VVDN_MODELS[i]#*|}" "${VVDN_MODELS[i]%%|*}"
    done
    while true; do
        read -r -p "SOM model [1-$n]: " choice || return 1
        if [[ "$choice" =~ ^[0-9]+$ ]] && [ "$choice" -ge 1 ] && [ "$choice" -le "$n" ]; then
            break
        fi
        echo "Invalid selection, try again."
    done
    model="${VVDN_MODELS[choice - 1]%%|*}"
    desc="${VVDN_MODELS[choice - 1]#*|}"

    # ---- image ----
    echo
    echo "Select the image to build:"
    n=${#VVDN_IMAGES[@]}
    for ((i = 0; i < n; i++)); do
        printf '  %d) %-22s %s\n' $((i + 1)) "${VVDN_IMAGES[i]%%|*}" "${VVDN_IMAGES[i]#*|}"
    done
    while true; do
        read -r -p "Image [1-$n, Enter = 1]: " choice || return 1
        choice="${choice:-1}"
        if [[ "$choice" =~ ^[0-9]+$ ]] && [ "$choice" -ge 1 ] && [ "$choice" -le "$n" ]; then
            break
        fi
        echo "Invalid selection, try again."
    done
    image="${VVDN_IMAGES[choice - 1]%%|*}"

    build_dir="build-$model"

    echo
    echo "SOM model : $desc"
    echo "MACHINE   : $model"
    echo "DISTRO    : $VVDN_DISTRO"
    echo "Image     : $image"
    echo "Build dir : $root/$build_dir"
    echo

    # ---- build directory ----
    if [ -f "$root/$build_dir/conf/local.conf" ]; then
        # Existing build directory: only set up the environment again
        . "$root/setup-environment" "$build_dir" || return 1
    else
        # New build directory: NXP setup (asks to accept the NXP EULA)
        MACHINE="$model" DISTRO="$VVDN_DISTRO" \
            . "$root/sources/meta-imx/tools/imx-setup-release.sh" -b "$build_dir" || return 1
    fi

    # ---- VVDN layer ----
    if ! grep -q "sources/$VVDN_LAYER" conf/bblayers.conf; then
        echo "BBLAYERS += \"\${BSPDIR}/sources/$VVDN_LAYER\"" >> conf/bblayers.conf
    fi

    # ---- build ----
    echo
    read -r -p "Start building $image for $model now? [Y/n]: " choice || return 1
    case "$choice" in
        n|N|no|NO|No)
            echo
            echo "Build not started. To build later, from $PWD run:"
            echo "  bitbake $image"
            return 0
            ;;
    esac

    bitbake "$image" || return 1

    echo
    echo "Build finished. Images are in:"
    echo "  $PWD/tmp/deploy/images/$model/"
}

_vvdn_main
VVDN_RC=$?
unset -f _vvdn_main
unset VVDN_MODELS VVDN_IMAGES VVDN_DISTRO VVDN_LAYER
return $VVDN_RC
