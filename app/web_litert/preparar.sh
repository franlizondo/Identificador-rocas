#!/bin/sh
# Prepara los archivos de LiteRT.js para la versión web de la app:
#   1. Instala LiteRT.js y esbuild (versiones fijas, ver package.json).
#   2. Empaqueta puente.js en un solo archivo: ../web/litert/puente.js
#   3. Copia los motores WebAssembly que usa LiteRT.js a ../web/litert/
#      (solo las dos versiones que podemos usar: la normal y la "compat" para Safari).
# Estos archivos NO se guardan en el repositorio (pesan unos 22 MB): se generan al compilar.
set -e
cd "$(dirname "$0")"
npm ci --no-audit --no-fund
mkdir -p ../web/litert
npx esbuild puente.js --bundle --format=iife --minify --target=es2020 --outfile=../web/litert/puente.js
for f in litert_wasm_internal litert_wasm_compat_internal; do
  cp "node_modules/@litertjs/core/wasm/$f.js" "node_modules/@litertjs/core/wasm/$f.wasm" ../web/litert/
done
echo "LiteRT.js listo en web/litert/"
