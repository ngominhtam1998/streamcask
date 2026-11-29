<#
.SYNOPSIS
  Deploys StreamCask (p/streammath + r/streamcask) to Gno.land Onyx Testnet (onyx-1)
  and runs 3 verifiable on-chain lifecycle demo transactions (CreateStream, Withdraw, Cancel).

.EXAMPLE
  .\scripts\deploy_onyx.ps1 -KeyName streamcask_onyx -RecipientAddr g1vtl2gnrq43k2et8x3s0jr5nmguckfnl22kxere
#>
param(
  [string]$KeyName = "streamcask_onyx",
  [string]$BobKeyName = "streamcask_bob",
  [string]$Namespace = "g1hgn99wf05pj3d6yuvmq8cpl30ph78ne8hah8m3",
  [string]$RecipientAddr = "g1vtl2gnrq43k2et8x3s0jr5nmguckfnl22kxere",
  [string]$Remote = "https://rpc.onyx.testnets.gno.land:443",
  [string]$ChainId = "onyx-1",
  [string]$GnokeyBin = "D:\go\bin\gnokey.exe",
  [string]$GnokeyHome = "D:\go\gnokey_home",
  [string]$GasFee = "1000000ugnot",
  [string]$MaxDeposit = "100000000ugnot",
  [switch]$SkipDemoTxs
)

$ErrorActionPreference = "Stop"
$RepoRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
$PkgMathPath = "gno.land/p/$Namespace/streammath"
$RealmPath   = "gno.land/r/$Namespace/streamcask"

Write-Host "=== StreamCask Onyx Deployment ===" -ForegroundColor Cyan
Write-Host "Remote   : $Remote (chainid=$ChainId)"
Write-Host "Key      : $KeyName (home=$GnokeyHome)"
Write-Host "Math Pkg : $PkgMathPath"
Write-Host "Realm    : $RealmPath"

# 0. Verify deployer balance before broadcasting
Write-Host "`n[0/5] Checking deployer balance on $ChainId..." -ForegroundColor Yellow
$balOut = & $GnokeyBin query --remote $Remote "bank/balances/$Namespace" 2>&1 | Out-String
Write-Host $balOut
if ($balOut -notmatch "ugnot") {
  Write-Host @"
ERROR: Deployer address $Namespace has 0 ugnot on $ChainId.
Fund this address once (free, no mainnet balance required) via the official Gno Faucet Hub:
  https://faucet.gno.land   (select onyx-1 -> paste $Namespace -> complete hCaptcha -> Drip)
Then re-run this script!
"@ -ForegroundColor Red
  exit 1
}

# 1. Deploy pure package p/<ns>/streammath (~26.7M gas, ~1.39 GNOT storage deposit)
Write-Host "`n[1/5] Deploying $PkgMathPath..." -ForegroundColor Yellow
& $GnokeyBin maketx addpkg `
  --home $GnokeyHome `
  --remote $Remote `
  --chainid $ChainId `
  --pkgpath $PkgMathPath `
  --pkgdir (Join-Path $RepoRoot "p\streammath") `
  --gas-fee $GasFee `
  --gas-wanted 50000000 `
  --max-deposit $MaxDeposit `
  --simulate=skip `
  --broadcast=true `
  $KeyName

# 2. Deploy stateful realm r/<ns>/streamcask (~80.1M gas, ~3.55 GNOT storage deposit)
Write-Host "`n[2/5] Deploying $RealmPath..." -ForegroundColor Yellow
& $GnokeyBin maketx addpkg `
  --home $GnokeyHome `
  --remote $Remote `
  --chainid $ChainId `
  --pkgpath $RealmPath `
  --pkgdir (Join-Path $RepoRoot "r\streamcask") `
  --gas-fee $GasFee `
  --gas-wanted 180000000 `
  --max-deposit $MaxDeposit `
  --simulate=skip `
  --broadcast=true `
  $KeyName

if ($SkipDemoTxs) {
  Write-Host "`nDeployment complete (--SkipDemoTxs set)." -ForegroundColor Green
  exit 0
}

$now = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()

# 3. Live Demo Tx #1: 1-hour continuous live-ticking payroll stream (1 GNOT)
Write-Host "`n[3/5] Tx #1: CreateStream (1h linear demo stream, 1 GNOT)..." -ForegroundColor Yellow
$start1 = $now - 60
$end1   = $now + 3540
& $GnokeyBin maketx call `
  --home $GnokeyHome `
  --remote $Remote `
  --chainid $ChainId `
  --pkgpath $RealmPath `
  --func CreateStream `
  --args $RecipientAddr `
  --args "$start1" `
  --args "$start1" `
  --args "$end1" `
  --args "0" `
  --args "true" `
  --args "Live Tavern Payroll (1h Linear)" `
  --send "1000000ugnot" `
  --gas-fee $GasFee `
  --gas-wanted 20000000 `
  --simulate=skip `
  --broadcast=true `
  $KeyName

# 4. Live Demo Tx #2: 30-day Cliff + Stepped Contributor Grant (2 GNOT, 4 steps)
Write-Host "`n[4/5] Tx #2: CreateStream (30d cliff+stepped contributor grant, 2 GNOT)..." -ForegroundColor Yellow
$start2 = $now
$cliff2 = $now + 604800   # 7-day cliff
$end2   = $now + 2592000  # 30-day end
& $GnokeyBin maketx call `
  --home $GnokeyHome `
  --remote $Remote `
  --chainid $ChainId `
  --pkgpath $RealmPath `
  --func CreateStream `
  --args $RecipientAddr `
  --args "$start2" `
  --args "$cliff2" `
  --args "$end2" `
  --args "4" `
  --args "true" `
  --args "Gno Builder Grant (30d Cliff + 4 Steps)" `
  --send "2000000ugnot" `
  --gas-fee $GasFee `
  --gas-wanted 20000000 `
  --simulate=skip `
  --broadcast=true `
  $KeyName

# 5. Live Demo Tx #3: Short stream -> Atomic Prorated Cancel (pays vested to recipient + refunds unvested to sender)
Write-Host "`n[5/5] Tx #3: CreateStream -> Atomic Prorated Cancel..." -ForegroundColor Yellow
$start3 = $now - 120
$end3   = $now + 480
& $GnokeyBin maketx call `
  --home $GnokeyHome `
  --remote $Remote `
  --chainid $ChainId `
  --pkgpath $RealmPath `
  --func CreateStream `
  --args $RecipientAddr `
  --args "$start3" `
  --args "$start3" `
  --args "$end3" `
  --args "0" `
  --args "true" `
  --args "Prorated Cancel Verification Cask" `
  --send "600000ugnot" `
  --gas-fee $GasFee `
  --gas-wanted 20000000 `
  --simulate=skip `
  --broadcast=true `
  $KeyName

Write-Host "Executing atomic prorated Cancel on Stream #3..." -ForegroundColor Yellow
& $GnokeyBin maketx call `
  --home $GnokeyHome `
  --remote $Remote `
  --chainid $ChainId `
  --pkgpath $RealmPath `
  --func Cancel `
  --args "3" `
  --gas-fee $GasFee `
  --gas-wanted 20000000 `
  --simulate=skip `
  --broadcast=true `
  $KeyName

Write-Host "`n=== Live Query Verification ===" -ForegroundColor Green
& $GnokeyBin query --remote $Remote --data "$RealmPath:json" "vm/qrender"
Write-Host "`nLive gnoweb URL: https://onyx.testnets.gno.land/r/$Namespace/streamcask" -ForegroundColor Cyan
