#!/bin/bash
set -e

NAMESPACE="FeedToNotion"
BASENAME="feed2notion"

BUILD_DIR="build"
# esbuild でビルドされた結果(定義は "esbuild.config.mjs" でされている).
OUT_MAIN="${BUILD_DIR}/main.js"
# 上記ファイルに結合して Apps Scpirt で参照できるようにするファイル.
SRC_INDEX="src/index.js"

# Apps Scipt へ push する用.
# iife 形式でビルドする(Apps Scriptからは参照できない状態).
# LICENSE の情報をまとめる.
node esbuild.config.mjs
tsc --emitDeclarationOnly --declaration --project ./tsconfig.build.json
# App Script で参照できるようにするファイルと結合.
cat "${SRC_INDEX}" "${OUT_MAIN}" >"${BUILD_DIR}/${BASENAME}.js"

# Assets に含める LICENSE ファイルをコピー.
cp LICENSE "${BUILD_DIR}/LICENSE.txt"

# 型定義を良くない方法で namespace にまとめる.
# index.d.ts へ移動.
cat <(echo "declare namespace ${NAMESPACE} {") "${BUILD_DIR}/src/${BASENAME}.d.ts" <(echo "}") |
    sed -e 's/^\(export declare \|export \)//' >"index.d.ts"
rm "${BUILD_DIR}/src/${BASENAME}.d.ts"

# 作業用ファイルなどを削除.
rm -rf "${OUT_MAIN}" "${BUILD_DIR}/src" "${BUILD_DIR}/test" "${BUILD_DIR}/src/main.js.map"
