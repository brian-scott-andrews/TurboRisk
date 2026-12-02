# TRComp improvement and compatibility checklist

This checklist is stored in the repository. Referenced recovery exports and
analysis notes are separate session artifacts and are not included here.

Goal: improve the existing TRComp to support historical and modern features,
plus the suggested IDE features. Keep working functionality and add or correct
features incrementally rather than creating a separate clean replacement.
Prefer TurboRisk's existing game types, script APIs and runtime logic for game
behavior so TRComp remains compatible with the game.
Work feature by feature, using the existing evidence and implementation.
The priority order below governs the work; numbered items are the detailed
backlog and retain their original numbers for traceability. Unchecked items
are not prerequisites for each individual improvement.

## Priority order

1. **Runner compatibility:** implement the known input-to-working-buffer
   reset while preserving the game buffer APIs and runner isolation; check
   successive runs and relevant state restoration. See items 96–99, 139,
   148, 152–153 and 159–161.
2. **Snapshot import:** add the useful historical context-loading workflow
   using existing loader and format evidence, preserve relevant player and
   buffer fields, and report unsupported or malformed inputs explicitly.
   Keep snapshot writing unavailable until implemented. See items 87–92 and
   176–180.
3. **Map-based test context:** add missing map selection, display, territory
   owner/army assignment and required context controls, reusing TurboRisk map
   logic. Creating or editing map definitions belongs to TRMap, not TRComp.
   Verify representative workflows. See items 95, 100–106 and 160.
4. **Remaining core compatibility:** address editor, compiler, runner,
   utilities and dialog gaps in the order that makes each workflow usable;
   preserve existing working functionality. See items 50–86, 93–94 and
   107–115.
5. **Requested IDE enhancements:** implement the existing backlog
   incrementally, starting with enhancements that most directly support TRP
   editing and testing. See items 116–130 and 192.
6. **Broader validation and delivery:** run focused checks as features land;
   assess remaining compatibility gaps, documentation and distribution
   requirements before claiming complete parity. See items 131–194.

Investigation and design items 28–35, 37, 41–49 apply only as needed to the
active priority; completed recovery evidence remains below for reference.

## Efficient workflow

1. Select a requested feature or a concrete compatibility gap and inspect
   only its relevant current TRComp and TurboRisk code, existing findings and
   historical evidence.
2. Record the intended behavior, important uncertainty and relevant checklist
   items briefly. Where original behavior is unknown, use a reasonable
   documented assumption rather than blocking on exhaustive recovery.
3. Reuse working TurboRisk game logic and types where appropriate, or make the
   smallest suitable change; keep existing modern features unless they
   conflict with the preferred original behavior.
4. Run the smallest useful checks and add focused tests for the change. The
   user permits targeted checks using current and original TRComp when they
   can save CPU or tokens. Record unverified behavior and update directly
   related documentation. Escalate investigation or testing only when a
   concrete issue or compatibility requirement warrants it.

Favor small file reads, existing evidence and focused commands to conserve
tokens and local CPU, especially while the tournament runs. Avoid repeated
investigations, broad inventories and full builds or suites unless needed.
Pause or defer CPU-intensive checks rather than competing with the tournament.

## Safeguards and interpretation

- Keep the original executable read-only; do not patch or delete it. The user
  permits targeted checks with current and original TRComp when useful for
  conserving CPU or tokens; keep those checks bounded.
- Ask before other runtime testing or installing software. Use locally
  available tools; do not upload the executable or extracted data, or bypass
  licensing, authentication, DRM, anti-tamper or security controls.
- Put recovered documentation and exports in `phase1-static-inventory`;
  improve the existing repository project without overwriting recovery
  artifacts or unrelated work.
- There is no blanket investigation or specification gate: investigate only what is
  needed for each change before implementing it. Keep unresolved details
  visible and revisit them when relevant.
- Working recovered code, forms and assets may be reused or adapted where
  provenance, permissions and technical suitability support reuse. Preserve
  original exports unchanged, document adaptations, verify behavior, and do
  not invent event implementations.
- Use the game's existing API, buffer and rules implementations rather than
  duplicating them where possible. Keep TRComp-specific context editing,
  isolated execution and runner lifecycle separate; do not change game
  behavior merely to accommodate TRComp. Where game and historical TRComp
  behavior differ, distinguish game semantics from test-runner semantics
  and record consequential compatibility differences.
- Checked evidence items describe completed prior investigation, not proof of
  full executable equivalence. Existing and prior-preview functionality can
  satisfy implementation items when verified against their requirements;
  "prior preview only" remains historical context, not a requirement to rewrite.
- Treat investigations and comparisons as conditional when their outcome is
  not needed for the current feature. Record significant unknowns without
  making them blockers; do not mark unperformed work complete.
- Feature and script compatibility remain required. Exact internal binary,
  random-sequence and incidental UI-edge equivalence are not goals by
  themselves; investigate them when a concrete compatibility requirement or
  observed defect makes them necessary.
- When historical and newer behavior differ, default to the original behavior
  unless evidence indicates the original is buggy. Record the evidence before
  departing from it; the newer implementation alone is not evidence that the
  historical behavior was a defect.
- Do not declare full feature parity while an inventoried feature is missing,
  unverified, blocked or deferred; record limitations and obtain the user's
  decision on any proposed exception or incompatible behaviors.
- Treat decompiler output as potentially inaccurate; verify provenance,
  permissions and behavior before adapting recovered code.

## Detailed backlog and completed evidence

### Executable provenance

- [x] **1.** Preserve the original executable hash. _(previously #1)_
- [x] **2.** Complete Phase 1 executable identification and save metadata,
  including the hash, PE structure, imports, resources and signature status.
  Evidence: `phase1-static-inventory\analysis\metadata.md`. _(previously #169)_

## Targeted static analysis

Continue the open items below when they inform an active feature or a concrete
compatibility problem; completing the entire section is not required first.

### Imports, strings and initial resource inventory

- [x] **3.** Save the static import inventory to `analysis\imports.txt`. _(previously #170)_
- [x] **4.** Extract and organize relevant embedded strings in
  `analysis\strings.txt`, including paths, configuration and error messages. _(previously #171)_
- [x] **5.** Inventory forms, dialogs, icons, menus and other resources in
  `analysis\resources.md`. _(previously #172)_
- [x] **6.** Identify static evidence for command-line options, registry
  references, network endpoints, file formats and external dependencies. _(previously #173)_
- [x] **7.** Identify likely major workflows, functions and program states
  using locally available, read-only tools. _(previously #174)_

### Detailed form-resource recovery

- [x] **8.** Inspect PE resources for RCDATA, TPF0, DFM, FMX and LFM evidence. _(previously #182)_
- [x] **9.** Identify form and component class names from available resources. _(previously #183)_
- [x] **10.** Identify captions, menus, dialog resources and icons. _(previously #184)_
- [x] **11.** Identify event-handler names without inventing their implementations. _(previously #185)_
- [x] **12.** Export recoverable form resources into the output folder. _(previously #186)_
- [x] **13.** Preserve each exported original resource unchanged. _(previously #187)_
- [x] **14.** Convert binary forms to separate text files when a suitable local
  converter exists; never overwrite the binary exports. _(previously #188)_
- [x] **15.** Inventory each form's component hierarchy and properties. _(previously #189)_
- [x] **16.** Inventory each form's event-handler names. _(previously #190)_
- [x] **17.** Identify missing third-party component classes and embedded assets. _(previously #191)_
- [x] **18.** Assess each form as reusable, partially reusable or unrecoverable,
  recording evidence and uncertainty for each classification. _(previously #192)_
- [x] **19.** Save the detailed findings to `analysis\forms-inventory.md`. _(previously #193)_

### Historical analysis and remaining static questions

- [x] **20.** Preserve extracted form resources and handler names. _(previously #2)_
- [x] **21.** Preserve the Ghidra project and pseudocode exports. _(previously #3)_
- [x] **22.** Recover all 81 named form handlers, including random assignment. _(previously #4)_
- [x] **23.** Preserve relevant 2.0.5a game source and the shared dialog source. _(previously #5)_
- [x] **24.** Audit every recovered form and handler against the port; see
  `RECOVERY.txt` for coverage, gaps and unresolved equivalence. _(previously #6)_
- [x] **25.** Distinguish application handlers from bundled-component handlers;
  document that component reachability remains unverified. _(previously #7)_
- [x] **26.** Investigate relevant one-byte and other suspicious Ghidra boundaries. _(previously #8)_
- [x] **27.** Check TurboRisk/TRSim source for shared code and dependencies. _(formerly step 30; previously #12)_
- [ ] **28.** Investigate Delphi calling conventions and types only where
  needed for a feature or compatibility issue; record remaining uncertainty
  without requiring complete ABI reconstruction. _(formerly step 27; previously #9)_
- [ ] **29.** Resolve uncertain constants and global-state relationships when
  needed for a feature or compatibility issue. _(formerly step 28; previously #10)_
- [x] **30.** Check original help for remaining behavior and assumptions. _(formerly step 29; previously #11)_
- [ ] **31.** Record evidence, inferred behavior and deviations separately. _(previously #13)_
- [x] **32.** Recover the snapshot loader at `0060a580`. _(previously #56)_
- [x] **33.** Recover and test random territory assignment logic. _(previously #81)_
- [ ] **34.** Investigate runner main-program entry behavior as needed. _(previously #98)_
- [ ] **35.** Investigate supported scalar parameter and result types as needed. _(previously #99)_

### Modern feature inventory

- [x] **36.** Inventory historical and modern editor features and behavior.
  Evidence: `phase1-static-inventory\analysis\editor-feature-inventory.md`;
  unresolved historical behavior remains identified for later comparison. _(previously #111)_
- [ ] **37.** Compare historical and modern compiler and script API behavior
  as relevant to active features and compatibility gaps.
  In progress: `phase1-static-inventory\analysis\compiler-api-feature-inventory.md`. _(previously #112)_
- [x] **38.** Inventory execution context and runner features in both versions.
  Evidence: `phase1-static-inventory\analysis\runner-context-feature-inventory.md`;
  remaining map, snapshot and type details are tracked in steps 34–35 and 39–41.
  Inventory completion does not establish runtime parity. _(previously #113)_
- [x] **39.** Inventory dialog, logging and preference features in both versions.
  Evidence: `phase1-static-inventory\analysis\dialog-log-preference-inventory.md`;
  unresolved behavior remains assigned to later comparison steps. _(previously #114)_
- [x] **40.** Inventory map and snapshot features in both versions.
  Evidence: `phase1-static-inventory\analysis\map-snapshot-inventory.md`;
  field-level and behavioral verification remains open. _(previously #115)_
- [ ] **41.** Review relevant historical and modern help topics as needed for
  active features, recording consequential behavior, differences and
  contradictions. Screening all remaining topics and exhaustive full review
  are optional and are not prerequisites for implementation. In progress:
  `phase1-static-inventory\analysis\help-topic-inventory.md` includes the
  review priorities and completed topics. _(previously #116)_
- [ ] **42.** Use the existing inventories and steps 116–130 to identify the
  next relevant feature, gap and dependencies; expand the inventory as needed
  rather than requiring it to be exhaustive upfront. _(previously #152)_

## Feature notes and improvement planning

### Specification and design

- [ ] **43.** Maintain a concise feature and gap list with evidence and
  verification for work as it is undertaken; record consequential
  differences and unresolved choices. _(previously #117)_
- [ ] **44.** Record relevant observed facts, assumptions and unresolved
  questions in the existing analysis notes as needed; a comprehensive
  specification is not a prerequisite. _(previously #175)_
- [ ] **45.** Note important inputs, outputs, dependencies and focused checks
  for each change when needed. _(previously #176)_
- [ ] **46.** Confirm existing project dependencies are suitable as needed;
  document alternatives only if a concrete limitation requires them. _(previously #177)_

## Implementation and compatibility backlog

### Foundation and feature parity

- [ ] **47.** Establish the existing TRComp project as the buildable baseline;
  record its current capabilities and limitations. _(previously #178)_
- [ ] **48.** Implement or correct confirmed behaviors incrementally,
  reusing verified existing or recovered code where appropriate. _(previously #179)_
- [ ] **49.** Assess whether recovered code, forms or assets are suitable for
  the project. Reuse or adapt them only if useful and legally and
  technically appropriate; otherwise implement the required features without
  them. Preserve original exports and document compatibility changes. _(previously #194)_
- [ ] **50.** Verify and complete inventoried historical and modern editor features. _(previously #118)_
- [ ] **51.** Verify and complete inventoried historical and modern compiler and runtime features, reusing TurboRisk's shared implementations where suitable. _(previously #119)_
- [ ] **52.** Verify and complete inventoried historical and modern context, runner and utility features. _(previously #120)_
- [ ] **53.** Verify and complete TRComp map-based context and snapshot features; map creation and definition editing belong to TRMap. _(previously #121)_
- [ ] **54.** Keep interfaces and user-facing behavior consistent. _(previously #122)_
- [ ] **55.** Preserve and verify remaining inventoried modern functionality and newer script APIs. _(previously #123)_
- [ ] **56.** Identify and resolve compatibility differences in the improved project. _(previously #124)_

### Editor and main window

- [ ] **57.** Implement a source editor with syntax highlighting. _(previously #14; prior preview only)_
- [ ] **58.** Implement new, open, save and save-as actions. _(previously #15; prior preview only)_
- [ ] **59.** Protect unsaved changes in TRComp. _(previously #16; prior preview only)_
- [ ] **60.** Implement undo, redo, cut, copy and paste. _(previously #17; prior preview only)_
- [ ] **61.** Connect compile diagnostics in TRComp. _(previously #18; prior preview only)_
- [ ] **62.** Implement log and preferences forms in TRComp. _(previously #19; prior preview only)_
- [ ] **63.** Implement find and find-next/previous commands. _(previously #20; prior preview only)_
- [ ] **64.** Implement replace with confirmation. _(previously #21; prior preview only)_
- [ ] **65.** Implement case, whole-word, direction, selection and regex search options. _(previously #22; prior preview only)_
- [ ] **66.** Implement indentation and unindentation. _(previously #23; prior preview only)_
- [ ] **67.** Implement numbered bookmark setting, navigation and clearing. _(previously #24; prior preview only)_
- [ ] **68.** Reconstruct the original window layout and toolbar. _(previously #25)_
- [ ] **69.** Reconstruct remaining menus and their enable/disable state. _(previously #26)_
- [ ] **70.** Reconstruct window lifecycle and persisted settings. _(previously #27)_
- [ ] **71.** Implement the API tree. _(previously #33)_
- [ ] **72.** Implement API insertion and navigation. _(previously #34)_
- [ ] **73.** Implement contextual API help. _(previously #35)_
- [ ] **74.** Implement the routine list and source navigation. _(previously #36)_
- [ ] **75.** Implement source status and line coloring. _(previously #37)_
- [ ] **76.** Implement diagnostic double-click navigation. _(previously #38)_
- [ ] **77.** Implement help guide and program commands. _(previously #39)_
- [ ] **78.** Implement file reopen behavior. _(previously #40)_
- [ ] **79.** Restore remaining original keyboard shortcuts and editing actions. _(previously #41)_

### Compiler, script APIs and snapshots

- [ ] **80.** Verify registration of the 60 historical API declarations in TRComp. _(previously #45; prior preview only)_
- [ ] **81.** Register required callback signatures and check all five are present. _(previously #46; prior preview only)_
- [ ] **82.** Implement a five-callback runner. _(previously #47; prior preview only)_
- [ ] **83.** Reuse and verify the game's territory graph and game-query routines for TRComp; address relevant compatibility gaps. _(previously #50; prior preview only)_
- [ ] **84.** Implement logging and its enable/disable flags. _(previously #53; prior preview only)_
- [ ] **85.** Implement message and dialog services and flags. _(previously #54; prior preview only)_
- [ ] **86.** Implement the abort request. _(previously #55; prior preview only)_
- [ ] **87.** Import supported snapshot fields into the replacement context. _(previously #57; prior preview only)_
- [ ] **88.** Preserve the current-player buffers and player card turn-in values on import. _(previously #58; prior preview only)_
- [ ] **89.** Model the missing state needed for full snapshot restoration. _(previously #59)_
- [ ] **90.** Implement and validate full historical snapshot loading. _(previously #60)_
- [ ] **91.** Implement historical snapshot creation. _(previously #61)_
- [ ] **92.** Keep unsupported snapshot writing explicitly unavailable until implemented. _(previously #62)_
- [ ] **93.** Decide and document the replacement's instruction limit. _(previously #78)_

### Execution context, runner and dialogs

- [ ] **94.** Implement an execution-context editor. _(previously #80; prior preview only)_
- [ ] **95.** Implement a random-assignment control. _(previously #82; prior preview only)_
- [ ] **96.** Implement per-player buffer editing. _(previously #83; prior preview only)_
- [ ] **97.** Implement current-player buffer clearing. _(previously #84; prior preview only)_
- [ ] **98.** Implement utility flags and snapshot player overrides. _(previously #85; prior preview only)_
- [ ] **99.** Provide a runner for the five required integer-parameter callbacks. _(previously #86; prior preview only)_
- [ ] **100.** Reconstruct the complete original player grid. _(previously #87)_
- [ ] **101.** Reconstruct original game-state and card-rule controls. _(previously #88)_
- [ ] **102.** Make trade schedules editable. _(previously #89)_
- [ ] **103.** Reconstruct map display and territory owner/army editing in the test context, not map-definition editing. _(previously #90)_
- [ ] **104.** Implement map selection and loading. _(previously #91)_
- [ ] **105.** Reconstruct message/context fields. _(previously #92)_
- [ ] **106.** Reconstruct original context lifecycle and persistence. _(previously #95)_
- [ ] **107.** Reconstruct the runner's procedure/function list. _(previously #96)_
- [ ] **108.** Reconstruct the runner's parameter grid. _(previously #97)_
- [ ] **109.** Implement supported arbitrary procedures and functions. _(previously #100)_
- [ ] **110.** Implement and verify by-reference parameters and function results. _(previously #101)_
- [ ] **111.** Report unsupported parameter and result types explicitly. _(previously #102)_
- [ ] **112.** Implement and verify the required grid editing behavior.
  If the chosen design uses Lazarus or adapts the historical `TKGrid` form,
  assess `TStringGrid` and relevant event differences; document consequential
  compatibility differences. _(previously #104)_
- [ ] **113.** Implement and verify required numeric editing behavior. If
  adapting a form that uses `TEdisNumEdit`, assess its compatibility or
  document consequential replacement differences. _(previously #105)_
- [ ] **114.** Verify and complete the historical dialog layout and five button positions. _(previously #106; prior preview only)_
- [ ] **115.** Verify and complete dialog escape handling and result numbering. _(previously #107; prior preview only)_

### Modern TRP IDE capabilities

Keep all requested capabilities in the backlog. Implement them incrementally
when selected, without making unrelated features prerequisites for a change.

- [ ] **116.** Add API-aware autocomplete. _(previously #153)_
- [ ] **117.** Add routine and API parameter hints. _(previously #154)_
- [ ] **118.** Add inline compile diagnostics. _(previously #155)_
- [ ] **119.** Add go-to-definition for script symbols. _(previously #156)_
- [ ] **120.** Add find-references for script symbols. _(previously #157)_
- [ ] **121.** Assess PascalScript debugging support and identify limitations. _(previously #158)_
- [ ] **122.** Add breakpoints and controlled execution where supported. _(previously #159)_
- [ ] **123.** Add variable inspection where supported. _(previously #160)_
- [ ] **124.** Add a repeatable TRP test runner. _(previously #161)_
- [ ] **125.** Support saved game contexts for repeatable tests. _(previously #162)_
- [ ] **126.** Add clear script execution traces. _(previously #163)_
- [ ] **127.** Add multi-file editor tabs. _(previously #164)_
- [ ] **128.** Add code folding. _(previously #165)_
- [ ] **129.** Add Pascal/TRP formatting. _(previously #166)_
- [ ] **130.** Detect external file changes and protect unsaved edits. _(previously #167)_

### Comparison, tests, help and delivery

For each change, verify relevant workflows and representative boundary cases
using focused checks. The comparisons below are a backlog, not mandatory for
each change. Investigate historical edge cases only when needed; record
consequential unknowns or differences. Original-executable checks are allowed
when targeted and useful for conserving CPU or tokens.

- [ ] **131.** Compare search defaults and repeat/selection scope with the original. _(previously #28)_
- [ ] **132.** Compare regex semantics and search history with the original. _(previously #29)_
- [ ] **133.** Compare search dialogs, shortcuts and replacement prompts. _(previously #30)_
- [ ] **134.** Compare indentation behavior with the original. _(previously #31)_
- [ ] **135.** Compare bookmark placement, edits, file changes and keyboard handling. _(previously #32)_
- [ ] **136.** Compare open, save and close handling with the original. _(previously #42)_
- [ ] **137.** Compare log display and clearing with the original. _(previously #43)_
- [ ] **138.** Compare preferences behavior with the original. _(previously #44)_
- [ ] **139.** Test callback parameters, per-player buffers and runtime errors in the replacement. _(previously #48; prior preview only)_
- [ ] **140.** Test the replacement's execution limit. _(previously #49; prior preview only)_
- [ ] **141.** Exercise representative game APIs through the replacement's script runtime. _(previously #51; prior preview only)_
- [ ] **142.** Exercise Simple's assignment and placement routines in the replacement. _(previously #52; prior preview only)_
- [ ] **143.** Finish verifying player names, programs and human/computer status. _(previously #63)_
- [ ] **144.** Finish verifying player active and alive status. _(previously #64)_
- [ ] **145.** Finish verifying armies and territory ownership. _(previously #65)_
- [ ] **146.** Finish verifying cards, trades and card-rule settings. _(previously #66)_
- [ ] **147.** Finish verifying continent ownership. _(previously #67)_
- [ ] **148.** Finish verifying buffer and utility state. _(previously #68)_
- [ ] **149.** Verify relevant API invalid inputs and boundary values when
  changed or implicated by a compatibility issue. _(previously #69)_
- [ ] **150.** Verify API `var` arguments, return types and side effects. _(previously #70)_
- [ ] **151.** Verify historical path tie-breaking. _(previously #71)_
- [ ] **152.** Test script initialization and re-execution. _(previously #72)_
- [ ] **153.** Test runtime failure recovery and state isolation. _(previously #73)_
- [ ] **154.** Test utilities and unavailable service handling end to end. _(previously #74)_
- [ ] **155.** Compare compiler preprocessing and diagnostics with the original. _(previously #75)_
- [ ] **156.** Compare callback validation and script compatibility with the original. _(previously #76)_
- [ ] **157.** Compare script runtime behavior with the original as needed to
  verify compatibility. Compare bytecode only if a concrete binary
  compatibility requirement or observed script failure makes it necessary.
  The preview uses current-repository PascalScript, not the original
  executable's copy. _(previously #77)_
- [ ] **158.** Verify random-dependent features behave correctly. Compare
  exact historical Delphi random sequences only if repeatable historical
  sequences are required or an observed compatibility issue depends on them. _(previously #79)_
- [ ] **159.** Compare buffer editing and clearing with the original. _(previously #93)_
- [ ] **160.** Compare random-assignment controls with the original. _(previously #94)_
- [ ] **161.** Compare runner input/output buffers and initialization behavior.
  Default to the observed historical reset-from-input behavior unless evidence
  shows it was a bug; preserve input and output as distinct concepts for the
  test runner while reusing the game's buffer APIs and types where suitable.
  Implemented and checked: TRComp resets working buffers from edited inputs
  before each routine, retains those inputs across runs and reports changed
  outputs. The shared game-oriented runner retains its existing chaining
  behavior. Broader historical main-program initialization remains item 34.
  Do not assume the test-runner reset changes game persistence. Further
  comparison is conditional on a concrete need. _(previously #103)_
- [ ] **162.** Verify button positions and visibility in the replacement. _(previously #108; prior preview only)_
- [ ] **163.** Compare dialog keyboard behavior with the original. _(previously #109)_
- [ ] **164.** Investigate the original dialog clipboard side effect only if a
  documented feature, workflow or compatibility issue requires it; otherwise
  record it as an incidental difference. _(previously #110)_
- [ ] **165.** Write help for the replacement covering all implemented features, using both prior help files where appropriate. _(previously #125)_
- [ ] **166.** Test the improved TRComp with historical scripts. _(previously #126)_
- [ ] **167.** Test the improved TRComp with current scripts and newer APIs. _(previously #127)_
- [ ] **168.** Before claiming full parity, verify the relevant inventoried
  features and requested IDE features, and record unresolved gaps. This is
  not a prerequisite for delivering individual improvements. _(previously #128)_
- [ ] **169.** Document implementation choices and remaining differences. _(previously #129)_
- [ ] **170.** Verify the replacement build includes its required forms and resources. _(previously #130)_
- [ ] **171.** Verify the distribution includes maps, compiler dependencies and help. _(previously #131)_
- [ ] **172.** Test replacement application startup. _(previously #132)_
- [ ] **173.** Document settings and file-format migration requirements. _(previously #133)_
- [ ] **174.** Compare original and reconstructed editor workflows with identical inputs. _(previously #134)_
- [ ] **175.** Compare original and reconstructed script execution with identical scripts. _(previously #135)_
- [ ] **176.** Compare original and reconstructed map and context behavior. _(previously #136)_
- [ ] **177.** Record observed differences and unresolved reverse-engineering questions. _(previously #137)_
- [ ] **178.** Compare snapshot imports with the original for omitted keys. _(previously #138)_
- [ ] **179.** Compare malformed snapshot data and regional float formats. _(previously #139)_
- [ ] **180.** Compare snapshot-related context fields not loaded by the original. _(previously #140)_
- [ ] **181.** Exercise each callback end to end. _(previously #141)_
- [ ] **182.** Exercise supported utility services end to end. _(previously #142)_
- [ ] **183.** Test malformed scripts and invalid context. _(previously #143)_
- [ ] **184.** Test execution failure recovery. _(previously #144)_
- [ ] **185.** Run focused compiler and runtime checks on final source. _(previously #145)_
- [ ] **186.** Run focused context, log, preferences and UI checks on final source. _(previously #146)_
- [ ] **187.** Investigate test failures and preserve validation evidence. _(previously #147)_
- [ ] **188.** Keep output-folder recovery notes current after each meaningful milestone. _(previously #148)_
- [ ] **189.** Preserve recovery artifacts in a new output-folder archive when needed. _(previously #149)_
- [ ] **190.** Keep this checklist current and mark only verified completed items. _(previously #150)_
- [ ] **191.** Tell the user if a specific additional program or component is confirmed
  necessary; do not install one without asking. _(previously #151)_
- [ ] **192.** Test and document the added IDE capabilities. _(previously #168)_
- [ ] **193.** Add focused automated tests for confirmed behavior; keep
  original-executable checks targeted under the user's permission. _(previously #180)_
- [ ] **194.** Create `RECOVERY_NOTES.md` distinguishing recovered facts,
  inferences and information that could not be recovered. _(previously #181)_

**Current limitation:** the existing TRComp is the baseline, but historical
and modern feature parity has not been established. Successful prior checks
do not prove whole-program equivalence.
