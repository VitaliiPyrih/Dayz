#!/bin/bash
set -e

mkdir -p /home/steam/dayz /home/steam/Steam
chown -R steam:steam /home/steam/dayz /home/steam/Steam

# Приводимо до нижнього регістру, щоб працювали True / TRUE / true
UPDATE_ON_START="${UPDATE_ON_START:-true}"
UPDATE_ON_START="${UPDATE_ON_START,,}"

if [ "$UPDATE_ON_START" = "true" ]; then
  if [ -z "$STEAM_USER" ]; then
    echo "[entrypoint] ПОМИЛКА: STEAM_USER не заданий в .env"
    exit 1
  fi
  echo "[entrypoint] Оновлення сервера через SteamCMD..."
  gosu steam /home/steam/steamcmd/steamcmd.sh \
    +force_install_dir /home/steam/dayz \
    +login "$STEAM_USER" \
    +app_update 223350 validate \
    +quit
else
  echo "[entrypoint] UPDATE_ON_START=false, пропускаю підключення до Steam."
fi

if [ ! -x /home/steam/dayz/DayZServer ]; then
  echo "[entrypoint] ПОМИЛКА: DayZServer не знайдено. Запустіть один раз з UPDATE_ON_START=true."
  exit 1
fi

cd /home/steam/dayz

ARGS=(-config=serverDZ.cfg -port=2302 -profiles=profiles -BEpath=battleye -dologs -adminlog -netlog -freezecheck)
[ -n "$MODS" ] && ARGS+=("-mod=$MODS")

exec gosu steam ./DayZServer "${ARGS[@]}"