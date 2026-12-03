# TRComp recovery notes

The checklist in this directory tracks the current implementation and its
remaining checks. The original recovery exports are separate session artifacts;
they are not bundled with this repository. Their `RECOVERY.txt` describes an
earlier experimental preview and is not a description of the current editor.

## Recovered and observed facts

- The executable distributed with the 2.0.5 release identifies itself as
  TRComp 2.0.4. Its extracted form resources and decompiled handler exports
  are preserved in the recovery artifact directory.
- A targeted original-executable probe observed the runner restoring edited
  input buffers before each run, and loaded a TRD fixture with player,
  territory and buffer values. The observed 42-territory adjacency matched
  the game's graph.
- The original runner identified default `String` parameter metadata, but the
  tested String parameter produced an Error dialog. Its body was not recovered.
  The combined scalar comparison below distinguishes this from the original's
  working `AnsiString` support; the current runner supports both.
- Historical editor help advertises regular-expression search, and its main
  form resource assigns `SynEditRegexSearch`; Search and Replace dialogs expose
  combo boxes. A targeted probe confirmed an accepted Find query appears in
  the combo history after reopening the dialog. Another probe found that an
  unmatched Replace query and its replacement text appeared in their
  respective histories after reopening. On the same bundled Simple script, original
  searches using a character class, whitespace quantifiers and a line-start
  anchor found matches, while a nonexistent pattern did not. The replacement
  passes focused checks for those patterns; broader regex equivalence remains
  unverified.
- The recovered original `simple.trp` compiled in the current runner and its
  assignment and placement callbacks passed focused context checks. This is
  not a comparison of all callbacks against the original executable.
- The original context form says an empty program means a human player, and
  an isolated original-executable probe confirmed `PHuman(1)` is true for the
  default context.
- In a further original-runner probe, the main block set buffer 1 to 77 and
  `IncrementBuffer` added 1. Selecting `IncrementBuffer` produced 1, not 78;
  selecting the runner's `Main` entry produced 0. The lookup defect explaining
  that failure is recorded below.
- An additional original 2.0.4 probe set a global to 77 in the main block;
  a named routine observed 0. The replacement's ordinary run initializes
  like the game, while its separate no-initialization command reproduces that
  named-routine observation. Its `[Main program]` entry executes the main
  block instead of reproducing the original's broken entry.
- Original 2.0.4 displayed enabled `UMessage` and `UDialog` calls modally;
  choosing the second of two dialog buttons returned 2. An enabled snapshot
  call displayed an information dialog and did not create a TRD in the probe.
  The replacement's GUI displays messages and dialogs, but deliberately keeps
  its snapshot-writing extension. Non-interactive calls without a dialog
  handler log requests and return 0.
- The original Help menu's compiled CHM context IDs 2000 and 2100 resolve to
  `tp_trcomp.htm` and `tp_api.htm`, respectively. The replacement provides
  these guide commands and routes source-editor F1 to known API topics.
- Historical help documents loading TRD snapshots and TRS saved games; the
  recovered file dialog instead filters TRD and TRG. Actual historical
  saved-game format support remains unverified. TurboRisk's recovered and
  current game sources write the same INI-style game fields; TurboRisk uses
  the TRG extension. TRSim writes TRD snapshots and SGL/SCL logs, not
  verified TRS files.
- The version 1.2 executable at repository commit `5eb912b` contains a main
  form whose File menu has New, End and Exit but no Save or Restore command.
  Its executable has no literal `.trg` or `.trs` extension; neither format is
  established as a version 1.2 output.
- The original and replacement compiled the same bundled Simple, rejected a
  missing Placement, a syntax error and five separate callback `var`-signature
  changes. An undefined `IFDEF` containing invalid syntax failed in the
  original but succeeded in the replacement's game-compatible mode. The
  original also rejected a duplicate
  declaration inside an undefined branch and invalid syntax in the inactive
  `ELSE` of a defined branch; game-compatible mode accepted both, while the
  replacement's historical mode rejected them. These focused observations do
  not establish behavior for every directive.

## Compiler and API comparison (checklist 37)

Item 189 is now a standing artifact-preservation instruction under safeguards,
not an unfinished feature. This follow-up resolves the concrete questions in
the old `compiler-api-feature-inventory.md`; that separate artifact is
preserved unchanged and its earlier statements about empty TRComp history
are superseded by the current imported-history implementation.

Observed compiler boundaries:

| Input or operation | Original TRComp 2.0.4 | Current TRComp |
| --- | --- | --- |
| Valid complete legacy fixture | Compile succeeds; Run opens and executes | Compile and Run succeed in both modes |
| Helper-only source without the five callbacks | Both Compile and Run reject it and list all five missing callbacks | Compile rejects it and now lists all five; Run supports isolated helpers |
| Missing Placement | Compile and Run reject it | Compile rejects missing callbacks; isolated Run does not require unused callbacks |
| Incorrect declared callback signature | Compile and Run reject it | Compile and Run reject it, including helper testing |
| Eight modern-only API names | Each rejected as an unknown identifier | All eight accepted in both compiler modes |

Original Run's gate is also visible in the recovered
`TfMain_mnuScriptRunClick` at `006169bc`: it calls the Compile handler
(`0060e890`) and opens the runner only on success. Existing evidence and
`TestHistoricalCompilerComparison` cover valid Simple, malformed syntax,
five callback `var`-signature changes and three conditional-directive cases.
Game-compatible mode preprocesses directives; historical mode treats them as
comments. Historical mode deliberately retains the current API/runtime and
is not an emulation of every original compiler property.

The current compiler previously stopped its missing-callback report after
the first missing declaration. `ValidateTRPSource` now reports all absent
callbacks together, matching the original's useful diagnostic behavior.
This does not change game-side compilation or make incomplete scripts valid.
Helper-only Run is retained as an intentional extension for existing isolated
tests; it still rejects incorrect signatures for callbacks that are present.
Help and `TRComp.md` make both distinctions explicit.

API evidence and bounded runtime coverage:

- Recompared literal registrations in preserved historical game source and
  current `Globals.pas`: 60 versus 68 unique APIs, with no changed normalized
  shared signatures. These counts alone do not prove runtime parity.
- The new shared fixture `tests\TRCompCompatibility.trp` invokes all 60 legacy
  API names. Original GUI Run and current Run in both compiler modes produce
  the expected buffer result 255. Its assertions cover invalid territory,
  player and continent indices, string returns, Boolean results, path
  by-reference outputs, random bounds rather than random sequences, and
  buffer indices 0, 1, 500 and 501. Utility switches and disabled calls
  execute without modal interaction; enabled dialogs/snapshots retain the
  separately recorded utility comparison, not a new whole-utility parity claim.
- Invalid strongest/weakest-front calls retain their output variables,
  whereas invalid shortest/weakest-path calls zero their outputs. The first
  fixture draft incorrectly expected both kinds to retain outputs, producing
  251 instead of 255 in the original. Historical/current source agreed on
  zeroing the path outputs; the corrected fixture passed in both versions.
  This was a fixture assumption, not a runtime defect.
- Individual original compiler probes reject `HCount`, `HGet`,
  `UPropagateEnemyCosts`, `A09RelaxValues`, `A09Vulnerability`,
  `A09AddContinentThreat`, `A09LoneTerritoryValue`, and `A09ConquestAttack`.
  The current compiler accepts all eight in either directive mode.
- Focused current runtime checks exercise native relaxation and vulnerability
  arrays, exact output values and by-reference resizing, both malformed input
  array lengths, successful recovery after errors, continent-threat counters,
  floating-point/native attack outputs under both card rules, and propagated
  buffer costs. Existing saved-game tests exercise imported `HCount`/`HGet`,
  invalid fields/indices, empty older saves, repeatability and live-history
  isolation. Context API checks cover player/card/continent values and
  assigning versus playing state.

Validation:

- `C:\lazarus\lazbuild.exe --quiet .\tests\TRCompWorkflowTests.lpi` passed.
- `C:\lazarus\lazbuild.exe --quiet .\TRComp.lpi` passed.
- `tests\TRCompWorkflowTests.exe --trcomp-compatibility-tests` passed on a
  separate Windows desktop. This bounded selector avoids the unrelated
  editor and tournament/strategy suites.
- Session probe `probe_original_compiler_api.py` passed its 12-case matrix
  on a separate desktop, using a temporary executable copy and read-only
  process inspection; the original executable hash was preserved. Structured
  output is retained as `original-compiler-api-results.json`.
- Rebuilt the CHM and checked packaged topics/links after the related help edits.

The modern scalar fixture initially used the combination-card expected value
in a progression-card context; it now explicitly checks each rule branch.
No native API algorithm was changed. Full language equivalence, every API
input combination, diagnostic-text/position equivalence, scalar runner
conversions (item 35), and exact random sequences remain unclaimed. The
bounded comparison closes item 37's identified gaps, not all conceivable
compiler or API research.

## Original Main entry defect

The original 2.0.4 `Main` selection fails because its display/compiler metadata
name is not the runtime's exported name. This is a confirmed original defect,
not evidence that the program's main block should be skipped when selected.

- `TfRun_FormShow` displays metadata name `Main Proc` as `Main`.
- `TfRun_cmdRunClick` converts the selected metadata name and passes it to
  the runtime lookup at `005b0f48`, then to execution at `005b0ae0`.
  The call at `0060683b` does not check the execution result.
- Read-only inspection of a running temporary copy found runtime export
  `!MAIN` at index 0, but no export matching `Main Proc`. The lookup returns
  the invalid procedure sentinel; the execution routine's invalid-index
  branch records error 9 (`erOutOfProcRange`) and returns false.
- A bounded, ASCII-only probe selected `Main`, `IncrementBuffer`, `CheckInit`,
  then `Main` again. Both `Main` attempts left buffer 1 at 0 and runtime error
  9. Both named routines resolved to valid exports and finished with error 0;
  `IncrementBuffer` produced 1. This also rules out a general failure to run
  routines or read their buffer output. The original executable's hash was
  unchanged.

The current runner's `[Main program]` path calls `RunScript` directly and
avoids the invalid name lookup. A GUI regression checks that the main block
runs exactly once and remains distinct from a user procedure named `Main`.
Ordinary initialization and the explicit no-initialization command are unchanged.
Session evidence: `probe_original_main_lookup.py`,
`original-main-lookup-results.txt`, `InspectMainLookup.java`, and
`main-lookup-analysis.txt`; prior recovery evidence:
`form-handlers-decompiled.c`, `runner-exception-handler-decompiled.c` and
`phase1-static-inventory\analysis\runner-abi-instructions.txt`.

## Help consistency review (checklist 41)

Reviewed current TRComp editing/running help, program structure and variables,
compiler-mode guidance, the legacy API family pages, action-history help, and
the map-package and save/restore topics relevant to TRComp. Compared the
recovered `help-205` topics directly where applicable; unchanged API pages
also establish which mistakes were inherited. The old
`phase1-static-inventory\analysis\help-topic-inventory.md` remains a historical
inventory, not a description of today's implementation.

Confirmed corrections:

- The variable guide said 100 buffers instead of `MAXBUFFER = 500`. Globals
  are reset when `ExecuteComputerTurnInternal` loads the player's script, not
  between every callback within that turn. Persistent state belongs in the
  per-player buffers. Ordinary TRComp tests instead load and initialize a
  fresh script for each selected routine.
- Old warnings that mixed integer/double comparisons and fractional `/`
  results necessarily abort are false for the current runtime. A bounded
  ASCII script exercised both comparisons, a fractional division, and the
  difference between comparing 17 with 17.5 and with `Trunc(17.5)`. The
  existing `--trcomp-buffer-probe` path passed twice through `RunTRPRoutine`
  and produced buffer output 223 from input 222. This does not establish
  every historical scalar conversion (conditional item 35 remains; the
  bounded compiler/API follow-up is recorded above under item 37).
- `UDialog` separates button positions with semicolons, not commas; empty
  positions retain their return numbers. Game-GUI log-to-clipboard behavior
  is not performed by TRComp's handler. Enabled GUI dialogs remain
  interactive; runner callers without a handler capture the request.
- `USnapShotOn` linked its Off command to `ULogOff`; the target is now
  `api_usnapshotoff.htm`. The Off page described logging instead of disabling
  snapshot creation. Snapshot help also describes collision suffixes.
- `TArmies` returns the stored count even for unowned territories.
  `TFront`, `TFrontsCount`, `TIsFront`, `TPressure`, and strongest/weakest
  front candidates use ownership relative to the current player and can
  include unassigned neighbors. The old strongest-front exclusion was not
  implemented. `TPathToFront` also returns 0 when no owned route reaches a
  front. These descriptions now match `ExpSubr.pas` and `Territ.Confine`;
  no game behavior was changed. The territory API index uses consistent
  descriptions and now links the previously omitted `TPathToFront` page.
- `CAnalysis` had a truncated ET description and omitted EA entirely.
  `CLeader` actually selects by `territories * 1000 + armies`, rather than
  a strict territory-first ordering for arbitrarily large army counts.
  Its score, equal-score ordering, and empty-continent results are now
  explicit; the continent API index uses the same description.
- TRComp's run topic and `TRComp.md` retained tree-only F1 wording despite
  source-identifier help. The routine-list help now mentions `[Main program]`.
  Context editing no longer implies editable full turn information.
- Program-header conventions are distinguished from compiler requirements;
  game-compatible and historical compiler modes are no longer presented as
  interchangeable validation. Removed an unsupported testing superlative
  from the historical TRComp fallback notice.
- Game save/restore help no longer claims absolutely everything is saved:
  map identity and script source are not included. It distinguishes full
  TurboRisk restoration from limited TRComp context import and covers
  restoring at startup. Map dependency descriptions include optional vector
  backgrounds, and relevant HTML no longer displays Markdown delimiters.

Rebuilt `Doc\TurboRisk.chm` with the documented Free Pascal `chmcmd` workflow.
The source-link check covered 114 HTML/navigation files, including fragment
anchors. Extracted all 112 compiled HTML topics, compared them byte-for-byte
with their sources, and checked their packaged local targets. The numeric
probe input is retained as session evidence in `help-numeric-probe.trp`;
the existing test executable's `--trcomp-buffer-probe` run passed.
The recovered help and original executable were not modified. No runtime
implementation was changed for this review. Exhaustive unrelated help,
original clipboard parity, all compiler/API edge cases, and all scalar
conversions remain outside this bounded documentation pass.

## Inferences and implementation choices

- Decompiled routines and form resources inform behavior but are not original
  source code; inferred types, boundaries and execution paths may be wrong.
- The replacement reuses the game's script APIs and territory graph, while
  isolating routine execution and adding optional per-player buffer inputs,
  source tabs and debugger controls. These extensions are not historical
  parity claims.
- Bookmark shortcuts now match the recovered main-form resource:
  Ctrl+Shift+1..9 sets a bookmark and Ctrl+1..9 navigates to it. The replacement
  also exposes bookmark 0, an extension beyond the historical help/resource.
- Find and Replace now keep in-memory dropdown histories, including unmatched
  queries, following the confirmed historical behavior. Exact history limits,
  ordering and cross-session persistence have not been compared.
- Stopping a paused debugger run reports an interruption and leaves output
  parameters unchanged, including when execution stops during initialization.
  Focused tests exercise Stop and Continue through the runner's debugger
  dialog and a later successful run. Additional UI tests step into and over a
  called routine; tab tests cover independent breakpoints and canceling close
  after an earlier modified tab was saved.
- By user decision, game-compatible preprocessing remains the default; an
  opt-in historical mode compiles the source without preprocessing for both
  Compile and Run. Focused UI, runtime, debugger and preference-persistence
  tests cover the choice.
- New players now default to human. Editing or choosing a program updates the
  computer flag from its presence; a later explicit override and imported
  computer status remain supported.
- API tree hover hints show registered signatures and concise purposes based
  on the help topics. The follow-up below observes five original node hints;
  exact tooltip appearance/timing and exhaustive wording parity remain unclaimed.
- The main toolbar uses icons extracted from the original form's `imlToolbar`
  image list; Save As uses the Save icon with an added red dot. The user
  confirmed permission to reuse these assets. `TRCompToolbar.png` contains the
  color and transparency data; regenerate the embedded `TRCompToolbar.lrs` with
  `lazres TRCompToolbar.lrs TRCompToolbar.png` after changing the image.
- The toolbar now includes the original file, undo/redo, clipboard, find,
  indentation, compile, run and context actions in their recovered order,
  plus Save As. Buttons are icon-only with hints and no extra group gaps.
- File > New now creates a starter script with the five required callbacks,
  matching the callback stubs visible in the recovered New handler; the new
  template does not leak into a document's undo history.
- Rebuilt the compiled CHM after the editor-help updates. A staged package
  containing the executable, `Doc` and `maps` opened and closed successfully.
  A later packaged-GUI probe compiled valid and invalid ASCII scripts, loaded
  and rendered the standard map, retained it when reopening the context, and
  ran a selected routine. This exposed and fixed a missing routine-list refresh
  after opening or reopening a file.
- TRD files are treated as error-context snapshots, not complete saved games.
  TRG import accepts files with the verified TurboRisk INI save structure,
  loads all player buffers and card schedules, and is tested with files from
  the current game's SaveGame serializer. This does not establish an
  independent historical TRS format, and TRS import is not supported. The
  current documentation lists fields retained or unavailable on import.

## Saved-game history and play

- An original TRComp compiler probe accepted a baseline script but rejected
  `HCount` and `HGet` as unknown identifiers. These APIs are newer extensions;
  that probe does not establish whether the original internally preserved
  any other form of action history.
- TRD and TRG contexts import available action events without modifying live
  game history; repeated routine tests and runner-created snapshots retain
  them. Older files with no history remain empty.
- TRComp can launch a saved game in TurboRisk, which restores it after startup
  using the same restore path as its File menu. The save does not identify its
  map, so the correct map must already be selected in TurboRisk. The chooser
  defaults to the TurboRisk executable's folder. An end-to-end staged GUI
  probe selected a save through that chooser, restored a human turn, accepted
  a placement, and advanced to the next human player.

## Combined constants/state and scalar comparison (checklist 29 and 35)

The shared `tests\TRCompScalars.trp` fixture was run through the original
2.0.4 GUI on a separate Windows desktop and the current runner. The original
executable and its settings/help were copied into a temporary directory;
only UI messages and read-only process inspection were used, and the original
executable's SHA-256 was unchanged. Scalar probes actually clicked the routine
list and edited/read the grid, rather than treating metadata as conversion
evidence. The session artifacts `probe_original_scalars.py` and
`original-scalar-state-results.json` preserve the bounded probe and results.

### Scalars

| Type/case | Original observation | Current behavior |
| --- | --- | --- |
| Byte, ShortInt, Word, SmallInt, LongWord, Integer | Inputs 7/3, unchanged value input 7, `var` output 5, result 9 | Same values; signed minima and unsigned maximum also checked |
| Single, Double, Extended | Inputs 2.5/1.25, unchanged value input, `var` 3.25, result 7.25; outputs have twelve decimal places | Same values; current formatting retained |
| Currency | Same fractional input/writeback/result values | Fixed-point input/result formatting; a large four-decimal value is retained exactly |
| Int64 above Double's exact range | Both inputs exactly 9007199254740993; in-script checks confirm `var` 9007199254740995 and result 9007199254740996, but the grid displays 3 and 4 | Full input, writeback and result integers preserved |
| LongWord input 4294967295 | Grid retains that text, but the routine receives 0 | Routine receives 4294967295; 4294967296 is rejected |
| AnsiString | Spaces retained in ` hello `; `var` becomes `var:local`, result `var:local!` | Same ASCII values and whitespace behavior |
| Boolean parameters | Metadata type 129; both numeric 1/0 and textual True/False inputs cause an Error dialog before the body runs | True/False supported |
| Default String parameters | Metadata type 28; Error dialog before body runs | String values supported |
| No-parameter default-String / Char function result | Body runs, result cell is blank | String result shown; GUI rejects Char explicitly before execution |

Recovered input conversion at `006062ec` rejects selectors above 24, which
explains the observed Boolean/default-String failures. The output converter
at `00606428` has unsupported cases, while the result call sites at
`0060688e`/`006068d9` ignore its return status. Blank results are now dynamically
confirmed, not inferred from that code alone. The visible Error dialog body
was not captured; its exact displayed wording is not claimed.

The comparison exposed a current-runner bug as well: PascalScript's
`RunProcPVar` returns local value-parameter copies in addition to reference
parameters. The runner previously copied both back, displaying 1 instead of
the entered 7 after the Byte routine assigned its local value parameter.
It now respects the compiled declaration's parameter modes and copies back
only reference/out values. Currency previously passed through Double parsing
and generic Variant formatting; it now uses Currency parsing and formatting
without losing four-decimal precision. Nonfinite floating inputs, Single
overflow, out-of-range Currency/integer inputs and malformed numbers fail
explicitly before routine execution.

These are supported-behavior checks, not complete type-system equivalence.
All aliases, non-ASCII encodings, locale combinations, user-defined types,
arrays and floating boundary/rounding combinations were not compared.
The current GUI's Real/Extended input and Variant result boundary remains
Double precision, not an 80-bit compatibility promise. Char and aggregate
parameter/result types remain explicitly unsupported by the GUI. Historical
compiler mode changes directives, not these conversion decisions.

### Constants and state

The public continent mapping is now checked territory by territory:
North America ID 1 = territories 1-9; South America ID 2 = 10-13;
Europe ID 3 = 20-26; Africa ID 4 = 14-19; Asia ID 5 = 27-38;
Australia ID 6 = 39-42. The corresponding bonuses are 5, 2, 5, 3, 7, 2.
This supplements the previously verified 42-territory adjacency graph.

The original snapshot probe selected player 2, loaded three cards and CTIV 17,
and used progressive rules. Script-visible outputs were current player 2,
combination false, conquest false, CTIV 17, total cards 3, active count 10
and shared input buffer 500 = 333. Omitted player sections default to active;
the current loader already uses that same default. Clicking combination and
conquest yielded combination true, conquest true and CTIV 0 without changing
the current player, card count or shared buffer. Current checks reproduce
these relationships in both compiler modes. Existing tests separately cover
shared-input reset on repeated runs, separate-player input extensions,
imported CTIV overrides, custom schedules and restoration after success/error.

The old `state-constant-audit.txt` is an earlier investigation inventory,
not a remaining feature list. Its relevant sizes reconcile with the source
and completed probes: 10 players, 42 territories, 6 continents, at most
6 borders, 500 buffers and 5 dialog button positions. The original form's
initial 101 buffer rows do not override its FormCreate reset to 501 rows
(header plus 500 buffers). The map record layout reserves 20 flood-fill
points; current map loading rejects counts outside 0-20. Unsafe malformed
original maps were not executed, so original enforcement of that bound is
not claimed.

The current game's eight-entry progressive trade schedule and increment,
and its separate combination values, are retained. The original TRComp
context exposes per-player CTIV, not a verified complete schedule; it is
not evidence for a new hardcoded historical progression. Explicit imported
CTIV and the current automatic/custom schedule are therefore kept distinct.
The compact original player-context records are not treated as the current
game's `TPlayer` memory layout.

Validation: the original scalar/state matrix passed, including independent
in-script Int64 checks and original-binary hash preservation. Current TRComp
and workflow-test builds passed; `--trcomp-scalar-state-tests` and the adjacent
`--trcomp-compatibility-tests` passed. The scalar/state selector includes the
shared fixture, GUI integer/Currency/finite validation, exact continent tables,
custom schedules, per-player buffers, maps, snapshot imports, routine-state
restoration and invalid-context checks. Items 29 and 35 are complete for this
measured scope; the item 28 ABI follow-up is recorded below.
The rebuilt CHM passed checks for 114 source/navigation files and 362 local
links; its 112 compiled topics matched the source files byte for byte.

## Calling conventions and type boundaries (checklist 28)

The earlier `calling-convention-type-inventory.txt` and
`phase1-static-inventory\analysis\calling-conventions.md` are historical
investigation snapshots. Their open questions were reconciled with the
compiler/API, scalar and state work above, then checked against the remaining
required interfaces. They do not require reconstructing all 81 inventoried
event handlers or all 67 candidate helpers. Those overlapping inventories
include component/internal routines whose complete reachability is unknown.
The historical artifacts were not rewritten.

### Machine ABI versus the script interface

Read-only inspection of the actual executables confirmed original TRComp is
I386 PE32 (machine `014c`, optional header `010b`) and current TRComp is AMD64
PE32+ (`8664`, `020b`). The current application recompiles Pascal sources and
uses its own framework/runtime; it does not call into the original executable.
Original object pointers, VCL method layouts and context-record offsets must
not be copied into the current process as native declarations.

The checked original converter instructions support register arguments:
input helper `006062ec` receives the grid string in EAX, selector in DL and
runtime-slot address in ECX, and returns a zero/nonzero success indication
in EAX/AL. Its caller at `0060670d` checks AL. Output helper `00606428` receives
the runtime value, selector and output-string address through the same
register positions. Callers at `0060688e`/`006068d9` ignore its success result.
These instruction facts supersede the decompiler's inferred `void` return;
they do not establish every underlying helper prototype or ownership rule.

The type-17 output path calls the value getter at `006064d8`, overwrites EDX
with a string-temporary address, and calls the same formatter used by the
32-bit integer cases. This is consistent with the scalar probe's exact
in-script Int64 arithmetic but displayed truncated results 3 and 4. It does
not justify copying inferred C prototypes or that truncation into the
replacement.

Current `ScriptSetup` registrations use `cdRegister`, but this is handled
by the architecture-specific PascalScript bridge, not by forcing Win32
EAX/EDX/ECX arguments on Win64. `uPSRuntime.pas` selects `x64.inc`;
its Windows path assigns integer/pointer positions through RCX/RDX/R8/R9,
floating positions through XMM registers and remaining arguments through
the stack. `PascalScriptFPC.inc` enables the FPC hidden string-result
parameter before ordinary arguments. The bridge handles this when returning
native `TName`/`PName` strings. Script Integer/LongInt data remain 32-bit;
addresses use the current build's pointer-sized `IPointer`.

### Callback argument and reference modes

The shared `tests\TRCompScalars.trp` fixture now includes distinguishing
callback bodies. Each records its incoming values before changing parameters,
so successful invocation alone cannot conceal reordered or zeroed arguments.
Original metadata identified every callback integer as type 6, with these
reference flags and actual grid results:

| Callback | Inputs | Reference flags | Outputs |
| --- | --- | --- | --- |
| Assignment | -7 | 1 | 4 |
| Placement | -7 | 1 | 6 |
| Attack | -7, -11 | 1, 1 | 10, 8 |
| Occupation | -7, -11, 5 | 0, 0, 1 | -7, -11, 28 |
| Fortification | -7, -11, 5 | 1, 1, 1 | 22, 20, 42 |

Occupation assigns 101/102 to its local value parameters; neither value is
written back, while its third parameter is. The current runner produced the
same inputs and outputs in both compiler modes. These results connect the
recovered callback declarations and `@`/`!` export modes to actual runner
marshalling, including the correction preventing by-value writeback in item 35.
They are not a full-game callback simulation.

The fixture's `NativeAbi` routine also produced 31 in the original and both
current modes. It checks positive `CAnalysis` calls with four distinct output
positions after the continent input (including the fifth machine argument),
managed string results from `TName`/`PName`, true and false native Boolean
results, and an exact negative fractional Double passed through
`UBufferSet`/`UBufferGet`. Item 37's broader legacy API fixture and current-only
native scalar/array checks provide complementary coverage. Modern APIs are
not claimed to exist in the original.

### Typed event and managed-value boundaries

Recovered `UDialog.pas` declares ordinary Sender notifications and
`FormKeyPress(Sender; var Key: Char)`. Checked original method/register
evidence and a two-byte key access are consistent with that Delphi build;
they do not make a current LCL key a two-byte native character. Current code
uses the compiler/framework's declared event types, not hand-built old method
frames. Existing focused event checks cover:

- Sender/button identity and dialog Escape handling.
- `var Word` F1 consumption and `var TWinControl` editor selection.
- replacement-action enum outputs and close-query cancellation.
- mouse button/coordinate delivery and resulting territory edits.

Native strings, arrays and records are also not interchangeable byte layouts
between the two executables. Snapshot/map readers populate current typed
fields rather than overlaying compact original records. Current modern-array
adapters use shared Pascal types and validate required lengths; focused checks
cover input preservation, output resizing, explicit errors and a subsequent
successful call. Tested native errors are signalled through the script runtime
rather than relying on arbitrary exceptions unwinding the native call bridge.

### Validation and disposition

The current workflow test build and `--trcomp-abi-tests` selector passed on
an isolated desktop. It runs the new callback/native fixture plus existing
compiler/API, modern native binding, parameter-grid, dialog, help-key,
replacement-action, close-query and map-event checks. The workflow selector
also includes the new callback check.

`probe_original_scalars.py --abi-only` passed on a fresh temporary copy of
the original, checking all five callback metadata/value/output layouts and
the positive native fixture. The original executable's SHA-256 was unchanged.
`original-abi-results.json` preserves those observations separately from the
earlier scalar results. An initial combined probe stopped on an unexpected
modal response while resetting after an unsupported String test. The fresh
ABI-only probe avoids that unrelated failure sequence; its exact cause is
not established, and it is not evidence of a current-version defect.

No additional current ABI defect or unresolved required signature was found.
Unverified details remain: complete managed-string ownership/exception paths
inside original helpers, unused/component event prototypes and reachability,
other CPU/compiler targets, all string encodings, Extended precision and
arbitrary native exception unwinding. These are explicit research limits,
not missing features or a claim that every machine-level ABI has been rebuilt.
Item 28 is complete for the required, measured interfaces.

## Conditional follow-up investigation

The user requested the remaining source-edit/status, TRS, search/hint, random
and clipboard questions be investigated together. The original inventory
snapshots remain unchanged; this section describes the current implementation
and the additional bounded evidence, not a new whole-program parity claim.

### Source edits and imported player status

The shared `tests\TRCompFollowups.trp` and isolated original probe establish:

- Two calls in one original runner session returned marker/counter pairs
  `[101,1]` and `[101,2]`: input buffers reset, but script globals persist.
  The main editor was disabled while the modal runner was open. After closing
  it, using Find and typing `202` over `101`, reopening Run returned `[202,1]`.
  This verifies actual editor changes, recompilation and global reset, rather
  than merely reopening a different file.
- Current runs compile the supplied current source and create fresh globals
  each time, including no-initialization tests. Repeated calls return counter
  1 without initialization and 71 after the fixture's main block sets it to
  70. Editing the marker returns 202 in either compiler mode. Keeping runs
  independent is intentional, not full emulation of the old session lifetime.
- Two imported TRD contexts cover fully assigned and partly unassigned maps,
  an inactive player owning territory, an active player without territory,
  an omitted player section, human/computer flags and name/program values.
  Original active/alive counts were 4/2 while playing and 4/4 while assigning.
  Inactive owners remain not alive; omitted player 10 defaults active/human.
- Both versions discard a human player's supplied program and normalize a
  computer program's API name to lowercase. Original context opening turns an
  explicitly computer player with an empty program into human; its API-name
  result becomes `human`. The current import and context round trip retain
  that explicit computer flag and empty program. This preserves the already
  supported imported-status/override behavior rather than silently normalizing
  the user's data. The ordinary empty/nonempty program-edit behavior is unchanged.

Current regressions exercise these imports through context editing and execution,
and source edits/repeated runs in both compiler modes. Existing TRG import
coverage is retained separately; the original status fixtures above were TRD.

### Search and API hints

On the shared comment `cat scatter Cat cat`, original Find accepted `scat`
normally but reported no match with whole-word enabled. `CAT` matched without
case sensitivity but not with it. Literal `c.t` did not match; the same query
with regex enabled did. Searching for `ProbeCalls` within the selected
`scatter` reported no match. These supplement the earlier query/replacement
history and character-class, whitespace and anchor observations.

A separate read-only probe expanded the original API tree and sent mouse
movement messages over actual nodes. Its assigned Hint values contained both
signatures and purposes for TArmies, TBorder, TBordersCount, TContinent and
TDistance, including range details and multiline distance text. This confirms
the original hover content rather than inferring it solely from help/resources.
Current API hints deliberately use current registered signatures and corrected
help descriptions; literal wording, all regex dialects and tooltip timing are
not compatibility requirements. Current search/completion/contextual-help
regressions remain part of the bounded selector.

### Random sequences and a current isolation defect

Original helper `004048e0` reads/writes seed `00621008`, multiplying it by
134775813 and adding 1 modulo 2^32. Two consecutive four-call `URandom` probes
with bounds `[1000,0,-1,1]` matched that LCG exactly, including the integer
high-product scaling, fractional scaling by 2^32, final seed and continuation
into the second call. The original runtime does not reset that stream per
routine. This is measured original behavior, not an FPC sequence guarantee.

The current FPC 3.2.2 RTL uses MT19937 with a private 624-word state and index.
Saving/restoring `RandSeed` alone does not save that state. A new regression
advanced the host generator 620 draws, ran a routine, and compared the next
eight draws across the state boundary. It failed before the fix despite the
previous fresh-seed/scalar-restoration checks passing.

Each routine runtime now binds `URandom` to its own `TTRCompRandom` instance,
adapted from the RTL's public-domain MT19937 implementation. It never advances
or reseeds the host generator. Ordinary game registration and map-assignment
randomness remain unchanged. Successful and failing runs preserve an already
advanced host stream in both compiler modes, with both initialized and
not-yet-initialized utility state. A 1,300-draw mixed integer/fractional test
crosses two MT state updates and matches the current seeded native generator.
Runtime failures, debugger cleanup and existing native API checks remain covered.
Normal GUI runs use a fresh time-derived seed; a harness can explicitly seed
tests. Neither identical GUI inputs nor historical compiler mode promises
identical random choices or the original Delphi sequence.

### TRS evidence and clipboard disposition

The preserved 2.0.5 archive contains no TRS or saved-game fixture; repository
history searches found no tracked TRS/TRG fixture. The available archived 1.3
release `turborisk.1.zip` also contains no such save. Its unpacked PE contains
neither extension, and the only collected Save/Restore strings were GDI
SaveDC/RestoreDC, not a verified saved-game producer. Archive SHA-256:
`ce8e2939f58ea4bb1352f2806627c7b50c55e2b95648c859a95c263f543b0611`.
Together with the earlier 1.2 and 2.0.5 source/resource review, this establishes
no independent TRS producer in the available evidence. It does not prove that
none ever existed or that renaming a file establishes its format. TRS remains
explicitly rejected; current TRD/TRG import behavior is unchanged.

Current TRComp's enabled UMessage/UDialog branches capture/show their requests
without entering the separate game branches that copy the log to the clipboard.
Keep that non-destructive distinction and explicit editor clipboard actions.
Creating a private window station for an original clipboard probe returned
access denied. A separate desktop alone does not isolate a window station's
clipboard, so no original utility/clipboard probe was run against the shared
user clipboard. Original runtime clipboard parity remains unverified, not a
missing requirement or a reason to add an incidental overwrite.

Evidence and validation:

- Session `original-followups-results.json` records source edits, status, search
  and original LCG outputs; `original-hints-results.json` records live hints.
  Original probes used temporary executable copies, normal UI messages and
  read-only process inspection; the original executable hash was preserved.
  A Python ctypes property-enumeration attempt aborted in the harness; its
  specific orphaned probe process was stopped, and a replacement using verified
  VCL window properties succeeded. This was not a current TRComp crash.
- `C:\lazarus\lazbuild.exe --quiet .\tests\TRCompWorkflowTests.lpi` and
  `tests\TRCompWorkflowTests.exe --trcomp-followup-tests` both passed. The latter
  ran on a separate Windows desktop and includes
  source/status/RNG, editor hints/search, saved games, callback/native interfaces,
  routine cleanup and debugger paths, without tournament/strategy suites.
- `C:\lazarus\lazbuild.exe --quiet .\TRComp.lpi` passed.
  Rebuilt `Doc\TurboRisk.chm` with `chmcmd .\TurboRisk.hhp` from
  `Doc\HelpSource`; all 112 extracted compiled topics matched their source
  byte-for-byte, including the updated run guide. `git diff --check` passed.

## Remaining unknowns

- Full compiler, script, dialog, editor and runtime equivalence has not been
  established. Owner-drawn historical menu labels were not recoverable by the
  attempted menu enumeration.
- Exhaustive search dialect/tooltip timing equivalence, an independent TRS
  fixture or producer, and original runtime clipboard side effects remain
  unverified. The requested bounded follow-up findings and intentional
  differences are recorded above; these limits are not unimplemented features.
- The context lifecycle test driver fired more than once for the same dialog,
  seeing its own edits as unexpected initial values; it now disables its timer
  when it finds the dialog. Whether this explains every earlier context failure
  is unknown. A separate intermittent completion-prefix failure remains
  unexplained; its test now reports the caret and source line if it recurs.
  Thirty additional consecutive workflow-suite runs, followed by ten after the
  compiler-mode changes, passed without reproducing either failure, but their
  earlier root cause is not established. After the player-context edits, eleven
  further runs passed on a separate Windows desktop, distinct from the input
  desktop. The completion test focuses a real editor; the user noted that
  concurrent typing or focus changes might have interfered with earlier runs.
  That is plausible, but these isolated passes do not establish the cause. The
  user accepted the repeated passing results as sufficient to close the
  intermittent-failure investigation.
- No numbered checklist task remains open. The requested conditional review
  has explicit dispositions above; passing focused checks is not evidence of
  whole-program parity.
