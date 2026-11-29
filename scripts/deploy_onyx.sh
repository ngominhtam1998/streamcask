#!/usr/bin/env bash
set -euo pipefail

# StreamCask — Reproducible Gno.land Onyx Testnet (onyx-1) Deploy Script
KEY_NAME="${KEY_NAME:-streamcask_onyx}"
NAMESPACE="${NAMESPACE:-g1hgn99wf05pj3d6yuvmq8cpl30ph78ne8hah8m3}"
RECIPIENT="${RECIPIENT:-g1vtl2gnrq43k2et8x3s0jr5nmguckfnl22kxere}"
REMOTE="${REMOTE:-https://rpc.onyx.testnets.gno.land:443}"
CHAIN_ID="${CHAIN_ID:-onyx-1}"
GAS_FEE="${GAS_FEE:-1000000ugnot}"
MAX_DEPOSIT="${MAX_DEPOSIT:-100000000ugnot}"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PKG_MATH="gno.land/p/${NAMESPACE}/streammath"
RLM_CASK="gno.land/r/${NAMESPACE}/streamcask"

echo "=== Deploying StreamCask to ${CHAIN_ID} (${REMOTE}) ==="

echo "[1/4] Deploying ${PKG_MATH}..."
gnokey maketx addpkg \
  --remote "${REMOTE}" \
  --chainid "${CHAIN_ID}" \
  --pkgpath "${PKG_MATH}" \
  --pkgdir "${REPO_ROOT}/p/streammath" \
  --gas-fee "${GAS_FEE}" \
  --gas-wanted 50000000 \
  --max-deposit "${MAX_DEPOSIT}" \
  --simulate=skip \
  --broadcast=true \
  "${KEY_NAME}"

echo "[2/4] Deploying ${RLM_CASK}..."
gnokey maketx addpkg \
  --remote "${REMOTE}" \
  --chainid "${CHAIN_ID}" \
  --pkgpath "${RLM_CASK}" \
  --pkgdir "${REPO_ROOT}/r/streamcask" \
  --gas-fee "${GAS_FEE}" \
  --gas-wanted 180000000 \
  --max-deposit "${MAX_DEPOSIT}" \
  --simulate=skip \
  --broadcast=true \
  "${KEY_NAME}"

NOW=$(date +%s)
echo "[3/4] Creating live 1-hour linear stream (1 GNOT)..."
gnokey maketx call \
  --remote "${REMOTE}" \
  --chainid "${CHAIN_ID}" \
  --pkgpath "${RLM_CASK}" \
  --func CreateStream \
  --args "${RECIPIENT}" \
  --args "$((NOW - 60))" \
  --args "$((NOW - 60))" \
  --args "$((NOW + 3540))" \
  --args "0" \
  --args "true" \
  --args "Live Tavern Payroll (1h Linear)" \
  --send "1000000ugnot" \
  --gas-fee "${GAS_FEE}" \
  --gas-wanted 20000000 \
  --simulate=skip \
  --broadcast=true \
  "${KEY_NAME}"

echo "[4/4] Querying live JSON state via vm/qrender..."
gnokey query --remote "${REMOTE}" --data "${RLM_CASK}:json" "vm/qrender"
echo "Done! Inspect live at: https://onyx.testnets.gno.land/r/${NAMESPACE}/streamcask"
