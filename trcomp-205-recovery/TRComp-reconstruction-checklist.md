# TRComp improvement and compatibility checklist

This checklist is stored in the repository. Referenced recovery exports and
analysis notes are separate session artifacts and are not included here.

Goal: improve the existing TRComp to support historical and modern features,
plus the suggested IDE features. Keep working functionality and add or correct
features incrementally rather than creating a separate clean replacement.
Prefer TurboRisk's existing game types, script APIs and runtime logic for game
behavior so TRComp remains compatible with the game.
Work feature by feature, using the existing evidence and implementation.
Completed numbered items below retain their original numbers and evidence for
traceability. Active work, conditional investigations and standing instructions
are separated here so conditional research is not mistaken for a missing feature.

## Compatibility and documentation investigation

- [x] **28. Calling conventions and type boundaries.** Reconciled the old
  ABI inventories with recovered instructions/source and the runtime evidence
  from items 29, 35 and 37. A shared original/current fixture verified all
  five callback argument orders and value/var modes, including Occupation's
  two value inputs and final var output. Positive native string, Boolean,
  Double and five-argument reference-output checks passed; current checks
  also exercise modern native arrays and typed GUI event outputs. The
  original Win32 Delphi ABI is not copied into the current Win64 FPC build.
  No additional current-version defect was found. Detailed scope and
  remaining managed-value/internal-helper uncertainties are recorded in
  `RECOVERY_NOTES.md`; exhaustive binary ABI reconstruction is not claimed.
  _(formerly step 27; previously #9)_
- [x] **29. Constants and global-state relationships.** Reconciled the old
  state inventory with current code and completed evidence. A shared
  original/current probe verified all 42 continent memberships, six bonuses,
  current-player/card-rule/conquest relationships, imported CTIV and total
  cards, ten active defaults and the last shared buffer. Existing focused
  checks cover state restoration, repeated runs, per-player buffer extensions,
  map limits and custom card schedules. Original malformed-map handling and
  a complete internal ABI are not claimed. See `RECOVERY_NOTES.md`.
  _(formerly step 28; previously #10)_
- [x] **35. Scalar parameter and result comparison.** Actual original-grid
  probes exercised value inputs, `var` writeback and function results for
  numeric types and AnsiString, plus Boolean/default-String and unsupported
  results. Documented original Int64-output, unsigned-boundary and unsupported
  conversion defects rather than reproducing them. Fixed current by-value
  writeback and Currency precision, and added finite/range input validation.
  Shared fixtures and focused GUI/runtime checks cover the measured behavior;
  this does not establish all aliases, encodings or Extended precision.
  See `RECOVERY_NOTES.md`. _(previously #99)_
- [x] **34. Runner main entry and initialization.** Original 2.0.4 tests showed
  that named routines did not run the main block or initialize a global set
  there. The replacement offers **Run selected routine without initialization**
  for that behavior, keeps game-style initialization for ordinary runs, and
  provides **[Main program]** to run the block alone. The original's silent
  `Main` failure is now explained: its metadata names the entry `Main Proc`,
  but the runtime exports `!MAIN`. The lookup fails, and the original ignores
  the failed execution result. A read-only process probe confirmed runtime
  error 9 (`erOutOfProcRange`), with named routines succeeding in between.
  The replacement intentionally does not reproduce this original bug.
  GUI and runtime checks cover both named modes and the main block, including
  a separate user procedure named `Main`.
  _(previously #98)_
- [x] **197. Editor contextual help.** F1 routes known source identifiers to
  their API topics, including the shared history topic, with general help as a
  fallback. The Help menu provides separate User's guide and TRP Reference
  guide commands. Recovered CHM context IDs map them to `tp_trcomp.htm` and
  `tp_api.htm`; focused GUI checks cover routing (items 73 and 77).
- [x] **198. Runner utility differences.** Original 2.0.4 probes showed modal
  `UMessage` and `UDialog` windows and returned 2 for the second button;
  enabled `UTakeSnapshot` displayed a message without writing a TRD. TRComp's
  GUI now displays messages and dialogs and returns the selected button.
  Non-interactive callers log requests and return 0 without a dialog handler.
  Snapshot file creation remains a documented modern extension. GUI checks
  exercise the dialog choice (items 85, 91, 163 and 182).
- [x] **200. Assignment-state API behavior.** The runner uses `gsAssigning`
  when any territory is unowned and `gsPlaying` otherwise, matching the context
  display. Focused checks cover `PAlive`, `SAlivePlayersCount`, both phases
  and restoration of the previous game state (items 101, 144 and 147).
- [x] **37. Compiler and API comparison.** Compared original Compile/Run gates,
  callback errors, the 60 shared declarations, and a shared runtime fixture
  exercising legacy boundaries, strings, doubles and by-reference outputs.
  Original and current runs produced the same expected result. All eight
  current-only APIs were rejected as unknown by the original and accepted in
  both current compiler modes; focused current checks cover their runtime
  bindings, native-array validation, and imported history/error handling.
  Compile now reports every missing callback together. Helper-only routine
  testing remains a documented modern extension; historical directive mode
  does not remove modern APIs. Detailed scope, evidence and validation are
  recorded in `RECOVERY_NOTES.md`; this is not exhaustive runtime equivalence.
  _(previously #112)_
- [x] **41. Help consistency review.** Compared recovered and current TRComp,
  programming, legacy API, history, and relevant map/save guidance with the
  implementation. Corrected confirmed contradictions, including buffer count
  and lifetime, numeric-expression warnings, dialog separators, snapshot
  guidance, unassigned-territory APIs, and saved-game limits. Rebuilt and
  checked the compiled help; details and bounded verification are recorded in
  `RECOVERY_NOTES.md`. Historical artifacts remain unchanged; this is not an
  exhaustive language/runtime parity claim. _(previously #116)_
- [x] **199. Reconcile current help.** Updated snapshot, dialog, initialization,
  contextual-help and packaged-GUI descriptions, rebuilt `Doc\TurboRisk.chm`,
  and checked the compiled run topic.
- [x] **168. Compatibility verification.** The workflow suite and staged GUI
  checks cover the changes and representative scripts, editor and map paths.
  Known differences and conditional unknowns remain documented; these checks
  do not prove exhaustive equivalence. _(previously #128)_

## Conditional follow-up research

No numbered checklist item remains open. Items 28, 29 and 35 are complete for
their documented scopes, not proof of exhaustive original/current equivalence.
Investigate further only when a concrete compatibility requirement, observed
defect, or parity decision makes an unknown relevant; preserve uncertainty
otherwise.

The requested follow-up review is recorded under **Conditional follow-up
investigation** in `RECOVERY_NOTES.md`:

- [x] **Source edits and runner lifetime.** Original globals persist while its
  modal runner stays open; editing and reopening recompiles and resets them.
  Current tests intentionally use fresh globals on every run.
- [x] **Imported player status.** Compared playing/assigning TRD contexts,
  active/alive/human flags, missing-player defaults, names and programs.
  Current import deliberately preserves explicit computer/empty-program status.
- [x] **Historical TRS evidence.** Reviewed available releases, archived 1.3
  material and producer evidence. No independent TRS fixture or producer was
  established; keep TRS unsupported rather than guessing a format.
- [x] **Search and hints.** Original probes verify case, whole-word, regex and
  selection-only behavior, plus five live API hint values. Current focused
  editor checks cover those features; exhaustive dialect/timing parity is not
  claimed.
- [x] **Random behavior.** Verified original LCG draws and stream continuation.
  Fixed current seed-only isolation: routine tests now own their complete RNG
  state, without changing gameplay's generator or promising historical sequences.
- [x] **Clipboard disposition.** Retain explicit editor copy/paste, not the
  game's incidental log-copy side effect. Original runtime clipboard parity
  remains unverified: private-station creation was denied, and the shared user
  clipboard was not touched for that probe.

These are completed, bounded investigations, not claims of exhaustive parity.
Revisit TRS only with a verified fixture or producer, and clipboard side effects
only with safe isolation and a concrete compatibility requirement. Do not treat
old inventory snapshots as the current implementation.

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

- **189. Artifact preservation instruction.** Preserve recovery artifacts in
  a new output-folder archive when needed. This is conditional preservation
  guidance, not an unfinished feature or investigation. _(previously #149)_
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
- Record observed evidence, assumptions, inferred behavior and deviations
  separately; keep relevant feature gaps, dependencies and focused checks
  current. Expand the inventories and assess existing dependencies or
  recovered assets when a concrete change calls for it. Reuse suitable
  recovered code and assets without overwriting original exports. These are
  continuing instructions, formerly checklist items 31, 42–46, 48 and 49.
- Tell the user if a specific additional program or component is confirmed
  necessary; do not install one without asking (formerly item 191).

## Detailed backlog and completed evidence

### Executable provenance

- [x] **1.** Preserve the original executable hash. _(previously #1)_
- [x] **2.** Complete Phase 1 executable identification and save metadata,
  including the hash, PE structure, imports, resources and signature status.
  Evidence: `phase1-static-inventory\analysis\metadata.md`. _(previously #169)_

## Targeted static analysis

Completed static-analysis evidence is retained below. Related conditional
investigations are grouped above rather than treated as prerequisites.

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
- [x] **30.** Check original help for remaining behavior and assumptions. _(formerly step 29; previously #11)_
- [x] **32.** Recover the snapshot loader at `0060a580`. _(previously #56)_
- [x] **33.** Recover and test random territory assignment logic. _(previously #81)_

### Modern feature inventory

- [x] **36.** Inventory historical and modern editor features and behavior.
  Evidence: `phase1-static-inventory\analysis\editor-feature-inventory.md`;
  unresolved historical behavior remains identified for later comparison. _(previously #111)_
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
## Implementation and compatibility backlog

### Foundation and feature parity

- [x] **47.** Establish the existing TRComp project as the buildable baseline.
  `TRComp.lpi` builds, the staged application runs, and `TRComp.md` and this
  checklist document its current capabilities and limitations. _(previously #178)_
- [x] **50.** Verify the implemented editor features in the active scope. The editor/menu, file lifecycle, search/replace, bookmarks, folding, API-tree help, API hover hints, preferences, log and recovered shortcuts have focused workflow coverage (items 57–79). Source-editor contextual help is covered in item 197; exact historical hover behavior and the old help/resource bookmark-count discrepancy remain unverified. _(previously #118)_
- [x] **51.** Verify and complete the inventoried compiler and runtime features in the active scope, reusing TurboRisk's shared implementations where suitable. The 60 shared historical API declarations, required callbacks, territory queries, utility state and execution limits are covered by focused tests (items 80–86, 93); modern API and routine-runner behavior is exercised separately. This does not claim complete historical executable equivalence. _(previously #119)_
- [x] **52.** Verify and complete the inventoried context, runner and utility features in the active scope. Map and snapshot workflows, context editing, parameter handling, utility capture and runner limits have focused workflow coverage (items 84–94 and 107–115); remaining design differences are recorded in the inventories. _(previously #120)_
- [x] **53.** Verify and complete TRComp map-based context and snapshot features; map creation and definition editing belong to TRMap. Focused workflow tests cover map rendering/editing and TRD snapshot import. _(previously #121)_
- [x] **54.** Keep interfaces and user-facing behavior consistent. Menu labels, shortcuts, preferences, log behavior and contextual help match the implemented workflows; TRComp documentation and the run/edit help topics now describe those behaviors, with focused tests covering the actionable UI. _(previously #122)_
- [x] **55.** Preserve and verify inventoried modern functionality and newer script APIs. Current-only APIs and action-history access remain registered; runner tests exercise `HCount`/`HGet`, and the existing optimization suites cover the A09 and enemy-cost APIs. _(previously #123)_
- [x] **56.** Identify and resolve compatibility differences in the improved project. Core actionable gaps in the active priority have been fixed and tested; known intentional or unverified differences (including historical executable behavior, exact API hint behavior, and runner/context semantics outside the active scope) remain explicitly documented in the inventories and are not represented as full parity. _(previously #124)_

### Editor and main window

- [x] **57.** Implement a source editor with syntax highlighting. The source editor uses the Pascal highlighter; focused UI tests verify it is configured. _(previously #14; prior preview only)_
- [x] **58.** Implement new, open, save and save-as actions. The File menu and toolbar expose these actions; focused workflow tests verify New resets a document. _(previously #15; prior preview only)_
- [x] **59.** Protect unsaved changes in TRComp. New, Open and close guard modified documents with save/discard/cancel choices. _(previously #16; prior preview only)_
- [x] **60.** Implement undo, redo, cut, copy and paste. The Edit menu commands delegate to the source editor's corresponding SynEdit operations. _(previously #17; prior preview only)_
- [x] **61.** Connect compile diagnostics in TRComp. Focused workflow tests verify successful compilation status and visible diagnostics for a missing required callback. _(previously #18; prior preview only)_
- [x] **62.** Implement log and preferences forms in TRComp. Edit > Preferences configures font size, tab width, and line-number visibility; OK applies changes and Cancel leaves settings unchanged. TRP > Log window displays captured `ULog` messages separately and supports clearing and hiding. Focused workflow tests cover both forms; preferences continue to use existing INI persistence. _(previously #19; prior preview only)_
- [x] **63.** Implement find and find-next/previous commands. The Find/Replace bar, F3 and Shift+F3 use SynEdit search; focused workflow tests verify forward and backward navigation and no-match status. _(previously #20; prior preview only)_
- [x] **64.** Implement replace with confirmation. Replace and Replace All prompt for each match; focused tests verify confirmation callbacks and resulting source text without opening modal UI. _(previously #21; prior preview only)_
- [x] **65.** Implement case, whole-word, direction, selection and regex search options. The search bar exposes each option; focused workflow tests cover case, whole-word, backward, selection-only and regex matching. _(previously #22; prior preview only)_
- [x] **66.** Implement indentation and unindentation. Edit menu commands and Ctrl+I/Ctrl+U operate on the current line or selection; the workflow test verifies indent/unindent. _(previously #23; prior preview only)_
- [x] **67.** Implement numbered bookmark setting, navigation and clearing. Edit > Bookmarks exposes set/go/clear actions for 0–9; the workflow test verifies bookmark creation, navigation and removal. _(previously #24; prior preview only)_
- [x] **68.** Reconstruct the original window layout and toolbar. Focused workflow tests verify the editor, API sidebar, results pane, toolbar actions and main menu layout. _(previously #25)_
- [x] **69.** Reconstruct remaining menus and their enable/disable state. Undo/redo follow editor history; cut/copy follow selection, paste is available when the editor is writable, and Find, Compile, Run, and bookmark navigation reflect current state. Focused workflow tests verify the menu-state transitions. _(previously #26)_
- [x] **70.** Reconstruct window lifecycle and persisted settings. Close prompts protect modified files, and accepted closes persist window geometry, panel dimensions, editor font/tab settings, line-number visibility and dark mode. _(previously #27)_
- [x] **71.** Implement the API tree. Focused workflow tests verify the API category and entries are available. _(previously #33)_
- [x] **72.** Implement API insertion and navigation. Focused workflow tests verify that double-clicking an API inserts it at the source caret and returns focus to the editor. _(previously #34)_
- [x] **73.** Implement API-tree help. F1 opens the selected API topic when the API tree has focus; source-editor routing is covered by item 197. _(previously #35)_
- [x] **74.** Implement the routine list and source navigation. Focused workflow checks cover declaration filtering, sorting, refresh and navigation. _(previously #36)_
- [x] **75.** Implement source status and line coloring. The toolbar tracks the caret's line and column, and the active source line is highlighted with theme-aware colors; focused workflow tests verify both. _(previously #37)_
- [x] **76.** Implement diagnostic double-click navigation. Focused workflow tests verify that a diagnostic selects its reported source line. _(previously #38)_
- [x] **77.** Implement the current help reference and program commands. The Help menu opens the separate guides and TRP API reference; compile, run and exit commands are available from the main menu. Guide destinations were compared in item 197. _(previously #39)_
- [x] **78.** Implement file reopen behavior. File > Reopen reloads the current file from disk after the existing unsaved-change guard; a focused workflow test verifies refreshed contents. _(previously #40)_
- [x] **79.** Restore original keyboard shortcuts and editing actions. Recovered from the historical editor help: Ctrl+A Select All, Ctrl+T Delete Word, Ctrl+Y Delete Line, Ctrl+Shift+Z Redo, Ctrl+Shift+I/U Indent/Unindent, and Ctrl+Shift+N/C/L Normal/Column/Line selection modes. Added the editor context menu; focused workflow tests verify the shortcuts and editing actions. _(previously #41)_

### Compiler, script APIs and snapshots

- [x] **80.** Verify registration of the 60 historical API declarations in TRComp. A compile-only workflow test references all 60 historical declarations; duplicate `TName` and `TOwner` registrations were removed. _(previously #45; prior preview only)_
- [x] **81.** Register required callback signatures and check all five are present. Focused workflow tests reject missing required callbacks and verify all five names, parameter counts and types. _(previously #46; prior preview only)_
- [x] **82.** Implement a five-callback runner. Focused UI tests execute all five callbacks through the routine runner. _(previously #47; prior preview only)_
- [x] **83.** Reuse and verify the game's territory graph and game-query routines for TRComp; address relevant compatibility gaps. Focused runner tests verify shared weakest-path outputs against populated context and safe outputs for invalid territory input. _(previously #50; prior preview only)_
- [x] **84.** Implement logging and its enable/disable flags. Focused workflow tests verify enabled logging is captured, disabled requests are ignored, and utility state is restored after execution. _(previously #53; prior preview only)_
- [x] **85.** Implement message and dialog services and flags. Focused workflow tests verify enabled message/dialog capture, disabled requests, and state restoration. _(previously #54; prior preview only)_
- [x] **86.** Implement the abort request. `UAbortGame` sets the game's stop request; focused runner tests exercise it and verify the live game's control state is restored. _(previously #55; prior preview only)_
- [x] **87.** Import supported snapshot fields into the replacement context. _(previously #57; prior preview only)_
- [x] **88.** Preserve the current-player buffers and player card turn-in values on import. _(previously #58; prior preview only)_
- [x] **89.** Model missing TRD player state for full context restoration:
  player color, keep-log setting, and automatic card handling. The context
  record carries these fields through editing and runner setup; item 90
  imports them. Map identity and game-wide turn state are not fields in the
  original TRD error-snapshot loader. _(previously #59)_
- [x] **90.** Implement and validate historical TRD error-snapshot loading.
  Imports context fields read by the original loader, including player color,
  keep-log, card-handling, and utility settings; honors the original
  computer-only program path rule; and rejects malformed data atomically.
  Focused tests cover these fields and the remaining supported TRD context.
  The recovered TRComp 2.0.4 executable loaded the historical
  `global-state-probe.trd` fixture; the replacement's `--trcomp-snapshot`
  check also passed against that fixture. This does not claim full saved-game
  restoration or restore fields absent from TRD files. _(previously #60)_
- [x] **91.** Implement runner snapshot creation. The TRComp runner now
  writes a unique `.trd` file under the application's `Dump` folder when
  `USnapShot` is enabled, reports its path, and round-trips the created file
  through the loader. The confirmed historical modal-message difference and
  the retained modern behavior are recorded in item 198. _(previously #61)_
- [x] **92.** Keep unsupported snapshot writing explicitly unavailable until
  implemented. Verified writing stayed unavailable until item 91 added
  runner snapshot writing; historical TRComp behavior is tracked in item 198.
  _(previously #62)_
- [x] **93.** Cap each TRComp test at 10,000,000 PascalScript VM instructions
  across script initialization and the selected routine. The runner reports
  when the limit is exceeded; live game execution is unaffected. Documented
  and covered by an infinite-loop regression test. _(previously #78)_

### Execution context, runner and dialogs

- [x] **94.** Implement an execution-context editor. Focused workflow checks cover context editing, acceptance/cancel, lifecycle, maps and snapshot import. _(previously #80; prior preview only)_
- [x] **95.** Implement a random-assignment control. Assigns each territory to an active player with 1 to the chosen maximum armies; invalid limits are reported and normalized to 1. Focused checks cover bounds, invalid player state and shared random-stream consumption. Historical behavior is supported by `random-handler-decompiled.c` and the original help; exact random sequences remain unverified. _(previously #82; prior preview only)_
- [x] **96.** Implement per-player buffer editing. Shared inputs remain the
  historical default; an optional separate-player mode preserves both input
  sets and restores each player's values when switching. _(previously #83; prior preview only)_
- [x] **97.** Implement current-player buffer clearing. The context editor
  clears its input grid without changing the saved context until accepted. _(previously #84; prior preview only)_
- [x] **98.** Implement utility flags and snapshot player overrides. Focused
  checks cover utility On/Off behavior and imported human/computer and CTIV
  values, including combination-based card rules. _(previously #85; prior preview only)_
- [x] **99.** Provide a runner for the five required integer-parameter callbacks.
  Focused checks run all five through the routine list, context and parameter
  dialogs, including a multiline callback declaration. _(previously #86; prior preview only)_
- [x] **100.** Restore the historical player-grid fields and order, including
  active-state toggling, color editing and calculated total cards, armies,
  territories and complete continents. Cards display the sum of the editable
  per-card counts; keep those and replacement-specific computer/card-trade
  controls as additional columns. Focused workflow checks cover edits and
  derived totals. The original form says an empty program is human; an original
  executable probe confirmed its default player is human. New players now
  default to human, and program edits update the computer flag while allowing
  later explicit overrides and preserving imported status. Exact historical
  program-picker behavior remains unverified.
  _(previously #87)_
- [x] **101.** Restore the derived Assigning/Playing state, current-player
  conquest flag and combination/progression card-rule radio group in the
  historical order. Focused workflow checks verify state changes and saved
  context values. _(previously #88)_
- [x] **102.** Make card trade schedules editable in the test context. The
  editor exposes combination values, progressive values for trades 1–8, and
  the increment after trade 8. Context runs apply custom values temporarily
  and restore the game's global rules; focused workflow tests cover editing,
  progressive calculation, validation, and restoration. _(previously #89)_
- [x] **103.** Reconstruct map display and territory owner/army editing in the
  test context, not map-definition editing. TRM flood-fill colors and label
  coordinates drive owner-color and army overlays; left-click quick assignment,
  right-click **Assign Territory** editing, and the editable grid are available.
  Focused workflow checks cover rendering, quick assignment, and right-click
  edits. _(previously #90)_
- [x] **104.** Implement map selection and loading. BMP and SVG-backed TRM maps, including SVG overlays with bitmap backgrounds, use the game's shared artwork loader; selection is retained for later edits in the current context. The historical executable's 42-territory graph loaded with the TRD fixture matched the source graph. _(previously #91)_
- [x] **105.** Reconstruct message/context fields. The original separate
  **Message** tab is restored and read-only; snapshot error text is displayed
  and retained without line-ending changes when saving the test context.
  Focused workflow checks cover the tab, read-only state, and message
  round-trip. _(previously #92)_
- [x] **106.** Reconstruct original context lifecycle and persistence. The
  context dialog commits edits only after acceptance; cancel discards them.
  Accepted values remain in TRComp's in-memory context for subsequent runs,
  while no separate context-file persistence is supported or indicated by the
  recovered historical workflow. Modal regression checks cover cancel, accept,
  message preservation and reopening with the accepted values. _(previously #95)_
- [x] **107.** Reconstruct the runner's procedure/function list. The live
  list refreshes from source, ignores declarations inside Pascal comments,
  sorts names and navigates to declaration lines. Focused workflow checks cover
  procedures, functions, comment filtering, refresh and navigation. _(previously #96)_
- [x] **108.** Reconstruct the runner's parameter grid. The grid displays
  parameter names, declared types and type-appropriate defaults in editable
  rows. Focused UI checks cover callback signatures, multiline parameters and
  mixed string, Boolean, floating-point and integer values. _(previously #97)_
- [x] **109.** Implement supported arbitrary procedures and functions.
  Focused UI checks run a user-defined procedure with mixed scalar parameters
  and a zero-parameter function. _(previously #100)_
- [x] **110.** Implement and verify by-reference parameters and function
  results. Focused UI checks verify the returned `var` argument and displayed
  function result. _(previously #101)_
- [x] **111.** Report unsupported parameter and result types explicitly.
  Unsupported scalar/aggregate types are rejected before context editing, with
  the routine, parameter and type named in the results pane. Historical
  metadata includes string parameters, but invoking one in the original
  executable produced an Error dialog; the replacement's string support is
  an intentional extension, not demonstrated historical parity. _(previously #102)_
- [x] **112.** Implement and verify the required grid editing behavior.
  Parameter names and types are read-only; only value cells are editable.
  Focused UI checks cover the `TStringGrid` editor-selection behavior and
  displayed fields. _(previously #104)_
- [x] **113.** Implement and verify required numeric editing behavior.
  Integer and floating-point values are parsed when the run is submitted,
  integer subtype ranges are enforced, and malformed values are rejected with
  a persistent explanation in the results pane.
  Unlike historical `TEdisNumEdit`, the `TStringGrid` allows typing before
  validation; this replacement difference is documented. _(previously #105)_
- [x] **114.** Verify and complete the historical dialog layout and five button positions. The dialog sizes itself to contain the fifth button; focused workflow tests verify the client area, message label, all button positions, tags and visibility. _(previously #106; prior preview only)_
- [x] **115.** Verify and complete dialog escape handling and result numbering. Focused workflow tests verify each button's result and Escape's zero result. _(previously #107; prior preview only)_

### Modern TRP IDE capabilities

Keep all requested capabilities in the backlog. Implement them incrementally
when selected, without making unrelated features prerequisites for a change.

- [x] **116.** Add API-aware autocomplete. Ctrl+Space offers the documented
  APIs shown in the API tree and procedures/functions in the current source;
  typing filters case-insensitively and accepting a suggestion replaces the
  current identifier prefix. Focused workflow tests cover API and source
  routine suggestions. _(previously #153)_
- [x] **117.** Add routine and API parameter hints. Completion entries show
  parameter names and types, plus API result types; accepting a signature
  inserts only its identifier. Metadata is derived from the runtime API
  registration and current-source declarations. _(previously #154)_
- [x] **118.** Add inline compile diagnostics. Compiler errors with source
  locations highlight their editor lines and are cleared after edits or a
  successful compile; diagnostics remain available in the results pane.
  _(previously #155)_
- [x] **119.** Add go-to-definition for script symbols. F12 locates a
  procedure/function declaration from its identifier; source and context menus
  expose the command. _(previously #156)_
- [x] **120.** Add find-references for script symbols. Shift+F12 lists
  case-insensitive identifier matches in code, excluding comments and strings;
  results navigate to their source lines. _(previously #157)_
- [x] **121.** Assess PascalScript debugging support and identify limitations.
  `TPSDebugExec` supports source-line callbacks, pause/run, step-into/over and
  runtime variable metadata; `TPSPascalCompiler.GetDebugOutput` must be loaded
  into that executor. TRComp currently uses `TPSExec` and discards debug output.
  A paused executor requires `OnIdleCall` to keep the UI responsive; without
  it, the debugger resumes execution. _(previously #158)_
- [x] **122.** Add breakpoints and controlled execution where supported. F9
  toggles line breakpoints; the debugger can continue, step into, step over, or
  stop, with the UI remaining responsive while paused. Editing clears the
  line-based breakpoints. _(previously #159)_
- [x] **123.** Add variable inspection where supported. The pause dialog
  displays routine parameters, local variables, and globals using PascalScript
  debug metadata. Runtime workflow tests cover pause/resume and variable access.
  _(previously #160)_
- [x] **124.** Add a repeatable TRP test runner. The selected-routine runner
  validates typed inputs, executes against an isolated context, reports results,
  and can be run repeatedly with identical inputs. Workflow tests verify repeat
  runs start from the same buffer state. _(previously #161)_
- [x] **125.** Support saved game contexts for repeatable tests. TRD error
  snapshots and TRG files containing TurboRisk INI-format saves can be
  imported as runner contexts. TRG imports all player buffers and card
  schedules; both formats import available action history. Full game play
  uses the separate TurboRisk restore command. The chooser defaults to the
  TurboRisk executable's folder; a staged end-to-end GUI test selected a save,
  restored it, and played a placement. Saves do not identify their map.
  An independent historical TRS format or producer remains unverified and
  TRS import is not supported.
  _(previously #162)_
- [x] **126.** Add clear script execution traces. Routine results and captured
  utility calls appear in the results pane and runtime log; the log window
  supports clearing its trace. _(previously #163)_
- [x] **127.** Add multi-file editor tabs. New and opened TRP files use
  independent tabs, repeated opens select the existing tab, and unsaved tabs
  are handled individually on close. Save As refuses a path open in another
  tab. Each tab retains its own undo history, bookmarks, breakpoint markers,
  caret and selection; switching resets selection-search scope. Workflow tests
  cover those behaviors and saving two modified files on close.
  _(previously #164)_
- [x] **128.** Add code folding. Gutter controls and Edit menu commands use
  SynEdit's Pascal folding; focused editor checks cover folding, expanding and
  navigation without changing source. _(previously #165)_
- [x] **129.** Add Pascal/TRP formatting. Edit > Format Source applies
  structure-aware indentation for Pascal blocks, while preserving comments,
  strings, and statement text. It intentionally does not reflow code. Workflow
  tests cover nested blocks, multiline comments and undo. _(previously #166)_
- [x] **130.** Detect external file changes and protect unsaved edits. TRComp
  compares the active file bytes against its loaded/saved contents before saving and
  requires confirmation before replacing external changes. Workflow tests verify
  rejected and accepted conflicts, including a line-ending-only change.
  _(previously #167)_
- [x] **195.** Add a dark mode to TRComp. Dark is the default; the View menu
  toggles the saved preference. Native Windows controls and dialogs retain
  their system styling.
- [x] **196.** Bring the toolbar closer to the original TRComp 2.0.4: add its
  missing icon actions and use icon-only buttons with tooltips instead of
  adjacent descriptions. The original action order and icons are retained,
  with Save As added and the extra gaps removed as requested. Focused workflow
  checks cover the layout, context action and enabled states.

### Comparison, tests, help and delivery

For each change, verify relevant workflows and representative boundary cases
using focused checks. The comparisons below are a backlog, not mandatory for
each change. Investigate historical edge cases only when needed; record
consequential unknowns or differences. Original-executable checks are allowed
when targeted and useful for conserving CPU or tokens.

- [x] **131.** Compare search defaults and repeat/selection scope with the
  original. The recovered search dialog defaults to forward direction and
  exposes case, whole-word, from-caret and selected-text options; runtime
  defaults are not established by the form resource. The replacement uses an
  inline search bar, with the corresponding case/whole-word/direction/selection
  controls unchecked by default; focused tests cover repeat, wrap and selection
  boundaries, and tab switches reset selection scope. Historical repeat and
  selection behavior remains unverified. _(previously #28)_
- [x] **132.** Compare regex semantics and search history with the original.
  Historical help advertises regular-expression support and the main-form
  resource assigns `SynEditRegexSearch`; Search/Replace dialogs expose combo
  boxes. In an isolated original-app probe, an accepted search query appeared
  in the combo history after reopening Find. A Replace probe retained both
  search and replacement text even when the query did not match. The
  replacement now retains both in session-only dropdowns; focused tests cover
  reuse, unmatched searches and duplicates. An original-app probe on bundled Simple
  found patterns using a character class, whitespace quantifiers and a
  line-start anchor, and reported a missing pattern; replacement workflow
  tests cover the same patterns on the same script. This does not
  establish complete regex-engine equivalence. _(previously #29)_
- [x] **133.** Compare search dialogs, shortcuts and replacement prompts.
  Recovered resources show modal Search/Replace dialogs with search and
  replacement combo boxes, while the replacement uses an inline panel with
  Find and Replace history dropdowns. Both expose the core search options;
  replacement tests verify per-match prompts and replace-all
  behavior. The exact historical prompt behavior is unknown. _(previously #30)_
- [x] **134.** Compare indentation behavior with the original. Historical help
  and the main-form resource list block indent/unindent and the same
  Ctrl+Shift+I/U shortcuts used by the replacement. Current focused checks
  verify the commands and line indentation; exact historical handling of
  multi-line selections is unverified. _(previously #31)_
- [x] **135.** Compare bookmark placement, edits, file changes and keyboard
  handling. The recovered main-form resource assigns Ctrl+Shift+1..9 to set
  bookmarks and Ctrl+1..9 to navigate; the replacement now uses the same
  shortcuts. Workflow tests verify those bindings, set/go/clear behavior,
  bookmark movement after inserting a line, and per-document bookmark state
  across tab switches. The replacement additionally exposes bookmark 0;
  historical help documents only 1..9. _(previously #32)_
- [x] **136.** Compare open, save and close handling with the original.
  Recovered handlers show New/Open guarding unsaved work and saving through
  Save/Save As; the replacement preserves per-document close prompts and
  protects open-file Save As and external modifications. Historical New
  creates the five callback stubs, now restored and tested. The historical
  Reopen item has no serialized click handler, while the replacement implements
  it. Multi-tab handling is a replacement extension; exact historical prompt
  text and close behavior remain uncertain. _(previously #42)_
- [x] **137.** Compare log display and clearing with the original. Recovered
  handlers show the historical Log window tracking visible/closed state and
  clearing its memo. The replacement hides on close and clears its read-only
  runtime log; workflow checks cover log filtering, display, hide and clear.
  Exact historical formatting and the full runtime-log contents were not
  established. _(previously #43)_
- [x] **138.** Compare preferences behavior with the original. The recovered
  Preferences form and handlers cover font size, tab width and line numbers,
  which the replacement also exposes. The replacement validates input ranges
  and persists settings in its INI file; focused checks cover Apply and Cancel.
  Exact historical validation and persistence details remain unverified.
  _(previously #44)_
- [x] **139.** Test callback parameters, per-player buffers and runtime errors
  in the replacement. Focused checks cover the five callback parameter lists,
  separate player inputs, runtime failures and recovery. _(previously #48; prior preview only)_
- [x] **140.** Test the replacement's execution limit. Workflow tests stop an
  infinite routine at the ten-million-instruction limit, verify state
  restoration, and run another routine afterward. _(previously #49; prior preview only)_
- [x] **141.** Exercise representative game APIs through the replacement's
  script runtime. Focused checks exercise player and territory queries,
  border pressure and weakest-front output parameters against a known context.
  _(previously #51; prior preview only)_
- [x] **142.** Exercise Simple's assignment and placement routines in the
  replacement. Workflow tests compile the shipped `players\simple.trp` and
  check the first free territory and most threatened front choices.
  _(previously #52; prior preview only)_
- [x] **143.** Finish verifying player names, programs and human/computer status.
  The context API probe verifies names, normalized computer program names and
  human/computer results; snapshot tests cover imported values. An original
  executable probe confirms the default player is human, which the replacement
  now matches. Program edits update the computer flag; explicit overrides and
  imported values remain available. _(previously #63)_
- [x] **144.** Finish verifying player active and alive status. A context API
  probe covers active, inactive and active-without-territories players and
  their counts in the synthetic playing state. _(previously #64)_
- [x] **145.** Finish verifying armies and territory ownership. Context API
  probes verify territory values, player totals and remaining placements;
  snapshot tests cover imported ownership and armies. _(previously #65)_
- [x] **146.** Finish verifying cards, trades and card-rule settings. Context
  probes check card totals and progressive and combination trade values;
  focused schedule and snapshot tests cover custom and imported values.
  _(previously #66)_
- [x] **147.** Finish verifying continent ownership. A runtime context probe
  checks both wholly owned and mixed/unassigned continents. _(previously #67)_
- [x] **148.** Finish verifying buffer and utility state. Focused checks cover
  shared and per-player input buffers, output reporting, utility calls,
  per-player utility flags imported from TRD, and runtime-state restoration.
  Full historical snapshot state and end-to-end utility services remain
  separate work (items 89, 90 and 154). _(previously #68)_
- [x] **149.** Verify relevant API invalid inputs and boundary values when
  changed or implicated by a compatibility issue. Focused runner checks verify
  `TWeakestPath` rejects an out-of-range territory with initialized `var`
  outputs, `A09RelaxValues` rejects an invalid map length and recovers on a
  later run, and invalid territory ownership is reported before a valid retry.
  This is targeted coverage, not exhaustive validation of every API.
  _(previously #69)_
- [x] **150.** Verify API `var` arguments, return types and side effects.
  Workflow checks verify a script `var` parameter is returned and uses updated
  inputs on re-execution; `TWeakestPath` returns its Boolean result and all
  three `var` outputs; callbacks return their modified parameters; and runtime
  context state is preserved across execution. This does not claim exhaustive
  coverage of every API. _(previously #70)_
- [x] **151.** Verify historical path tie-breaking. The recovered historical
  `ExpSubr.pas` and replacement `TPath` implementations match exactly; both
  use territory-number-adjusted costs for equal-distance routes and retain the
  first parent on equal-cost alternatives. Existing route tie fixtures also
  check representative strategy behavior. This is source-level evidence, not
  a separate historical-executable probe. _(previously #71)_
- [x] **152.** Test script initialization and re-execution. Focused checks
  exercise main-program initialization, fresh script globals, repeat runs and
  changed buffer inputs. Historical entry behavior was investigated in item 34. _(previously #72)_
- [x] **153.** Test runtime failure recovery and state isolation. Focused
  checks exercise routine and initialization failures, state restoration and
  a successful subsequent run. _(previously #73)_
- [x] **154.** Test utilities and unavailable service handling end to end.
  Focused runner checks cover enabled and disabled utilities, captured dialog
  requests returning zero, snapshot creation and an unavailable snapshot path
  reporting an error with state restored. Unavailable action history is also
  reported as a runtime error. _(previously #74)_
- [x] **155.** Compare compiler preprocessing and diagnostics with the original.
  Both compiled the same bundled Simple and reported a syntax error on the
  same invalid assignment. For a disabled `IFDEF` containing invalid syntax,
  the original reported a syntax error while the replacement preprocessed it
  successfully, consistent with the game's preprocessor. The original also
  rejected a duplicate declaration in an undefined branch and invalid syntax
  in an inactive `ELSE`; game-compatible mode accepted both. By user decision,
  the game-compatible mode is the default and an opt-in historical mode
  compiles without preprocessing. Both Compile and Run honor the setting,
  which persists across restarts. Focused tests cover these fixtures and the
  UI, runtime and debugger; this is not complete directive or diagnostic
  parity. _(previously #75)_
- [x] **156.** Compare callback validation and script compatibility with the
  original. Both compiled bundled Simple, reported its missing Placement
  callback, and rejected each of the five callbacks when its `var` argument
  was changed to a value argument. Focused workflow tests retain the same
  replacement fixtures; broader script compatibility is not established.
  _(previously #76)_
- [x] **157.** Compare script runtime behavior with the original as needed to
  verify compatibility. Both ran the same buffer probe twice with identical
  inputs and outputs, as described in item 175. Compare bytecode only if a
  concrete binary compatibility requirement or observed failure makes it
  necessary. The replacement uses the current PascalScript implementation;
  this focused probe does not establish complete runtime parity.
  _(previously #77)_
- [x] **158.** Verify random-dependent features behave correctly. Focused
  checks cover random assignment's player and army bounds, shared RNG
  consumption, and runner RNG isolation on success and failure, including an
  already-advanced stream. Script `URandom` tests cover positive, zero and
  negative arguments. Follow-up probes measured original Delphi LCG draws;
  the current FPC generator deliberately does not promise those sequences.
  _(previously #79)_
- [x] **159.** Compare buffer editing and clearing with the original. The
  original context has editable IN values, separate OUT values, and a
  “Clear all IN buffers” command that zeroes all 500 input slots. The
  replacement keeps shared editable inputs as the default, resets all inputs
  from the clear command, and reports run outputs separately; optional
  per-player inputs are an extension. Focused tests cover edits, clearing the
  first/interior/last slots, and preserving unrelated context. Evidence:
  original `TFCONTEXT.dfm` and `TfContext_cmdClearBuffersClick` /
  `TfContext_grdBuffersEditorDataToGrid` decompiles. _(previously #93)_
- [x] **160.** Compare random-assignment controls with the original. The
  original has a Random button and maximum-armies input defaulting to 1; its
  handler assigns all 42 territories to active players with 1..max armies,
  using the application's shared RNG stream. The replacement matches those
  controls and distributions, validates invalid input/no-active-player cases,
  and now consumes the shared stream without reseeding/restoring it. Focused
  checks cover valid bounds, single-player fallback, invalid state and RNG
  consumption. Exact historical random sequences remain unverified
  (conditional item 158). Evidence: original `TFCONTEXT.dfm`,
  `random-handler-decompiled.c`, and startup `Randomize` in shared
  `Globals.pas`. _(previously #94)_
- [x] **161.** Compare runner input/output buffers and initialization behavior.
  Default to the observed historical reset-from-input behavior unless evidence
  shows it was a bug; preserve input and output as distinct concepts for the
  test runner while reusing the game's buffer APIs and types where suitable.
  Implemented and checked: TRComp resets working buffers from edited inputs
  before each routine, retains those inputs across runs and reports changed
  outputs. The shared game-oriented runner retains its existing chaining
  behavior. A TRComp 2.0.4 executable probe ran `IncrementBuffer` twice:
  input buffer 1 stayed 222 and working output was 223 on each run; input
  buffer 500 stayed 333. The current workflow tests verify the same
  reset-from-input behavior. Main-program initialization was investigated in
  item 34. Do not assume the test-runner reset changes game
  persistence. Further comparison is conditional on a concrete need.
  _(previously #103)_
- [x] **162.** Verify button positions and visibility in the replacement.
  Focused dialog-layout checks cover all five buttons, tags and visibility.
  _(previously #108; prior preview only)_
- [x] **163.** Compare dialog keyboard behavior with the original. The
  recovered `TFUDIALOG` resource enables key preview, and its keypress handler
  closes on Escape with result 0. The shared `UDialog` form has the same
  handler, covered by the workflow test. The runner now displays the shared
  dialog and returns the selected button; see item 198. _(previously #109)_
- [x] **164.** Record the clipboard side effect as incidental. The shared
  game dialog path copies its log to the clipboard; TRComp's dialog path
  does not. Whether the original TRComp runner performed that side effect is
  unverified, and no active workflow requires it. _(previously #110)_
- [x] **165.** Write help for the replacement covering all implemented
  features, using both prior help files where appropriate. `TRComp.md` and the
  rebuilt editor/runner help document the context and script workflow, editor
  commands, tabs, search, debugger, preferences, log and remaining migration
  limits. _(previously #125)_
- [x] **166.** Test the improved TRComp with historical scripts. The recovered
  original `simple.trp` compiles and its assignment and placement routines pass
  focused context checks. Historical Alexander, Napoleon and Rambo compile
  and choose an unoccupied territory in a representative assignment context.
  Other scripts, callbacks and historical-executable equivalence remain
  unverified. The workflow runner accepts `--trcomp-simple <path>` and
  `--trcomp-historical-script <path>` for these focused checks.
  _(previously #126)_
- [x] **167.** Test the improved TRComp with current scripts and newer APIs.
  The current `tortoise.trp` compiles and its placement callback runs with
  empty test history; an attempted history read reports that history is
  unavailable. Focused runner checks also exercise `A09RelaxValues`, including
  an invalid array and recovery. These checks do not establish full strategy
  compatibility; imported action history is now available for focused
  history-dependent tests. _(previously #127)_
- [x] **169.** Document implementation choices and remaining differences.
  `TRComp.md`, the editor/runner help and `RECOVERY_NOTES.md` describe the
  implemented workflows, compatibility choices and evidence limits. _(previously #129)_
- [x] **170.** Verify the replacement build includes its required forms and
  resources. The application builds and starts; focused workflows construct
  the main editor, context, preferences, log and user-dialog forms, including
  the user-dialog form resource. External distribution assets are tracked
  separately in item 171. _(previously #130)_
- [x] **171.** Verify the distribution includes maps, compiler dependencies and
  help. Rebuilt `Doc\TurboRisk.chm` after the latest help-source edits, and
  staged `TRComp.exe`, `Doc` and `maps` in an isolated temporary package. The
  staged executable opened its main window and closed cleanly; the compiled
  help and maps directory were present, with no external PascalScript files
  needed for startup. A later packaged-GUI probe rejected an invalid script,
  compiled a valid script, rendered and retained the standard map, and ran a
  selected routine with its expected buffer output.
  _(previously #131)_
- [x] **172.** Test replacement application startup. An isolated copy of the
  built executable opened its main window and exited after a close request,
  using a temporary INI rather than existing user settings. _(previously #132)_
- [x] **173.** Document settings and file-format migration requirements.
  `TRComp.md` describes the supported INI settings, `.trp` files, TRD import
  limits and in-memory-only context. _(previously #133)_
- [x] **174.** Compare original and reconstructed editor workflows with
  identical inputs. The original opened and compiled the bundled Simple and
  found the three regex patterns in item 132, reporting the fourth absent.
  Replacement workflow tests load the same source, check those searches and
  compile it. The original probe used its GUI; the replacement test loads the
  editor directly. This focused comparison does not establish full editor
  workflow parity. _(previously #134)_
- [x] **175.** Compare original and reconstructed script execution with
  identical scripts. The original executable and replacement both ran the
  recovered `global-state-runner-probe.trp` twice with input buffers 1 and
  500 set to 222 and 333; each run returned buffer 1 output 223 while inputs
  remained unchanged. This targeted comparison does not establish general
  runtime equivalence. _(previously #135)_
- [x] **176.** Compare map/context effects of snapshot import. The recovered
  original loader has no map identity input; the replacement retains the
  selected map while importing TRD fields. Broader map-editor parity remains
  tracked under items 100–106. _(previously #136)_
- [x] **177.** Record snapshot-import differences and evidence limits. The
  recovered loader is Ghidra pseudocode rather than source, so inferred types
  and call boundaries remain uncertain; the observed field differences are
  recorded in items 178–180. _(previously #137)_
- [x] **178.** Compare omitted keys. The original loader reads only its
  recovered Status, CardUsage, player, current-player buffer, and territory
  fields; it does not restore first-turn/rank/turn-list data, map identity,
  starting-army values, or custom card rules. The replacement retains the
  selected map and does not claim full-game restoration. _(previously #138)_
- [x] **179.** Compare malformed values and regional floats. Historical
  `SaveGame` writes buffers using locale-sensitive `FloatToStr`; the
  replacement's `TryStrToFloat` follows the current format settings, tested
  with a comma decimal separator. Malformed buffer values are rejected
  atomically alongside the existing malformed-field checks. _(previously #139)_
- [x] **180.** Compare snapshot context fields omitted by the original. The
  recovered loader reduces card digits to a total and imports CTIV, but does
  not read `CardTrades` or rank. The replacement retains per-card counts and
  saved `CardTrades` when present; limitations are documented. _(previously #140)_
- [x] **181.** Exercise each callback end to end. The runner UI test selects
  each of the five callbacks, enters parameters and verifies its reported
  output; runner tests independently check returned arguments. _(previously #141)_
- [x] **182.** Exercise supported utility services end to end. Workflow tests
  cover utility flags, captured messages, logs and dialog requests, buffer
  updates and actual snapshot creation and import. TRComp captures dialog
  requests rather than showing the game dialog. _(previously #142)_
- [x] **183.** Test malformed scripts and invalid context. Tests check compiler
  diagnostics, inactive current player and invalid territory owner, followed by
  a successful run. _(previously #143)_
- [x] **184.** Test execution failure recovery. Tests exercise routine and
  initialization errors and instruction-limit failure, verify restored state
  and run another routine successfully. _(previously #144)_
- [x] **185.** Run focused compiler and runtime checks on final source.
  `C:\lazarus\lazbuild.exe tests\TRCompWorkflowTests.lpi` and
  `.\tests\TRCompWorkflowTests.exe --trcomp-workflow-tests` both passed on the
  current source. _(previously #145)_
- [x] **186.** Run focused context, log, preferences and UI checks on final
  source. The same focused workflow suite passed, including context lifecycle,
  parameter-grid, card-schedule, snapshot-import, routine-execution and
  debugger checks. _(previously #146)_
- [x] **187.** Investigate test failures and preserve validation evidence. The
  focused GUI suite intermittently reported completion-prefix and
  context-cancel failures in separate runs; immediate reruns passed. These
  failures need investigation before claiming stable validation. A later
  context accept failure showed the timer driver seeing its own edits as
  unexpected initial values; the driver now disables its timer when it finds
  the dialog. Whether this explains the earlier cancel failure is unknown.
  Completion now reports the caret and source line on failure, but its
  intermittent prefix failure remains unexplained. Thirty additional consecutive
  workflow-suite runs, then ten after the compiler-mode changes, passed without
  reproducing either failure. After the final player-context edits, eleven
  more runs passed on a separate Windows desktop that was not the input
  desktop. The completion test focuses a real editor, so the user's suggestion
  that concurrent typing or focus changes may have interfered is plausible,
  but has not been verified as the cause of the earlier failures. The user
  accepted the repeated passing results as sufficient to close this item
  despite the unresolved cause.
  _(previously #147)_
- [x] **188.** Keep output-folder recovery notes current after each meaningful
  milestone. Updated `RECOVERY_NOTES.md` with the latest editor compatibility
  changes and evidence limits. _(previously #148)_
- [x] **190.** Keep this checklist current and mark only verified completed
  items. This update records the verified bookmark and New-template changes,
  validation results, and remaining gaps. _(previously #150)_
- [x] **192.** Test and document the added IDE capabilities. Focused checks
  cover the implemented editor features, including multi-tab close/save,
  rejecting Save As to a file open in another tab, formatter undo and
  external-file conflict cases. Stopping a paused debugger after mutating a
  parameter, or during script initialization, now reports an interruption
  without publishing the parameter; a later run succeeds. The runner UI test
  exercises the actual Stop and Continue buttons. Additional UI checks verify
  Step into enters a called routine, Step over returns to the caller, and the
  variable display is populated. Tab checks verify independent breakpoints and
  canceling close after saving an earlier modified tab. Three full workflow
  runs with these checks passed on a separate Windows desktop. Earlier
  isolated stability evidence was accepted by the user for item 187. These
  focused checks do not claim exhaustive debugger or tab coverage.
  _(previously #168)_
- [x] **193.** Add focused automated tests for confirmed behavior; keep
  original-executable checks targeted under the user's permission. Focused
  workflow tests now verify historical bookmark shortcuts, bookmark movement
  on insertion and the New-script callback template. _(previously #180)_
- [x] **194.** Create `RECOVERY_NOTES.md` distinguishing recovered facts,
  inferences and information that could not be recovered. The notes in this
  directory summarize evidence limits and link back to this checklist.
  _(previously #181)_

**Current limitation:** the existing TRComp is the baseline, but historical
and modern feature parity has not been established. Successful prior checks
do not prove whole-program equivalence.
