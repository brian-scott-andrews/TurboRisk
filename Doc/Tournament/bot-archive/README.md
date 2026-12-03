# Bot archive

Development and historical versions of selected computer players, kept for
reference and benchmarking. The source snapshots in this folder are not loaded
by the game; benchmark aliases are separately bundled under `players\`.
`challenger.trp` is the separately bundled pre-stalemate Doomstack baseline,
copied from `doomstack-before-opt.trp`. To test other old versions, copy them
into `players\` under a different file name.

Except for the CounterVexer attribution update noted below, historical snapshots
retain their original headers unchanged, including old names
and descriptions that may not distinguish strategy inspiration from code
adaptation. For Doomstack and its Challenger baseline, the Brainless IV and
Vexer references credit strategy concepts, not copied source code. Actuary's
Doomstack reference likewise credits stack and consolidation ideas. The tables
below and the Brainless version notes identify the actual variant; a snapshot
named `current` means current when archived, not necessarily today's player.
See the bundled scripts and the help's TRP Bot Strategies topic for clarified
current descriptions. Other historical snapshots are left intact to preserve
hashes and benchmark provenance.

## Actuary (exact dice-odds bot, 2026-10-23)

| File | Change from previous | 2p score vs top 6* | Notes |
|---|---|---|---|
| actuary-v0-smoke.trp | First version | - | Smoke test: 2/4 duels won |
| actuary-v1-base.trp | v0 with simplified staging placement | 42.3% (175 g) | Also 48.5% vs top 10 (198 g, run v1_2p) |
| actuary-v1-aggr.trp | Duel attrition weight 0.15 -> 0.05 | 49.4% (178 g) | |
| actuary-v1-cons.trp | Duel attrition weight 0.15 -> 0.30 | 44.3% (176 g) | |
| actuary-v1-cont.trp | Continent targeting in all <=4-player games | 51.7% (176 g) | |
| actuary-v1-p65.trp | Minimum win probability 0.50 -> 0.65 | 45.8% (177 g) | |
| actuary-v2-base2.trp | aggr + cont combined | 57.9% (235 g) | 45% vs Vexer (100 g, seed 5000) |
| actuary-v2-guard-noop.trp | Intended guard edit failed to apply; identical to base2 | 55.9% (236 g) | Shows run-to-run noise of ~2 points |
| actuary-v2-guard.trp | base2 + rear guard when occupying next to enemy stacks | - | 47% vs Vexer (100 g, seed 5000) |
| actuary-v2-stop.trp | base2 + duel stack bonus only when stack >= 6 | 56.4% (236 g) | |
| actuary-current.trp | = base2; released as `players\actuary.trp` | 83.1% vs all 53 bots (1056 g) | Run full2p_v2 |
| actuary-v3-giant.trp | base2 + normal approximation for battles over 20 defenders, enemy losses counted in expected value | 53.0% (236 g) | Fewer limited multiplayer games but fewer wins; not adopted |

\* Top 6 = vexer, finisher, doomstack, brainless V, frank+, brainless_iv;
alternating seats; TRSimCLI time limit 120 s.

## Doomstack (2026-10-14)

| File | Notes |
|---|---|
| doomstack-v0.trp .. doomstack-v3.trp | Iterations on the brainless_iv-style concentrated stack |
| doomstack-before-opt.trp | Version before the small-game optimisation pass |
| doomstack-current.trp | Version merged in PR #41; identical to before-opt. Baseline for v4 |
| doomstack-v4-stalemate.trp | Stalemate breaker test: Factor 1 vs players with 30+ armies on <=2 territories, allowed without cards. 8p (51 opps x2, seed 9008): 51 wins/16 limited vs baseline 43/37. 2p vs 8 strong bots x60: 227 vs 228 wins |
| doomstack-v4-release.trp | v4 with release header and description; released as `players\doomstack.trp` |

In `bot-matrix.html`, historical results from `doomstack-current.trp` before
the v4 stalemate breaker was introduced are attributed to `challenger`; the
name `doomstack` is reserved for the stalemate-breaker version. `challenger`
is the matching bundled TRP for that historical strategy.

Earlier `vexerchallenger.trp` drafts (the bot later renamed Doomstack) were
rewritten in place and no copies survive.

## Brainless V and VI

The Brainless V and VI source versions and the 27 October 2026 VI route-planner
rerun are documented in [`brainless/README.md`](brainless/README.md).
Historical pre-restoration V results, including the `brainless V legacy`
alias, are pooled with `brainless V` under the safety-fix policy.
Pre-route-planner VI results retain the `brainless vi legacy` alias; the original
result rows remain unchanged in the external master-results archive. The
archive also preserves the earlier IV-derived elimination-helper snapshots
that were tried in both bots before the user chose to keep V close to its
original strategy and make VI the route-planning variant.

## Vexer logging variant

`vexer\vexerlog.trp` is a diagnostic variant of bundled `players\vexer.trp`
at commit `6dad7b3`. `VexerLogEnabled` is true, and the `l`, `m` and `m2`
helpers write their diagnostic text through `ULog`, enabled by `ULogOn` at
initialization. Interactive dialogs,
snapshots and debug abort hooks remain disabled; already commented-out call
sites remain commented out. The original strategy and the Boolean results of
`m` and `m2` are unchanged.

It is archived outside `players\` and is not included in routine tournaments.
Copy it into `players\vexerlog.trp` only when explicitly choosing to use the
logging variant. Normal bundled Vexer remains quiet.

## CounterVexer supplied versions

The supplied v0.1 and v0.2 snapshots are in `countervexer\`, outside the
bundled players. Their headers were updated with author and date information on
2026-12-02; the original supplied-file hashes are recorded below. Renamed playable copies are
`players\spoilsguard.trp` and `players\redoubt.trp`; the separately supplied
current script became `players\backfield.trp` after safety fixes. Both archived
snapshots compile with the current script compiler; neither was run in
tournaments. Version 0.1 records a conquest
flag but never checks it before choosing another attack. Version 0.2 clears
its one-conquest flag in Placement, which can also be called mid-turn after
an elimination and card trade, potentially allowing another conquest.

| File | Original supplied SHA-256 | Current SHA-256 |
|---|---|---|
| `countervexer\countervexer-v0.1.trp` | `A147324083FAA8DC07CEF0E82309E9B8BE696C5A18356122F4C94EE43EC9E006` | `77B73298045F6C33858C0294451BA60B098ED6DC8C7919564B1CD64E96235F07` |
| `countervexer\countervexer-v0.2.trp` | `B5BC5FC22481A1610CDFB6AFA33E8F7AE52FB2E942B725555CBBB6F0E9DD6581` | `4FCBE62AC681C139534F5F5CCB85D6E79C2B17784F841D741DB60BC3C92E0B6F` |

## Hashes (SHA-256, first 12 hex)

| File | Hash |
|---|---|
| actuary-v0-smoke.trp | AD7DA991D970 |
| actuary-v1-base.trp | C32E62D797C9 |
| actuary-v1-aggr.trp | DD3B9B859C66 |
| actuary-v1-cons.trp | 32C333B242E1 |
| actuary-v1-cont.trp | E6E657FFB029 |
| actuary-v1-p65.trp | C3B4475488E4 |
| actuary-v2-base2.trp / guard-noop / current | 5AC052144CD7 |
| actuary-v2-guard.trp | 4B6ADFA5A087 |
| actuary-v2-stop.trp | 4D244BD2BBD8 |
| actuary-v3-giant.trp | 7A2DDEBFF57E |
| doomstack-v0.trp | 0F7B4106EE11 |
| doomstack-v1.trp | 19728983C66B |
| doomstack-v2.trp | 5D68F23CD522 |
| doomstack-v3.trp | 64274685A0DA |
| doomstack-before-opt.trp / current | 4157F22B84CE |
| doomstack-v4-stalemate.trp | 88108C45F416 |
| doomstack-v4-release.trp | 95B6E912ADBC |

## Decisions (2026-10-23)

- actuary-v3-giant.trp: large-battle odds approximation + enemy-loss EV. Fewer limited games (6p 2, 8p 9) but fewer wins (6p 31/106, 8p 27/105, top-6 2p 53.0% vs v2 57.9%). Not adopted; `players\actuary.trp` restored to v2-base2.
- Doomstack v4 adopted (see above).
