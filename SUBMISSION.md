# StreamCask — DoraHacks Gnome Tavern Hackathon Submission Pack

> **Hackathon:** Gnome Tavern Hackathon (Gno.land) — https://dorahacks.io/hackathon/gnome-tavern  
> **Deadline:** `2026-12-18 01:00 UTC` (Winners Dec 21 · Paid Dec 23–24)  
> **Rule Compliance:** Project name **`StreamCask`** (no `"Gno"` prefix), 100% open-source MIT, genuine composable Gno pure package (`p/streammath`) + stateful realm (`r/streamcask`), `$0.00` real-money spend.

---

## Copy-Paste DoraHacks BUIDL Fields

### Project Name
`StreamCask`

### Tagline / One-Liner (<= 120 chars)
`Composable per-second ugnot payment streaming, cliff vesting & zero-dust atomic payroll protocol on Gno.land.`

### Links
- **GitHub Repository:** `https://github.com/ngominhtam1998/streamcask`
- **Live Interactive Web Companion (GitHub Pages):** `https://ngominhtam1998.github.io/streamcask/`
- **Live Onyx-1 `gnoweb` Realm URL (DEPLOYED & VERIFIED ON-CHAIN):**
  `https://onyx.testnets.gno.land/r/g1hgn99wf05pj3d6yuvmq8cpl30ph78ne8hah8m3/streamcask` (Block `1497288`, TX `RW/RLw6HvjC00XZKuK3bdHtpWeAuEJ+ns9WbygqTc/Q=`)
- **Live Onyx-1 Pure Package URL (DEPLOYED & VERIFIED ON-CHAIN):**
  `https://onyx.testnets.gno.land/p/g1hgn99wf05pj3d6yuvmq8cpl30ph78ne8hah8m3/streammath` (Block `1497286`, TX `vbS5qlyXbciBhnnGawrrH5PEVRSXM4r77uPTOYxQfKs=`)
- **Live On-Chain Lifecycle Demo Transactions (`onyx-1`):**
  - `CreateStream #1` (`1 GNOT` 1h linear payroll): Block `1497420`, TX `wclwuHlmo7oAKcvwg8M8UAS+db1n/55F7+tuOmxB3AI=`
  - `CreateStream #2` (`2 GNOT` 30d cliff + 4-step grant): Block `1497433`, TX `wTLigtDDqlccbvnptp/vVg77ITqaSsrRcqPZ6TAvhPw=`
  - `CreateStream #3` (`0.6 GNOT`): Block `1497434`, TX `Zx4pcZAWcHp6tIXGYvaGq6bvkIKmB0U6zCCYylk8lZc=`
  - `Cancel Stream #3` (atomic zero-dust split `126,000` recipient + `474,000` sender = `600,000`, `solvent: true`): Block `1497435`, TX `P3vgT1jqJq6N/5qqjpElkOd+Xa+1ezoZp8OhkF6OmyE=`

### Short Project Description (Copy-Paste Ready)
StreamCask is a composable, zero-dust native `ugnot` payment streaming and cliff-vesting payroll protocol built for Gno.land (`onyx-1`). Modeled around the tavern metaphor of tapping a cask drop-by-drop every second, StreamCask solves a core post-mainnet DAO & grant infrastructure gap on Gno.land: continuous contributor payroll, cliff-vested grants, stepped milestone tranches, and atomic prorated cancellations.

**Architecture & Technical Highlights (Gno v1.8 / Onyx-1):**
1. **Composable Pure Math Package (`p/streammath`)** — Zero-state library any Gno DAO or treasury realm can import (`gno.land/p/<ns>/streammath`) for exact 128-bit overflow-safe `MulDiv` (`math/bits`), linear/cliff/stepped `VestedAmount`, zero-dust `SplitOnCancel` (`withdrawn + payout + refund == deposit`), Unicode `RenderBar` / `RenderSparkline`, and `EscapeJSON`.
2. **Hardened Stateful Vault Realm (`r/streamcask`)** — Native `chain/banker` custody with strict Gno v1.8 security invariants:
   - Anti-phishing caller auth via `cur.Previous().Address()` (never `OriginCaller`).
   - Anti-phantom-deposit guard (`cur.Previous().IsUserCall()` + single-denom `ugnot` envelope + live vault solvency assertion `vaultBalance >= vaultLiability + deposit`).
   - Sender-only `TopUp` preventing third-party deposit/cancel refund theft.
   - Checks-Effects-Interactions before every `SendCoins` transfer.
   - O(log n) `avl.Tree` + `seqid` primary and secondary (`senderIndex`, `recipientIndex`) indexes with atomic updates on `TransferRecipient`.
   - Machine-readable JSON getters (`GetStatsJSON`, `GetStreamJSON`, `ListStreamsJSON`, `ListBySenderJSON`, `ListByRecipientJSON`) for AI agents / `gnomcp`.
   - Rich native `gnoweb` `Render(path)` routes (`/`, `:stream/<id>`, `:address/<addr>`, `:json`) with clickable `txlink` actions.
3. **31/31 Passing `gno test` Security & Invariant Suite** (`10` in `p/streammath` + `21` in `r/streamcask`) plus end-to-end `gnodev` v1.8.0-rc.1 signed-tx (`addpkg`, `CreateStream`, `Withdraw`, `TopUp`, `Cancel`), `vm/qeval`/`vm/qrender`, and `gnoweb` HTTP 200 verification.
4. **Zero-Backend Web Companion (`https://ngominhtam1998.github.io/streamcask/`)** — Queries Onyx-1 RPC directly via CORS `abci_query`, ticks accrued `ugnot` live every second with exact `BigInt` math, renders an interactive SVG vesting curve with zero-dust cancel-split scrubber, includes an Interactive Sandbox mode, and generates 1-click Adena Wallet & `gnokey maketx` transactions.

---

## Remaining 1-Minute Human Action Before Final DoraHacks Submit

> **Why not automated:** `https://faucet.onyx.testnets.gno.land` enforces **hCaptcha** (`{"error":{"message":"invalid captcha request","code":-32600}}`). Per policy, CAPTCHAs are never bypassed automatically.

### Step 1 — Drip Free `onyx-1` `ugnot` (10 seconds)
1. Open **https://faucet.gno.land** in your browser.
2. Select network **`onyx-1`**.
3. Paste deployer address: **`g1hgn99wf05pj3d6yuvmq8cpl30ph78ne8hah8m3`** (key name `streamcask_onyx`, stored locally in `D:\go\gnokey_home`, recovery backup strictly outside repo at `..\.onyx_testnet_key.txt`).
4. Complete hCaptcha and click **Drip** (~15 GNOT covers both package deployments + 3 live demo streams).

### Step 2 — Run One-Command Onyx-1 Deployment & Live Demo Txs (30 seconds)
```powershell
cd C:\Users\DELL\.gemini\antigravity\scratch\survival-30d\hackathons\streamcask
.\scripts\deploy_onyx.ps1
```
*(Key password for throwaway testnet key is `streamcask-onyx-testnet-only`.)*

This will broadcast on **`onyx-1` (`https://rpc.onyx.testnets.gno.land:443`)**:
1. `addpkg` -> `gno.land/p/g1hgn99wf05pj3d6yuvmq8cpl30ph78ne8hah8m3/streammath`
2. `addpkg` -> `gno.land/r/g1hgn99wf05pj3d6yuvmq8cpl30ph78ne8hah8m3/streamcask`
3. `CreateStream` #1 (1-hour live-ticking payroll stream, `1 GNOT`)
4. `CreateStream` #2 (30-day cliff + 4-step builder grant, `2 GNOT`)
5. `CreateStream` #3 -> `Cancel` (atomic zero-dust prorated settlement proof)

Copy the resulting Onyx-1 transaction hashes from stdout into `README.md` and `SUBMISSION.md` and push (`git commit -am "docs: add live onyx-1 tx hashes" && git push`). Once deployed, `https://ngominhtam1998.github.io/streamcask/` will automatically switch from **Interactive Sandbox** to **Live On-Chain** on reload!

### Step 3 — Demo Video Ready (`DEMO_LINK_NOTE`) & Submit on DoraHacks
- **`DEMO_LINK_NOTE` (Broadcast 90s Demo MP4 Built & Verified):**
  - **Local artifact (gitignored — do NOT commit `.mp4` binary):** `demo/streamcask_demo_90s.mp4` (`1920×1080` · `30fps` · `H.264 High yuv420p bt709` / `AAC 48kHz stereo` · `92.33s` · `28.3 MiB` · `-14.0 LUFS` / `-1.4 dBFS` true peak · `+faststart` web-ready).
  - **Segments covered:**
    1. `00:00–00:19` — Title, problem/solution & live `https://ngominhtam1998.github.io/streamcask/` (`onyx-1` live status, ticking stream rate, linear & 30d-cliff 4-step SVG cancel-split scrubbers).
    2. `00:19–00:43` — Composable architecture (`p/streammath` 128-bit `MulDiv` + `SplitOnCancel` source live on `onyx.testnets.gno.land` + `r/streamcask` `gnoweb` UI & `:json` AI-agent endpoint).
    3. `00:43–01:07` — Live Onyx-1 verification across Blocks `1497286`–`1497435` + Stream #3 atomic zero-dust cancel proof (`126,000 + 474,000 = 600,000 ugnot`, `vaultBalance == vaultLiability`, `solvent: true`).
    4. `01:07–01:32` — Gno v1.8 security invariants (`cur.Previous()`, anti-phantom-deposit guard, CEI, `O(log n)` `avl.Tree`), `gno test -v ./...` (`31/31 PASS`), and closing CTA with all live links.
  - **Embed Readiness:** Upload `demo/streamcask_demo_90s.mp4` directly to **YouTube (Unlisted or Public)** or attach directly in the **DoraHacks BUIDL** media field, then paste the hosted URL into the DoraHacks **Demo Video** link before final submit.
- Submit BUIDL at **https://dorahacks.io/hackathon/gnome-tavern** before `2026-12-18 01:00 UTC`.

---

## Verified Local Chain (`gnodev` v1.8.0-rc.1) Proof Log
- **`p/streammath` `addpkg`:** `OK!` · `26,687,486` gas · `13,851 B` storage
- **`r/streamcask` `addpkg`:** `OK!` · `80,061,378` gas · `35,487 B` storage
- **`CreateStream` (1,000,000 ugnot):** `OK!` · `8,161,781` gas · `StreamCreated` event
- **`Withdraw` (100,000 ugnot):** `OK!` · `7,533,781` gas · `StreamWithdrawn` event
- **`TopUp` (+500,000 ugnot):** `OK!` · `6,427,284` gas · `StreamToppedUp` event
- **`Cancel` (zero-dust split):** `OK!` · `8,024,240` gas · Paid `351,500` to Bob + Refunded `1,048,500` to Alice (`100,000 + 351,500 + 1,048,500 == 1,500,000 ugnot`, `vaultLiabilityUgnot == 0`, `solvent == true`)
- **`gnoweb` Routes:** `/` (`200 OK`), `:stream/1` (`200 OK`), `:address/<bob>` (`200 OK`)
- **`gno test -v ./...`:** **31/31 PASS** (`10/10` `p/streammath` + `21/21` `r/streamcask`)
