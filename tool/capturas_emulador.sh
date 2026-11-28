#!/usr/bin/env bash
# Ejecuta los integration tests en el emulador y hace una captura real
# (adb exec-out screencap) cada vez que un test imprime «CAPTURA:<nombre>».
#
# Uso: tool/capturas_emulador.sh <carpeta_salida> <sufijo> [test]
#   tool/capturas_emulador.sh docs/semana5/capturas_emulador 100
#   tool/capturas_emulador.sh docs/semana5/capturas_emulador 200 integration_test/r2_test.dart
set -euo pipefail
salida="$1"; sufijo="$2"
# Por defecto, los tres recorridos (PR06 y PR14 se ejecutan aparte, con el texto normal).
objetivos=("${@:3}"); [ ${#objetivos[@]} -eq 0 ] && objetivos=(integration_test/r1_test.dart integration_test/r2_test.dart integration_test/r3_test.dart)
adb="${ANDROID_HOME:-$HOME/Library/Android/sdk}/platform-tools/adb"
mkdir -p "$salida"
flutter test "${objetivos[@]}" -d emulator-5554 --dart-define=CAPTURAS=true --reporter expanded 2>&1 |
  while IFS= read -r linea; do
    printf '%s\n' "$linea"
    if [[ "$linea" =~ CAPTURA:([A-Za-z0-9_]+) ]]; then
      nombre="${BASH_REMATCH[1]}"
      sleep 1 # deja terminar el último frame
      "$adb" exec-out screencap -p > "$salida/emulador_${nombre}_${sufijo}.png"
      printf '  -> %s\n' "$salida/emulador_${nombre}_${sufijo}.png"
    fi
  done
