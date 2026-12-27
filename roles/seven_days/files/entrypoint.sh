#!/bin/bash
# Démarrage du serveur 7 Days to Die.
#   start  : installe le jeu s'il manque, puis lance le serveur (par défaut)
#   update : installe ou met à jour le jeu avec SteamCMD, puis quitte
set -euo pipefail

SERVER=/home/sdtd/server
CONFIG=/home/sdtd/config/serverconfig.xml
STEAMCMD=/home/sdtd/steamcmd/steamcmd.sh
APP_ID=294420   # 7 Days to Die Dedicated Server

install() {
  local args=(+force_install_dir "$SERVER" +login anonymous +app_update "$APP_ID")
  [ -n "${SDTD_BRANCH:-}" ] && args+=(-beta "$SDTD_BRANCH")
  args+=(validate +quit)
  # SteamCMD échoue parfois au 1er essai : on réessaie
  for i in 1 2 3; do
    "$STEAMCMD" "${args[@]}" && [ -x "$SERVER/7DaysToDieServer.x86_64" ] && return 0
    echo "SteamCMD a échoué (essai $i/3), nouvel essai dans 15 s..."
    sleep 15
  done
  echo "Installation du jeu impossible."
  return 1
}

case "${1:-start}" in
  update)
    install
    ;;
  start)
    [ -x "$SERVER/7DaysToDieServer.x86_64" ] || install
    if [ ! -f "$CONFIG" ]; then
      echo "Configuration manquante : importez serverconfig.xml dans le volume 7dtd-config."
      exit 1
    fi
    cd "$SERVER"
    export LD_LIBRARY_PATH=.
    exec ./7DaysToDieServer.x86_64 -logfile /dev/stdout -quit -batchmode -nographics -dedicated -configfile="$CONFIG"
    ;;
  *)
    exec "$@"
    ;;
esac
