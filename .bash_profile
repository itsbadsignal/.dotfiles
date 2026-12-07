[[ -f ~/.bashrc ]] && . ~/.bashrc
if [[ -z $WAYLAND_DISPLAY && $(tty) == /dev/tty1 ]]; then
  export WLR_DRM_DEVICES=/dev/dri/igpu:/dev/dri/dgpu
  export XDG_CURRENT_DESKTOP=sway MOZ_ENABLE_WAYLAND=1 QT_QPA_PLATFORM=wayland
  exec sway --unsupported-gpu
fi
