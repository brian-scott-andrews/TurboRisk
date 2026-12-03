# TRComp TRP editor and compiler

TRComp is a desktop editor and routine tester for TurboRisk player (`.trp`) scripts. Its layout follows the legacy TRComp guide: a categorized TurboRisk API browser and a live procedure/function list at left, a Pascal editor in the center, and compiler messages at the bottom.

Build it with Lazarus:

```powershell
C:\lazarus\lazbuild.exe .\TRComp.lpi
```

For a standalone layout, put `Doc\TurboRisk.chm` and the `maps` directory
beside `TRComp.exe`; maps need their companion bitmap or vector artwork.
PascalScript is built into the executable. An isolated staged package was
checked through the GUI for startup, compiling valid and invalid scripts,
loading the standard map, and running a selected routine. This is not exhaustive
verification of every packaged feature.

Run `TRComp.exe`, open or write a `.trp` file, and select **Compile**. The results pane displays compiler errors and hints. A successful compile also checks that `ASSIGNMENT`, `PLACEMENT`, `ATTACK`, `OCCUPATION`, and `FORTIFICATION` are present and have the declarations expected by TurboRisk. Double-click an API name to insert it, or double-click a listed procedure/function to jump to its declaration.

**Edit > Preferences > Compiler** selects conditional-directive behavior for
both Compile and Run. **Game compatible** (default) uses the game's
preprocessor. **Historical TRComp** compiles conditional directives as comments,
matching focused original-compiler observations. In historical mode the game
may compile and execute the same script differently. The selection is saved in
the `[Compiler]` section of `TRComp.ini` when the window closes.
Historical mode changes directive handling, not the current runtime or API
catalog; modern APIs remain available in either mode.

Compile lists all missing game callbacks together. Unlike original TRComp,
the routine tester also accepts helper-only or incomplete source; any game
callback that is declared must still have the correct signature. An isolated
routine passing does not establish that the source is a complete playable TRP.

Select a procedure/function and choose **Run** to test it. Select **[Main program]** to run only the main block. Normal named-routine tests run the main block first, like game initialization. Choose **TRP > Run selected routine without initialization...** to reproduce the behavior observed in original TRComp 2.0.4. TRComp asks for a test context (players, territory owners and armies, player buffers, card rules and trade schedules, and an optional snapshot message), then prompts for the routine's parameters. The parameter grid keeps parameter names and types read-only; only value cells are editable. String, Boolean, integer and floating-point values are validated when you run the routine. Invalid values stop the run and leave an explanation visible in the results pane. This `TStringGrid` replacement for the historical `TKGrid`/`TEdisNumEdit` controls validates on submission rather than restricting keystrokes as you type.

Every run compiles the current editor text and creates fresh script globals,
including without initialization. The original runner retained globals between
calls while its modal runner stayed open; closing it, editing and running again
recompiled the source and reset them. The current runner deliberately keeps
tests independent rather than retaining that hidden state.

Value parameters retain their entered values in the results; only `var`
parameters are written back. Signed integers and `Int64` retain integer
precision, including values above Double's exact-integer range. `Currency`
uses fixed-point parsing and result formatting with up to four decimal places.
Floating-point inputs must be finite; `Single` inputs must also fit its range.
The GUI's `Real`/`Extended` input and Variant result boundary uses Double
precision, not a promise of the original 80-bit Extended range.
`Char`, arrays and user-defined parameter/result types are not supported by
the parameter dialog and produce an explicit diagnostic.

Original-runner probes verified numeric and `AnsiString` value/`var`/result
conversions, but exposed truncated large `Int64` outputs, zeroed unsigned
boundary inputs, rejected Boolean/default-String parameters, and blank
default-String/Char results. These original defects are not compatibility
requirements; the current runner supports Boolean and String values and
correct large integer results.

**Load TRD/TRG...** imports `.trd` error snapshots or `.trg` files containing
TurboRisk's INI-format saved-game data. Both import player/card state, colors,
keep-log and card-handling settings, utility flags, and territory ownership and
armies. TRD import loads the current player's buffers; TRG import loads separate
buffers for every player and the saved card-trade schedule. The **Message** tab
displays the imported error message read-only. Imported color, keep-log,
card-handling, utility values and available action history are retained but
cannot be edited in the context dialog. Neither import restores map identity,
player rank, first-player or turn order, starting-army rules, or a full game.
TRD also leaves the existing card-trade schedule and other players' buffers
unchanged. When present, the replacement retains per-card counts and
`CardTrades` values beyond the historical context's total-card count and `CTIV`.

TurboRisk saves games as `.trg`. Historical help mentions TRS, but no
independent TRS fixture or producer has been verified; TRS import is not
supported.

To play a saved game, choose **File > Open saved game in TurboRisk...**.
TurboRisk must be installed beside TRComp, with its normal assets and player
scripts. Saves do not record the map identity: select the correct map in
TurboRisk before opening the save.

Updated `var` parameters, a function return value, and captured `UMessage`,
`ULog`, and `UDialog` calls appear in the messages pane. When `USnapShot` is
enabled, `UTakeSnapshot` writes a `.trd` file under `Dump` and reports its path,
unlike original TRComp, which displayed a message instead.
Enabled `UMessage` and `UDialog` calls also open dialogs, and `UDialog` returns
the chosen button number. Non-interactive runner calls capture the request and
return 0 when no dialog handler is supplied.
TRComp's utility dialogs do not copy the log to the clipboard. Clipboard editing
remains an explicit editor action; the game's separate dialog side effect is
not reproduced in the routine tester.
Routine execution does not start a full game simulation. The runner stops a
test after 10,000,000 PascalScript instructions across script initialization and
the selected routine, and reports when the limit is exceeded. This limit
applies only to TRComp tests, not scripts running in a game.
Imported history is available through `HCount` and `HGet` in repeatable,
isolated tests and is preserved in runner snapshots. Synthetic contexts and
older saves without history have no recorded actions.
The **File** menu and toolbar provide **New**, **Open**, **Save**, and **Save As**. **New** starts a script with the five required callback stubs; each new or opened file has its own tab. **File > Reopen** reloads the current file. TRComp prompts for each unsaved tab on close and asks before overwriting a file changed externally since it was loaded or saved. Save As cannot target a file already open in another tab.
The icon-only toolbar uses the recovered original icons, with tooltips for
file, edit, search, indentation, compile, run and context actions. Save As
uses the Save icon with a red corner dot because the historical toolbar had
no Save As button. **TRP > Test context...** also opens the context editor
without running a routine.
Undo history, bookmarks, breakpoints, the caret and selection stay with their
tab. Bookmarks 1–9 use Ctrl+Shift+number to set and Ctrl+number to navigate;
bookmark 0 is also available from the menu. Switching tabs resets the current
selection-only search scope.
The source editor highlights the current line and shows the caret's line and column in the toolbar. Edit and TRP menu commands enable or disable as applicable: undo/redo follow editor history, cut/copy follow the selection, paste is available when the editor is writable, and Find, Compile, Run, and bookmark commands follow their current inputs and selection.

The **Card trade schedule** tab edits the combination value for each set, the progressive value for trades 1–8, and the increment after trade 8. It initially displays the game's current rule values; saved test contexts use their own edited schedule without changing the global game rules. Schedule values must be nonnegative integers. TRD imports do not replace the schedule; TRG imports do.

On the **Players** tab, game state reads **Assigning** until every territory has
an owner, then **Playing**. The tab also exposes the current player's conquest
flag and the historical card-trade choices, **Based on combination** and
**Based on progression**.
New players start as human with an empty program. Editing or selecting a program
sets the computer flag according to whether the program is empty; the flag can
then be overridden independently. Imported player status is retained.
In particular, an explicit imported computer flag survives an empty program
name. Original TRComp normalized that combination to human when its context
opened. A human player's imported program name is cleared in both versions.

Each routine run starts with the buffer values in the edited context. Those
input values remain unchanged for repeat runs; changed buffer outputs are
reported separately in the messages pane. By default the same input values
apply when the current player changes, matching the observed historical
behavior. Enable **Separate player inputs** to edit independent values for each
player; the first time, each player starts with a copy of the shared inputs.
Switching modes preserves both sets of inputs. The clear button resets the
displayed inputs, and canceling the context editor discards the edits.
Accepting commits them to TRComp's in-memory context for subsequent runs; the
test context is not saved to a separate file and does not survive an
application restart. A TRD import replaces the snapshot player's inputs in
the active mode, not other players' separate inputs. A TRG import enables
separate inputs and replaces them for every player.

On the **Map** tab, **Load map...** displays a TurboRisk `.trm` map, including
SVG-backed maps with optional bitmap backgrounds, and
retains the selection for later context edits. Choose a quick-assignment player
and army count, then left-click a territory to assign it; choosing player 0
clears the owner and armies. Right-click a territory to open the historical
**Assign Territory** dialog and edit its owner and army count. Territory values
can also be edited in the grid. Where the map defines flood-fill and label
coordinates, the display overlays each owner's color and the territory's army
count. **Random** assigns each territory to an active player with 1 to
**Max armies** armies; invalid or smaller limits are reported and normalized
to 1.

The editor provides Pascal syntax highlighting, line numbers, undo/redo, and clipboard editing. **Ctrl+A** selects all source; **Ctrl+T** deletes the word at the caret, **Ctrl+Y** deletes the current line, and **Ctrl+Shift+Z** redoes. **Ctrl+F** or **Ctrl+H** opens the Find/Replace bar; **F3** and **Shift+F3** search next and previous. The Find and Replace dropdowns retain text for the current session. Search options include case sensitivity, whole words, direction, selection-only scope, and regular expressions. Replace and Replace All ask for confirmation on each match. Choose **Edit > Indent** or **Edit > Unindent** (**Ctrl+Shift+I/U**) to adjust the current line or selection. **Edit > Selection Mode** switches between normal, column and line selection with **Ctrl+Shift+N/C/L**. The right-click editor menu provides common editing commands. Set and clear numbered bookmarks under **Edit > Bookmarks**; **Ctrl+Shift+1-9** sets bookmarks and **Ctrl+1-9** navigates to them. Bookmark 0 is available from the menu. Use the folding gutter to collapse or expand individual Pascal blocks, or choose **Edit > Fold all** or **Edit > Expand all**. Double-clicking a compiler message with a source line navigates to that line. Hover over an API tree entry for its signature and a brief purpose from the help. F1 opens the selected API topic when the tree has focus; in the editor it uses the API identifier at the caret or in the selection, with general help as a fallback. **Edit > Preferences** sets editor font size, tab width and line-number visibility; values are saved in the `[Edit]` section of `TRComp.ini` beside the executable, so the legacy editor settings file can be reused. Window dimensions and pane sizes are saved in the `[Windows]` section.

When moving an existing installation, back up `TRComp.ini` before reusing it.
Only the settings listed here are read and written by this editor; other legacy
settings are not guaranteed to carry over. Existing `.trp` scripts remain
source files, while `.trd` and `.trg` imports have the limitations described
above. Context edits and unsaved tabs are not persisted across restarts.

**Ctrl+Space** completes API names and source routines with signatures. **F12**
finds a source procedure or function declaration; **Shift+F12** lists code
references. Compile errors with locations are highlighted until the source
changes. **Edit > Format Source** indents Pascal blocks without reflowing
statements and can be undone. **F9** toggles a breakpoint; running a selected
routine pauses there with Continue, Step Into, Step Over, Stop and variable
inspection. Stop reports an interrupted run without applying its output
parameters. Editing clears line-based breakpoints.

Choose **TRP > Log window** to view `ULog` output from routine runs separately
from the results pane; **Clear log** removes the accumulated entries.

TRComp starts in dark mode by default. Use **View > Dark mode** to switch
between dark and light; the choice is saved in the `[Appearance]` section of
`TRComp.ini` when the window closes. Native Windows menus, buttons, scrollbars
and system dialogs follow Windows styling and may remain light.

Routine tests run in an isolated game context. Territory, continent, player,
turn-order, game-control, random-number, and script-runtime state is restored
after each run. Each call starts with the edited player-buffer inputs; changed
outputs are shown in the results without changing the next call's inputs.
Script `URandom` uses a per-run generator, so it cannot advance or reseed the
application's existing random stream. It follows the current FPC generator,
not the original Delphi generator. Normal GUI runs use a fresh time-derived
seed; repeating context and parameters does not freeze random choices.

The shared `RunTRPRoutine` API returns updated buffers for chained game-oriented
calls. The editor uses `RunTRCompTestRoutine` to keep its edited inputs separate
from the working outputs.

Build and run the TRComp regression workflow tests with:

```powershell
C:\lazarus\lazbuild.exe .\tests\TRCompWorkflowTests.lpi
.\tests\TRCompWorkflowTests.exe --trcomp-workflow-tests
```

These tests check valid and incomplete TRP validation, editable context values,
function results, `var` parameters, captured utility calls, and restoration of
the active game state and random sequence.

For the focused scalar-conversion and state comparison, run
`.\tests\TRCompWorkflowTests.exe --trcomp-scalar-state-tests`.
It covers the shared `TRCompScalars.trp` fixture, integer boundaries, Currency
precision, finite input validation, continent membership/bonuses, card rules,
buffer isolation, maps, snapshots and failure-state restoration.

For the focused calling-convention/type-boundary checks, run
`.\tests\TRCompWorkflowTests.exe --trcomp-abi-tests`.
This covers callback argument order and value/`var` modes, native API bindings
and typed GUI event outputs. The current Win64 FPC application uses its own
PascalScript ABI adapter; historical compiler mode does not turn it into the
original Win32 Delphi runtime. Detailed original/current evidence and
unverified internal ABI details are in
`trcomp-205-recovery\RECOVERY_NOTES.md`.

The bounded conditional follow-up checks run with
`.\tests\TRCompWorkflowTests.exe --trcomp-followup-tests`.
They cover source edits, imported status, advanced random-stream isolation on
success and failure, seeded generator behavior, search/hints and related
runtime/import paths. They do not establish an unsupported TRS format or
exhaustive historical UI equivalence.

To run the Simple assignment and placement checks against another copy of
`simple.trp`, use `.\tests\TRCompWorkflowTests.exe --trcomp-simple <path>`.
To compile another historical script and check that its assignment chooses an
unoccupied territory, use
`.\tests\TRCompWorkflowTests.exe --trcomp-historical-script <path>`.

Run just the strategy-preserving search optimization comparisons with:

```powershell
.\tests\TRCompWorkflowTests.exe --search-optimization-tests
```

These compare callback outputs and player buffers against frozen route and
scoring references for Counterweight, Challenger, Doomstack, Shadow, Brainless VI,
Actuary and Shadow2. Cases cover route tie-breaking and budgets, Shadow's duel
and Vexer-triggered modes, and continent ownership changes between callbacks.

For legacy player-script migration guidance and numbered territory maps, see
the [TRP conversion reference](Doc/README.md).
