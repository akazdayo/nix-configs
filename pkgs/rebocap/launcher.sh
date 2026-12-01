set -eu

# The upstream client keeps its settings, logs and recordings under its app root.
app="@app@"
runtime="${XDG_DATA_HOME:-$HOME/.local/share}/rebocap"
mkdir -p "$runtime/data/anim_data" "$runtime/data/rebo3d" "$runtime/data/rebo3d_linux/bin"

link_asset() {
    if [ ! -e "$2" ] || [ -L "$2" ]; then
        ln -sfnT "$1" "$2"
    fi
}

link_asset "$app/resource" "$runtime/resource"
for asset in "$app"/data/*; do
    case "${asset##*/}" in
        anim_data|rebo3d|rebo3d_linux) continue ;;
    esac
    link_asset "$asset" "$runtime/data/${asset##*/}"
done
for sample in "$app"/data/anim_data/*; do
    link_asset "$sample" "$runtime/data/anim_data/${sample##*/}"
done

renderer="$app/data/rebo3d_linux/bin"
for name in Rebocap3D Media resources rebocap.png; do
    link_asset "$renderer/$name" "$runtime/data/rebo3d_linux/bin/$name"
done

export REBOCAP_APP_ROOT="$runtime"
export REBOCAP_NO_DESKTOP_INTEGRATION=1
export QT_PLUGIN_PATH="$app/PySide6/qt-plugins"
export REBOCAP_SYSTEM_LD_LIBRARY_PATH="@libgl@/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export LD_LIBRARY_PATH="@libusb@/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

exec "$app/rebocap_ui" "$@"
