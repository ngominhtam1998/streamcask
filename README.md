# StreamCask

**Composable Per-Second `ugnot` Payment Streaming, Cliff Vesting, Stepped Milestones & Atomic Zero-Dust Payroll Protocol on Gno.land (`onyx-1`).**

[![Gno Version](https://img.shields.io/badge/Gno-v1.8.0--rc.1%20(Onyx--1)-10b981?style=flat-square)](https://onyx.testnets.gno.land)
[![Tests](https://img.shields.io/badge/gno%20test-31%2F31%20PASS-e4b449?style=flat-square)](#-test-suite--verification)
[![Live Companion](https://img.shields.io/badge/Live%20Web%20App-GitHub%20Pages-0e1b17?style=flat-square)](https://ngominhtam1998.github.io/streamcask/)
[![License](https://img.shields.io/badge/License-MIT-blue?style=flat-square)](LICENSE)

> **Live Web Companion (On-Chain Live):** https://ngominhtam1998.github.io/streamcask/  
> **Live Onyx-1 Namespace:** `g1hgn99wf05pj3d6yuvmq8cpl30ph78ne8hah8m3`  
> **Live Pure Package:** `gno.land/p/g1hgn99wf05pj3d6yuvmq8cpl30ph78ne8hah8m3/streammath` ([gnoweb](https://onyx.testnets.gno.land/p/g1hgn99wf05pj3d6yuvmq8cpl30ph78ne8hah8m3/streammath))  
> **Live Stateful Realm:** `gno.land/r/g1hgn99wf05pj3d6yuvmq8cpl30ph78ne8hah8m3/streamcask` ([gnoweb](https://onyx.testnets.gno.land/r/g1hgn99wf05pj3d6yuvmq8cpl30ph78ne8hah8m3/streamcask))  

### Verified Live `onyx-1` Deployment & On-Chain Transactions (`2026-11-29`)

| Step | Action | Block Height | Transaction Hash | Result |
|---:|---|---:|---|---|
| 1 | `addpkg` `p/.../streammath` | `1497286` | `vbS5qlyXbciBhnnGawrrH5PEVRSXM4r77uPTOYxQfKs=` | Deployed (`25.21M` gas) |
| 2 | `addpkg` `r/.../streamcask` | `1497288` | `RW/RLw6HvjC00XZKuK3bdHtpWeAuEJ+ns9WbygqTc/Q=` | Deployed (`71.35M` gas) |
| 3 | `CreateStream` #1 (`1 GNOT` 1h Linear) | `1497420` | `wclwuHlmo7oAKcvwg8M8UAS+db1n/55F7+tuOmxB3AI=` | Live Streaming (`id=1`) |
| 4 | `CreateStream` #2 (`2 GNOT` 30d Cliff + 4 Steps) | `1497433` | `wTLigtDDqlccbvnptp/vVg77ITqaSsrRcqPZ6TAvhPw=` | Cliff Locked (`id=2`) |
| 5 | `CreateStream` #3 (`0.6 GNOT` Linear) | `1497434` | `Zx4pcZAWcHp6tIXGYvaGq6bvkIKmB0U6zCCYylk8lZc=` | Created (`id=3`) |
| 6 | `Cancel` Stream #3 (Zero-Dust Prorated) | `1497435` | `P3vgT1jqJq6N/5qqjpElkOd+Xa+1ezoZp8OhkF6OmyE=` | `126,000` recipient + `474,000` sender (`0` dust, `solvent: true`) |

---

## Why StreamCask?

DAO contributor payroll, builder retention grants, and team vesting schedules need deterministic per-second disbursement without manual monthly payouts or custodial spreadsheets. **StreamCask** models each funding commitment as an immutable on-chain **cask** holding native `ugnot`, tapped drop-by-drop every second (or across discrete milestones) with mathematically guaranteed zero-dust settlement on cancellation.

Unlike monolithic single-file realms, StreamCask cleanly separates **stateless math** (`p/streammath`) from **stateful custody** (`r/streamcask`), so **any Gno DAO, treasury, or grant realm** can import `streammath` directly.

---

## Architecture

```mermaid
flowchart LR
    subgraph Pure["Pure Package (Stateless, Zero Custody)"]
        M["gno.land/p/.../streammath<br/>• 128-bit MulDiv (math/bits)<br/>• VestedAmount / WithdrawableAmount<br/>• SplitOnCancel (0-dust proof)<br/>• RenderBar / RenderSparkline / EscapeJSON"]
    end

    subgraph Realm["Stateful Vault Realm (Gno v1.8 / Onyx-1)"]
        R["gno.land/r/.../streamcask<br/>• CreateStream / Withdraw / Cancel<br/>• TopUp / TransferRecipient<br/>• avl.Tree + seqid O(log n) Indexes<br/>• chain/banker Custody + Solvency Guard<br/>• JSON Getters + Native gnoweb Render()"]
    end

    subgraph Interfaces["Zero-Backend Clients"]
        GW["Native gnoweb UI<br/>/, :stream/:id, :address/:addr, :json<br/>+ clickable txlink actions"]
        WEB["GitHub Pages Companion<br/>Direct Onyx JSON-RPC abci_query<br/>Live 1s ticker · SVG Curve · Adena + gnokey"]
        AI["AI Agents / gnomcp<br/>vm/qeval GetStatsJSON()<br/>ListStreamsJSON / ListByRecipientJSON"]
    end

    M -->|"import"| R
    R --> GW
    R -->|"CORS * ABCI RPC"| WEB
    R -->|"vm/qeval"| AI
```

---

## Composable Pure Package (`p/streammath`)

Any Gno realm can import `streammath` directly for overflow-safe linear, cliff, and stepped vesting calculations:

```go
import "gno.land/p/g1hgn99wf05pj3d6yuvmq8cpl30ph78ne8hah8m3/streammath"

// Compute exact integer vested amount (128-bit intermediate arithmetic via math/bits):
vested := streammath.VestedAmount(deposit, startUnix, cliffUnix, endUnix, steps, nowUnix)

// Atomic zero-dust cancel split (withdrawn + payout + refund == deposit ALWAYS):
recipientPayout, senderRefund := streammath.SplitOnCancel(
    deposit, withdrawn, startUnix, cliffUnix, endUnix, steps, nowUnix,
)

// Native Markdown visuals for gnoweb Render():
bar := streammath.RenderBar(vested, deposit, 20)
curve := streammath.RenderSparkline(deposit, startUnix, cliffUnix, endUnix, steps, nowUnix, 16)
```

---

## Security Invariants (Gno v1.8 / Onyx-1)

| Invariant | Implementation Detail | Verified By |
|---|---|---|
| **Anti-Phishing Caller Auth** | Strictly checks `cur.Previous().Address()` (never `OriginCaller`) on `Withdraw`, `Cancel`, `TopUp`, and `TransferRecipient`. | `TestUnauthorizedWithdrawCancelTopUpTransferRejected` |
| **Anti-Phantom `OriginSend` Deposit** | Enforces `cur.Previous().IsUserCall()` + single-denom `ugnot` envelope + live vault solvency check `banker.NewReadonlyBanker().GetCoin(cur.Address(), "ugnot") >= vaultLiability + amount`. | `TestAntiPhishingCodeRealmOriginSendRejected` |
| **Zero-Dust Cancel Conservation** | `SplitOnCancel` guarantees exact integer identity `withdrawn + recipientPayout + senderRefund == deposit` across prime deposits, prime durations, partial withdrawals, and stepped modes. | `TestSplitOnCancel_ZeroDustConservation`, `TestCancelAtomicProratedZeroDust` |
| **128-Bit Overflow Protection** | Uses `math/bits.Mul64` + `bits.Div64` inside `MulDiv(a, b, d)` — zero `int64` wraparound even at `deposit == math.MaxInt64`. | `TestMulDiv_MaxInt64OverflowSafe` |
| **Sender-Only `TopUp` Guard** | Only `stream.Sender` may top up an active uncompleted stream, closing the third-party donation -> sender-cancel refund theft vector. | `TestUnauthorizedWithdrawCancelTopUpTransferRejected`, `TestTopUpAccountingAndSolvency` |
| **Checks-Effects-Interactions** | All stream state, `vaultLiability`, and `activeStreams` updates commit **before** `banker.NewBanker(banker.BankerTypeRealmSend, cur).SendCoins(...)`. | `TestMultiStreamConcurrentAccountingInvariant` |
| **Atomic Index Consistency** | `TransferRecipient` removes the old `<recipient>/<seqid>` key and inserts the new key in the same transaction; `avl.Tree` range bounds (`addr+"/"` .. `addr+"0"`) guarantee O(log n + k) queries. | `TestTransferRecipientAndSecondaryIndexUpdate` |

---

## On-Chain API Reference (`r/streamcask`)

### Mutating Crossing Functions (`cur realm`)
- `CreateStream(cur realm, recipient address, startTime, cliffTime, endTime, steps int64, cancelable bool, title string) uint64` — Locks sent `-send <amt>ugnot` into a new stream cask; emits `StreamCreated`. Pass `cliffTime == 0` for no cliff; `steps <= 1` for continuous per-second linear, `steps >= 2` for equal milestone tranches.
- `Withdraw(cur realm, streamID uint64, amount int64) int64` — Recipient withdraws `amount` `ugnot` (or full withdrawable balance when `amount == 0`); emits `StreamWithdrawn`.
- `Cancel(cur realm, streamID uint64) (recipientPayout, senderRefund int64)` — Sender atomically terminates a cancelable stream, paying vested remainder to recipient and refunding exact unvested remainder to sender; emits `StreamCanceled`.
- `TopUp(cur realm, streamID uint64) int64` — Sender adds `-send <amt>ugnot` to an active, uncompleted stream; emits `StreamToppedUp`.
- `TransferRecipient(cur realm, streamID uint64, newRecipient address)` — Current recipient delegates payout rights and atomically updates `recipientIndex`; emits `RecipientTransferred`.

### Read-Only Getters (`vm/qeval` & `gnomcp` Ready)
- `VestedOf(streamID uint64) int64` · `WithdrawableOf(streamID uint64) int64`
- `TotalStreams() uint64` · `ActiveStreams() uint64` · `TotalVolumeUgnot() int64` · `VaultLiabilityUgnot() int64`
- `GetStreamJSON(streamID uint64) string` · `GetStatsJSON() string`
- `ListStreamsJSON(offset, limit int) string` · `ListBySenderJSON(sender string, offset, limit int) string` · `ListByRecipientJSON(recipient string, offset, limit int) string`

### Native `gnoweb` Routes (`Render(path string)`)
- `""` — Overview dashboard (Vault TVL, solvency badge, recent streams with Unicode progress bars, `txlink` Create CTA)
- `"stream/<id>"` — Stream detail card with Unicode progress bar, ASCII vesting sparkline, full accounting table, and `txlink` buttons (`Withdraw`, `TopUp`, `TransferRecipient`, `Cancel`)
- `"address/<bech32>"` — Incoming (claimable) & outgoing portfolio powered by O(log n) AVL secondary indexes
- `"json"` — Single-call raw JSON snapshot `{"stats":...,"streams":[...]}`

---

## Test Suite & Verification

### 1. Unit & Security Invariant Tests (`31 / 31 PASS`)

Run locally with Gno `v1.8.0-rc.1`:

```bash
gno test -v ./...
```

```text
=== p/streammath (10/10 PASS) ===
PASS TestValidateSchedule
PASS TestVestedAmount_LinearAndCliffBoundaries
PASS TestVestedAmount_SteppedMilestones
PASS TestSplitOnCancel_ZeroDustConservation
PASS TestMulDiv_MaxInt64OverflowSafe
PASS TestRenderingAndFormattingHelpers
PASS TestVestedAmount_CliffPlusSteppedCombination
PASS TestVestedAmount_MonotonicityInvariant
PASS TestWithdrawableAmount_ExactAndClamped
PASS TestMulDiv_BoundaryIdentities
ok   ./p/streammath

=== r/streamcask (21/21 PASS) ===
PASS TestCreateAndLinearWithdrawFullLifecycle
PASS TestCliffExactBoundaries
PASS TestSteppedMilestoneVesting
PASS TestCancelAtomicProratedZeroDust
PASS TestCancelBeforeCliffRefundsFullDeposit
PASS TestNonCancelableStreamRejectsCancel
PASS TestDoubleCancelAndWithdrawAfterCancelRejected
PASS TestUnauthorizedWithdrawCancelTopUpTransferRejected
PASS TestAntiPhishingCodeRealmOriginSendRejected
PASS TestInvalidDepositsAndParamsRejected
PASS TestTopUpAccountingAndSolvency
PASS TestTransferRecipientAndSecondaryIndexUpdate
PASS TestWithdrawBoundsAndOverdrawRejected
PASS TestJSONGettersAndPagination
PASS TestRenderAllRoutes
PASS TestCancelAfterFullVestingSettles100PercentToRecipient
PASS TestMissingStreamPanicsCleanly
PASS TestMultiStreamConcurrentAccountingInvariant
PASS TestTransferRecipientInvalidTargetsRejected
PASS TestTopUpOnCanceledStreamRejected
PASS TestFutureStartStreamStatusAndPreStartWithdraw
ok   ./r/streamcask
```

### 2. Full End-to-End Gno v1.8.0-rc.1 Chain Lifecycle Verification (`gnodev` + `gnokey` + `gnoweb`)

Verified end-to-end against a real local Gno `v1.8.0-rc.1` node with real signed `gnokey` transactions:

| Step | Action | Measured Gas / Storage | On-Chain Verified Result |
|---:|---|---|---|
| 1 | `gnokey maketx addpkg` (`p/streammath`) | `26,687,486` gas · `13,851 B` | `OK!` Deployed pure package |
| 2 | `gnokey maketx addpkg` (`r/streamcask`) | `80,061,378` gas · `35,487 B` | `OK!` Deployed stateful realm |
| 3 | `CreateStream` (`1,000,000 ugnot`, 1000s linear) | `8,161,781` gas · `4,718 B` | Returned `(1 uint64)`, emitted `StreamCreated` |
| 4 | `Withdraw` by Bob (`100,000 ugnot`) | `7,533,781` gas · `25 B` | Returned `(100000 int64)`, emitted `StreamWithdrawn` |
| 5 | `TopUp` by Alice (`+500,000 ugnot`) | `6,427,284` gas | Returned `(1500000 int64)`, emitted `StreamToppedUp` |
| 6 | `Cancel` by Alice (atomic prorated split) | `8,024,240` gas · `5 B` | Paid `351,500` to Bob + refunded `1,048,500` to Alice (`100,000 + 351,500 + 1,048,500 == 1,500,000` **0 dust**, `vaultLiabilityUgnot: 0`, `solvent: true`) |
| 7 | `vm/qrender :json` & `vm/qeval GetStatsJSON()` | Query | Exact valid JSON snapshot |
| 8 | `gnoweb` HTTP Rendering | `/`, `:stream/1`, `:address/<bob>` | `HTTP 200 OK` on all 3 routes |

---

## Deploying to Onyx Testnet (`onyx-1`)

> Note: The official Onyx-1 faucet (`https://faucet.gno.land` / `https://faucet.onyx.testnets.gno.land`) is protected by hCaptcha, so testnet funding requires a quick one-time human faucet drip before running the automated deploy script.

1. **Fund your deployer address once (free, `$0.00`, no mainnet balance required):**
   - Visit https://faucet.gno.land, select **`onyx-1`**, paste `g1hgn99wf05pj3d6yuvmq8cpl30ph78ne8hah8m3` (or your own `gnokey` address), complete hCaptcha, and drip `ugnot` (~15 GNOT covers both deployments + all 3 demo streams).
2. **Deploy & seed 3 live demo transactions with one command:**
   - **Windows PowerShell:**
     ```powershell
     .\scripts\deploy_onyx.ps1
     ```
   - **macOS / Linux:**
     ```bash
     ./scripts/deploy_onyx.sh
     ```
3. **Inspect Live:**
   - Native `gnoweb`: `https://onyx.testnets.gno.land/r/g1hgn99wf05pj3d6yuvmq8cpl30ph78ne8hah8m3/streamcask`
   - Live Companion App (auto-detects live Onyx-1 deployment via CORS `abci_query`): https://ngominhtam1998.github.io/streamcask/

---

## Repository Structure

```text
streamcask/
├── gnowork.toml                  # Gno v1.8 workspace root (resolves p/streammath offline)
├── p/streammath/
│   ├── gnomod.toml               # module = "gno.land/p/<ns>/streammath"
│   ├── streammath.gno            # 128-bit MulDiv, VestedAmount, SplitOnCancel, RenderBar, RenderSparkline, EscapeJSON
│   └── streammath_test.gno       # 10 math, boundary, overflow, monotonicity & conservation tests
├── r/streamcask/
│   ├── gnomod.toml               # module = "gno.land/r/<ns>/streamcask"
│   ├── types.gno                 # Stream struct, live status/vesting methods, RFC-8259 JSON serializer
│   ├── streamcask.gno            # CreateStream, Withdraw, Cancel, TopUp, TransferRecipient, AVL indexes, JSON getters
│   ├── render.gno                # Native gnoweb Render(): home, :stream/<id>, :address/<addr>, :json, txlink actions
│   └── streamcask_test.gno       # 21 crossing, banker, anti-phishing, solvency, invariant & render tests
├── web/
│   └── index.html                # Zero-backend Onyx-1 RPC companion + Interactive Sandbox + SVG curve + Adena/gnokey builder
├── scripts/
│   ├── deploy_onyx.ps1           # Reproducible Windows PowerShell Onyx-1 deploy + demo tx runner
│   └── deploy_onyx.sh            # Reproducible Bash Onyx-1 deploy + demo tx runner
├── SUBMISSION.md                 # DoraHacks copy-paste submission pack
└── README.md
```
