program TRCompWorkflowTests;

{$MODE Delphi}

uses
  Interfaces, Forms, Classes, SysUtils, Variants, Grids, StdCtrls, Controls,
  uPSRuntime, Globals, ExpSubr, TRCompContextForm, ActionHistory,
  BrainlessMovementTests, ErasorMovementTests, ZotobAttackTests,
  TectonicPlacementTests, PortedAIRegressionTests, BrainlessRouteTests,
  Walker3Tests, ShadowTests, CooperationRecognitionTests, IdentityAblationTests,
  KamikazeTests, TortoiseTests, VultureTests, CounterweightTests,
  RaptorPlacementTests, AustralianOptimizationTests, SearchOptimizationTests,
  CounterVexerTests;

procedure Check(ACondition: Boolean; const AMessage: string);
begin
  if not ACondition then
    raise Exception.Create(AMessage);
end;

function ValidScript: string;
begin
  Result :=
    'procedure Assignment(var Territory: integer); begin Territory := 1; end;' +
    LineEnding +
    'procedure Placement(var Territory: integer); begin Territory := 1; end;' +
    LineEnding +
    'procedure Attack(var FromTerritory, ToTerritory: integer); begin FromTerritory := 0; ToTerritory := 0; end;' +
    LineEnding +
    'procedure Occupation(FromTerritory, ToTerritory: integer; var Armies: integer); begin Armies := 1; end;' +
    LineEnding +
    'procedure Fortification(var FromTerritory, ToTerritory, Armies: integer); begin Armies := 0; end;' +
    LineEnding +
    'function ReturnAnswer: integer; begin Result := 42; end;' +
    LineEnding +
    'function HistoryCount: integer; begin Result := HCount; end;' +
    LineEnding +
    'function ReadHistory: integer; begin Result := HGet(1, AF_KIND); end;' +
    LineEnding +
    'procedure AddFive(var Value: integer); begin Value := Value + 5; end;' +
    LineEnding +
    'type TStaticArray = array[1..3] of integer;' +
    ' TDynamicArray = array of integer;' + LineEnding +
    'function StaticTotal(Values: TStaticArray): integer;' +
    ' begin Result := Values[1] + Values[2] + Values[3]; end;' + LineEnding +
    'procedure ChangeStatic(var Values: TStaticArray);' +
    ' begin Values[2] := Values[2] + 10; end;' + LineEnding +
    'function DynamicTotal(Values: TDynamicArray): integer;' +
    ' begin Result := Values[0] + Values[1] + Values[2]; end;' + LineEnding +
    'procedure ChangeDynamic(var Values: TDynamicArray);' +
    ' begin Values[1] := Values[1] + 20; end;' + LineEnding +
    'function TestArrayPassing: integer;' + LineEnding +
    'var StaticValues: TStaticArray; DynamicValues: TDynamicArray;' +
    LineEnding +
    'begin' + LineEnding +
    ' StaticValues[1] := 1; StaticValues[2] := 2; StaticValues[3] := 3;' +
    LineEnding +
    ' SetArrayLength(DynamicValues, 3);' + LineEnding +
    ' DynamicValues[0] := 4; DynamicValues[1] := 5; DynamicValues[2] := 6;' +
    LineEnding +
    ' Result := StaticTotal(StaticValues);' + LineEnding +
    ' ChangeStatic(StaticValues);' + LineEnding +
    ' Result := Result + StaticTotal(StaticValues) * 10;' + LineEnding +
    ' Result := Result + DynamicTotal(DynamicValues) * 100;' + LineEnding +
    ' ChangeDynamic(DynamicValues);' + LineEnding +
    ' Result := Result + DynamicTotal(DynamicValues) * 1000;' + LineEnding +
    'end;' + LineEnding +
    'function MyWeakestPath(ST, DT: integer; var TT, PL, EA: integer): boolean;' +
    LineEnding +
    'begin Result := TWeakestPath(ST, DT, TT, PL, EA); end;' +
    LineEnding +
    'procedure Mutate;' + LineEnding +
    'var RandomValue: double;' + LineEnding +
    'begin' + LineEnding +
    ' UBufferSet(1, 123); UMessageOn; UMessage(''isolated'');' + LineEnding +
    ' ULogOn; UDialogOn; USnapShotOn; UAbortGame;' + LineEnding +
    ' RandomValue := URandom(100);' + LineEnding +
    'end;' + LineEnding +
    'procedure IncrementBuffers;' + LineEnding +
    'begin UBufferSet(1, UBufferGet(1) + 1);' +
    ' UBufferSet(500, UBufferGet(500) + 2); end;' + LineEnding +
    'begin end.';
end;

procedure InitializeContext(out Context: TTRCompContext);
var
  I, P: Integer;
  Card: TCard;
begin
  Context.CurrentPlayer := 1;
  Context.Conquest := False;
  Context.CardTradeByCombination := False;
  Context.Message := '';
  for I := 1 to MAXTERRITORIES do begin
    Context.TerritoryOwner[I] := 0;
    Context.TerritoryArmies[I] := 1;
  end;
  for P := 1 to MAXPLAYERS do begin
    Context.PlayerActive[P] := P = 1;
    Context.PlayerName[P] := 'Player ' + IntToStr(P);
    Context.PlayerProgram[P] := 'test.trp';
    Context.PlayerNewArmies[P] := 0;
    for Card := Low(TCard) to High(TCard) do
      Context.PlayerCards[P, Card] := 0;
  end;
  for I := 1 to MAXBUFFER do
    Context.Buffers[I] := 0;
  Context.TerritoryOwner[1] := 1;
  Context.Buffers[1] := 10;
end;

procedure TestContextEditing;
var
  Form: TfTRCompContext;
  EditedContext: TTRCompContext;
  Grid: TStringGrid;
  I: Integer;
  bFoundPlayerGrid, bFoundTerritoryGrid, bFoundBufferGrid: Boolean;
begin
  InitializeContext(EditedContext);
  Form := TfTRCompContext.Create(nil);
  try
    Form.LoadContext(EditedContext);
    bFoundPlayerGrid := False;
    bFoundTerritoryGrid := False;
    bFoundBufferGrid := False;
    for I := 0 to Form.ComponentCount - 1 do
      if Form.Components[I] is TStringGrid then begin
        Grid := TStringGrid(Form.Components[I]);
        if Grid.Cells[0, 0] = 'Player' then begin
          Grid.Cells[2, 1] := 'Edited player';
          Grid.Cells[4, 1] := '7';
          bFoundPlayerGrid := True;
        end
        else if Grid.Cells[0, 0] = 'Territory' then begin
          Grid.Cells[1, 1] := '1';
          Grid.Cells[2, 1] := '4';
          bFoundTerritoryGrid := True;
        end
        else if Grid.Cells[0, 0] = 'Buffer' then begin
          Grid.Cells[1, 1] := FloatToStr(19.5);
          bFoundBufferGrid := True;
        end;
      end;
    Check(bFoundPlayerGrid and bFoundTerritoryGrid and bFoundBufferGrid,
      'Execution-context editor did not expose all editable grids.');
    Check(Form.SaveContext(EditedContext),
      'Execution-context editor rejected valid edited values.');
    Check((EditedContext.PlayerName[1] = 'Edited player') and
      (EditedContext.PlayerNewArmies[1] = 7),
      'Execution-context editor did not save player edits.');
    Check((EditedContext.TerritoryOwner[1] = 1) and
      (EditedContext.TerritoryArmies[1] = 4),
      'Execution-context editor did not save territory edits.');
    Check(Abs(EditedContext.Buffers[1] - 19.5) < 0.001,
      'Execution-context editor did not save buffer edits.');
    Form.LoadContext(EditedContext);
    for I := 0 to Form.ComponentCount - 1 do
      if (Form.Components[I] is TStringGrid) and
         (TStringGrid(Form.Components[I]).Cells[0, 0] = 'Player') then begin
        TStringGrid(Form.Components[I]).Cells[4, 1] := '8';
        Break;
      end;
    Check(Form.SaveContext(EditedContext),
      'Execution-context editor rejected a second edit to the same context.');
    Check((EditedContext.PlayerName[1] = 'Edited player') and
      (EditedContext.PlayerNewArmies[1] = 8) and
      (EditedContext.TerritoryArmies[1] = 4) and
      (Abs(EditedContext.Buffers[1] - 19.5) < 0.001),
      'Editing the context a second time discarded existing inputs.');
  finally
    Form.Free;
  end;
end;

procedure TestIsolatedBufferInputs;
var
  Context: TTRCompContext;
  OutputBuffers: TPlayerBuffer;
  Parameters: array of Variant;
  Diagnostics, ReturnValue, Source: string;
  I: Integer;
begin
  InitializeContext(Context);
  Context.Buffers[1] := 222;
  Context.Buffers[500] := 333;
  SetLength(Parameters, 0);
  Source := StringReplace(ValidScript, 'begin end.',
    'begin UBufferSet(1, 999); UBufferSet(500, 999); end.', []);
  for I := 1 to 2 do begin
    Check(RunTRCompTestRoutine('workflow-test.trp', Source,
      'IncrementBuffers', Context, Parameters, OutputBuffers, ReturnValue,
      Diagnostics), 'Isolated buffer test failed: ' + Diagnostics);
    Check((Context.Buffers[1] = 222) and (Context.Buffers[500] = 333),
      'Routine execution changed the edited input buffers.');
    Check((OutputBuffers[1] = 223) and (OutputBuffers[500] = 335),
      'Routine execution did not start from the original input buffers.');
  end;
  Context.Buffers[1] := 7;
  Check(RunTRCompTestRoutine('workflow-test.trp', Source,
    'IncrementBuffers', Context, Parameters, OutputBuffers, ReturnValue,
    Diagnostics), 'Edited buffer test failed: ' + Diagnostics);
  Check((Context.Buffers[1] = 7) and (OutputBuffers[1] = 8),
    'Routine execution did not use the newly edited input.');
  Check(not RunTRCompTestRoutine('workflow-test.trp', Source,
    'MissingRoutine', Context, Parameters, OutputBuffers, ReturnValue,
    Diagnostics), 'Missing routine unexpectedly succeeded.');
  Check((Context.Buffers[1] = 7) and (OutputBuffers[1] = 7),
    'Failed execution changed the buffer inputs or returned stale output.');
end;

procedure TestRoutineExecution;
var
  Context: TTRCompContext;
  Parameters: array of Variant;
  Diagnostics, ReturnValue: string;
  Source: string;
  ExistingExec: TPSExec;
  ExpectedRandom, ActualRandom: Integer;
  bSuccess: Boolean;
  Event: TActionEvent;
begin
  BeginActionHistory('{}');
  FillChar(Event, SizeOf(Event), 0);
  Event[AF_KIND] := AK_TURN_START;
  RecordAction(Event);
  Source := ValidScript;
  bSuccess := ValidateTRPSource('workflow-test.trp', Source, Diagnostics);
  Check(bSuccess,
    'Known-good TRP source was rejected: ' + Diagnostics);
  bSuccess := ValidateTRPSource('incomplete-test.trp',
    'procedure Assignment(var Territory: integer); begin Territory := 1; end;' +
    LineEnding + 'begin end.',
    Diagnostics);
  Check(not bSuccess, 'Incomplete TRP source passed legacy validation.');
  Check(Pos('PLACEMENT procedure not found', Diagnostics) > 0,
    'Incomplete-script diagnostics did not identify the missing routine.');

  InitializeContext(Context);
  ExistingExec := TPSExec.Create;
  ScriptExec := ExistingExec;
  arTerritory[1].Name := 'original territory';
  arTerritory[1].Owner := 9;
  arTerritory[1].Army := 77;
  arContinent[coNA].Name := 'original continent';
  arContinent[coNA].Owner := 8;
  arPlayer[1].Name := 'original player';
  arPlayer[1].Buffer[1] := 999;
  arPlayer[1].UMessageEnabled := False;
  arPlayer[1].ULogEnabled := False;
  arPlayer[1].UDialogEnabled := False;
  arPlayer[1].USnapShotEnabled := False;
  iTurnCounter := 321;
  iTurn := 4;
  iFirstTurn := 3;
  iNPlayers := 6;
  iToAssign := 5;
  iRank := 2;
  aiTurnList[1] := 7;
  GameState := gsDistributing;
  HumanPhase := hpAttack;
  bHumanTurn := True;
  bEliminatedPlayer := True;
  bStopASAP := False;
  bCloseASAP := True;
  sTRCompRuntimeLog := 'existing runtime output';
  SetURandomSeed(1729);
  ExpectedRandom := Random(1000);
  RandSeed := 1729;

  try
    SetLength(Parameters, 0);
    bSuccess := RunTRPRoutine('workflow-test.trp', Source, 'Mutate', Context,
      Parameters, ReturnValue, Diagnostics);
    Check(bSuccess,
      'TRP procedure execution failed: ' + Diagnostics);
    Check(Context.Buffers[1] = 123,
      'Routine execution did not return the edited player buffer.');
    Check(Pos('Message: isolated', Diagnostics) > 0,
      'TRP runtime messages were not captured.');
    Check((ScriptExec = ExistingExec) and
      (arTerritory[1].Name = 'original territory') and
      (arTerritory[1].Owner = 9) and (arTerritory[1].Army = 77),
      'Routine execution did not restore script runtime or territory state.');
    Check((arContinent[coNA].Name = 'original continent') and
      (arContinent[coNA].Owner = 8) and
      (arPlayer[1].Name = 'original player') and
      (arPlayer[1].Buffer[1] = 999),
      'Routine execution did not restore continent and player state.');
    Check(not arPlayer[1].UMessageEnabled and not arPlayer[1].ULogEnabled and
      not arPlayer[1].UDialogEnabled and not arPlayer[1].USnapShotEnabled,
      'Routine execution leaked changed player utility flags.');
    Check((iTurnCounter = 321) and (iTurn = 4) and (iFirstTurn = 3) and
      (iNPlayers = 6) and (iToAssign = 5) and (iRank = 2) and
      (aiTurnList[1] = 7),
      'Routine execution did not restore turn-order state.');
    Check((GameState = gsDistributing) and (HumanPhase = hpAttack) and
      bHumanTurn and bEliminatedPlayer and not bStopASAP and bCloseASAP,
      'Routine execution did not restore game-control flags.');
    Check(sTRCompRuntimeLog = 'existing runtime output',
      'Routine execution did not restore the prior runtime log.');
    ActualRandom := Random(1000);
    Check(ActualRandom = ExpectedRandom,
      'Routine execution changed the game random-number sequence.');

    bSuccess := RunTRPRoutine('workflow-test.trp', Source, 'ReturnAnswer',
      Context, Parameters, ReturnValue, Diagnostics);
    Check(bSuccess,
      'TRP function execution failed: ' + Diagnostics);
    Check(ReturnValue = '42', 'TRP function return value was not captured.');

    bSuccess := RunTRPRoutine('workflow-test.trp', Source, 'HistoryCount',
      Context, Parameters, ReturnValue, Diagnostics);
    Check(bSuccess and (ReturnValue = '0'),
      'Synthetic context exposed a live game action history: ' + Diagnostics);
    bSuccess := RunTRPRoutine('workflow-test.trp', Source, 'ReadHistory',
      Context, Parameters, ReturnValue, Diagnostics);
    Check(not bSuccess, 'Synthetic context allowed reading a live game action');
    Check(ActionCount = 1, 'Synthetic routine changed the live action history');

    bSuccess := RunTRPRoutine('workflow-test.trp', Source, 'TestArrayPassing',
      Context, Parameters, ReturnValue, Diagnostics);
    Check(bSuccess,
      'Static/dynamic array routine execution failed: ' + Diagnostics);
    Check(ReturnValue = '36666',
      'Static/dynamic array parameters returned unexpected values: ' +
      ReturnValue);

    SetLength(Parameters, 1);
    Parameters[0] := 8;
    bSuccess := RunTRPRoutine('workflow-test.trp', Source, 'AddFive', Context,
      Parameters, ReturnValue, Diagnostics);
    Check(bSuccess,
      'TRP var-parameter execution failed: ' + Diagnostics);
    Check(Parameters[0] = 13,
      'TRP routine did not return its updated var parameter.');

    Parameters[0] := 21;
    bSuccess := RunTRPRoutine('workflow-test.trp', Source, 'AddFive', Context,
      Parameters, ReturnValue, Diagnostics);
    Check(bSuccess,
      'Second TRP routine execution failed: ' + Diagnostics);
    Check(Parameters[0] = 26,
      'Second routine execution did not use its newly supplied input.');
    Check(Context.Buffers[1] = 123,
      'A second routine execution lost the prior execution context.');

    Context.TerritoryOwner[1] := 1;
    Context.TerritoryOwner[2] := 2;
    Context.TerritoryArmies[2] := 4;
    SetLength(Parameters, 5);
    Parameters[0] := 1;
    Parameters[1] := 2;
    Parameters[2] := 0;
    Parameters[3] := 0;
    Parameters[4] := 0;
    bSuccess := RunTRPRoutine('workflow-test.trp', Source, 'MyWeakestPath',
      Context, Parameters, ReturnValue, Diagnostics);
    Check(bSuccess,
      'Wrapper routine calling TWeakestPath failed: ' + Diagnostics);
    Check((ReturnValue = 'True') and (Parameters[2] = 2) and
      (Parameters[3] = 1) and (Parameters[4] = 4),
      'TWeakestPath wrapper returned incorrect path outputs.');

    Parameters[0] := 0;
    Parameters[1] := 2;
    Parameters[2] := -1;
    Parameters[3] := -1;
    Parameters[4] := -1;
    bSuccess := RunTRPRoutine('workflow-test.trp', Source, 'MyWeakestPath',
      Context, Parameters, ReturnValue, Diagnostics);
    Check(bSuccess,
      'Wrapper routine failed for invalid territory input: ' + Diagnostics);
    Check((ReturnValue = 'False') and (Parameters[2] = 0) and
      (Parameters[3] = 0) and (Parameters[4] = 0),
      'TWeakestPath did not safely reject invalid territory input.');
  finally
    ScriptExec := nil;
    ExistingExec.Free;
  end;
end;

begin
  try
    Application.Initialize;
    if (ParamCount=1) and (ParamStr(1)='--buffer-reset-tests') then begin
      TestIsolatedBufferInputs;
      WriteLn('TRComp isolated buffer tests passed.');
      Halt(0);
    end;
    if (ParamCount=1) and (ParamStr(1)='--trcomp-core-tests') then begin
      TestContextEditing;
      TestRoutineExecution;
      TestIsolatedBufferInputs;
      WriteLn('TRComp core workflow tests passed.');
      Halt(0);
    end;
    if (ParamCount=1) and (ParamStr(1)='--enemy-cost-tests') then begin
      RunEnemyCostOptimizationTests;
      Halt(0);
    end;
    if (ParamCount=1) and (ParamStr(1)='--legacy-tests') then begin
      RunLegacyOptimizationTests;
      Halt(0);
    end;
    if (ParamCount=1) and (ParamStr(1)='--search-optimization-tests') then begin
      RunSearchOptimizationTests;
      Halt(0);
    end;
    if (ParamCount=1) and (ParamStr(1)='--australian-tests') then begin
      RunAustralianOptimizationTests;
      Halt(0);
    end;
    if (ParamCount=1) and (ParamStr(1)='--raptor-tests') then begin
      RunRaptorPlacementTests;
      Halt(0);
    end;
    if (ParamCount=1) and (ParamStr(1)='--counter-vexer-tests') then begin
      RunCounterVexerTests;
      Halt(0);
    end;
    if (ParamCount=1) and (ParamStr(1)='--counterweight-tests') then begin
      RunCounterweightTests;
      Halt(0);
    end;
    if (ParamCount=1) and (ParamStr(1)='--vulture-tests') then begin
      RunVultureTests;
      Halt(0);
    end;
    if (ParamCount=1) and (ParamStr(1)='--tortoise-tests') then begin
      RunTortoiseTests;
      Halt(0);
    end;
    if (ParamCount=1) and (ParamStr(1)='--kamikaze-tests') then begin
      RunKamikazeTests;
      Halt(0);
    end;
    if (ParamCount=1) and (ParamStr(1)='--shadow-tests') then begin
      RunShadowTests;
      RunShadow2Tests;
      RunShadow2OptimizationTests;
      Halt(0);
    end;
    TestContextEditing;
    TestRoutineExecution;
    RunBrainlessMovementTests;
    RunAustralianOptimizationTests;
    RunEnemyCostOptimizationTests;
    RunLegacyOptimizationTests;
    RunSearchOptimizationTests;
    RunErasorMovementTests;
    RunZotobAttackTests;
    RunTectonicPlacementTests;
    RunCounterVexerTests;
    RunRaptorPlacementTests;
    RunPortedAIRegressionTests;
    RunBrainlessRouteTests;
    RunWalker3Tests;
    RunKamikazeTests;
    RunTortoiseTests;
    RunVultureTests;
    RunCounterweightTests;
    RunShadowTests;
    RunShadow2Tests;
    RunShadow2OptimizationTests;
    RunCooperationRecognitionTests;
    RunIdentityAblationTests;
    WriteLn('TRComp validation, context-editing, and routine-execution tests passed.');
  except
    on E: Exception do begin
      WriteLn(StdErr, 'TRComp workflow test failed: ', E.Message);
      DumpExceptionBackTrace(StdErr);
      Halt(1);
    end;
  end;
end.
