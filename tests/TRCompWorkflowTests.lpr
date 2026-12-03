program TRCompWorkflowTests;

{$MODE Delphi}

uses
  Interfaces, Forms, Classes, SysUtils, Types, Variants, Grids, StdCtrls, Controls, ExtCtrls, Graphics,
  Buttons,
  Menus, ComCtrls, Dialogs, IniFiles, LCLType, SynEditTypes, SynEdit, SynEditFoldedView,
  SynCompletion, SynEditMiscClasses,
  uPSDebugger,
  uPSRuntime, Globals, ExpSubr, TRCompContextForm, ActionHistory,
  TRCompSnapshot, TRCompApiHints, TRCompForm, TRCompTheme, TRCompRandom, Territ, UDialog,
  BrainlessMovementTests, ErasorMovementTests, ZotobAttackTests,
  TectonicPlacementTests, PortedAIRegressionTests, BrainlessRouteTests,
  Walker3Tests, ShadowTests, CooperationRecognitionTests, IdentityAblationTests,
  KamikazeTests, TortoiseTests, VultureTests, CounterweightTests,
  RaptorPlacementTests, AustralianOptimizationTests, SearchOptimizationTests,
  CounterVexerTests;

type
  TAutoConfirmTRComp = class(TfTRComp)
  private
    fConfirmationCount: Integer;
  protected
    procedure ConfirmReplaceText(Sender: TObject; const ASearch, AReplace: string;
      Line, Column: Integer; var ReplaceAction: TSynReplaceAction); override;
  public
    property ConfirmationCount: Integer read fConfirmationCount;
  end;

  TApiHelpTRComp = class(TfTRComp)
  public
    LastHelpTarget: string;
  protected
    procedure OpenHelpTarget(const ATarget, AHelpFile: string); override;
  end;

  TGameLaunchTRComp = class(TfTRComp)
  public
    ExecutablePath, SavedGamePath: string;
    AcceptSelection: Boolean;
  protected
    function TurboRiskExecutable: string; override;
    function SelectSavedGame(out FileName: string): Boolean; override;
  end;

  TFileReopenTRComp = class(TfTRComp)
  private
    fExternalChangeConfirmations: Integer;
  protected
    function ConfirmExternalFileChange(const FileName: string): Boolean;
      override;
    procedure ReportFileAlreadyOpen(const FileName: string); override;
  public
    AllowExternalOverwrite: Boolean;
    DuplicateFile: string;
    function LoadFileForTest(const FileName: string): Boolean;
    function SaveFileForTest: Boolean;
    function SaveAsForTest(const FileName: string): Boolean;
    property ExternalChangeConfirmations: Integer
      read fExternalChangeConfirmations;
  end;

  TSaveOnCloseTRComp = class(TFileReopenTRComp)
  public
    PromptNames: string;
    PromptCount, CancelOnPrompt: Integer;
  protected
    function ConfirmCloseDocument(const DocumentName: string): Integer; override;
  end;

  TRuntimeLogTRComp = class(TfTRComp)
  public
    procedure AppendOutputForTest(const Output: string);
  end;

  TPreferencesDialogDriver = class
    FontSize, TabWidth: string;
    CompilerModeToSet, ObservedCompilerMode: Integer;
    ShowLineNumbers, Accept: Boolean;
    SawDialog: Boolean;
    Failure: string;
    procedure HandleTimer(Sender: TObject);
  end;

  TCallbackDialogDriver = class
    ExpectedCount: Integer;
    ExpectedNames, ExpectedTypes, ExpectedDefaults, EnteredValues: TStringList;
    TerritoryOwner, TerritoryArmies: Integer;
    SawContext, SawParameters, SawDebugger: Boolean;
    DebugButtonCaption: string;
    DebugCommands, DebugHeadings, DebugVariables: TStringList;
    DebugCommandIndex: Integer;
    SawTerritory: Boolean;
    ScriptDialogs: Integer;
    Failure: string;
    procedure HandleTimer(Sender: TObject);
    procedure HandleTerritoryTimer(Sender: TObject);
  end;

  TContextLifecycleDriver = class
    ModalResultValue: TModalResult;
    ExpectedPlayerName, NewPlayerName: string;
    ExpectedTerritoryArmies, NewTerritoryArmies: string;
    NewProgram: string;
    EditProgram: Boolean;
    SawContext: Boolean;
    Failure: string;
    procedure HandleTimer(Sender: TObject);
  end;

  TTRCompDebugProbe = class
    BreakpointLine: Cardinal;
    BreakpointHits, IdleCalls: Integer;
    SawParameters, SawLocalVariables: Boolean;
    StopAtPause: Boolean;
    procedure SourceLine(Sender: TPSDebugExec; const FileName: string;
      Position, Row, Col: Cardinal);
    procedure Idle(Sender: TPSDebugExec);
  end;

procedure TAutoConfirmTRComp.ConfirmReplaceText(Sender: TObject;
  const ASearch, AReplace: string; Line, Column: Integer;
  var ReplaceAction: TSynReplaceAction);
begin
  Inc(fConfirmationCount);
  ReplaceAction := raReplace;
end;

procedure TApiHelpTRComp.OpenHelpTarget(const ATarget, AHelpFile: string);
begin
  LastHelpTarget := ATarget;
end;

function TGameLaunchTRComp.TurboRiskExecutable: string;
begin
  Result := ExecutablePath;
end;

function TGameLaunchTRComp.SelectSavedGame(out FileName: string): Boolean;
begin
  Result := AcceptSelection;
  if Result then FileName := SavedGamePath;
end;

function TFileReopenTRComp.LoadFileForTest(const FileName: string): Boolean;
begin
  Result := LoadTRPFile(FileName);
end;

function TFileReopenTRComp.SaveFileForTest: Boolean;
begin
  Result := SaveCurrentFile;
end;

function TFileReopenTRComp.SaveAsForTest(const FileName: string): Boolean;
begin
  Result := SaveFileAs(FileName);
end;

procedure TFileReopenTRComp.ReportFileAlreadyOpen(const FileName: string);
begin
  DuplicateFile := FileName;
end;

function TFileReopenTRComp.ConfirmExternalFileChange(
  const FileName: string): Boolean;
begin
  Inc(fExternalChangeConfirmations);
  Result := AllowExternalOverwrite;
end;

function TSaveOnCloseTRComp.ConfirmCloseDocument(
  const DocumentName: string): Integer;
begin
  PromptNames := PromptNames + '[' + DocumentName + ']';
  Inc(PromptCount);
  if PromptCount = CancelOnPrompt then
    Result := mrCancel
  else
    Result := mrYes;
end;

procedure TRuntimeLogTRComp.AppendOutputForTest(const Output: string);
begin
  AppendRuntimeLog(Output);
end;

procedure TTRCompDebugProbe.SourceLine(Sender: TPSDebugExec;
  const FileName: string; Position, Row, Col: Cardinal);
begin
  if Row = BreakpointLine then begin
    Inc(BreakpointHits);
    Sender.Pause;
  end;
end;

procedure TTRCompDebugProbe.Idle(Sender: TPSDebugExec);
begin
  Inc(IdleCalls);
  SawParameters := (Sender.CurrentProcParams <> nil) and
    (Sender.CurrentProcParams.Count > 0) and
    (Sender.GetProcParam(0) <> nil);
  SawLocalVariables := (Sender.CurrentProcVars <> nil) and
    (Sender.CurrentProcVars.Count > 0) and
    (Sender.GetProcVar(0) <> nil);
  if StopAtPause then
    Sender.Stop
  else if IdleCalls = 1 then
    Sender.StepInto
  else if IdleCalls = 2 then
    Sender.StepOver
  else
    Sender.Run;
end;

procedure TPreferencesDialogDriver.HandleTimer(Sender: TObject);
var
  Dialog: TCustomForm;
  FontEdit, TabEdit: TEdit;
  LineNumbers: TCheckBox;
  CompilerMode: TComboBox;
  Button: TButton;
begin
  Dialog := Screen.ActiveCustomForm;
  if (Dialog = nil) or (Dialog.Name <> 'TRCompPreferencesDialog') then
    Exit;
  TTimer(Sender).Enabled := False;
  SawDialog := True;
  FontEdit := Dialog.FindComponent('TRCompPreferenceFontSize') as TEdit;
  TabEdit := Dialog.FindComponent('TRCompPreferenceTabWidth') as TEdit;
  LineNumbers := Dialog.FindComponent('TRCompPreferenceLineNumbers')
    as TCheckBox;
  CompilerMode := Dialog.FindComponent('TRCompPreferenceCompilerMode')
    as TComboBox;
  if (FontEdit = nil) or (TabEdit = nil) or (LineNumbers = nil) or
    (CompilerMode = nil) then begin
    Failure := 'TRComp preference controls are missing.';
    Dialog.ModalResult := mrCancel;
    Exit;
  end;
  FontEdit.Text := FontSize;
  TabEdit.Text := TabWidth;
  LineNumbers.Checked := ShowLineNumbers;
  ObservedCompilerMode := CompilerMode.ItemIndex;
  if CompilerModeToSet < 0 then
    CompilerMode.ItemIndex := 1 - ObservedCompilerMode
  else
    CompilerMode.ItemIndex := CompilerModeToSet;
  if Accept then
    Button := Dialog.FindComponent('TRCompPreferenceOK') as TButton
  else
    Button := Dialog.FindComponent('TRCompPreferenceCancel') as TButton;
  if Button = nil then begin
    Failure := 'TRComp preference result button is missing.';
    Dialog.ModalResult := mrCancel;
    Exit;
  end;
  Button.Click;
end;

procedure TCallbackDialogDriver.HandleTimer(Sender: TObject);
var
  Dialog: TCustomForm;
  Grid: TStringGrid;
  EditControl: TWinControl;
  ButtonCaption: string;
  I: Integer;
begin
  Dialog := Screen.ActiveCustomForm;
  if Dialog is TfTRCompContext then begin
    SawContext := True;
    Dialog.ModalResult := mrOk;
  end
  else if Dialog is TfUDialog then begin
    Inc(ScriptDialogs);
    if TfUDialog(Dialog).sMsg = 'message probe' then
      TfUDialog(Dialog).cmdB1.Click
    else if TfUDialog(Dialog).sMsg = 'dialog probe' then
      TfUDialog(Dialog).cmdB2.Click
    else begin
      Failure := 'Unexpected script dialog.';
      Dialog.ModalResult := mrCancel;
    end;
  end
  else if (Dialog <> nil) and
    (Pos('Parameters - ', Dialog.Caption) = 1) then begin
    SawParameters := True;
    Grid := nil;
    for I := 0 to Dialog.ComponentCount - 1 do
      if Dialog.Components[I] is TStringGrid then
        Grid := TStringGrid(Dialog.Components[I]);
    if (Grid = nil) or (Grid.RowCount <> ExpectedCount + 1) then begin
      Failure := 'Unexpected callback parameter grid.';
      Dialog.ModalResult := mrCancel;
      Exit;
    end;
    if (ExpectedNames = nil) or (ExpectedTypes = nil) or
       (ExpectedDefaults = nil) or (EnteredValues = nil) or
       (ExpectedNames.Count <> ExpectedCount) or
       (ExpectedTypes.Count <> ExpectedCount) or
       (ExpectedDefaults.Count <> ExpectedCount) or
       (EnteredValues.Count <> ExpectedCount) or
       (Grid.ColCount <> 3) or (Grid.Cells[0, 0] <> 'Parameter') or
       (Grid.Cells[1, 0] <> 'Type') or (Grid.Cells[2, 0] <> 'Value') then begin
      Failure := 'Parameter grid columns or expected values are missing.';
      Dialog.ModalResult := mrCancel;
      Exit;
    end;
    if not Assigned(Grid.OnSelectEditor) then begin
      Failure := 'Parameter grid editing behavior is not configured.';
      Dialog.ModalResult := mrCancel;
      Exit;
    end;
    EditControl := TEdit.Create(nil);
    try
      Grid.OnSelectEditor(Grid, 0, 1, EditControl);
      if EditControl <> nil then begin
        Failure := 'Parameter names should not be editable.';
        Dialog.ModalResult := mrCancel;
        Exit;
      end;
    finally
      EditControl.Free;
    end;
    EditControl := TEdit.Create(nil);
    try
      Grid.OnSelectEditor(Grid, 2, 1, EditControl);
      if EditControl = nil then begin
        Failure := 'Parameter values should be editable.';
        Dialog.ModalResult := mrCancel;
        Exit;
      end;
    finally
      EditControl.Free;
    end;
    for I := 1 to ExpectedCount do begin
      if (Grid.Cells[0, I] <> ExpectedNames[I - 1]) or
         (Grid.Cells[1, I] <> ExpectedTypes[I - 1]) or
         (Grid.Cells[2, I] <> ExpectedDefaults[I - 1]) then begin
        Failure := 'Parameter row did not show its declared name, type, or default.';
        Dialog.ModalResult := mrCancel;
        Exit;
      end;
      Grid.Cells[2, I] := EnteredValues[I - 1];
    end;
    Dialog.ModalResult := mrOk;
  end
  else if (Dialog <> nil) and (Dialog.Caption = 'TRComp Debugger') and
    (DebugButtonCaption <> '') then begin
    TTimer(Sender).Enabled := False;
    SawDebugger := True;
    ButtonCaption := DebugButtonCaption;
    if DebugCommands <> nil then begin
      if DebugCommandIndex >= DebugCommands.Count then begin
        Failure := 'Unexpected debugger pause.';
        Dialog.ModalResult := mrCancel;
        Exit;
      end;
      ButtonCaption := DebugCommands[DebugCommandIndex];
      Inc(DebugCommandIndex);
      for I := 0 to Dialog.ComponentCount - 1 do
        if Dialog.Components[I] is TLabel then
          DebugHeadings.Add(TLabel(Dialog.Components[I]).Caption)
        else if Dialog.Components[I] is TMemo then
          DebugVariables.Add(TMemo(Dialog.Components[I]).Text);
    end;
    for I := 0 to Dialog.ComponentCount - 1 do
      if (Dialog.Components[I] is TButton) and
        (TButton(Dialog.Components[I]).Caption = ButtonCaption) then begin
        TButton(Dialog.Components[I]).Click;
        if (DebugCommands <> nil) and
          (DebugCommandIndex < DebugCommands.Count) then
          TTimer(Sender).Enabled := True;
        Exit;
      end;
    Failure := 'Debugger button not found: ' + ButtonCaption;
    Dialog.ModalResult := mrCancel;
  end
  else if (Dialog <> nil) and not (Dialog is TfTRComp) then begin
    Failure := 'Unexpected dialog: ' + Dialog.Caption;
    Dialog.ModalResult := mrCancel;
  end;
end;

procedure TCallbackDialogDriver.HandleTerritoryTimer(Sender: TObject);
var
  Dialog: TCustomForm;
  PlayerChoice: TComboBox;
  ArmiesEdit: TEdit;
begin
  Dialog := Screen.ActiveCustomForm;
  if (Dialog = nil) or (Dialog.Caption <> 'Assign Territory') then
    Exit;
  PlayerChoice := Dialog.FindComponent('TerritoryPlayer') as TComboBox;
  ArmiesEdit := Dialog.FindComponent('TerritoryArmies') as TEdit;
  if (PlayerChoice = nil) or (ArmiesEdit = nil) then begin
    Failure := 'Territory assignment controls are missing.';
    Dialog.ModalResult := mrCancel;
    Exit;
  end;
  SawTerritory := True;
  PlayerChoice.ItemIndex := TerritoryOwner;
  ArmiesEdit.Text := IntToStr(TerritoryArmies);
  Dialog.ModalResult := mrOk;
end;

procedure TContextLifecycleDriver.HandleTimer(Sender: TObject);
var
  Dialog: TCustomForm;
  Players, Territories: TStringGrid;
  I: Integer;
begin
  Dialog := Screen.ActiveCustomForm;
  if not (Dialog is TfTRCompContext) then
    Exit;
  TTimer(Sender).Enabled := False;
  SawContext := True;
  Players := nil;
  Territories := nil;
  for I := 0 to Dialog.ComponentCount - 1 do
    if Dialog.Components[I] is TStringGrid then begin
      if TStringGrid(Dialog.Components[I]).Cells[0, 0] = 'Player' then
        Players := TStringGrid(Dialog.Components[I])
      else if TStringGrid(Dialog.Components[I]).Cells[0, 0] = 'Territory' then
        Territories := TStringGrid(Dialog.Components[I]);
    end;
  if (Players = nil) or (Territories = nil) then begin
    Failure := 'Context player or territory grid is missing.';
    Dialog.ModalResult := mrCancel;
    Exit;
  end;
  if (ExpectedPlayerName <> '') and
     (Players.Cells[2, 1] <> ExpectedPlayerName) then
    Failure := 'Player name: expected "' + ExpectedPlayerName +
      '", observed "' + Players.Cells[2, 1] + '".';
  if (ExpectedTerritoryArmies <> '') and
     (Territories.Cells[2, 1] <> ExpectedTerritoryArmies) then
    Failure := Failure + ' Territory armies: expected "' +
      ExpectedTerritoryArmies + '", observed "' +
      Territories.Cells[2, 1] + '".';
  if (Failure <> '') then begin
    Dialog.ModalResult := mrCancel;
    Exit;
  end;
  if NewPlayerName <> '' then
    Players.Cells[2, 1] := NewPlayerName;
  if NewTerritoryArmies <> '' then
    Territories.Cells[2, 1] := NewTerritoryArmies;
  if EditProgram then begin
    Players.Col := 3;
    Players.Row := 1;
    Players.EditorMode := True;
    if not (Players.InplaceEditor is TCustomEdit) then begin
      Failure := 'Program cell editor is missing.';
      Dialog.ModalResult := mrCancel;
      Exit;
    end;
    TCustomEdit(Players.InplaceEditor).Text := NewProgram;
  end;
  Dialog.ModalResult := ModalResultValue;
end;

procedure Check(ACondition: Boolean; const AMessage: string);
begin
  if not ACondition then
    raise Exception.Create(AMessage);
end;

procedure TestDefaultSnapshotPath;
var
  Form: TfTRComp;
  OldAppPath: string;
begin
  OldAppPath := sG_AppPath;
  try
    sG_AppPath := '';
    Form := TfTRComp.Create(nil);
    try
      Check((sG_AppPath <> '') and SameText(ExpandFileName(sG_AppPath),
        ExpandFileName(ExtractFilePath(Application.ExeName))),
        'The TRComp window did not initialize the application snapshot path.');
    finally
      Form.Free;
    end;
  finally
    sG_AppPath := OldAppPath;
  end;
end;

procedure TestTRCompPreferences;
var
  Form: TfTRComp;
  Editor: TSynEdit;
  EditMenu, PreferencesItem: TMenuItem;
  Driver: TPreferencesDialogDriver;
  Timer: TTimer;
  OldFontSize, OldTabWidth, OldCompilerMode: Integer;
  OldLineNumbers: Boolean;
  I: Integer;
begin
  Form := TfTRComp.Create(nil);
  Driver := TPreferencesDialogDriver.Create;
  Timer := TTimer.Create(nil);
  try
    Editor := nil;
    for I := 0 to Form.ComponentCount - 1 do
      if Form.Components[I] is TSynEdit then
        Editor := TSynEdit(Form.Components[I]);
    Check(Editor <> nil, 'TRComp source editor is missing.');
    EditMenu := Form.Menu.Items[1];
    PreferencesItem := nil;
    for I := 0 to EditMenu.Count - 1 do
      if EditMenu.Items[I].Caption = '&Preferences...' then
        PreferencesItem := EditMenu.Items[I];
    Check(PreferencesItem <> nil, 'Edit > Preferences is missing.');
    OldFontSize := Editor.Font.Size;
    OldTabWidth := Editor.TabWidth;
    OldLineNumbers := Editor.Gutter.LineNumberPart(0).Visible;
    Timer.Interval := 25;
    Timer.OnTimer := Driver.HandleTimer;

    Driver.FontSize := '20';
    Driver.TabWidth := '5';
    Driver.ShowLineNumbers := not OldLineNumbers;
    Driver.CompilerModeToSet := -1;
    Driver.Accept := False;
    Timer.Enabled := True;
    PreferencesItem.Click;
    Timer.Enabled := False;
    Check(Driver.SawDialog and (Driver.Failure = ''),
      'TRComp preferences dialog could not be exercised: ' + Driver.Failure);
    OldCompilerMode := Driver.ObservedCompilerMode;
    Driver.CompilerModeToSet := 1 - OldCompilerMode;
    Check((Editor.Font.Size = OldFontSize) and
      (Editor.TabWidth = OldTabWidth) and
      (Editor.Gutter.LineNumberPart(0).Visible = OldLineNumbers),
      'Cancelling preferences changed editor settings.');

    Driver.SawDialog := False;
    Driver.Accept := True;
    Timer.Enabled := True;
    PreferencesItem.Click;
    Timer.Enabled := False;
    Check(Driver.SawDialog and (Driver.Failure = ''),
      'TRComp preferences dialog could not be accepted: ' + Driver.Failure);
    Check(Driver.ObservedCompilerMode = OldCompilerMode,
      'Cancelling preferences changed the compiler mode.');
    Check((Editor.Font.Size = 20) and (Editor.TabWidth = 5) and
      (Editor.Gutter.LineNumberPart(0).Visible <> OldLineNumbers),
      'Accepting preferences did not apply editor settings.');
    Driver.SawDialog := False;
    Driver.Accept := False;
    Timer.Enabled := True;
    PreferencesItem.Click;
    Timer.Enabled := False;
    Check(Driver.SawDialog and (Driver.Failure = '') and
      (Driver.ObservedCompilerMode = 1 - OldCompilerMode),
      'Accepting preferences did not apply the compiler mode.');
  finally
    Timer.Free;
    Driver.Free;
    Form.Free;
  end;
end;

procedure TestTRCompLogWindow;
var
  Form: TRuntimeLogTRComp;
  LogForm: TForm;
  LogMemo: TMemo;
  ClearButton: TButton;
  LogMenuItem: TMenuItem;
  I, J: Integer;
begin
  Form := TRuntimeLogTRComp.Create(nil);
  try
    Form.AppendOutputForTest('ordinary diagnostic' + LineEnding +
      'Log: first message' + LineEnding + 'Log: second message');
    LogForm := nil;
    LogMemo := nil;
    for I := 0 to Form.ComponentCount - 1 do
      if Form.Components[I] is TForm then begin
        LogForm := TForm(Form.Components[I]);
        if LogForm.Caption = 'Log' then
          for J := 0 to LogForm.ComponentCount - 1 do
            if LogForm.Components[J] is TMemo then
              LogMemo := TMemo(LogForm.Components[J]);
      end;
    Check((LogForm <> nil) and (LogMemo <> nil),
      'TRComp log window or its memo is missing.');
    Check(LogMemo.ReadOnly, 'TRComp log memo is editable.');
    Check(LogMemo.Lines.Text = 'first message' + LineEnding + 'second message' +
      LineEnding, 'TRComp log window did not show only runtime log entries: ' +
      StringReplace(LogMemo.Lines.Text, LineEnding, '|', [rfReplaceAll]));
    ClearButton := LogForm.FindComponent('TRCompClearLog') as TButton;
    Check(ClearButton <> nil, 'TRComp Clear log button is missing.');
    LogMenuItem := nil;
    for I := 0 to Form.Menu.Items[3].Count - 1 do
      if Form.Menu.Items[3].Items[I].Caption = '&Log window...' then
        LogMenuItem := Form.Menu.Items[3].Items[I];
    Check(LogMenuItem <> nil, 'TRP > Log window is missing.');
    LogMenuItem.Click;
    Check(LogForm.Visible, 'TRP > Log window did not show the log window.');
    ClearButton.Click;
    Check(LogMemo.Lines.Count = 0, 'Clear log did not clear runtime entries.');
    LogForm.Close;
    Check(not LogForm.Visible, 'Closing the log window did not hide it.');
  finally
    Form.Free;
  end;
end;

procedure TestDarkMode;
var
  Form: TfTRComp;
  ContextForm: TfTRCompContext;
  Editor: TSynEdit;
  Grid: TStringGrid;
  Tree: TTreeView;
  ModeItem: TMenuItem;
  Ini: TMemIniFile;
  TempName, OriginalText, OriginalCaption: string;
  I: Integer;
begin
  TempName := GetTempFileName(GetTempDir(False), 'trc');
  try
    Ini := TMemIniFile.Create(TempName);
    try
      Check(ReadTRCompDarkMode(Ini), 'Dark mode is not the default.');
      Ini.WriteBool('Appearance', 'DarkMode', False);
      Ini.UpdateFile;
    finally
      Ini.Free;
    end;
    Ini := TMemIniFile.Create(TempName);
    try
      Check(not ReadTRCompDarkMode(Ini), 'Light-mode preference was not restored.');
    finally
      Ini.Free;
    end;
  finally
    if FileExists(TempName) and not DeleteFile(TempName) then
      raise Exception.Create('Could not delete theme settings fixture.');
  end;
  Form := TfTRComp.Create(nil);
  try
    Editor := nil;
    for I := 0 to Form.ComponentCount - 1 do
      if Form.Components[I] is TSynEdit then
        Editor := TSynEdit(Form.Components[I]);
    Check(Editor <> nil, 'TRComp source editor is missing.');
    ModeItem := Form.Menu.Items[2].Items[0];
    if not ModeItem.Checked then
      ModeItem.Click;
    Check(ModeItem.Checked and (Editor.Color <> clWindow) and
      (Editor.Font.Color <> clWindowText), 'Dark editor colors were not applied.');
    Tree := nil;
    for I := 0 to Form.ComponentCount - 1 do
      if Form.Components[I] is TTreeView then
        Tree := TTreeView(Form.Components[I]);
    Check((Tree <> nil) and (Tree.Color <> clWindow) and
      (Tree.Font.Color <> clWindowText) and
      not (tvoThemedDraw in Tree.Options), 'Dark API tree colors were not applied.');
    Editor.Text := 'begin end.';
    OriginalText := Editor.Text;
    OriginalCaption := Form.Caption;
    ModeItem.Click;
    Check(not ModeItem.Checked and (Editor.Color = clWindow) and
      (Editor.Font.Color = clWindowText) and
      (tvoThemedDraw in Tree.Options), 'Light editor colors were not restored.');
    ModeItem.Click;
    Check(ModeItem.Checked and (Editor.Text = OriginalText) and
      (Form.Caption = OriginalCaption), 'Changing theme altered the script.');
  finally
    Form.Free;
  end;
  ContextForm := TfTRCompContext.Create(nil);
  try
    Grid := nil;
    for I := 0 to ContextForm.ComponentCount - 1 do
      if ContextForm.Components[I] is TStringGrid then begin
        Grid := TStringGrid(ContextForm.Components[I]);
        Break;
      end;
    Check(Grid <> nil, 'Execution-context grid is missing.');
    ApplyTRCompTheme(ContextForm, True);
    Check((Grid.Color <> clWindow) and (Grid.Font.Color <> clWindowText),
      'Dark execution-context colors were not applied.');
    ApplyTRCompTheme(ContextForm, False);
    Check((Grid.Color = clWindow) and (Grid.Font.Color = clWindowText),
      'Light execution-context colors were not restored.');
  finally
    ContextForm.Free;
  end;
end;

procedure TestCodeFolding;
var
  Form: TfTRComp;
  Editor: TSynEdit;
  FoldedView: TSynEditFoldedView;
  CursorStatus: TLabel;
  EditMenu, FoldMenu, ExpandMenu: TMenuItem;
  OriginalText, OriginalCaption: string;
  I: Integer;
begin
  Form := TfTRComp.Create(nil);
  try
    Form.Show;
    Application.ProcessMessages;
    Editor := nil;
    CursorStatus := nil;
    for I := 0 to Form.ComponentCount - 1 do begin
      if Form.Components[I] is TSynEdit then
        Editor := TSynEdit(Form.Components[I])
      else if (Form.Components[I] is TLabel) and
        (Pos('Ln ', TLabel(Form.Components[I]).Caption) = 1) then
        CursorStatus := TLabel(Form.Components[I]);
    end;
    Check(Editor <> nil, 'TRComp source editor is missing.');
    Check(Editor.Highlighter <> nil,
      'TRComp source editor has no Pascal syntax highlighter.');
    Check((Editor.LineHighlightColor.Background <> clNone) and
      (CursorStatus <> nil),
      'TRComp source status or active-line coloring is missing.');
    Check(Editor.Gutter.CodeFoldPart(0).Visible, 'Code-fold gutter is hidden.');
    Editor.Text := 'procedure Test;' + LineEnding + 'begin' + LineEnding +
      '  if True then begin' + LineEnding + '    WriteLn(''begin end'');' +
      LineEnding + '  end;' + LineEnding + 'end;' + LineEnding +
      'begin end.';
    OriginalText := Editor.Text;
    OriginalCaption := Form.Caption;
    FoldedView := TSynEditFoldedView(
      Editor.TextViewsManager.SynTextViewByClass[TSynEditFoldedView]);
    EditMenu := Form.Menu.Items[1];
    FoldMenu := nil;
    ExpandMenu := nil;
    for I := 0 to EditMenu.Count - 1 do begin
      if EditMenu.Items[I].Caption = 'Fold &all' then FoldMenu := EditMenu.Items[I];
      if EditMenu.Items[I].Caption = 'E&xpand all' then ExpandMenu := EditMenu.Items[I];
    end;
    Check((FoldMenu <> nil) and (ExpandMenu <> nil),
      'Fold and expand commands are missing.');
    FoldMenu.Click;
    Check(FoldedView.CollapsedLineForFoldAtLine(4) > 0,
      'Fold all did not collapse a procedure.');
    Check((Editor.Text = OriginalText) and (Form.Caption = OriginalCaption),
      'Folding changed the source or its modified state.');
    Editor.CaretXY := Point(1, 4);
    Check((Editor.CaretY = 4) and
      (CursorStatus.Caption = 'Ln 4, Col 1') and
      (FoldedView.CollapsedLineForFoldAtLine(4) = -1),
      'Source status did not follow caret movement or folded navigation.');
    FoldMenu.Click;
    ExpandMenu.Click;
    Check(FoldedView.CollapsedLineForFoldAtLine(4) = -1,
      'Expand all did not reveal the procedure.');
    FoldedView.FoldAtTextIndex(2);
    Check(FoldedView.CollapsedLineForFoldAtLine(4) > 0,
      'An individual nested block could not be folded.');
    FoldedView.UnFoldAtTextIndex(2);
    Check(FoldedView.CollapsedLineForFoldAtLine(4) = -1,
      'An individual nested block could not be expanded.');
    Check(Editor.Text = OriginalText, 'Folding altered the script.');
  finally
    Form.Free;
  end;
end;

procedure TestMainWindowLayout;
const
  ToolbarOrder: array[0..14] of string = ('New', 'Open', 'Save', 'SaveAs',
    'Undo', 'Redo', 'Cut', 'Copy', 'Paste', 'Find', 'Indent', 'Unindent',
    'Compile', 'Run', 'Context');
var
  Form: TfTRComp;
  Editor: TSynEdit;
  EditorPages: TPageControl;
  Messages: TMemo;
  ApiTree: TTreeView;
  Toolbar: TPanel;
  Button: TBitBtn;
  Icon: TBitmap;
  FirstColor: TColor;
  HasDifferentColor: Boolean;
  ButtonNames: TStringList;
  I, X, Y, ExpectedIndex, PreviousLeft, PreviousRight: Integer;
begin
  Form := TfTRComp.Create(nil);
  ButtonNames := TStringList.Create;
  try
    Form.Show;
    Application.ProcessMessages;
    Editor := nil;
    EditorPages := nil;
    Messages := nil;
    ApiTree := nil;
    Toolbar := nil;
    for I := 0 to Form.ComponentCount - 1 do begin
      if Form.Components[I] is TSynEdit then
        Editor := TSynEdit(Form.Components[I])
      else if Form.Components[I] is TPageControl then
        EditorPages := TPageControl(Form.Components[I])
      else if Form.Components[I] is TMemo then
        Messages := TMemo(Form.Components[I])
      else if Form.Components[I] is TTreeView then
        ApiTree := TTreeView(Form.Components[I])
      else if (Form.Components[I] is TBitBtn) and
        (TBitBtn(Form.Components[I]).Hint = 'New') then
        Toolbar := TPanel(TBitBtn(Form.Components[I]).Parent);
    end;
    Check((Editor <> nil) and (EditorPages <> nil) and (Messages <> nil) and
      (ApiTree <> nil) and (Toolbar <> nil) and (Form.Menu.Items.Count = 5),
      'TRComp main window components are missing.');
    Check((Editor.Parent = EditorPages.ActivePage) and
      (Editor.Align = alClient) and (EditorPages.Parent = Form) and
      (EditorPages.Align = alClient),
      'TRComp source editor is not client-aligned inside its tab.');
    Check((Messages.Align = alClient) and
      (Messages.Parent.Align = alBottom),
      'TRComp results pane is not docked at the bottom.');
    Check((ApiTree.Parent.Parent.Align = alLeft) and
      (Toolbar.Align = alTop),
      'TRComp sidebar or toolbar alignment is incorrect.');
    Check((Form.Menu.Items[0].Caption = '&File') and
      (Form.Menu.Items[1].Caption = '&Edit') and
      (Form.Menu.Items[2].Caption = '&View') and
      (Form.Menu.Items[3].Caption = '&TRP') and
      (Form.Menu.Items[4].Caption = '&Help'),
      'TRComp main menu order is incorrect.');
    for I := 0 to Toolbar.ControlCount - 1 do
      if Toolbar.Controls[I] is TBitBtn then begin
        Button := TBitBtn(Toolbar.Controls[I]);
        ButtonNames.Add(Button.Hint);
        if Button.Hint = 'New' then
          ExpectedIndex := 0
        else if Button.Hint = 'Open' then
          ExpectedIndex := 1
        else if Button.Hint = 'Save' then
          ExpectedIndex := 2
        else if Button.Hint = 'Save As' then
          ExpectedIndex := 16
        else if Button.Hint = 'Undo' then
          ExpectedIndex := 13
        else if Button.Hint = 'Redo' then
          ExpectedIndex := 12
        else if Button.Hint = 'Cut' then
          ExpectedIndex := 4
        else if Button.Hint = 'Copy' then
          ExpectedIndex := 5
        else if Button.Hint = 'Paste' then
          ExpectedIndex := 6
        else if Button.Hint = 'Find' then
          ExpectedIndex := 11
        else if Button.Hint = 'Indent' then
          ExpectedIndex := 14
        else if Button.Hint = 'Unindent' then
          ExpectedIndex := 15
        else if Button.Hint = 'Compile' then
          ExpectedIndex := 3
        else if Button.Hint = 'Run' then
          ExpectedIndex := 9
        else if Button.Hint = 'Context' then
          ExpectedIndex := 10
        else
          ExpectedIndex := -1;
        Check((ExpectedIndex >= 0) and (Button.Images <> nil) and
          (Button.Images.Count = 17) and (Button.ImageIndex = ExpectedIndex) and
          (Button.Caption = '') and Button.ShowHint and
          (Button.Width = 28) and Assigned(Button.OnClick),
          'A toolbar action is missing its original icon or click handler.');
        Icon := TBitmap.Create;
        try
          Button.Images.GetBitmap(Button.ImageIndex, Icon);
          Check((Icon.Width = 16) and (Icon.Height = 16),
            'Toolbar icon has invalid dimensions.');
          if Button.Hint = 'Save As' then
            Check(ColorToRGB(Icon.Canvas.Pixels[13, 1]) = ColorToRGB(clRed),
              'Save As icon is missing its red corner dot.')
          else if Button.Hint = 'Save' then
            Check(ColorToRGB(Icon.Canvas.Pixels[13, 1]) <> ColorToRGB(clRed),
              'The Save icon was changed along with Save As.');
          FirstColor := Icon.Canvas.Pixels[0, 0];
          HasDifferentColor := False;
          for Y := 0 to Icon.Height - 1 do
            for X := 0 to Icon.Width - 1 do
              if Icon.Canvas.Pixels[X, Y] <> FirstColor then
                HasDifferentColor := True;
          Check(HasDifferentColor, 'Toolbar icon was loaded as a blank image.');
        finally
          Icon.Free;
        end;
      end;
    Check((ButtonNames.IndexOf('New') >= 0) and
      (ButtonNames.IndexOf('Open') >= 0) and
      (ButtonNames.IndexOf('Save') >= 0) and
      (ButtonNames.IndexOf('Save As') >= 0) and
      (ButtonNames.IndexOf('Undo') >= 0) and
      (ButtonNames.IndexOf('Redo') >= 0) and
      (ButtonNames.IndexOf('Cut') >= 0) and
      (ButtonNames.IndexOf('Copy') >= 0) and
      (ButtonNames.IndexOf('Paste') >= 0) and
      (ButtonNames.IndexOf('Find') >= 0) and
      (ButtonNames.IndexOf('Indent') >= 0) and
      (ButtonNames.IndexOf('Unindent') >= 0) and
      (ButtonNames.IndexOf('Compile') >= 0) and
      (ButtonNames.IndexOf('Run') >= 0) and
      (ButtonNames.IndexOf('Context') >= 0) and (ButtonNames.Count = 15),
      'TRComp toolbar is missing a primary action.');
    PreviousLeft := -1;
    PreviousRight := 0;
    for I := Low(ToolbarOrder) to High(ToolbarOrder) do begin
      Button := Form.FindComponent('TRCompToolbar' + ToolbarOrder[I]) as TBitBtn;
      Check((Button <> nil) and (Button.Left > PreviousLeft),
        'Toolbar actions are not in the expected order: ' + ToolbarOrder[I] +
        ', previous=' + IntToStr(PreviousLeft) + ', left=' + IntToStr(Button.Left));
      if I > Low(ToolbarOrder) then
        Check(Button.Left = PreviousRight,
          'Unexpected gap before toolbar action: ' + ToolbarOrder[I]);
      PreviousLeft := Button.Left;
      PreviousRight := Button.Left + Button.Width;
    end;
    Check(Assigned(Form.OnCloseQuery),
      'TRComp does not guard the main-window close lifecycle.');
  finally
    ButtonNames.Free;
    Form.Free;
  end;
end;

procedure TestSavedGameLauncher;
var
  Form: TGameLaunchTRComp;
  Source, Destination: TFileStream;
  Output: TStringList;
  MenuItem: TMenuItem;
  TempName, DirectoryName, OutputName: string;
  I: Integer;
begin
  TempName := GetTempFileName(GetTempDir(False), 'tgl');
  if FileExists(TempName) and not DeleteFile(TempName) then
    raise Exception.Create('Could not prepare launcher fixture.');
  DirectoryName := TempName + '.launcher';
  if not CreateDir(DirectoryName) then
    raise Exception.Create('Could not create launcher fixture directory.');
  Form := TGameLaunchTRComp.Create(nil);
  Output := TStringList.Create;
  try
    Form.ExecutablePath := IncludeTrailingPathDelimiter(DirectoryName) +
      'TurboRisk.exe';
    Form.SavedGamePath := IncludeTrailingPathDelimiter(DirectoryName) + 'game.trg';
    OutputName := ChangeFileExt(Form.SavedGamePath, '.args');
    Source := TFileStream.Create(ParamStr(0), fmOpenRead or fmShareDenyNone);
    try
      Destination := TFileStream.Create(Form.ExecutablePath, fmCreate);
      try
        Destination.CopyFrom(Source, 0);
      finally
        Destination.Free;
      end;
    finally
      Source.Free;
    end;
    MenuItem := nil;
    for I := 0 to Form.Menu.Items[0].Count - 1 do
      if Form.Menu.Items[0].Items[I].Caption =
        'Open saved game in TurboRisk...' then
        MenuItem := Form.Menu.Items[0].Items[I];
    Check(MenuItem <> nil, 'Saved-game launcher menu item is missing.');
    Form.AcceptSelection := False;
    MenuItem.Click;
    Check(not FileExists(OutputName), 'Canceling game selection launched a process.');
    Form.AcceptSelection := True;
    MenuItem.Click;
    for I := 1 to 100 do begin
      if FileExists(OutputName) then Break;
      Sleep(50);
    end;
    Check(FileExists(OutputName), 'Saved-game launcher did not start its process.');
    Output.LoadFromFile(OutputName);
    Check((Output.Count = 2) and (Output[0] = '--restore') and
      (Output[1] = Form.SavedGamePath),
      'Saved-game launcher passed incorrect process arguments.');
  finally
    Output.Free;
    Form.Free;
    if FileExists(OutputName) and not DeleteFile(OutputName) then
      raise Exception.Create('Could not remove launcher output.');
    for I := 1 to 100 do begin
      if not FileExists(IncludeTrailingPathDelimiter(DirectoryName) +
        'TurboRisk.exe') then Break;
      if DeleteFile(IncludeTrailingPathDelimiter(DirectoryName) +
        'TurboRisk.exe') then Break;
      Sleep(50);
    end;
    if not RemoveDir(DirectoryName) then
      raise Exception.Create('Could not remove launcher fixture directory.');
  end;
end;

procedure TestMenuCommandStates;
var
  Form: TfTRComp;
  Editor: TSynEdit;
  RoutineList: TListBox;
  SearchEdit: TComboBox;
  EditMenu, BookmarksMenu, BookmarkMenu, TRPMenu: TMenuItem;
  ContextDriver: TCallbackDialogDriver;
  Timer: TTimer;
  I: Integer;
begin
  Form := TfTRComp.Create(nil);
  ContextDriver := TCallbackDialogDriver.Create;
  Timer := TTimer.Create(nil);
  try
    Form.Show;
    Application.ProcessMessages;
    Timer.Interval := 25;
    Timer.OnTimer := ContextDriver.HandleTimer;
    Timer.Enabled := True;
    try
      (Form.FindComponent('TRCompToolbarContext') as TBitBtn).Click;
    finally
      Timer.Enabled := False;
    end;
    Check(ContextDriver.SawContext,
      'Toolbar Context did not open the test context editor.');
    Editor := nil;
    RoutineList := nil;
    SearchEdit := TComboBox(Form.FindComponent('TRCompSearchText'));
    for I := 0 to Form.ComponentCount - 1 do begin
      if Form.Components[I] is TSynEdit then
        Editor := TSynEdit(Form.Components[I])
      else if Form.Components[I] is TListBox then
        RoutineList := TListBox(Form.Components[I]);
    end;
    Check((Editor <> nil) and (RoutineList <> nil) and
      (SearchEdit <> nil), 'TRComp editor menu state controls are missing.');

    EditMenu := Form.Menu.Items[1];
    TRPMenu := Form.Menu.Items[3];
    BookmarksMenu := nil;
    for I := 0 to EditMenu.Count - 1 do
      if EditMenu.Items[I].Caption = '&Bookmarks' then
        BookmarksMenu := EditMenu.Items[I];
    Check(BookmarksMenu <> nil, 'TRComp bookmark menu is missing.');

    Check(EditMenu.Items[0].Enabled = Editor.CanUndo,
      'TRComp Undo menu state does not match the editor.');
    Check(EditMenu.Items[1].Enabled = Editor.CanRedo,
      'TRComp Redo menu state does not match the editor.');
    Check(not EditMenu.Items[2].Enabled and not EditMenu.Items[3].Enabled,
      'TRComp enabled Cut or Copy without a selection.');
    Check(not EditMenu.Items[5].Enabled,
      'TRComp enabled Select All for an empty document.');
    Check(not EditMenu.Items[12].Enabled and not EditMenu.Items[13].Enabled,
      'TRComp enabled Find Next or Previous without a search term (text="' +
      SearchEdit.Text + '", next="' + EditMenu.Items[12].Caption + '", prev="' +
      EditMenu.Items[13].Caption + '").');
    Check(not TRPMenu.Items[0].Enabled and not TRPMenu.Items[1].Enabled,
      'TRComp enabled Compile or Run without source or a selected routine.');
    Check(not (Form.FindComponent('TRCompToolbarCut') as TBitBtn).Enabled and
      not (Form.FindComponent('TRCompToolbarCopy') as TBitBtn).Enabled and
      not (Form.FindComponent('TRCompToolbarCompile') as TBitBtn).Enabled and
      not (Form.FindComponent('TRCompToolbarRun') as TBitBtn).Enabled,
      'Toolbar actions do not reflect the initial menu state.');

    Editor.SelText := 'procedure TestRoutine;' + LineEnding +
      'begin' + LineEnding + 'end;';
    Check(Form.Menu.Items[0].Items[3].Enabled,
      'TRComp did not enable Save after source was added.');
    Check(TRPMenu.Items[0].Enabled,
      'TRComp did not enable Compile after source was added (source length ' +
      IntToStr(Length(Editor.Text)) + ').');
    Editor.CaretXY := Point(1, 1);
    Editor.SelText := ' ';
    Check(EditMenu.Items[0].Enabled,
      'TRComp did not enable Undo after an editor change.');
    Check((Form.FindComponent('TRCompToolbarUndo') as TBitBtn).Enabled,
      'Toolbar Undo did not follow the menu state.');
    (Form.FindComponent('TRCompToolbarUndo') as TBitBtn).Click;
    Check(EditMenu.Items[1].Enabled,
      'TRComp did not enable Redo after undoing an editor change.');

    Editor.BlockBegin := Point(1, 1);
    Editor.BlockEnd := Point(10, 1);
    Check(EditMenu.Items[2].Enabled and EditMenu.Items[3].Enabled,
      'TRComp did not enable Cut and Copy for a selected range.');
    Check((Form.FindComponent('TRCompToolbarCut') as TBitBtn).Enabled and
      (Form.FindComponent('TRCompToolbarCopy') as TBitBtn).Enabled and
      (Form.FindComponent('TRCompToolbarCompile') as TBitBtn).Enabled,
      'Toolbar actions did not follow the enabled menu state.');
    SearchEdit.Text := 'begin';
    SearchEdit.OnChange(SearchEdit);
    Check(EditMenu.Items[12].Enabled and EditMenu.Items[13].Enabled,
      'TRComp did not enable Find Next and Previous for a search term.');
    EditMenu.Items[5].Click;
    Check(Editor.SelAvail and
      (Pos('procedure TestRoutine;', Editor.SelText) = 1) and
      (Pos('end;', Editor.SelText) > 0),
      'Edit > Select All did not select the complete source.');

    BookmarkMenu := BookmarksMenu.Items[2];
    BookmarkMenu.Items[0].Click;
    Check(BookmarkMenu.Items[1].Enabled and BookmarkMenu.Items[2].Enabled,
      'TRComp did not enable bookmark navigation and clearing.');
    BookmarkMenu.Items[2].Click;
    Check(not BookmarkMenu.Items[1].Enabled and
      not BookmarkMenu.Items[2].Enabled,
      'TRComp did not disable bookmark navigation after clearing.');

    RoutineList.ItemIndex := RoutineList.Items.IndexOf('TestRoutine');
    if Assigned(RoutineList.OnClick) then
      RoutineList.OnClick(RoutineList);
    Check((RoutineList.ItemIndex >= 0) and TRPMenu.Items[1].Enabled,
      'TRComp did not enable Run for a selected routine.');
    Check((Form.FindComponent('TRCompToolbarRun') as TBitBtn).Enabled,
      'Toolbar Run did not follow the menu state.');
  finally
    Timer.Free;
    ContextDriver.Free;
    Form.Free;
  end;
end;

procedure TestHistoricalEditingShortcuts;
var
  Form: TfTRComp;
  Editor: TSynEdit;
  EditMenu, DeleteWordItem, DeleteLineItem, SelectionModeMenu: TMenuItem;
  UndoItem, RedoItem, IndentItem, UnindentItem, SelectAllItem: TMenuItem;
  Popup: TPopupMenu;
  bHasSelectAll, bHasDeleteWord, bHasDeleteLine: Boolean;
  I: Integer;
begin
  Form := TfTRComp.Create(nil);
  try
    Editor := nil;
    for I := 0 to Form.ComponentCount - 1 do
      if Form.Components[I] is TSynEdit then
        Editor := TSynEdit(Form.Components[I]);
    Check((Editor <> nil) and (Editor.PopupMenu <> nil),
      'TRComp editor popup menu is missing.');
    Popup := Editor.PopupMenu;
    bHasSelectAll := False;
    bHasDeleteWord := False;
    bHasDeleteLine := False;
    for I := 0 to Popup.Items.Count - 1 do begin
      bHasSelectAll := bHasSelectAll or
        (Popup.Items[I].Caption = 'Select &All');
      bHasDeleteWord := bHasDeleteWord or
        (Popup.Items[I].Caption = 'Delete &Word');
      bHasDeleteLine := bHasDeleteLine or
        (Popup.Items[I].Caption = 'Delete Line');
    end;
    Check(bHasSelectAll and bHasDeleteWord and bHasDeleteLine,
      'TRComp editor context menu is missing editing commands.');
    EditMenu := Form.Menu.Items[1];
    UndoItem := EditMenu.Items[0];
    RedoItem := EditMenu.Items[1];
    SelectAllItem := EditMenu.Items[5];
    DeleteWordItem := EditMenu.Items[6];
    DeleteLineItem := EditMenu.Items[7];
    SelectionModeMenu := EditMenu.Items[8];
    IndentItem := nil;
    UnindentItem := nil;
    for I := 0 to EditMenu.Count - 1 do begin
      if EditMenu.Items[I].Caption = '&Indent' then
        IndentItem := EditMenu.Items[I]
      else if EditMenu.Items[I].Caption = 'Unindent' then
        UnindentItem := EditMenu.Items[I];
    end;
    Check((IndentItem <> nil) and (UnindentItem <> nil) and
      (SelectionModeMenu.Caption = 'Selection &Mode'),
      'TRComp historical editing commands are missing.');
    Check((UndoItem.ShortCut = Menus.ShortCut(VK_Z, [ssCtrl])) and
      (RedoItem.ShortCut = Menus.ShortCut(VK_Z, [ssCtrl, ssShift])) and
      (IndentItem.ShortCut = Menus.ShortCut(Ord('I'), [ssCtrl, ssShift])) and
      (UnindentItem.ShortCut = Menus.ShortCut(Ord('U'), [ssCtrl, ssShift])) and
      (SelectAllItem.ShortCut = Menus.ShortCut(VK_A, [ssCtrl])) and
      (DeleteWordItem.ShortCut = Menus.ShortCut(Ord('T'), [ssCtrl])) and
      (DeleteLineItem.ShortCut = Menus.ShortCut(Ord('Y'), [ssCtrl])) and
      (SelectionModeMenu.Items[0].ShortCut =
        Menus.ShortCut(Ord('N'), [ssCtrl, ssShift])) and
      (SelectionModeMenu.Items[1].ShortCut =
        Menus.ShortCut(Ord('C'), [ssCtrl, ssShift])) and
      (SelectionModeMenu.Items[2].ShortCut =
        Menus.ShortCut(Ord('L'), [ssCtrl, ssShift])),
      'TRComp keyboard shortcuts differ from the documented editor shortcuts.');

    Editor.SelText := 'alpha beta';
    Editor.CaretXY := Point(7, 1);
    DeleteWordItem.Click;
    Check((Pos('alpha', Editor.Text) = 1) and
      (Pos('beta', Editor.Text) = 0),
      'Ctrl+T did not delete the word at the caret.');
    Editor.Text := 'first' + LineEnding + 'second';
    Editor.CaretXY := Point(1, 1);
    DeleteLineItem.Click;
    Check((Pos('first', Editor.Text) = 0) and
      (Pos('second', Editor.Text) > 0),
      'Ctrl+Y did not delete the current line.');

    SelectionModeMenu.Items[1].Click;
    Check(Editor.DefaultSelectionMode = smColumn,
      'Ctrl+Shift+C did not select column mode.');
    SelectionModeMenu.Items[2].Click;
    Check(Editor.DefaultSelectionMode = smLine,
      'Ctrl+Shift+L did not select line mode.');
    SelectionModeMenu.Items[0].Click;
    Check(Editor.DefaultSelectionMode = smNormal,
      'Ctrl+Shift+N did not restore normal selection mode.');
  finally
    Form.Free;
  end;
end;

procedure TestIndentationAndBookmarks;
var
  Form: TfTRComp;
  Editor: TSynEdit;
  EditMenu, BookmarksMenu, BookmarkMenu: TMenuItem;
  IndentItem, UnindentItem, SetItem, GoToItem, ClearItem: TMenuItem;
  I: Integer;
begin
  Form := TfTRComp.Create(nil);
  try
    Editor := nil;
    for I := 0 to Form.ComponentCount - 1 do
      if Form.Components[I] is TSynEdit then
        Editor := TSynEdit(Form.Components[I]);
    Check(Editor <> nil, 'TRComp source editor is missing.');

    EditMenu := Form.Menu.Items[1];
    IndentItem := nil;
    UnindentItem := nil;
    BookmarksMenu := nil;
    for I := 0 to EditMenu.Count - 1 do begin
      if EditMenu.Items[I].Caption = '&Indent' then
        IndentItem := EditMenu.Items[I]
      else if EditMenu.Items[I].Caption = 'Unindent' then
        UnindentItem := EditMenu.Items[I]
      else if EditMenu.Items[I].Caption = '&Bookmarks' then
        BookmarksMenu := EditMenu.Items[I];
    end;
    Check((IndentItem <> nil) and (UnindentItem <> nil) and
      (BookmarksMenu <> nil) and (BookmarksMenu.Count = 10),
      'Indentation or numbered bookmark commands are missing.');
    for I := 1 to 9 do begin
      BookmarkMenu := BookmarksMenu.Items[I];
      Check((BookmarkMenu.Items[0].ShortCut =
        Menus.ShortCut(Ord('0') + I, [ssCtrl, ssShift])) and
        (BookmarkMenu.Items[1].ShortCut =
        Menus.ShortCut(Ord('0') + I, [ssCtrl])),
        'Historical set/go bookmark shortcut is missing for bookmark ' +
        IntToStr(I) + '.');
    end;

    Editor.Lines.Text := 'alpha' + LineEnding + 'beta';
    Editor.CaretXY := Point(1, 1);
    IndentItem.Click;
    Check((TrimLeft(Editor.Lines[0]) = 'alpha') and
      (Length(TrimLeft(Editor.Lines[0])) < Length(Editor.Lines[0])),
      'Indent did not add leading whitespace to the current line.');
    UnindentItem.Click;
    Check(Editor.Lines[0] = 'alpha',
      'Unindent did not restore the current line.');

    BookmarkMenu := BookmarksMenu.Items[2];
    SetItem := BookmarkMenu.Items[0];
    GoToItem := BookmarkMenu.Items[1];
    ClearItem := BookmarkMenu.Items[2];
    Editor.CaretXY := Point(1, 2);
    SetItem.Click;
    Check(Editor.IsBookmark(2), 'Set bookmark did not create bookmark 2.');
    Editor.CaretXY := Point(1, 1);
    Editor.SelText := 'inserted before bookmark' + LineEnding;
    Editor.CaretXY := Point(1, 1);
    GoToItem.Click;
    Check(Editor.CaretY = 3,
      'Bookmark did not follow its line after an insertion.');
    ClearItem.Click;
    Check(not Editor.IsBookmark(2), 'Clear bookmark did not remove bookmark 2.');
  finally
    Form.Free;
  end;
end;

procedure TestSearchCommands;
var
  Form: TAutoConfirmTRComp;
  Editor: TSynEdit;
  SearchPanel: TPanel;
  SearchEdit, ReplaceEdit: TComboBox;
  MatchCase, WholeWord, Backwards, SelectionOnly, RegEx: TCheckBox;
  SearchStatus: TLabel;
  EditMenu, FindItem: TMenuItem;
  FindNextButton, FindPreviousButton, ReplaceButton,
    ReplaceAllButton: TButton;
  Pages: TPageControl;
  I: Integer;
begin
  Form := TAutoConfirmTRComp.Create(nil);
  try
    Editor := nil;
    SearchPanel := nil;
    SearchEdit := nil;
    ReplaceEdit := nil;
    MatchCase := nil;
    WholeWord := nil;
    Backwards := nil;
    SelectionOnly := nil;
    RegEx := nil;
    SearchStatus := nil;
    FindNextButton := nil;
    FindPreviousButton := nil;
    ReplaceButton := nil;
    ReplaceAllButton := nil;
    Pages := nil;
    for I := 0 to Form.ComponentCount - 1 do begin
      if Form.Components[I] is TSynEdit then
        Editor := TSynEdit(Form.Components[I])
      else if Form.Components[I] is TPageControl then
        Pages := TPageControl(Form.Components[I])
      else if Form.Components[I] is TPanel then begin
        if Form.Components[I].Name = 'TRCompSearchPanel' then
          SearchPanel := TPanel(Form.Components[I]);
      end else if Form.Components[I] is TComboBox then begin
        if Form.Components[I].Name = 'TRCompSearchText' then
          SearchEdit := TComboBox(Form.Components[I])
        else if Form.Components[I].Name = 'TRCompReplaceText' then
          ReplaceEdit := TComboBox(Form.Components[I]);
      end else if Form.Components[I] is TCheckBox then begin
        if Form.Components[I].Name = 'TRCompMatchCase' then
          MatchCase := TCheckBox(Form.Components[I])
        else if Form.Components[I].Name = 'TRCompWholeWord' then
          WholeWord := TCheckBox(Form.Components[I])
        else if Form.Components[I].Name = 'TRCompSearchBackwards' then
          Backwards := TCheckBox(Form.Components[I])
        else if Form.Components[I].Name = 'TRCompSearchSelectionOnly' then
          SelectionOnly := TCheckBox(Form.Components[I])
        else if Form.Components[I].Name = 'TRCompSearchRegEx' then
          RegEx := TCheckBox(Form.Components[I]);
      end else if Form.Components[I] is TLabel then begin
        if Form.Components[I].Name = 'TRCompSearchStatus' then
          SearchStatus := TLabel(Form.Components[I]);
      end else if Form.Components[I] is TButton then begin
        if Form.Components[I].Name = 'TRCompFindNext' then
          FindNextButton := TButton(Form.Components[I])
        else if Form.Components[I].Name = 'TRCompFindPrevious' then
          FindPreviousButton := TButton(Form.Components[I])
        else if Form.Components[I].Name = 'TRCompReplace' then
          ReplaceButton := TButton(Form.Components[I])
        else if Form.Components[I].Name = 'TRCompReplaceAll' then
          ReplaceAllButton := TButton(Form.Components[I]);
      end;
    end;
    Check((Editor <> nil) and (SearchPanel <> nil) and (SearchEdit <> nil) and
      (ReplaceEdit <> nil) and (MatchCase <> nil) and (WholeWord <> nil) and
      (Backwards <> nil) and (SelectionOnly <> nil) and
      (RegEx <> nil) and (SearchStatus <> nil) and (FindNextButton <> nil) and
      (FindPreviousButton <> nil) and (ReplaceButton <> nil) and
      (ReplaceAllButton <> nil),
      'TRComp search controls are missing.');

    EditMenu := Form.Menu.Items[1];
    FindItem := nil;
    for I := 0 to EditMenu.Count - 1 do
      if EditMenu.Items[I].Caption = '&Find/Replace...' then
        FindItem := EditMenu.Items[I];
    Check(FindItem <> nil, 'Edit > Find/Replace command is missing.');
    Editor.Lines.Text := 'cat scatter Cat';
    Editor.CaretXY := Point(1, 1);
    FindItem.Click;
    Check(SearchPanel.Visible, 'Find/Replace did not show the search bar.');

    SearchEdit.Text := 'cat';
    WholeWord.Checked := True;
    FindNextButton.Click;
    Check((SearchEdit.Items.Count = 1) and (SearchEdit.Items[0] = 'cat'),
      'Find did not retain the searched query.');
    Check(Editor.SelText = 'cat',
      'Find Next did not match a whole word.');
    FindNextButton.Click;
    Check(SearchEdit.Items.Count = 1,
      'Repeating a search added a duplicate history entry.');
    Check(Editor.SelText = 'Cat',
      'Find Next did not continue to the next whole-word match.');
    Editor.CaretXY := Point(Length(Editor.Lines[0]) + 1, 1);
    FindNextButton.Click;
    Check((Editor.SelText = 'cat') and (Editor.BlockBegin.X = 1),
      'Find Next did not wrap to the start of the document.');

    MatchCase.Checked := True;
    Editor.CaretXY := Point(1, 1);
    FindNextButton.Click;
    Check(Editor.SelText = 'cat',
      'Case-sensitive search did not find the matching lowercase text.');

    MatchCase.Checked := False;
    Editor.CaretXY := Point(Length(Editor.Lines[0]) + 1, 1);
    FindPreviousButton.Click;
    Check(Editor.SelText = 'Cat',
      'Find Previous did not search backwards.');
    Backwards.Checked := True;
    Editor.CaretXY := Point(Length(Editor.Lines[0]) + 1, 1);
    FindNextButton.Click;
    Check(Editor.SelText = 'Cat',
      'The backwards search option was ignored by Find Next.');
    Backwards.Checked := False;

    SearchEdit.Text := 'c.t';
    RegEx.Checked := True;
    Editor.CaretXY := Point(1, 1);
    FindNextButton.Click;
    Check(Editor.SelText = 'cat',
      'Regular-expression search did not select the expected match.');

    Editor.Lines.LoadFromFile(ExpandFileName(IncludeTrailingPathDelimiter(
      ExtractFilePath(ParamStr(0))) + '..\players\simple.trp'));
    WholeWord.Checked := False;
    SearchEdit.Text := '4[0-9]';
    Editor.CaretXY := Point(1, 1);
    FindNextButton.Click;
    Check(Editor.SelText = '42',
      'Regular-expression character class did not match the historical probe.');
    SearchEdit.Text := 'ToTerritory\s*:=\s*0';
    Editor.CaretXY := Point(1, 1);
    FindNextButton.Click;
    Check(Editor.SelText = 'ToTerritory:=0',
      'Regular-expression whitespace matching differed from the historical probe.');
    SearchEdit.Text := '^procedure\s+Assignment';
    Editor.CaretXY := Point(1, 1);
    FindNextButton.Click;
    Check(Editor.SelText = 'procedure Assignment',
      'Anchored regular-expression search differed from the historical probe.');
    SearchEdit.Text := 'NOBODY_EXPECTS_THE_REGEX';
    Editor.CaretXY := Point(1, 1);
    FindNextButton.Click;
    Check(SearchStatus.Caption = 'No match found.',
      'A missing regular expression did not match the historical probe.');

    SearchEdit.Text := 'cat';
    RegEx.Checked := False;
    SelectionOnly.Checked := True;
    Editor.Lines.Text := 'cat cat';
    Editor.BlockBegin := Point(1, 1);
    Editor.BlockEnd := Point(8, 1);
    Check(Editor.SelText = 'cat cat',
      'Search selection test did not select the expected source text.');
    FindNextButton.Click;
    Check(Editor.SelText = 'cat',
      'Search within selection did not find text in the selected range.');
    FindNextButton.Click;
    Check((Editor.SelText = 'cat') and (Editor.BlockBegin.X = 5),
      'Find Next did not continue within the original selection.');
    FindNextButton.Click;
    Check(SearchStatus.Caption = 'No match found.',
      'Selection-only search did not stop at the selection boundary.');

    SearchEdit.Text := 'missing';
    SelectionOnly.Checked := False;
    FindNextButton.Click;
    Check(SearchStatus.Caption = 'No match found.',
      'A missing search term did not report its result in the search bar.');
    Check((SearchEdit.Items.Count >= 2) and
      (SearchEdit.Items[0] = 'missing') and
      (SearchEdit.Items.IndexOf('cat') >= 0),
      'Find history did not retain both matched and unmatched searches.');
    SearchPanel.Visible := False;
    FindItem.Click;
    Check(SearchPanel.Visible and (SearchEdit.Items[0] = 'missing') and
      (SearchEdit.Items.IndexOf('cat') >= 0),
      'Find history was lost when reopening the search bar.');
    SearchEdit.ItemIndex := SearchEdit.Items.IndexOf('cat');
    Editor.CaretXY := Point(1, 1);
    FindNextButton.Click;
    Check((SearchEdit.Text = 'cat') and (Editor.SelText = 'cat') and
      (SearchEdit.Items[0] = 'cat'),
      'Selecting a previous search did not restore and run that query.');

    SearchEdit.Text := '[';
    RegEx.Checked := True;
    Editor.CaretXY := Point(1, 1);
    FindNextButton.Click;
    Check(Pos('Search failed:', SearchStatus.Caption) = 1,
      'An invalid regular expression did not report a readable search error.');

    Editor.Lines.Text := 'cat cat';
    SearchEdit.Text := 'cat';
    ReplaceEdit.Text := 'fox';
    RegEx.Checked := False;
    MatchCase.Checked := False;
    WholeWord.Checked := False;
    Editor.CaretXY := Point(1, 1);
    ReplaceButton.Click;
    Check((TrimRight(Editor.Lines.Text) = 'fox cat') and
      (Form.ConfirmationCount = 1),
      'Replace did not request confirmation and replace one match: "' +
      Editor.Lines.Text + '", confirmations=' +
      IntToStr(Form.ConfirmationCount));
    Check((ReplaceEdit.Items.Count = 1) and (ReplaceEdit.Items[0] = 'fox'),
      'Replace did not retain the replacement text.');
    ReplaceAllButton.Click;
    Check((TrimRight(Editor.Lines.Text) = 'fox fox') and
      (Form.ConfirmationCount = 2),
      'Replace All did not confirm and replace each remaining match.');
    Check(ReplaceEdit.Items.Count = 1,
      'Repeated replacement added a duplicate history entry.');
    SearchEdit.Text := 'not present';
    ReplaceEdit.Text := 'wolf';
    ReplaceAllButton.Click;
    Check((SearchStatus.Caption = 'No match found.') and
      (ReplaceEdit.Items.Count = 2) and (ReplaceEdit.Items[0] = 'wolf') and
      (ReplaceEdit.Items[1] = 'fox'),
      'An unmatched replacement was not retained in history.');
    SearchPanel.Visible := False;
    FindItem.Click;
    ReplaceEdit.ItemIndex := 1;
    Check(ReplaceEdit.Text = 'fox',
      'A prior replacement could not be selected after reopening the bar.');

    Editor.Lines.Text := 'cat cat';
    SearchEdit.Text := 'cat';
    ReplaceEdit.Text := 'fox';
    SelectionOnly.Checked := True;
    Editor.BlockBegin := Point(1, 1);
    Editor.BlockEnd := Point(8, 1);
    FindNextButton.Click;
    ReplaceAllButton.Click;
    Check((TrimRight(Editor.Lines.Text) = 'fox fox') and
      (Form.ConfirmationCount = 4),
      'Replace All did not preserve the original selected search scope.');

    Check(Pages <> nil, 'TRComp editor tabs are missing.');
    Editor.Text := 'cat cat';
    Form.Menu.Items[0].Items[0].Click;
    Editor.Text := 'cat dog cat';
    Editor.BlockBegin := Point(1, 1);
    Editor.BlockEnd := Point(4, 1);
    Pages.ActivePageIndex := 0;
    if Assigned(Pages.OnChange) then Pages.OnChange(Pages);
    Editor.BlockBegin := Point(1, 1);
    Editor.BlockEnd := Point(8, 1);
    FindNextButton.Click;
    Check((Editor.SelText = 'cat') and (Editor.BlockBegin.X = 1),
      'Could not establish the first tab selection search.');
    Pages.ActivePageIndex := 1;
    if Assigned(Pages.OnChange) then Pages.OnChange(Pages);
    FindNextButton.Click;
    Check((Editor.SelText = 'cat') and (Editor.BlockBegin.X = 1) and
      (SearchStatus.Caption <> 'No match found.'),
      'Selection search reused another tab''s search scope.');
  finally
    Form.Free;
  end;
end;

procedure TestNewFileAction;
var
  Form: TfTRComp;
  Editor: TSynEdit;
  EditorPages: TPageControl;
  FirstPage, SecondPage: TTabSheet;
  Messages: TMemo;
  Status: TLabel;
  FileMenu, NewItem: TMenuItem;
  I: Integer;
begin
  Form := TfTRComp.Create(nil);
  try
    Editor := nil;
    EditorPages := nil;
    Messages := nil;
    Status := nil;
    for I := 0 to Form.ComponentCount - 1 do begin
      if Form.Components[I] is TSynEdit then
        Editor := TSynEdit(Form.Components[I])
      else if Form.Components[I] is TPageControl then
        EditorPages := TPageControl(Form.Components[I])
      else if Form.Components[I] is TMemo then
        Messages := TMemo(Form.Components[I])
      else if (Form.Components[I] is TLabel) and
        (TLabel(Form.Components[I]).Caption = 'Ready') then
        Status := TLabel(Form.Components[I]);
    end;
    Check((Editor <> nil) and (EditorPages <> nil) and (Messages <> nil) and
      (Status <> nil),
      'TRComp new-file controls are missing.');
    FileMenu := Form.Menu.Items[0];
    NewItem := nil;
    for I := 0 to FileMenu.Count - 1 do
      if FileMenu.Items[I].Caption = '&New' then
        NewItem := FileMenu.Items[I];
    Check(NewItem <> nil, 'File > New command is missing.');

    FirstPage := EditorPages.ActivePage;
    Editor.Text := 'first document';
    Messages.Lines.Text := 'Old diagnostics';
    NewItem.Click;
    Check((Pos('program New;', Editor.Text) = 1) and
      (Pos('procedure Assignment(var ToTerritory: integer);',
       Editor.Text) > 0) and
      (Pos('procedure Fortification(', Editor.Text) > 0) and
      (EditorPages.PageCount = 2) and
      (Form.Caption = 'Untitled.trp - TRComp') and
      (Messages.Lines.Count = 0) and (Status.Caption = 'New file'),
      'File > New did not create a historical starter script in a new tab.');
    SecondPage := EditorPages.ActivePage;
    Editor.Text := 'second document';
    EditorPages.ActivePage := FirstPage;
    if Assigned(EditorPages.OnChange) then
      EditorPages.OnChange(EditorPages);
    Check(TrimRight(Editor.Text) = 'first document',
      'Switching tabs did not restore the first document.');
    EditorPages.ActivePage := SecondPage;
    if Assigned(EditorPages.OnChange) then
      EditorPages.OnChange(EditorPages);
    Check(TrimRight(Editor.Text) = 'second document',
      'Switching tabs did not restore the second document.');
  finally
    Form.Free;
  end;
end;

procedure TestReopenCurrentFile;
var
  Form: TFileReopenTRComp;
  Editor: TSynEdit;
  RoutineList: TListBox;
  Source: TStringList;
  FileMenu, ReopenItem: TMenuItem;
  FileName: string;
  I: Integer;
begin
  FileName := GetTempFileName(GetTempDir(False), 'trp');
  Source := TStringList.Create;
  Form := TFileReopenTRComp.Create(nil);
  try
    Source.Text := 'procedure Initial; begin end;' + LineEnding + 'begin end.';
    Source.SaveToFile(FileName);
    Check(Form.LoadFileForTest(FileName),
      'TRComp could not load the initial file for the reopen test.');
    Editor := nil;
    RoutineList := nil;
    for I := 0 to Form.ComponentCount - 1 do
      if Form.Components[I] is TSynEdit then
        Editor := TSynEdit(Form.Components[I])
      else if Form.Components[I] is TListBox then
        RoutineList := TListBox(Form.Components[I]);
    Check((Editor <> nil) and (RoutineList <> nil),
      'TRComp source editor or routine list is missing.');
    Check(RoutineList.Items.IndexOf('Initial') >= 0,
      'Opening a file did not refresh the routine list.');
    FileMenu := Form.Menu.Items[0];
    ReopenItem := nil;
    for I := 0 to FileMenu.Count - 1 do
      if FileMenu.Items[I].Caption = '&Reopen' then
        ReopenItem := FileMenu.Items[I];
    Check((ReopenItem <> nil) and ReopenItem.Enabled,
      'File > Reopen is missing or disabled for an open file.');

    Source.Text := 'procedure Reloaded; begin end;';
    Source.SaveToFile(FileName);
    ReopenItem.Click;
    Check(Pos('procedure Reloaded', Editor.Text) > 0,
      'File > Reopen did not reload the saved file contents.');
    Check((RoutineList.Items.IndexOf('Reloaded') >= 0) and
      (RoutineList.Items.IndexOf('Initial') < 0),
      'Reopening a file did not refresh the routine list.');
  finally
    Form.Free;
    Source.Free;
    if FileExists(FileName) and not DeleteFile(FileName) then
      raise Exception.Create('Could not delete the file-reopen fixture.');
  end;
end;

procedure TestSaveMultipleDocumentsOnClose;
var
  Form: TSaveOnCloseTRComp;
  Editor: TSynEdit;
  Source: TStringList;
  NewItem: TMenuItem;
  FileNames: array[0..1] of string;
  I: Integer;
  CanClose: Boolean;
begin
  FileNames[0] := GetTempFileName(GetTempDir(False), 'tc1');
  FileNames[1] := GetTempFileName(GetTempDir(False), 'tc2');
  Source := TStringList.Create;
  Form := TSaveOnCloseTRComp.Create(nil);
  try
    Source.Text := 'initial';
    Source.SaveToFile(FileNames[0]);
    Source.SaveToFile(FileNames[1]);
    Check(Form.LoadFileForTest(FileNames[0]), 'Could not load first file.');
    Editor := nil;
    for I := 0 to Form.ComponentCount - 1 do
      if Form.Components[I] is TSynEdit then
        Editor := TSynEdit(Form.Components[I]);
    Check(Editor <> nil, 'TRComp source editor is missing.');
    Editor.SelectAll;
    Editor.SelText := 'first modified';
    Check(Pos('* - TRComp', Form.Caption) > 0,
      'First document was not marked modified: ' + Form.Caption);
    NewItem := Form.Menu.Items[0].Items[0];
    NewItem.Click;
    Check(Form.LoadFileForTest(FileNames[1]), 'Could not load second file.');
    Editor.SelectAll;
    Editor.SelText := 'second modified';
    Check(Pos('* - TRComp', Form.Caption) > 0,
      'Second document was not marked modified: ' + Form.Caption);
    Form.CancelOnPrompt := 2;
    CanClose := True;
    Form.OnCloseQuery(Form, CanClose);
    Check(not CanClose and (Form.PromptCount = 2),
      'Canceling the second modified document did not stop closing.');
    Source.LoadFromFile(FileNames[0]);
    Check(TrimRight(Source.Text) = 'first modified',
      'Saving the first tab before canceling did not persist its changes.');
    Source.LoadFromFile(FileNames[1]);
    Check((TrimRight(Source.Text) = 'initial') and
      (TrimRight(Editor.Text) = 'second modified') and
      (Pos('* - TRComp', Form.Caption) > 0),
      'Canceling the second tab lost or saved its pending edits.');
    Form.CancelOnPrompt := 0;
    CanClose := True;
    Form.OnCloseQuery(Form, CanClose);
    Check(CanClose, 'Saving modified tabs on close failed: ' +
      Form.PromptNames + ' / ' + Form.Caption + ' / conflicts=' +
      IntToStr(Form.ExternalChangeConfirmations));
    Source.LoadFromFile(FileNames[0]);
    Check(TrimRight(Source.Text) = 'first modified',
      'Closing did not save the first document to its own file: ' + Source.Text);
    Source.LoadFromFile(FileNames[1]);
    Check(TrimRight(Source.Text) = 'second modified',
      'Closing did not save the second document to its own file.');
  finally
    Form.Free;
    Source.Free;
    for I := 0 to 1 do
      if FileExists(FileNames[I]) and not DeleteFile(FileNames[I]) then
        raise Exception.Create('Could not delete the close-save fixture.');
  end;
end;

procedure TestExternalFileChangeProtection;
var
  Form: TFileReopenTRComp;
  Editor: TSynEdit;
  Source: TStringList;
  Stream: TFileStream;
  RawText: RawByteString;
  FileName: string;
  I: Integer;
begin
  FileName := GetTempFileName(GetTempDir(False), 'trp');
  Source := TStringList.Create;
  Form := TFileReopenTRComp.Create(nil);
  try
    Source.Text := 'begin end.';
    Source.SaveToFile(FileName);
    Check(Form.LoadFileForTest(FileName),
      'TRComp could not load the external-change test file.');
    Editor := nil;
    for I := 0 to Form.ComponentCount - 1 do
      if Form.Components[I] is TSynEdit then
        Editor := TSynEdit(Form.Components[I]);
    Check(Editor <> nil, 'TRComp source editor is missing.');
    Editor.SelectAll;
    Editor.SelText := 'begin 1; end.';
    Source.Text := 'begin 2; end.';
    Source.SaveToFile(FileName);
    Check(not Form.SaveFileForTest and
      (Form.ExternalChangeConfirmations = 1),
      'TRComp did not detect and reject an external file overwrite.');
    Source.LoadFromFile(FileName);
    Check(Pos('2', Source.Text) > 0,
      'TRComp overwrote the external file despite rejecting the conflict.');
    Check(Pos('1', Editor.Text) > 0,
      'Rejecting an external change discarded the editor buffer.');
    Form.AllowExternalOverwrite := True;
    Check(Form.SaveFileForTest and (Form.ExternalChangeConfirmations = 2),
      'Confirmed external overwrite did not save.');
    Check(Form.SaveFileForTest and (Form.ExternalChangeConfirmations = 2),
      'Saving an unchanged file incorrectly reported another conflict.');
    RawText := 'begin 1; end.' + #10;
    Stream := TFileStream.Create(FileName, fmCreate);
    try
      Stream.WriteBuffer(RawText[1], Length(RawText));
    finally
      Stream.Free;
    end;
    Form.AllowExternalOverwrite := False;
    Check(not Form.SaveFileForTest and
      (Form.ExternalChangeConfirmations = 3),
      'A line-ending-only external change was not detected.');
  finally
    Form.Free;
    Source.Free;
    if FileExists(FileName) and not DeleteFile(FileName) then
      raise Exception.Create('Could not delete the external-change fixture.');
  end;
end;

procedure TestSaveAsOpenDocument;
var
  Form: TFileReopenTRComp;
  Editor: TSynEdit;
  Source: TStringList;
  FileNames: array[0..2] of string;
  I: Integer;
begin
  FileNames[0] := GetTempFileName(GetTempDir(False), 'ta1');
  FileNames[1] := GetTempFileName(GetTempDir(False), 'ta2');
  FileNames[2] := GetTempFileName(GetTempDir(False), 'ta3');
  Source := TStringList.Create;
  Form := TFileReopenTRComp.Create(nil);
  try
    Source.Text := 'first document';
    Source.SaveToFile(FileNames[0]);
    Source.Text := 'second document';
    Source.SaveToFile(FileNames[1]);
    Check(Form.LoadFileForTest(FileNames[0]), 'Could not load first file.');
    Form.Menu.Items[0].Items[0].Click;
    Check(Form.LoadFileForTest(FileNames[1]), 'Could not load second file.');
    Editor := nil;
    for I := 0 to Form.ComponentCount - 1 do
      if Form.Components[I] is TSynEdit then
        Editor := TSynEdit(Form.Components[I]);
    Check(Editor <> nil, 'TRComp source editor is missing.');
    Editor.SelectAll;
    Editor.SelText := 'second modified';
    Check(not Form.SaveAsForTest(FileNames[0]) and
      SameText(Form.DuplicateFile, ExpandFileName(FileNames[0])),
      'Save As did not reject a file open in another tab.');
    Source.LoadFromFile(FileNames[0]);
    Check(TrimRight(Source.Text) = 'first document',
      'Save As overwrote the other open file.');
    Check((Pos('second modified', Editor.Text) > 0) and
      (Pos('* - TRComp', Form.Caption) > 0),
      'Rejected Save As changed the active document or its modified state.');
    Check(Form.SaveFileForTest, 'Save after rejected Save As failed.');
    Source.LoadFromFile(FileNames[1]);
    Check(TrimRight(Source.Text) = 'second modified',
      'Save after rejected Save As did not use the original file.');
    Check(Form.SaveAsForTest(FileNames[2]), 'Save As to a new file failed.');
    Editor.SelectAll;
    Editor.SelText := 'new destination';
    Check(Form.SaveFileForTest, 'Save after successful Save As failed.');
    Source.LoadFromFile(FileNames[2]);
    Check(TrimRight(Source.Text) = 'new destination',
      'Save after successful Save As did not use the new file.');
  finally
    Form.Free;
    Source.Free;
    for I := 0 to 2 do
      if FileExists(FileNames[I]) and not DeleteFile(FileNames[I]) then
        raise Exception.Create('Could not delete the Save As fixture.');
  end;
end;

procedure TestDocumentEditingState;
var
  Form: TfTRComp;
  Editor: TSynEdit;
  Pages: TPageControl;
  I: Integer;
  BreakpointItem: TMenuItem;
  Markup: TSynSelectedColor;
  Special: Boolean;
begin
  Form := TfTRComp.Create(nil);
  Markup := TSynSelectedColor.Create;
  try
    Editor := nil;
    Pages := nil;
    for I := 0 to Form.ComponentCount - 1 do
      if Form.Components[I] is TSynEdit then
        Editor := TSynEdit(Form.Components[I])
      else if Form.Components[I] is TPageControl then
        Pages := TPageControl(Form.Components[I]);
    Check((Editor <> nil) and (Pages <> nil),
      'TRComp editor or document tabs are missing.');
    BreakpointItem := nil;
    for I := 0 to Form.Menu.Items[1].Count - 1 do
      if Form.Menu.Items[1].Items[I].Caption = 'Toggle &Breakpoint' then
        BreakpointItem := Form.Menu.Items[1].Items[I];
    Check(BreakpointItem <> nil, 'Breakpoint command is missing.');
    Editor.Text := 'first';
    Editor.SelectAll;
    Editor.SelText := 'first edited';
    Check(Editor.CanUndo, 'The first document edit cannot be undone.');
    Editor.CaretXY := Point(4, 1);
    Editor.SetBookMark(2, 4, 1);
    BreakpointItem.Click;
    Editor.BlockBegin := Point(1, 1);
    Editor.BlockEnd := Point(3, 1);
    Form.Menu.Items[0].Items[0].Click;
    Check(not Editor.IsBookmark(2),
      'A bookmark from the first document appeared in the second.');
    Editor.SelectAll;
    Editor.SelText := 'second edited';
    Editor.CaretXY := Point(3, 1);
    Editor.SetBookMark(3, 3, 1);
    Special := False;
    Editor.OnSpecialLineMarkup(Editor, 1, Special, Markup);
    Check(not Special, 'A breakpoint appeared in the wrong document.');
    BreakpointItem.Click;
    Pages.ActivePageIndex := 0;
    if Assigned(Pages.OnChange) then Pages.OnChange(Pages);
    Check((Editor.CaretX = 4) and (Editor.CaretY = 1) and
      Editor.IsBookmark(2) and not Editor.IsBookmark(3),
      'Switching tabs did not restore the first document caret and bookmarks.');
    Check(Editor.SelText = 'fi',
      'Switching tabs did not restore the first document selection.');
    Special := False;
    Editor.OnSpecialLineMarkup(Editor, 1, Special, Markup);
    Check(Special, 'Switching tabs lost the first document breakpoint.');
    Pages.ActivePageIndex := 1;
    if Assigned(Pages.OnChange) then Pages.OnChange(Pages);
    Special := False;
    Editor.OnSpecialLineMarkup(Editor, 1, Special, Markup);
    Check(Special, 'Switching tabs lost the second document breakpoint.');
    BreakpointItem.Click;
    Special := False;
    Editor.OnSpecialLineMarkup(Editor, 1, Special, Markup);
    Check(not Special, 'The second document breakpoint was not removed.');
    Pages.ActivePageIndex := 0;
    if Assigned(Pages.OnChange) then Pages.OnChange(Pages);
    Special := False;
    Editor.OnSpecialLineMarkup(Editor, 1, Special, Markup);
    Check(Special, 'Removing a breakpoint changed the other document.');
    Check(Editor.CanUndo,
      'Switching tabs lost the first document undo history.');
    Editor.Undo;
    Check(TrimRight(Editor.Text) = 'first',
      'Undo after switching tabs did not restore the first document.');
    Special := False;
    Editor.OnSpecialLineMarkup(Editor, 1, Special, Markup);
    Check(not Special, 'Editing did not clear the document breakpoint.');
    Pages.ActivePageIndex := 1;
    if Assigned(Pages.OnChange) then Pages.OnChange(Pages);
    Check(TrimRight(Editor.Text) = 'second edited',
      'Undo in one document changed the other document.');
    Check((Editor.CaretX = 3) and (Editor.CaretY = 1) and
      Editor.IsBookmark(3) and not Editor.IsBookmark(2),
      'Switching tabs did not restore the second document caret and bookmarks.');
    Check(Editor.CanUndo,
      'Switching tabs lost the second document undo history.');
    Editor.Undo;
    Check((Pos('program New;', Editor.Text) = 1) and
      (Pos('procedure Assignment(', Editor.Text) > 0),
      'Undo after switching tabs did not restore the new-script template.');
  finally
    Markup.Free;
    Form.Free;
  end;
end;

procedure TestPascalSourceFormatting;
var
  Form: TfTRComp;
  Editor: TSynEdit;
  EditMenu, FormatItem: TMenuItem;
  Original: string;
  I: Integer;
begin
  Form := TfTRComp.Create(nil);
  try
    Editor := nil;
    for I := 0 to Form.ComponentCount - 1 do
      if Form.Components[I] is TSynEdit then
        Editor := TSynEdit(Form.Components[I]);
    Check(Editor <> nil, 'TRComp source editor is missing.');
    EditMenu := Form.Menu.Items[1];
    FormatItem := nil;
    for I := 0 to EditMenu.Count - 1 do
      if EditMenu.Items[I].Caption = 'Format Source' then
        FormatItem := EditMenu.Items[I];
    Check(FormatItem <> nil, 'Edit > Format Source is missing.');
    Editor.Lines.Text := 'procedure Demo;' + LineEnding +
      'begin' + LineEnding + 'if True then' + LineEnding + 'begin' +
      LineEnding + 'UMessage(''begin end'');' + LineEnding + 'end;' +
      LineEnding + 'end;';
    FormatItem.Click;
    Check((Editor.Lines.Count = 7) and
      (Editor.Lines[0] = 'procedure Demo;') and
      (Editor.Lines[1] = 'begin') and
      (Editor.Lines[2] = '  if True then') and
      (Editor.Lines[3] = '  begin') and
      (Editor.Lines[4] = '    UMessage(''begin end'');') and
      (Editor.Lines[5] = '  end;') and (Editor.Lines[6] = 'end;'),
      'Format Source did not indent Pascal blocks without changing strings.');
    Editor.Lines.Text := 'begin' + LineEnding + '{ first' + LineEnding +
      '      comment spacing' + LineEnding + '  }' + LineEnding +
      'UMessage(''end'');' + LineEnding + 'end;';
    Original := Editor.Text;
    FormatItem.Click;
    Check((Editor.Lines[2] = '      comment spacing') and
      (Editor.Lines[3] = '  }') and
      (Editor.Lines[4] = '  UMessage(''end'');'),
      'Formatting changed the contents of a multiline comment.');
    Editor.Undo;
    Check(Editor.Text = Original, 'Formatting could not be undone in one step.');
    Editor.Text := '{ last line is only a comment }';
    FormatItem.Click;
    Check(TrimRight(Editor.Text) = '{ last line is only a comment }',
      'Formatting failed on a comment-only source.');
  finally
    Form.Free;
  end;
end;

procedure TestApiTreeInsertion;
var
  Form: TfTRComp;
  Editor: TSynEdit;
  ApiTree: TTreeView;
  Node, ApiNode, OtherNode, ModernNode, CategoryNode: TTreeNode;
  HintInfo: THintInfo;
  NodeRect: TRect;
  I: Integer;
begin
  Form := TfTRComp.Create(nil);
  try
    Form.Show;
    Application.ProcessMessages;
    Editor := nil;
    ApiTree := nil;
    for I := 0 to Form.ComponentCount - 1 do begin
      if Form.Components[I] is TSynEdit then
        Editor := TSynEdit(Form.Components[I])
      else if Form.Components[I] is TTreeView then
        ApiTree := TTreeView(Form.Components[I]);
    end;
    Check((Editor <> nil) and (ApiTree <> nil),
      'TRComp API tree or source editor is missing.');
    ApiNode := nil;
    OtherNode := nil;
    ModernNode := nil;
    CategoryNode := nil;
    Node := ApiTree.Items.GetFirstNode;
    while Node <> nil do begin
      if Node.Text = 'Territories' then
        CategoryNode := Node;
      if Node.Text = 'TName' then
        ApiNode := Node;
      if Node.Text = 'TOwner' then
        OtherNode := Node;
      if Node.Text = 'A09Vulnerability' then
        ModernNode := Node;
      if (Node.Parent <> nil) and
        not SameText(Node.Text, 'A09Vulnerability') then
        Check(TRCompApiDescription(Node.Text) <> '',
          'Missing help-based API purpose: ' + Node.Text);
      Node := Node.GetNext;
    end;
    Check((CategoryNode <> nil) and (CategoryNode.Count > 0) and
      (ApiNode <> nil) and (OtherNode <> nil) and (ModernNode <> nil),
      'API tree is missing its Territories category or territory functions.');

    Check(ApiTree.ShowHint and Assigned(ApiTree.OnShowHint),
      'API tree hover hints are not enabled.');
    ApiTree.Selected := OtherNode;
    NodeRect := ApiNode.DisplayRect(True);
    HintInfo.CursorPos := Point(NodeRect.Left + 2, NodeRect.Top + 2);
    HintInfo.HintStr := '';
    ApiTree.OnShowHint(ApiTree, @HintInfo);
    Check((Pos('TName(', HintInfo.HintStr) > 0) and
      (Pos('territory name', HintInfo.HintStr) > 0),
      'Hover did not show the pointed-to API signature and purpose: ' +
      HintInfo.HintStr);
    NodeRect := OtherNode.DisplayRect(True);
    HintInfo.CursorPos := Point(NodeRect.Left + 2, NodeRect.Top + 2);
    ApiTree.OnShowHint(ApiTree, @HintInfo);
    Check((Pos('TOwner(', HintInfo.HintStr) > 0) and
      (Pos('owning a territory', HintInfo.HintStr) > 0),
      'Hover did not update for a different API: ' + HintInfo.HintStr);
    NodeRect := CategoryNode.DisplayRect(True);
    HintInfo.CursorPos := Point(NodeRect.Left + 2, NodeRect.Top + 2);
    ApiTree.OnShowHint(ApiTree, @HintInfo);
    Check(HintInfo.HintStr = '', 'Category hover retained an API hint.');
    HintInfo.CursorPos := Point(-1, -1);
    HintInfo.HintStr := 'stale hint';
    ApiTree.OnShowHint(ApiTree, @HintInfo);
    Check(HintInfo.HintStr = '', 'Empty-space hover retained an API hint.');
    ModernNode.MakeVisible;
    Application.ProcessMessages;
    NodeRect := ModernNode.DisplayRect(True);
    HintInfo.CursorPos := Point(NodeRect.Left + 2, NodeRect.Top + 2);
    ApiTree.OnShowHint(ApiTree, @HintInfo);
    Check((Pos('A09Vulnerability(', HintInfo.HintStr) > 0) and
      (Pos(LineEnding, HintInfo.HintStr) = 0),
      'API without a help topic did not fall back to its signature.');

    Editor.Text := 'begin end.';
    Editor.CaretXY := Point(1, 1);
    ApiTree.Selected := ApiNode;
    ApiTree.OnDblClick(ApiTree);
    Check(Pos('TName', Editor.Text) = 1,
      'Double-clicking an API did not insert it at the source caret: ' +
      Editor.Text);
    Check(Editor.Focused,
      'Double-clicking an API did not return focus to the source editor.');
  finally
    Form.Free;
  end;
end;

procedure TestApiCompletion;
var
  Form: TfTRComp;
  Editor: TSynEdit;
  Completion: TSynCompletion;
  i, ApiSignatureIndex, RoutineSignatureIndex: Integer;
begin
  Form := TfTRComp.Create(nil);
  Completion := nil;
  try
    Form.Show;
    Application.ProcessMessages;
    Editor := nil;
    for i := 0 to Form.ComponentCount - 1 do begin
      if Form.Components[i] is TSynEdit then
        Editor := TSynEdit(Form.Components[i])
      else if Form.Components[i] is TSynCompletion then
        Completion := TSynCompletion(Form.Components[i]);
    end;
    Check((Editor <> nil) and (Completion <> nil),
      'TRComp API completion or source editor is missing.');
    Check((Completion.Editor = Editor) and
      (Completion.ShortCut = Menus.ShortCut(VK_SPACE, [ssCtrl])),
      'API completion is not attached to the editor with Ctrl+Space.');

    Editor.Text := 'procedure OwnRoutine(var Territory: integer); begin end;' +
      LineEnding +
      'begin tNa end.';
    Editor.OnChange(Editor);
    Editor.CaretXY := Point(10, 2);
    Editor.SetFocus;
    Editor.CommandProcessor(Completion.ExecCommandID, #0, nil);
    Application.ProcessMessages;
    Check(Completion.IsActive,
      'Ctrl+Space did not open the completion popup.');
    Check(Completion.CurrentString = 'tNa',
      'Completion did not retain the current identifier prefix: ' +
      Completion.CurrentString + '; caret=' + IntToStr(Editor.CaretX) +
      ',' + IntToStr(Editor.CaretY) + '; line="' + Editor.Lines[1] + '".');
    ApiSignatureIndex := -1;
    RoutineSignatureIndex := -1;
    for i := 0 to Completion.ItemList.Count - 1 do begin
      if Pos('TName(', Completion.ItemList[i]) = 1 then
        ApiSignatureIndex := i;
      if Pos('OwnRoutine(', Completion.ItemList[i]) = 1 then
        RoutineSignatureIndex := i;
    end;
    Check(ApiSignatureIndex >= 0,
      'Completion did not include API parameter signatures.');
    Check((RoutineSignatureIndex >= 0) and
      (Pos('Territory: integer', Completion.ItemList[RoutineSignatureIndex]) > 0),
      'Completion did not include current routine parameter signatures.');
    Check((Pos('T: LongInt', Completion.ItemList[ApiSignatureIndex]) > 0) and
      (Pos(': string', Completion.ItemList[ApiSignatureIndex]) > 0),
      'API completion did not include parameter and result types: ' +
      Completion.ItemList[ApiSignatureIndex]);
    Check(Completion.TheForm.Position = ApiSignatureIndex,
      'Completion did not select the matching API entry.');
    Completion.TheForm.OnValidate(Completion.TheForm, #13, []);
    Check(Pos('TName', Editor.Text) > 0,
      'Accepting an API completion did not replace the identifier prefix.');
  finally
    if Completion <> nil then
      Completion.Deactivate;
    Form.Free;
  end;
end;

procedure TestContextualApiHelp;
var
  Form: TApiHelpTRComp;
  ApiTree: TTreeView;
  Editor: TSynEdit;
  Node: TTreeNode;
  Key: Word;
  I: Integer;
begin
  Form := TApiHelpTRComp.Create(nil);
  try
    ApiTree := nil;
    Editor := nil;
    for I := 0 to Form.ComponentCount - 1 do
      if Form.Components[I] is TTreeView then
        ApiTree := TTreeView(Form.Components[I])
      else if Form.Components[I] is TSynEdit then
        Editor := TSynEdit(Form.Components[I]);
    Check((ApiTree <> nil) and Assigned(ApiTree.OnKeyDown) and (Editor <> nil),
      'TRComp API tree has no contextual-help keyboard handler.');
    Node := ApiTree.Items.GetFirstNode;
    while (Node <> nil) and (Node.Text <> 'TName') do
      Node := Node.GetNext;
    Check(Node <> nil, 'TRComp API tree is missing TName.');
    Form.Show;
    Application.ProcessMessages;
    ApiTree.Selected := Node;
    ApiTree.SetFocus;
    Key := VK_F1;
    ApiTree.OnKeyDown(ApiTree, Key, []);
    Check((Key = 0) and
      (Pos('::/api_tname.htm', LowerCase(Form.LastHelpTarget)) > 0),
      'F1 on an API tree entry did not open its contextual help topic.');
    Editor.Text := 'begin TName(1); end.';
    Editor.CaretXY := Point(9, 1);
    Editor.SetFocus;
    Form.Menu.Items[4].Items[2].Click;
    Check(Pos('::/api_tname.htm', LowerCase(Form.LastHelpTarget)) > 0,
      'F1 in the source editor did not open the identifier help topic.');
    Editor.Text := 'begin HCount; end.';
    Editor.CaretXY := Point(9, 1);
    Form.Menu.Items[4].Items[2].Click;
    Check(Pos('::/api_history.htm', LowerCase(Form.LastHelpTarget)) > 0,
      'History API help did not open the history topic.');
    Editor.CaretXY := Point(2, 1);
    Form.Menu.Items[4].Items[2].Click;
    Check(Pos('::/', Form.LastHelpTarget) = 0,
      'Unknown source identifier did not fall back to general help.');
    Form.Menu.Items[4].Items[0].Click;
    Check(Pos('::/tp_trcomp.htm', LowerCase(Form.LastHelpTarget)) > 0,
      'User guide did not open the TRComp help topic.');
    Form.Menu.Items[4].Items[1].Click;
    Check(Pos('::/tp_api.htm', LowerCase(Form.LastHelpTarget)) > 0,
      'TRP reference guide did not open the API reference.');
  finally
    Form.Free;
  end;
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
    'procedure Occupation(FromTerritory, ToTerritory: integer;' + LineEnding +
    ' var Armies: integer); begin Armies := 1; end;' +
    LineEnding +
    'procedure Fortification(var FromTerritory, ToTerritory, Armies: integer); begin Armies := 0; end;' +
    LineEnding +
    'function ReturnAnswer: integer; begin Result := 42; end;' +
    LineEnding +
    'function HistoryCount: integer; begin Result := HCount; end;' +
    LineEnding +
    'function ReadHistory: integer; begin Result := HGet(1, AF_KIND); end;' +
    'function SnapshotContextValue: integer; begin' + LineEnding +
    ' if PHuman(PMe) then Result := PCardTurnInValue(PMe) else Result := -1;' +
    LineEnding + 'end;' + LineEnding +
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
    'procedure IncrementBuffer;' + LineEnding +
    'begin UBufferSet(1, UBufferGet(1) + 1); end;' + LineEnding +
    'procedure IncrementBuffers;' + LineEnding +
    'begin UBufferSet(1, UBufferGet(1) + 1);' +
    ' UBufferSet(500, UBufferGet(500) + 2); end;' + LineEnding +
    'function CheckRandomBounds: integer;' + LineEnding +
    'var I: integer; V: double;' + LineEnding +
    'begin Result := 1; for I := 1 to 100 do begin' + LineEnding +
    ' V := URandom(10); if (V < 0) or (V >= 10) or (V <> Trunc(V)) then Result := 0;' + LineEnding +
    ' V := URandom(0); if (V < 0) or (V >= 1) then Result := 0;' + LineEnding +
    ' V := URandom(-1); if (V < 0) or (V >= 1) then Result := 0;' + LineEnding +
    ' if URandom(1) <> 0 then Result := 0;' + LineEnding +
    'end; end;' + LineEnding +
    'function CheckBufferBounds: integer;' + LineEnding +
    'begin Result := 0;' + LineEnding +
    ' if (UBufferGet(0) = -1) and (UBufferGet(501) = -1) then Result := 1;' +
    LineEnding +
    ' UBufferSet(0, 999); UBufferSet(501, 999);' + LineEnding +
    ' UBufferSet(500, UBufferGet(500) + 1); end;' + LineEnding +
    'procedure UtilityFlags;' + LineEnding +
    'var N: integer;' + LineEnding +
    'begin' + LineEnding +
    ' UMessage(''disabled-before''); ULog(''disabled-before'');' + LineEnding +
    ' N := UDialog(''disabled-before'', ''OK'');' + LineEnding +
    ' UTakeSnapshot(''disabled-before'');' + LineEnding +
    ' UMessageOn; ULogOn; UDialogOn; USnapShotOn;' + LineEnding +
    ' UMessage(''enabled-message''); ULog(''enabled-log'');' + LineEnding +
    ' N := UDialog(''enabled-dialog'', ''OK'');' + LineEnding +
    ' UTakeSnapshot(''enabled-snapshot'');' + LineEnding +
    ' UMessageOff; ULogOff; UDialogOff; USnapShotOff;' + LineEnding +
    ' UMessage(''disabled-after''); ULog(''disabled-after'');' + LineEnding +
    ' N := UDialog(''disabled-after'', ''OK'');' + LineEnding +
    ' UTakeSnapshot(''disabled-after'');' + LineEnding +
    'end;' + LineEnding +
    'function CapturedDialogResult: integer;' + LineEnding +
    'begin UDialogOn; Result := UDialog(''choice'', ''Yes;No''); end;' +
    LineEnding +
    'procedure ImportedUtilityFlags;' + LineEnding +
    'var N: integer;' + LineEnding +
    'begin UMessage(''imported-message''); ULog(''imported-log'');' +
    LineEnding +
    ' N := UDialog(''imported-dialog'', ''OK'');' + LineEnding +
    ' UTakeSnapshot(''imported-snapshot''); end;' + LineEnding +
    'procedure FailAfterMutation(var Value: integer);' + LineEnding +
    'var N: integer; RandomValue: double;' + LineEnding +
    'begin' + LineEnding +
    ' Value := 99; UBufferSet(1, 456); UMessageOn;' + LineEnding +
    ' UMessage(''before failure''); UAbortGame;' + LineEnding +
    ' RandomValue := URandom(100); N := HGet(1, 1);' + LineEnding +
    'end;' + LineEnding +
    'begin end.';
end;

procedure TestCompileDiagnostics;
var
  Form: TfTRComp;
  Editor: TSynEdit;
  Messages: TMemo;
  Status: TLabel;
  CompileItem: TMenuItem;
  Markup: TSynSelectedColor;
  Special: Boolean;
  I: Integer;
begin
  Form := TfTRComp.Create(nil);
  try
    Editor := nil;
    Messages := nil;
    Status := nil;
    for I := 0 to Form.ComponentCount - 1 do begin
      if Form.Components[I] is TSynEdit then
        Editor := TSynEdit(Form.Components[I])
      else if Form.Components[I] is TMemo then
        Messages := TMemo(Form.Components[I])
      else if (Form.Components[I] is TLabel) and
        (TLabel(Form.Components[I]).Caption = 'Ready') then
        Status := TLabel(Form.Components[I]);
    end;
    Check((Editor <> nil) and (Messages <> nil) and (Status <> nil),
      'TRComp compiler controls are missing.');
    CompileItem := nil;
    for I := 0 to Form.Menu.Items[3].Count - 1 do
      if Form.Menu.Items[3].Items[I].Caption = '&Compile' then
        CompileItem := Form.Menu.Items[3].Items[I];
    Check(CompileItem <> nil, 'TRP > Compile command is missing.');

    Editor.Text := ValidScript;
    Editor.OnChange(Editor);
    CompileItem.Click;
    Check(Status.Caption = 'Compile succeeded',
      'A valid TRP did not compile in TRComp: ' + Messages.Text);

    Editor.Text :=
      'procedure Assignment(var Territory: integer); begin Territory := 1;' +
      ' end; begin end.';
    Editor.OnChange(Editor);
    CompileItem.Click;
    Check((Status.Caption = 'Compile failed') and
      (Pos('PLACEMENT procedure not found', Messages.Text) > 0),
      'TRComp did not show compile diagnostics: ' + Messages.Text);

    Editor.Text := 'procedure Assignment(var Territory: integer);' +
      LineEnding + 'begin Territory := ; end;' + LineEnding + 'begin end.';
    Editor.OnChange(Editor);
    CompileItem.Click;
    Check((Status.Caption = 'Compile failed') and
      ((Pos('[Error]', Messages.Text) > 0) or (Pos('Error:', Messages.Text) > 0)),
      'TRComp did not show syntax diagnostics: ' + Messages.Text);
    Check(Assigned(Editor.OnSpecialLineMarkup),
      'TRComp did not connect inline compiler diagnostics to the editor.');
    Markup := TSynSelectedColor.Create;
    try
      Special := False;
      Editor.OnSpecialLineMarkup(Editor, 2, Special, Markup);
      Check(Special and (Markup.Background <> clNone),
        'The compiler error line was not highlighted inline.');
    finally
      Markup.Free;
    end;

    Editor.Text := ValidScript;
    Editor.OnChange(Editor);
    CompileItem.Click;
    Check(Status.Caption = 'Compile succeeded',
      'TRComp did not compile after correcting the syntax error.');
    Markup := TSynSelectedColor.Create;
    try
      Special := False;
      Editor.OnSpecialLineMarkup(Editor, 2, Special, Markup);
      Check(not Special,
        'The inline compiler error highlight remained after a successful compile.');
    finally
      Markup.Free;
    end;
  finally
    Form.Free;
  end;
end;

procedure InitializeContext(out Context: TTRCompContext); forward;

procedure TestHistoricalCompilerComparison;
const
  Signatures: array[0..4] of string = (
    'procedure Assignment(var ToTerritory: integer);',
    'procedure Placement(var ToTerritory: integer);',
    'procedure Attack(var FromTerritory, ToTerritory: integer);',
    'procedure Occupation(FromTerritory, ToTerritory: integer; var Armies: integer);',
    'procedure Fortification(var FromTerritory, ToTerritory, Armies: integer);'
  );
  CallbackNames: array[0..4] of string =
    ('ASSIGNMENT', 'PLACEMENT', 'ATTACK', 'OCCUPATION', 'FORTIFICATION');
var
  SourceLines: TStringList;
  Source, ConditionalSource, MissingPlacement, SyntaxError, Diagnostics: string;
  Context: TTRCompContext;
  Parameters: array of Variant;
  ReturnValue: string;
  PlacementStart, AttackStart, I: Integer;
begin
  SourceLines := TStringList.Create;
  try
    SourceLines.LoadFromFile(ExpandFileName(IncludeTrailingPathDelimiter(
      ExtractFilePath(ParamStr(0))) + '..\players\simple.trp'));
    Source := SourceLines.Text;
  finally
    SourceLines.Free;
  end;
  PlacementStart := Pos('procedure Placement', Source);
  AttackStart := Pos('procedure Attack', Source);
  Check((PlacementStart > 0) and (AttackStart > PlacementStart) and
    (Pos('ToTerritory:=0;', Source) > 0),
    'Could not prepare the historical compiler comparison fixtures.');
  ConditionalSource := '{$IFDEF TRCOMP_PROBE_UNDEFINED}' + LineEnding +
    'this is invalid pascal!' + LineEnding + '{$ENDIF}' + LineEnding + Source;
  MissingPlacement := Copy(Source, 1, PlacementStart - 1) +
    Copy(Source, AttackStart, MaxInt);
  SyntaxError := StringReplace(Source, 'ToTerritory:=0;', 'ToTerritory:=;', []);

  Check(ValidateTRPSource('simple.trp', Source, Diagnostics),
    'Bundled Simple did not compile: ' + Diagnostics);
  Check(ValidateTRPSource('conditional.trp', ConditionalSource, Diagnostics),
    'The replacement did not preprocess a disabled conditional: ' + Diagnostics);
  Check(not ValidateTRPSource('conditional.trp', ConditionalSource, Diagnostics,
    tcmHistorical) and (Pos('[Error]', Diagnostics) > 0),
    'Historical mode accepted invalid syntax in a disabled branch: ' + Diagnostics);
  ConditionalSource := '{$IFDEF TRCOMP_PROBE_UNDEFINED}' + LineEnding +
    'procedure DuplicateProbe; begin end;' + LineEnding + '{$ENDIF}' +
    LineEnding + 'procedure DuplicateProbe; begin end;' + LineEnding + Source;
  Check(ValidateTRPSource('conditional-duplicate.trp', ConditionalSource, Diagnostics),
    'The replacement did not ignore a disabled duplicate declaration: ' + Diagnostics);
  Check(not ValidateTRPSource('conditional-duplicate.trp', ConditionalSource,
    Diagnostics, tcmHistorical) and (Pos('Duplicate identifier', Diagnostics) > 0),
    'Historical mode accepted a duplicate declaration: ' + Diagnostics);
  ConditionalSource := '{$DEFINE TRCOMP_PROBE_DEFINED}' + LineEnding +
    '{$IFDEF TRCOMP_PROBE_DEFINED}' + LineEnding +
    'procedure ActiveProbe; begin end;' + LineEnding + '{$ELSE}' + LineEnding +
    'this is invalid pascal!' + LineEnding + '{$ENDIF}' + LineEnding + Source;
  Check(ValidateTRPSource('conditional-defined.trp', ConditionalSource, Diagnostics),
    'The replacement did not preprocess a defined conditional: ' + Diagnostics);
  Check(not ValidateTRPSource('conditional-defined.trp', ConditionalSource,
    Diagnostics, tcmHistorical) and (Pos('[Error]', Diagnostics) > 0),
    'Historical mode skipped the inactive ELSE branch: ' + Diagnostics);
  InitializeContext(Context);
  SetLength(Parameters, 1);
  Parameters[0] := 0;
  ConditionalSource := 'procedure Conditional(var Value: integer);' + LineEnding +
    'begin' + LineEnding + '{$IFNDEF TRCOMP_PROBE_UNDEFINED}' + LineEnding +
    '  Value := 1;' + LineEnding + '{$ELSE}' + LineEnding +
    '  Value := 2;' + LineEnding + '{$ENDIF}' + LineEnding +
    'end; begin end.';
  Check(RunTRCompTestRoutine('conditional-run.trp', ConditionalSource, 'Conditional',
    Context, Parameters, ReturnValue, Diagnostics) and (Parameters[0] = 1),
    'Game-mode runner did not execute the active conditional: ' + Diagnostics);
  Parameters[0] := 0;
  Check(RunTRCompTestRoutine('conditional-run.trp', ConditionalSource, 'Conditional',
    Context, Parameters, ReturnValue, Diagnostics, nil, nil, tcmHistorical) and
    (Parameters[0] = 2),
    'Historical-mode runner did not execute both branches: ' + Diagnostics);
  Check(not ValidateTRPSource('missing-placement.trp', MissingPlacement, Diagnostics)
    and (Pos('PLACEMENT procedure not found', Diagnostics) > 0),
    'A missing Placement callback was not reported: ' + Diagnostics);
  Check(not ValidateTRPSource('syntax-error.trp', SyntaxError, Diagnostics)
    and (Pos('[Error]', Diagnostics) > 0),
    'A syntax error was not reported: ' + Diagnostics);
  for I := Low(Signatures) to High(Signatures) do begin
    Check(Pos(Signatures[I], Source) > 0,
      'Could not prepare ' + CallbackNames[I] + ' signature fixture.');
    SyntaxError := StringReplace(Source, Signatures[I],
      StringReplace(Signatures[I], 'var ', '', []), []);
    Check(not ValidateTRPSource('bad-signature.trp', SyntaxError, Diagnostics)
      and (Pos('Type mismatch in declaration of procedure ' +
      CallbackNames[I], Diagnostics) > 0),
      CallbackNames[I] + ' signature mismatch was not reported: ' + Diagnostics);
  end;
end;

procedure TestCompilerApiCompatibility;
const
  HelperSource =
    'function ReturnAnswer: integer; begin Result := 42; end; begin end.';
  CallbackNames: array[0..4] of string =
    ('ASSIGNMENT', 'PLACEMENT', 'ATTACK', 'OCCUPATION', 'FORTIFICATION');
  ModernCalls: array[0..7] of string = (
    'V := HCount;',
    'V := HGet(1, 1);',
    'UPropagateEnemyCosts;',
    'A09RelaxValues(Armies);',
    'B := A09Vulnerability(Armies, Mine, 1, 2, 0, 0, 0, Attacks);',
    'A09AddContinentThreat(1, I, J, L, M, N, O);',
    'V := A09LoneTerritoryValue(1, 0, I);',
    'A09ConquestAttack(0, 0, I, J, L, V);'
  );
var
  Source: TStringList;
  Context: TTRCompContext;
  Parameters: array of Variant;
  Mode: TTRCompCompilerMode;
  Diagnostics, ReturnValue, InvalidSource, ModernSource: string;
  I: Integer;
begin
  Source := TStringList.Create;
  try
    Source.LoadFromFile(IncludeTrailingPathDelimiter(
      ExtractFilePath(ParamStr(0))) + 'TRCompCompatibility.trp');
    InitializeContext(Context);
    SetLength(Parameters, 0);
    for Mode := Low(TTRCompCompilerMode) to High(TTRCompCompilerMode) do begin
      Check(not ValidateTRPSource('helper.trp', HelperSource, Diagnostics, Mode),
        'Compile accepted a helper without game callbacks.');
      for I := Low(CallbackNames) to High(CallbackNames) do
        Check(Pos(CallbackNames[I] + ' procedure not found', Diagnostics) > 0,
          'Compile omitted a missing callback: ' + Diagnostics);
      Check(RunTRCompTestRoutine('helper.trp', HelperSource, 'ReturnAnswer',
        Context, Parameters, ReturnValue, Diagnostics, nil, nil, Mode) and
        (ReturnValue = '42'),
        'Isolated helper testing requires unused game callbacks: ' + Diagnostics);
      InvalidSource := 'procedure Assignment(Territory: integer); begin end;' +
        LineEnding + HelperSource;
      Check(not ValidateTRPSource('bad-callback.trp', InvalidSource,
        Diagnostics, Mode) and
        (Pos('Type mismatch in declaration of procedure ASSIGNMENT', Diagnostics) > 0),
        'Compile accepted an invalid declared callback: ' + Diagnostics);
      Check(not RunTRCompTestRoutine('bad-callback.trp', InvalidSource, 'ReturnAnswer',
        Context, Parameters, ReturnValue, Diagnostics, nil, nil, Mode) and
        (Pos('Type mismatch in declaration of procedure ASSIGNMENT', Diagnostics) > 0),
        'Run accepted an invalid declared callback: ' + Diagnostics);
      Check(ValidateTRPSource('legacy-api.trp', Source.Text, Diagnostics, Mode),
        'Legacy API fixture did not compile: ' + Diagnostics);
      Check(RunTRCompTestRoutine('legacy-api.trp', Source.Text, 'ApiCompatibility',
        Context, Parameters, ReturnValue, Diagnostics, nil, nil, Mode) and
        (Pos('Buffer 1: input 10, output 255', Diagnostics) > 0) and
        (Context.Buffers[1] = 10) and (Context.Buffers[500] = 0),
        'Legacy API boundary/by-reference results differed: ' + Diagnostics);
      for I := Low(ModernCalls) to High(ModernCalls) do begin
        ModernSource := 'procedure ModernProbe;' + LineEnding +
          'var Armies, Attacks: TA09ArmyMap; Mine: TA09MineMap;' + LineEnding +
          ' I, J, L, M, N, O: integer; V: double; B: boolean;' + LineEnding +
          'begin ' + ModernCalls[I] + ' end;' + LineEnding + Source.Text;
        Check(ValidateTRPSource('modern-api.trp', ModernSource, Diagnostics, Mode),
          'Modern API missing from a compiler mode: ' + Diagnostics);
      end;
      InvalidSource := 'procedure UnknownApi; begin NoSuchTRCompApi; end;' +
        LineEnding + Source.Text;
      Check(not ValidateTRPSource('unknown-api.trp', InvalidSource,
        Diagnostics, Mode) and (Pos('Unknown identifier', Diagnostics) > 0),
        'An unknown API identifier was accepted: ' + Diagnostics);
    end;
  finally
    Source.Free;
  end;
end;

procedure TestScriptSymbolNavigation;
var
  Form: TfTRComp;
  Editor: TSynEdit;
  Messages: TMemo;
  GoToItem, ReferencesItem, BreakpointItem: TMenuItem;
  Markup: TSynSelectedColor;
  Special: Boolean;
  I: Integer;
begin
  Form := TfTRComp.Create(nil);
  try
    Form.Show;
    Application.ProcessMessages;
    Editor := nil;
    Messages := nil;
    GoToItem := nil;
    ReferencesItem := nil;
    BreakpointItem := nil;
    for I := 0 to Form.ComponentCount - 1 do begin
      if Form.Components[I] is TSynEdit then
        Editor := TSynEdit(Form.Components[I])
      else if Form.Components[I] is TMemo then
        Messages := TMemo(Form.Components[I]);
    end;
    for I := 0 to Form.Menu.Items[1].Count - 1 do begin
      if Form.Menu.Items[1].Items[I].Caption = 'Go to &Definition' then
        GoToItem := Form.Menu.Items[1].Items[I]
      else if Form.Menu.Items[1].Items[I].Caption = 'Find &References' then
        ReferencesItem := Form.Menu.Items[1].Items[I]
      else if Form.Menu.Items[1].Items[I].Caption = 'Toggle &Breakpoint' then
        BreakpointItem := Form.Menu.Items[1].Items[I];
    end;
    Check((Editor <> nil) and (Messages <> nil) and
      (GoToItem <> nil) and (ReferencesItem <> nil) and
      (BreakpointItem <> nil),
      'Script symbol navigation commands are missing.');
    Check((GoToItem.ShortCut = Menus.ShortCut(VK_F12, [])) and
      (ReferencesItem.ShortCut = Menus.ShortCut(VK_F12, [ssShift])) and
      (BreakpointItem.ShortCut = Menus.ShortCut(VK_F9, [])),
      'Script symbol navigation shortcuts are incorrect.');

    Editor.Text := 'procedure HelperRoutine;' + LineEnding +
      'begin end;' + LineEnding +
      '// HelperRoutine in a comment is not a reference' + LineEnding +
      'procedure Assignment(var Territory: integer);' + LineEnding +
      'begin' + LineEnding +
      '  HelperRoutine;' + LineEnding +
      '  ULog(''HelperRoutine'');' + LineEnding +
      'end;' + LineEnding +
      'begin' + LineEnding +
      '  HelperRoutine;' + LineEnding +
      'end.';
    Editor.OnChange(Editor);
    Editor.CaretXY := Point(7, 6);
    GoToItem.Click;
    Check(Editor.CaretY = 1,
      'Go to Definition did not navigate to the routine declaration.');

    Editor.CaretXY := Point(7, 6);
    ReferencesItem.Click;
    Check((Pos('3 reference(s) for HelperRoutine:', Messages.Text) = 1) and
      (Pos('Source(1,11)', Messages.Text) > 0) and
      (Pos('Source(6,3)', Messages.Text) > 0) and
      (Pos('Source(10,3)', Messages.Text) > 0),
      'Find References returned incorrect script locations: ' + Messages.Text);
    Messages.CaretPos := Point(1, 2);
    Messages.OnDblClick(Messages);
    Check(Editor.CaretY = 6,
      'Opening a reference result did not navigate to its source line.');

    Editor.CaretY := 6;
    BreakpointItem.Click;
    Markup := TSynSelectedColor.Create;
    try
      Special := False;
      Editor.OnSpecialLineMarkup(Editor, 6, Special, Markup);
      Check(Special and (Markup.Background <> clNone),
        'Toggling a breakpoint did not highlight its source line.');
    finally
      Markup.Free;
    end;
    Editor.Text := Editor.Text + LineEnding;
    Editor.OnChange(Editor);
    Markup := TSynSelectedColor.Create;
    try
      Special := False;
      Editor.OnSpecialLineMarkup(Editor, 6, Special, Markup);
      Check(not Special,
        'Editing source retained a stale line-number breakpoint.');
    finally
      Markup.Free;
    end;
  finally
    Form.Free;
  end;
end;

function HistoricalApiScript: string;
begin
  Result := Copy(ValidScript, 1, Length(ValidScript) - Length('begin end.')) +
    'procedure HistoricalApiProbe;' + LineEnding +
    'var I, A, B, C, D: integer; BoolValue: boolean; TextValue: string;' +
    ' NumberValue: double;' + LineEnding +
    'begin' + LineEnding +
    ' TextValue := TName(1); I := TOwner(1); I := TArmies(1);' + LineEnding +
    ' I := TContinent(1); I := TBordersCount(1); I := TBorder(1,1);' +
    LineEnding +
    ' BoolValue := TIsBordering(1,2); BoolValue := TIsFront(1);' +
    LineEnding +
    ' BoolValue := TIsMine(1); BoolValue := TIsEntry(1);' + LineEnding +
    ' I := TFrontsCount(1); I := TFront(1,1);' + LineEnding +
    ' BoolValue := TStrongestFront(1,A,B);' + LineEnding +
    ' BoolValue := TWeakestFront(1,A,B); I := TPressure(1);' + LineEnding +
    ' I := TDistance(1,1); BoolValue := TShortestPath(1,1,A,B);' +
    LineEnding +
    ' BoolValue := TWeakestPath(1,1,A,B,C); I := TPathToFront(1);' +
    LineEnding +
    ' I := PMe; TextValue := PName(1); TextValue := PProgram(1);' +
    LineEnding +
    ' BoolValue := PActive(1); BoolValue := PAlive(1);' + LineEnding +
    ' BoolValue := PHuman(1); I := PArmiesCount(1); I := PNewArmies(1);' +
    LineEnding +
    ' I := PTerritoriesCount(1); I := PCardCount(1);' + LineEnding +
    ' I := PCardTurnInValue(1); I := COwner(1); I := CBonus(1);' +
    LineEnding +
    ' I := CTerritoriesCount(1); I := CTerritory(1,1);' + LineEnding +
    ' I := CBordersCount(1); I := CBorder(1,1); I := CEntriesCount(1);' +
    LineEnding +
    ' I := CEntry(1,1); BoolValue := CAnalysis(1,A,B,C,D);' + LineEnding +
    ' BoolValue := CLeader(1,A,B,C); BoolValue := SConquest;' + LineEnding +
    ' I := SPlayersCount; I := SAlivePlayersCount;' + LineEnding +
    ' BoolValue := SCardsBasedOnCombo; UMessage(''test''); ULog(''test'');' +
    LineEnding +
    ' UBufferSet(1,NumberValue); NumberValue := UBufferGet(1);' +
    LineEnding +
    ' NumberValue := URandom(1); UTakeSnapshot(''test'');' + LineEnding +
    ' I := UDialog(''test'',''OK''); UAbortGame; ULogOff; ULogOn;' +
    LineEnding +
    ' UMessageOff; UMessageOn; UDialogOff; UDialogOn;' + LineEnding +
    ' USnapShotOff; USnapShotOn;' + LineEnding +
    'end;' + LineEnding + 'begin end.';
end;

procedure TestCallbackRunnerUI;
const
  Names: array[0..4] of string =
    ('Assignment', 'Placement', 'Attack', 'Occupation', 'Fortification');
  Counts: array[0..4] of Integer = (1, 1, 2, 3, 3);
  Expected: array[0..4] of string =
    ('Territory = 1', 'Territory = 1', 'ToTerritory = 0',
     'Armies = 1', 'Armies = 0');
var
  Form: TfTRComp;
  Editor: TSynEdit;
  RoutineList: TListBox;
  Messages: TMemo;
  Timer: TTimer;
  Driver: TCallbackDialogDriver;
  ExpectedNames, ExpectedTypes, ExpectedDefaults, EnteredValues: TStringList;
  DebugCommands, DebugHeadings, DebugVariables: TStringList;
  I, J: Integer;
  BreakpointItem: TMenuItem;
  procedure SelectRoutine(Index: Integer);
  begin
    RoutineList.ItemIndex := Index;
    if Assigned(RoutineList.OnClick) then
      RoutineList.OnClick(RoutineList);
  end;
begin
  Form := TfTRComp.Create(nil);
  Driver := TCallbackDialogDriver.Create;
  Timer := TTimer.Create(nil);
  ExpectedNames := TStringList.Create;
  ExpectedTypes := TStringList.Create;
  ExpectedDefaults := TStringList.Create;
  EnteredValues := TStringList.Create;
  DebugCommands := TStringList.Create;
  DebugHeadings := TStringList.Create;
  DebugVariables := TStringList.Create;
  try
    Driver.ExpectedNames := ExpectedNames;
    Driver.ExpectedTypes := ExpectedTypes;
    Driver.ExpectedDefaults := ExpectedDefaults;
    Driver.EnteredValues := EnteredValues;
    Editor := nil;
    RoutineList := nil;
    Messages := nil;
    for I := 0 to Form.ComponentCount - 1 do begin
      if Form.Components[I] is TSynEdit then
        Editor := TSynEdit(Form.Components[I])
      else if Form.Components[I] is TListBox then
        RoutineList := TListBox(Form.Components[I])
      else if Form.Components[I] is TMemo then
        Messages := TMemo(Form.Components[I]);
    end;
    Check((Editor <> nil) and (RoutineList <> nil) and (Messages <> nil),
      'TRComp runner controls are missing.');
    Form.Show;
    Application.ProcessMessages;
    Editor.Text := ValidScript;
    Editor.OnChange(Editor);
    Application.ProcessMessages;
    Timer.Enabled := False;
    Timer.Interval := 50;
    Timer.OnTimer := Driver.HandleTimer;
    for I := Low(Names) to High(Names) do begin
      J := RoutineList.Items.IndexOf(Names[I]);
      Check(J >= 0, 'Callback is missing from the routine list: ' + Names[I]);
      SelectRoutine(J);
      Driver.ExpectedCount := Counts[I];
      ExpectedNames.Clear;
      ExpectedTypes.Clear;
      ExpectedDefaults.Clear;
      EnteredValues.Clear;
      case I of
        0, 1: ExpectedNames.Add('Territory');
        2:
          begin
            ExpectedNames.Add('FromTerritory');
            ExpectedNames.Add('ToTerritory');
          end;
        3, 4:
          begin
            ExpectedNames.Add('FromTerritory');
            ExpectedNames.Add('ToTerritory');
            ExpectedNames.Add('Armies');
          end;
      end;
      for J := 0 to Driver.ExpectedCount - 1 do begin
        ExpectedTypes.Add('integer');
        ExpectedDefaults.Add('0');
        EnteredValues.Add(IntToStr(J + 11));
      end;
      Driver.SawContext := False;
      Driver.SawParameters := False;
      Driver.Failure := '';
      Timer.Enabled := True;
      Form.Menu.Items[3].Items[1].Click;
      Timer.Enabled := False;
      Check(Driver.SawContext and Driver.SawParameters and (Driver.Failure = ''),
        'Could not run ' + Names[I] + ' through its dialogs: ' + Driver.Failure);
      Check(Pos(Expected[I], Messages.Text) > 0,
        'Callback UI did not report ' + Names[I] + ' output: ' + Messages.Text);
    end;
    Editor.Text :=
      'procedure MixedParameters(Text: string; Enabled: boolean;' +
      ' Amount: double; Count: byte); begin end; begin end.';
    Editor.OnChange(Editor);
    J := RoutineList.Items.IndexOf('MixedParameters');
    Check(J >= 0, 'Mixed-parameter routine was not listed.');
    SelectRoutine(J);
    Driver.ExpectedCount := 4;
    ExpectedNames.Clear;
    ExpectedNames.Add('Text');
    ExpectedNames.Add('Enabled');
    ExpectedNames.Add('Amount');
    ExpectedNames.Add('Count');
    ExpectedTypes.Clear;
    ExpectedTypes.Add('string');
    ExpectedTypes.Add('boolean');
    ExpectedTypes.Add('double');
    ExpectedTypes.Add('byte');
    ExpectedDefaults.Clear;
    ExpectedDefaults.Add('');
    ExpectedDefaults.Add('False');
    ExpectedDefaults.Add('0');
    ExpectedDefaults.Add('0');
    EnteredValues.Clear;
    EnteredValues.Add('hello');
    EnteredValues.Add('True');
    EnteredValues.Add(FloatToStr(2.5));
    EnteredValues.Add('12');
    Driver.SawContext := False;
    Driver.SawParameters := False;
    Driver.Failure := '';
    Timer.Enabled := True;
    Form.Menu.Items[3].Items[1].Click;
    Timer.Enabled := False;
    Check(Driver.SawContext and Driver.SawParameters and
      (Driver.Failure = '') and (Pos('Routine: MixedParameters',
      Messages.Text) > 0),
      'Mixed-type parameter grid did not run with the entered values: ' +
      Driver.Failure + ' (context=' + BoolToStr(Driver.SawContext, True) +
      ', parameters=' + BoolToStr(Driver.SawParameters, True) + ') ' +
      Messages.Text);
    EnteredValues[2] := 'not a number';
    Driver.SawContext := False;
    Driver.SawParameters := False;
    Driver.Failure := '';
    Timer.Enabled := True;
    Form.Menu.Items[3].Items[1].Click;
    Timer.Enabled := False;
    Check(Driver.SawContext and Driver.SawParameters and
      (Driver.Failure = '') and
      (Pos('Enter a number for parameter Amount.', Messages.Text) > 0),
      'Numeric editing did not report malformed values in the results pane: ' +
      Messages.Text);
    EnteredValues[2] := FloatToStr(2.5);
    EnteredValues[3] := '256';
    Driver.SawContext := False;
    Driver.SawParameters := False;
    Driver.Failure := '';
    Timer.Enabled := True;
    Form.Menu.Items[3].Items[1].Click;
    Timer.Enabled := False;
    Check(Driver.SawContext and Driver.SawParameters and
      (Driver.Failure = '') and
      (Pos('Enter a value within the range of byte for parameter Count.',
      Messages.Text) > 0),
      'Numeric editing accepted an out-of-range value or hid the error.');
    Editor.Text :=
      'procedure AddFive(var Value: integer); begin Value := Value + 5;' +
      ' end; begin end.';
    Editor.OnChange(Editor);
    J := RoutineList.Items.IndexOf('AddFive');
    Check(J >= 0, 'By-reference routine was not listed.');
    SelectRoutine(J);
    Driver.ExpectedCount := 1;
    ExpectedNames.Clear;
    ExpectedNames.Add('Value');
    ExpectedTypes.Clear;
    ExpectedTypes.Add('integer');
    ExpectedDefaults.Clear;
    ExpectedDefaults.Add('0');
    EnteredValues.Clear;
    EnteredValues.Add('12');
    Driver.SawContext := False;
    Driver.SawParameters := False;
    Driver.Failure := '';
    Timer.Enabled := True;
    Form.Menu.Items[3].Items[1].Click;
    Timer.Enabled := False;
    Check(Driver.SawContext and Driver.SawParameters and
      (Driver.Failure = '') and (Pos('Value = 17', Messages.Text) > 0),
      'The runner did not return the updated by-reference parameter: ' +
      Messages.Text);
    Editor.Text := 'procedure AddFive(var Value: integer);' + LineEnding +
      'begin' + LineEnding + '  Value := Value + 5;' + LineEnding +
      '  Value := Value + 1;' + LineEnding + 'end;' + LineEnding +
      'begin end.';
    Editor.OnChange(Editor);
    J := RoutineList.Items.IndexOf('AddFive');
    Check(J >= 0, 'Debugger test routine was not listed.');
    SelectRoutine(J);
    BreakpointItem := nil;
    for I := 0 to Form.Menu.Items[1].Count - 1 do
      if Form.Menu.Items[1].Items[I].Caption = 'Toggle &Breakpoint' then
        BreakpointItem := Form.Menu.Items[1].Items[I];
    Check(BreakpointItem <> nil, 'Breakpoint command is missing.');
    Editor.CaretXY := Point(1, 4);
    BreakpointItem.Click;
    Driver.DebugButtonCaption := 'Stop';
    Driver.SawDebugger := False;
    Driver.Failure := '';
    Timer.Enabled := True;
    Form.Menu.Items[3].Items[1].Click;
    Timer.Enabled := False;
    Check(Driver.SawDebugger and (Driver.Failure = '') and
      (Pos('Execution stopped by debugger.', Messages.Text) > 0) and
      (Pos('Value = 18', Messages.Text) = 0),
      'Debugger Stop was not reported by the runner UI: ' +
      Driver.Failure + ' ' + Messages.Text);
    Driver.DebugButtonCaption := 'Continue';
    Driver.SawDebugger := False;
    Timer.Enabled := True;
    Form.Menu.Items[3].Items[1].Click;
    Timer.Enabled := False;
    Check(Driver.SawDebugger and (Driver.Failure = '') and
      (Pos('Value = 18', Messages.Text) > 0),
      'Runner UI did not recover after debugger Stop: ' +
      Driver.Failure + ' ' + Messages.Text);
    Editor.Text := 'procedure Helper(var Value: integer);' + LineEnding +
      'begin' + LineEnding + '  Value := Value + 5;' + LineEnding +
      'end;' + LineEnding + 'procedure AddFive(var Value: integer);' +
      LineEnding + 'begin' + LineEnding + '  Helper(Value);' + LineEnding +
      '  Value := Value + 1;' + LineEnding + '  Value := Value + 2;' +
      LineEnding + 'end;' + LineEnding + 'begin end.';
    Editor.OnChange(Editor);
    J := RoutineList.Items.IndexOf('AddFive');
    Check(J >= 0, 'Stepping test routine was not listed.');
    SelectRoutine(J);
    Editor.CaretXY := Point(1, 7);
    BreakpointItem.Click;
    Driver.DebugCommands := DebugCommands;
    Driver.DebugHeadings := DebugHeadings;
    Driver.DebugVariables := DebugVariables;
    DebugCommands.Add('Step into');
    DebugCommands.Add('Continue');
    Driver.DebugCommandIndex := 0;
    Driver.Failure := '';
    Timer.Enabled := True;
    Form.Menu.Items[3].Items[1].Click;
    Timer.Enabled := False;
    Check((Driver.Failure = '') and (DebugHeadings.Count = 2) and
      (Pos('line 7.', DebugHeadings[0]) > 0) and
      (Pos('line 3.', DebugHeadings[1]) > 0) and
      (DebugVariables.Count = 2) and
      (Pos('Value', DebugVariables[1]) > 0) and
      (Pos('Value = 20', Messages.Text) > 0),
      'Step into did not enter the called routine: ' + Driver.Failure +
      ' pauses=' + DebugHeadings.CommaText + ' ' + Messages.Text);
    DebugCommands.Clear;
    DebugCommands.Add('Step over');
    DebugCommands.Add('Continue');
    DebugHeadings.Clear;
    DebugVariables.Clear;
    Driver.DebugCommandIndex := 0;
    Driver.Failure := '';
    Timer.Enabled := True;
    Form.Menu.Items[3].Items[1].Click;
    Timer.Enabled := False;
    Check((Driver.Failure = '') and (DebugHeadings.Count = 2) and
      (Pos('line 7.', DebugHeadings[0]) > 0) and
      (Pos('line 8.', DebugHeadings[1]) > 0) and
      (Pos('Value = 20', Messages.Text) > 0),
      'Step over did not skip the called routine: ' + Driver.Failure +
      ' pauses=' + DebugHeadings.CommaText + ' ' + Messages.Text);
    Driver.DebugCommands := nil;
    Driver.DebugButtonCaption := '';
    Editor.Text :=
      'function ReturnAnswer: integer; begin Result := 42; end; begin end.';
    Editor.OnChange(Editor);
    J := RoutineList.Items.IndexOf('ReturnAnswer');
    Check(J >= 0, 'Function with no parameters was not listed.');
    SelectRoutine(J);
    Driver.SawContext := False;
    Driver.SawParameters := False;
    Driver.Failure := '';
    Timer.Enabled := True;
    Form.Menu.Items[3].Items[1].Click;
    Timer.Enabled := False;
    Check(Driver.SawContext and (Driver.Failure = '') and
      (Pos('Return value: 42', Messages.Text) > 0),
      'The runner did not display the function result: ' + Messages.Text);
    Editor.Text :=
      'function DefaultPlayerIsHuman: boolean; begin Result := PHuman(1);' +
      ' end; begin end.';
    Editor.OnChange(Editor);
    J := RoutineList.Items.IndexOf('DefaultPlayerIsHuman');
    Check(J >= 0, 'Default player test routine was not listed.');
    SelectRoutine(J);
    Driver.SawContext := False;
    Driver.Failure := '';
    Timer.Enabled := True;
    Form.Menu.Items[3].Items[1].Click;
    Timer.Enabled := False;
    Check(Driver.SawContext and (Driver.Failure = '') and
      (Pos('Return value: True', Messages.Text) > 0),
      'An empty default player program did not produce a human player: ' +
      Messages.Text);
    Editor.Text :=
      'function Ask: integer; begin UMessageOn; UMessage(''message probe'');' +
      ' UDialogOn; Result := UDialog(''dialog probe'', ''First;Second'');' +
      ' end; begin end.';
    Editor.OnChange(Editor);
    SelectRoutine(RoutineList.Items.IndexOf('Ask'));
    Driver.ScriptDialogs := 0;
    Driver.Failure := '';
    Timer.Enabled := True;
    Form.Menu.Items[3].Items[1].Click;
    Timer.Enabled := False;
    Check((Driver.ScriptDialogs = 2) and (Driver.Failure = '') and
      (Pos('Return value: 2', Messages.Text) > 0),
      'Interactive script messages or dialog choice failed: ' +
      Driver.Failure + ' ' + Messages.Text);
    Editor.Text := 'var Value: integer;' + LineEnding +
      'function ReadValue: integer; begin Result := Value; end;' + LineEnding +
      'begin Value := 77; end.';
    Editor.OnChange(Editor);
    SelectRoutine(RoutineList.Items.IndexOf('ReadValue'));
    Driver.Failure := '';
    Timer.Enabled := True;
    Form.Menu.Items[3].Items[5].Click;
    Timer.Enabled := False;
    Check((Driver.Failure = '') and (Pos('Return value: 0', Messages.Text) > 0),
      'Historical routine command did not skip initialization: ' + Messages.Text);
    Timer.Enabled := True;
    Form.Menu.Items[3].Items[1].Click;
    Timer.Enabled := False;
    Check((Driver.Failure = '') and (Pos('Return value: 77', Messages.Text) > 0),
      'Normal routine command did not initialize the script: ' + Messages.Text);
    Editor.Text := 'procedure Main; begin UBufferSet(1, 999); end;' +
      LineEnding + 'begin UBufferSet(1, UBufferGet(1) + 77); end.';
    Editor.OnChange(Editor);
    SelectRoutine(RoutineList.Items.IndexOf('[Main program]'));
    Driver.Failure := '';
    Timer.Enabled := True;
    Form.Menu.Items[3].Items[1].Click;
    Timer.Enabled := False;
    Check((Driver.Failure = '') and
      (Pos('Buffer 1: input 0, output 77', Messages.Text) > 0),
      'Main program did not run exactly once independently of procedure Main: ' +
      Messages.Text);
    SelectRoutine(RoutineList.Items.IndexOf('Main'));
    Driver.Failure := '';
    Timer.Enabled := True;
    Form.Menu.Items[3].Items[1].Click;
    Timer.Enabled := False;
    Check((Driver.Failure = '') and
      (Pos('Buffer 1: input 0, output 999', Messages.Text) > 0),
      'A procedure named Main was confused with the main program: ' +
      Messages.Text);
    Editor.Text :=
      'type TNumbers = array[1..3] of integer;' + LineEnding +
      'procedure UseNumbers(Values: TNumbers); begin end; begin end.';
    Editor.OnChange(Editor);
    J := RoutineList.Items.IndexOf('UseNumbers');
    Check(J >= 0, 'Unsupported-parameter routine was not listed.');
    SelectRoutine(J);
    Driver.SawContext := False;
    Form.Menu.Items[3].Items[1].Click;
    Check(not Driver.SawContext and
      (Pos('Unsupported parameter type "TNumbers"', Messages.Text) > 0),
      'Unsupported parameter type was not reported before context editing.');
    Editor.Text :=
      'type TNumbers = array[1..3] of integer;' + LineEnding +
      'function MakeNumbers: TNumbers; begin end; begin end.';
    Editor.OnChange(Editor);
    J := RoutineList.Items.IndexOf('MakeNumbers');
    Check(J >= 0, 'Unsupported-result function was not listed.');
    SelectRoutine(J);
    Driver.SawContext := False;
    Form.Menu.Items[3].Items[1].Click;
    Check(not Driver.SawContext and
      (Pos('Unsupported function result type "TNumbers"',
      Messages.Text) > 0),
      'Unsupported function result type was not reported.');
    Editor.Text :=
      '{ commented routine' + LineEnding +
      'procedure HiddenProcedure;' + LineEnding +
      '}' + LineEnding +
      '(* another commented routine' + LineEnding +
      'function HiddenFunction: integer;' + LineEnding +
      '*)' + LineEnding +
      '// procedure HiddenLineComment;' + LineEnding +
      'procedure{inline comment}Zed;' + LineEnding +
      'begin end;' + LineEnding +
      'function Alpha: integer;' + LineEnding +
      'begin Result := 1; end.';
    Editor.OnChange(Editor);
    Check((RoutineList.Items.Count = 3) and
      (RoutineList.Items[0] = 'Alpha') and
      (RoutineList.Items[1] = 'Zed') and
      (RoutineList.Items[2] = '[Main program]'),
      'Routine list included comments or missed procedure/function declarations.');
    RoutineList.ItemIndex := RoutineList.Items.IndexOf('Zed');
    RoutineList.OnDblClick(RoutineList);
    Check(Editor.CaretY = 8,
      'Routine list navigation did not select the declaration line.');
    Editor.Text := 'first line' + LineEnding + 'second line' + LineEnding +
      'third line';
    Messages.Lines.Text := 'Script error at (3,1)';
    Messages.CaretPos := Point(0, 0);
    Messages.OnDblClick(Messages);
    Check(Editor.CaretY = 3,
      'Diagnostic navigation did not select the reported source line.');
    Editor.Text := 'function OnlyRoutine: integer;' + LineEnding +
      'begin Result := 1; end.';
    Editor.OnChange(Editor);
    Check((RoutineList.Items.Count = 2) and
      (RoutineList.Items[0] = 'OnlyRoutine') and
      (RoutineList.Items[1] = '[Main program]'),
      'Routine list did not refresh after the source changed.');
  finally
    Timer.Free;
    Driver.Free;
    Form.Free;
    DebugVariables.Free;
    DebugHeadings.Free;
    DebugCommands.Free;
    EnteredValues.Free;
    ExpectedDefaults.Free;
    ExpectedTypes.Free;
    ExpectedNames.Free;
  end;
end;

procedure TestCompilerModeUI;
var
  Form: TfTRComp;
  Editor: TSynEdit;
  RoutineList: TListBox;
  Messages: TMemo;
  Status: TLabel;
  PreferencesItem, CompileItem: TMenuItem;
  PreferenceDriver: TPreferencesDialogDriver;
  RunDriver: TCallbackDialogDriver;
  Timer: TTimer;
  Names, Types, Defaults, Values: TStringList;
  I: Integer;
  procedure SelectMode(Mode: Integer);
  begin
    PreferenceDriver.FontSize := IntToStr(Editor.Font.Size);
    PreferenceDriver.TabWidth := IntToStr(Editor.TabWidth);
    PreferenceDriver.ShowLineNumbers := Editor.Gutter.LineNumberPart(0).Visible;
    PreferenceDriver.CompilerModeToSet := Mode;
    PreferenceDriver.Accept := True;
    PreferenceDriver.SawDialog := False;
    Timer.OnTimer := PreferenceDriver.HandleTimer;
    Timer.Enabled := True;
    PreferencesItem.Click;
    Timer.Enabled := False;
    Check(PreferenceDriver.SawDialog and (PreferenceDriver.Failure = ''),
      'Could not change compiler mode: ' + PreferenceDriver.Failure);
  end;
  procedure RunAssignment;
  begin
    I := RoutineList.Items.IndexOf('Assignment');
    Check(I >= 0, 'Conditional runner test has no Assignment routine.');
    RoutineList.ItemIndex := I;
    if Assigned(RoutineList.OnClick) then
      RoutineList.OnClick(RoutineList);
    RunDriver.SawContext := False;
    RunDriver.SawParameters := False;
    RunDriver.Failure := '';
    Timer.OnTimer := RunDriver.HandleTimer;
    Timer.Enabled := True;
    Form.Menu.Items[3].Items[1].Click;
    Timer.Enabled := False;
    Check(RunDriver.SawContext and RunDriver.SawParameters and
      (RunDriver.Failure = ''), 'Conditional runner dialogs failed: ' +
      RunDriver.Failure);
  end;
begin
  Form := TfTRComp.Create(nil);
  PreferenceDriver := TPreferencesDialogDriver.Create;
  RunDriver := TCallbackDialogDriver.Create;
  Timer := TTimer.Create(nil);
  Names := TStringList.Create;
  Types := TStringList.Create;
  Defaults := TStringList.Create;
  Values := TStringList.Create;
  try
    Editor := nil;
    RoutineList := nil;
    Messages := nil;
    Status := nil;
    PreferencesItem := nil;
    CompileItem := nil;
    for I := 0 to Form.ComponentCount - 1 do begin
      if Form.Components[I] is TSynEdit then
        Editor := TSynEdit(Form.Components[I])
      else if Form.Components[I] is TListBox then
        RoutineList := TListBox(Form.Components[I])
      else if Form.Components[I] is TMemo then
        Messages := TMemo(Form.Components[I])
      else if (Form.Components[I] is TLabel) and
        (TLabel(Form.Components[I]).Caption = 'Ready') then
        Status := TLabel(Form.Components[I]);
    end;
    for I := 0 to Form.Menu.Items[1].Count - 1 do
      if Form.Menu.Items[1].Items[I].Caption = '&Preferences...' then
        PreferencesItem := Form.Menu.Items[1].Items[I];
    for I := 0 to Form.Menu.Items[3].Count - 1 do
      if Form.Menu.Items[3].Items[I].Caption = '&Compile' then
        CompileItem := Form.Menu.Items[3].Items[I];
    Check((Editor <> nil) and (RoutineList <> nil) and (Messages <> nil) and
      (Status <> nil) and (PreferencesItem <> nil) and (CompileItem <> nil),
      'Compiler-mode UI controls are missing.');
    Form.Show;
    Application.ProcessMessages;
    Editor.Text := '{$IFDEF TRCOMP_PROBE_UNDEFINED}' + LineEnding +
      'procedure DuplicateProbe; begin end;' + LineEnding + '{$ENDIF}' +
      LineEnding + 'procedure DuplicateProbe; begin end;' + LineEnding +
      ValidScript;
    Editor.OnChange(Editor);
    Names.Add('Territory');
    Types.Add('integer');
    Defaults.Add('0');
    Values.Add('12');
    RunDriver.ExpectedCount := 1;
    RunDriver.ExpectedNames := Names;
    RunDriver.ExpectedTypes := Types;
    RunDriver.ExpectedDefaults := Defaults;
    RunDriver.EnteredValues := Values;
    Timer.Interval := 50;
    SelectMode(Ord(tcmHistorical));
    CompileItem.Click;
    Check((Status.Caption = 'Compile failed') and
      (Pos('Duplicate identifier', Messages.Text) > 0),
      'Historical-mode UI compile did not use historical directives: ' +
      Messages.Text);
    RunAssignment;
    Check((Status.Caption = 'Routine failed') and
      (Pos('Duplicate identifier', Messages.Text) > 0),
      'Historical-mode UI runner did not use historical directives: ' +
      Messages.Text);
    SelectMode(Ord(tcmGame));
    CompileItem.Click;
    Check(Status.Caption = 'Compile succeeded',
      'Game-mode UI compile failed: ' + Messages.Text);
    RunAssignment;
    Check((Status.Caption = 'Routine completed') and
      (Pos('Territory = 1', Messages.Text) > 0),
      'Game-mode UI runner failed: ' + Messages.Text);
  finally
    Values.Free;
    Defaults.Free;
    Types.Free;
    Names.Free;
    Timer.Free;
    RunDriver.Free;
    PreferenceDriver.Free;
    Form.Free;
  end;
end;

procedure TestCompilerModePersistence;
var
  Form: TfTRComp;
  Editor: TSynEdit;
  PreferencesItem: TMenuItem;
  Driver: TPreferencesDialogDriver;
  Timer: TTimer;
  I, Expected: Integer;
begin
  Driver := TPreferencesDialogDriver.Create;
  Timer := TTimer.Create(nil);
  try
    Timer.Interval := 50;
    Timer.OnTimer := Driver.HandleTimer;
    for Expected := 0 to 2 do begin
      Form := TfTRComp.Create(nil);
      try
        Editor := nil;
        PreferencesItem := nil;
        for I := 0 to Form.ComponentCount - 1 do
          if Form.Components[I] is TSynEdit then
            Editor := TSynEdit(Form.Components[I]);
        for I := 0 to Form.Menu.Items[1].Count - 1 do
          if Form.Menu.Items[1].Items[I].Caption = '&Preferences...' then
            PreferencesItem := Form.Menu.Items[1].Items[I];
        Check((Editor <> nil) and (PreferencesItem <> nil),
          'Compiler-mode persistence controls are missing.');
        Form.Show;
        Application.ProcessMessages;
        Driver.FontSize := IntToStr(Editor.Font.Size);
        Driver.TabWidth := IntToStr(Editor.TabWidth);
        Driver.ShowLineNumbers := Editor.Gutter.LineNumberPart(0).Visible;
        Driver.CompilerModeToSet := 1 - (Expected mod 2);
        Driver.Accept := True;
        Driver.SawDialog := False;
        Timer.Enabled := True;
        PreferencesItem.Click;
        Timer.Enabled := False;
        Check(Driver.SawDialog and (Driver.Failure = '') and
          (Driver.ObservedCompilerMode = Expected mod 2),
          'Compiler mode did not default or persist correctly.');
        Form.Close;
      finally
        Form.Free;
      end;
    end;
  finally
    Timer.Free;
    Driver.Free;
  end;
end;

procedure TestUserDialogLayoutAndResults;
var
  Dialog: TfUDialog;
  Buttons: array[1..5] of TButton;
  Key: Char;
  I: Integer;
begin
  Dialog := TfUDialog.Create(nil);
  try
    for I := 1 to 5 do
      Buttons[I] := TButton(Dialog.FindComponent('cmdB' + IntToStr(I)));
    Check(Dialog.KeyPreview,
      'User dialog does not preview keys for Escape handling.');
    Check((Dialog.lblMsg.Left = 8) and (Dialog.lblMsg.Top = 8) and
      (Dialog.lblMsg.Width = 394) and (Dialog.lblMsg.Height = 103),
      'User dialog message label does not match the form layout.');
    for I := 1 to 5 do
      Check((Buttons[I] <> nil) and (Buttons[I].Tag = I) and
        (Buttons[I].Left = 8 + (I - 1) * 80) and
        (Buttons[I].Top = 124) and (Buttons[I].Width = 74) and
        (Buttons[I].Height = 33),
        'User dialog button position or result number is incorrect.');

    Dialog.sMsg := 'Choose an action';
    Dialog.sButtons := 'One;Two;Three;Four;Five';
    Dialog.FormShow(Dialog);
    Check((Dialog.ClientWidth = 410) and (Dialog.ClientHeight = 165) and
      (Dialog.lblMsg.Caption = 'Choose an action') and
      Buttons[1].Visible and Buttons[5].Visible and
      (Buttons[1].Caption = 'One') and (Buttons[5].Caption = 'Five'),
      'User dialog did not fit or populate all five buttons.');
    for I := 1 to 5 do begin
      Dialog.sButtons := 'One;Two;Three;Four;Five';
      Dialog.FormShow(Dialog);
      Buttons[I].Click;
      Check(Dialog.iDlgResult = I,
        'User dialog returned the wrong button result number.');
    end;

    Dialog.sButtons := 'One;;;Four;Five';
    Dialog.FormShow(Dialog);
    Check(Buttons[1].Visible and not Buttons[2].Visible and
      not Buttons[3].Visible and Buttons[4].Visible and Buttons[5].Visible,
      'Empty user-dialog button slots changed the remaining button positions.');
    Key := #27;
    Dialog.iDlgResult := 4;
    Dialog.FormKeyPress(Dialog, Key);
    Check((Dialog.iDlgResult = 0) and (Key = #27),
      'Escape did not close the user dialog with result zero.');
  finally
    Dialog.Free;
  end;
end;

procedure InitializeContext(out Context: TTRCompContext);
var
  I, P: Integer;
  Card: TCard;
begin
  Context.CurrentPlayer := 1;
  Context.MapFile := '';
  Context.Conquest := False;
  Context.CardTradeByCombination := False;
  Context.HasCustomCardTradeSchedule := False;
  Context.UsePerPlayerBuffers := False;
  Context.PlayerBuffersInitialized := False;
  Context.Message := '';
  for I := 1 to MAXTERRITORIES do begin
    Context.TerritoryOwner[I] := 0;
    Context.TerritoryArmies[I] := 1;
  end;
  for P := 1 to MAXPLAYERS do begin
    Context.PlayerActive[P] := P = 1;
    Context.PlayerComputer[P] := True;
    Context.PlayerColor[P] := clBlue;
    Context.PlayerKeepLog[P] := False;
    Context.PlayerCardsHandling[P] := chSmart;
    Context.PlayerName[P] := 'Player ' + IntToStr(P);
    Context.PlayerProgram[P] := 'test.trp';
    Context.PlayerNewArmies[P] := 0;
    Context.PlayerCardTrades[P] := 0;
    Context.PlayerHasSnapshotTradeValue[P] := False;
    Context.PlayerSnapshotTradeValue[P] := 0;
    Context.PlayerSnapshotEnabled[P] := False;
    Context.PlayerLogEnabled[P] := False;
    Context.PlayerMessageEnabled[P] := False;
    Context.PlayerDialogEnabled[P] := False;
    for I := 1 to MAXBUFFER do
      Context.PlayerBuffers[P, I] := 0;
    for Card := Low(TCard) to High(TCard) do
      Context.PlayerCards[P, Card] := 0;
  end;
  for I := 1 to MAXBUFFER do
    Context.Buffers[I] := 0;
  Context.TerritoryOwner[1] := 1;
  Context.Buffers[1] := 10;
end;

procedure TestScalarRunnerUI;
const
  IntegerTypes: array[0..5] of string =
    ('Byte', 'ShortInt', 'Word', 'SmallInt', 'LongWord', 'Integer');
  FloatTypes: array[0..3] of string =
    ('Single', 'Double', 'Extended', 'Currency');
var
  Form: TfTRComp;
  Editor: TSynEdit;
  RoutineList: TListBox;
  Messages: TMemo;
  Driver: TCallbackDialogDriver;
  Timer: TTimer;
  Source, Names, Types, Defaults, Values: TStringList;
  I: Integer;
  DecimalMark: string;

  procedure RunCase(const Kind, A, B, ExpectedB, ExpectedReturn: string;
    const ExpectedError: string = '');
  var
    Index: Integer;
    DefaultValue: string;
  begin
    Index := RoutineList.Items.IndexOf('Scalar' + Kind);
    Check(Index >= 0, 'Scalar routine is missing: ' + Kind);
    RoutineList.ItemIndex := Index;
    RoutineList.OnClick(RoutineList);
    Types.Clear;
    Types.Add(Kind);
    Types.Add(Kind);
    Defaults.Clear;
    if Kind = 'Boolean' then
      DefaultValue := 'False'
    else if (Kind = 'String') or (Kind = 'AnsiString') then
      DefaultValue := ''
    else
      DefaultValue := '0';
    Defaults.Add(DefaultValue);
    Defaults.Add(DefaultValue);
    Values.Clear;
    Values.Add(A);
    Values.Add(B);
    Driver.Failure := '';
    Driver.SawContext := False;
    Driver.SawParameters := False;
    Timer.Enabled := True;
    try
      Form.Menu.Items[3].Items[1].Click;
    finally
      Timer.Enabled := False;
    end;
    Check(Driver.SawContext and Driver.SawParameters and
      (Driver.Failure = ''), 'Scalar parameter dialog failed for ' + Kind +
      ': ' + Driver.Failure);
    if ExpectedError <> '' then begin
      Check((Pos(ExpectedError, Messages.Text) > 0) and
        (Pos('Buffer 500:', Messages.Text) = 0),
        'Invalid ' + Kind + ' input was not rejected before execution: ' +
        Messages.Text);
      Exit;
    end;
    Check((Pos('Return value: ' + ExpectedReturn + LineEnding,
      Messages.Text) > 0) and
      (Pos('A = ' + A + LineEnding, Messages.Text) > 0) and
      (Pos('B = ' + ExpectedB + LineEnding, Messages.Text) > 0) and
      (Pos('Buffer 500: input 0, output 1', Messages.Text) > 0),
      'Scalar input, value/reference writeback, or result failed for ' +
      Kind + ': ' + Messages.Text);
  end;
begin
  Form := TfTRComp.Create(nil);
  Driver := TCallbackDialogDriver.Create;
  Timer := TTimer.Create(nil);
  Source := TStringList.Create;
  Names := TStringList.Create;
  Types := TStringList.Create;
  Defaults := TStringList.Create;
  Values := TStringList.Create;
  try
    Editor := nil;
    RoutineList := nil;
    Messages := nil;
    for I := 0 to Form.ComponentCount - 1 do
      if Form.Components[I] is TSynEdit then
        Editor := TSynEdit(Form.Components[I])
      else if Form.Components[I] is TListBox then
        RoutineList := TListBox(Form.Components[I])
      else if Form.Components[I] is TMemo then
        Messages := TMemo(Form.Components[I]);
    Check((Editor <> nil) and (RoutineList <> nil) and (Messages <> nil),
      'Scalar runner controls are missing.');
    Source.LoadFromFile(IncludeTrailingPathDelimiter(
      ExtractFilePath(ParamStr(0))) + 'TRCompScalars.trp');
    Form.Show;
    Editor.Text := Source.Text;
    Editor.OnChange(Editor);
    Application.ProcessMessages;
    Names.Add('A');
    Names.Add('B');
    Driver.ExpectedCount := 2;
    Driver.ExpectedNames := Names;
    Driver.ExpectedTypes := Types;
    Driver.ExpectedDefaults := Defaults;
    Driver.EnteredValues := Values;
    Timer.Enabled := False;
    Timer.Interval := 50;
    Timer.OnTimer := Driver.HandleTimer;
    DecimalMark := DefaultFormatSettings.DecimalSeparator;
    for I := Low(IntegerTypes) to High(IntegerTypes) do
      RunCase(IntegerTypes[I], '7', '3', '5', '9');
    for I := Low(FloatTypes) to High(FloatTypes) do
      RunCase(FloatTypes[I], FloatToStr(2.5), FloatToStr(1.25),
        FloatToStr(3.25), FloatToStr(7.25));
    RunCase('Int64', '9007199254740993', '9007199254740993',
      '9007199254740995', '9007199254740996');
    Check((Pos('Buffer 10: input 0, output 1', Messages.Text) > 0) and
      (Pos('Buffer 11: input 0, output 1', Messages.Text) > 0),
      'Int64 inputs lost precision before entering the script.');
    RunCase('LongWord', '4294967295', '3', '5', '9');
    Check(Pos('Buffer 10: input 0, output 4294967295', Messages.Text) > 0,
      'Unsigned 32-bit input was silently replaced with zero.');
    RunCase('ShortInt', '-128', '3', '5', '9');
    RunCase('SmallInt', '-32768', '3', '5', '9');
    RunCase('Integer', '-2147483648', '3', '5', '9');
    RunCase('Boolean', 'True', 'False', 'True', 'False');
    RunCase('AnsiString', ' hello ', 'var', 'var:local', 'var:local!');
    RunCase('String', ' hello ', 'var', 'var:local', 'var:local!');
    RunCase('Currency', FloatToStr(2.5), '900719925474' + DecimalMark +
      '0993', '900719925476' + DecimalMark + '0993',
      '900719925480' + DecimalMark + '0993');
    RunCase('Single', '1E40', '0', '', '',
      'Enter a finite value within the range of Single for parameter A.');
    RunCase('Double', 'NaN', '0', '', '',
      'Enter a finite value within the range of Double for parameter A.');
    RunCase('Currency', '922337203685478', '0', '', '',
      'Enter a value within the range of Currency for parameter A.');
    RunCase('LongWord', '4294967296', '0', '', '',
      'Enter a value within the range of LongWord for parameter A.');
    RunCase('Int64', '9223372036854775808', '0', '', '',
      'Enter an integer value for parameter A.');
    Driver.ExpectedCount := 0;
    RoutineList.ItemIndex := RoutineList.Items.IndexOf('StringResult');
    RoutineList.OnClick(RoutineList);
    Timer.Enabled := True;
    Form.Menu.Items[3].Items[1].Click;
    Timer.Enabled := False;
    Check(Pos('Return value: string result' + LineEnding, Messages.Text) > 0,
      'A string-only function result was hidden: ' + Messages.Text);
    RoutineList.ItemIndex := RoutineList.Items.IndexOf('CharResult');
    RoutineList.OnClick(RoutineList);
    Form.Menu.Items[3].Items[1].Click;
    Check(Pos('Unsupported function result type "Char"', Messages.Text) > 0,
      'Unsupported scalar results must fail explicitly: ' + Messages.Text);
  finally
    Timer.Free;
    Driver.Free;
    Values.Free;
    Defaults.Free;
    Types.Free;
    Names.Free;
    Source.Free;
    Form.Free;
  end;
end;

procedure TestCallbackAbi;
var
  Source: TStringList;
  Context: TTRCompContext;
  Parameters: array of Variant;
  ReturnValue, Diagnostics, FileName: string;
  Mode: TTRCompCompilerMode;
  I: Integer;

  procedure CheckCallback(const Name: string;
    const Inputs, Expected: array of Integer);
  var
    P: Integer;
  begin
    SetLength(Parameters, Length(Inputs));
    for P := 0 to High(Inputs) do
      Parameters[P] := Inputs[P];
    Check(RunTRCompTestRoutine(FileName, Source.Text, Name, Context, Parameters,
      ReturnValue, Diagnostics, nil, nil, Mode) and (ReturnValue = ''),
      Name + ' callback invocation failed: ' + Diagnostics);
    for P := 0 to High(Inputs) do
      Check((Parameters[P] = Expected[P]) and
        (Pos(Format('Buffer %d: input 0, output %d',
          [10 + P, Inputs[P]]) + LineEnding, Diagnostics) > 0),
        Name + ' callback reordered arguments or used the wrong value/var mode: ' +
        Diagnostics);
  end;
begin
  Source := TStringList.Create;
  try
    FileName := IncludeTrailingPathDelimiter(
      ExtractFilePath(ParamStr(0))) + 'TRCompScalars.trp';
    Source.LoadFromFile(FileName);
    for Mode := Low(TTRCompCompilerMode) to High(TTRCompCompilerMode) do begin
      InitializeContext(Context);
      Check(ValidateTRPSource(FileName, Source.Text, Diagnostics, Mode),
        'ABI fixture callback declarations were rejected: ' + Diagnostics);
      CheckCallback('Assignment', [-7], [4]);
      CheckCallback('Placement', [-7], [6]);
      CheckCallback('Attack', [-7, -11], [10, 8]);
      CheckCallback('Occupation', [-7, -11, 5], [-7, -11, 28]);
      CheckCallback('Fortification', [-7, -11, 5], [22, 20, 42]);
      Context.CurrentPlayer := 2;
      Context.PlayerActive[2] := True;
      Context.PlayerName[2] := 'Probe Two';
      for I := 1 to MAXTERRITORIES do begin
        if I < 14 then
          Context.TerritoryOwner[I] := 1
        else
          Context.TerritoryOwner[I] := 2;
        Context.TerritoryArmies[I] := 3;
      end;
      SetLength(Parameters, 0);
      Check(RunTRCompTestRoutine(FileName, Source.Text, 'NativeAbi', Context, Parameters,
        ReturnValue, Diagnostics, nil, nil, Mode) and (ReturnValue = '31') and
        (Pos('Buffer 498: input 0, output 31', Diagnostics) > 0),
        'Native string/Boolean/Double or five-argument var binding failed: ' +
        Diagnostics + ' (result ' + ReturnValue + ')');
    end;
  finally
    Source.Free;
  end;
end;

procedure TestStateConstants;
const
  Continents: array[1..42] of Integer =
    (1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 2, 2,
     4, 4, 4, 4, 4, 4, 3, 3, 3, 3, 3, 3, 3,
     5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 6, 6, 6, 6);
  Bonuses: array[1..6] of Integer = (5, 2, 5, 3, 7, 2);
var
  Context: TTRCompContext;
  Source: TStringList;
  Parameters: array of Variant;
  ReturnValue, Diagnostics: string;
  Mode: TTRCompCompilerMode;
  I: Integer;
begin
  Source := TStringList.Create;
  try
    Source.LoadFromFile(IncludeTrailingPathDelimiter(
      ExtractFilePath(ParamStr(0))) + 'TRCompScalars.trp');
    InitializeContext(Context);
    Context.CurrentPlayer := 2;
    for I := 1 to MAXPLAYERS do
      Context.PlayerActive[I] := True;
    for I := 1 to MAXTERRITORIES do
      if I < 14 then
        Context.TerritoryOwner[I] := 1
      else
        Context.TerritoryOwner[I] := 2;
    Context.PlayerHasSnapshotTradeValue[2] := True;
    Context.PlayerSnapshotTradeValue[2] := 17;
    Context.PlayerCards[2, caInf] := 1;
    Context.PlayerCards[2, caArt] := 2;
    Context.Buffers[500] := 333;
    SetLength(Parameters, 0);
    for Mode := Low(TTRCompCompilerMode) to High(TTRCompCompilerMode) do begin
      Check(RunTRCompTestRoutine('scalars.trp', Source.Text, 'StateConstants',
        Context, Parameters, ReturnValue, Diagnostics, nil, nil, Mode),
        'State comparison failed: ' + Diagnostics);
      for I := Low(Continents) to High(Continents) do
        Check(Pos(Format('Buffer %d: input 0, output %d',
          [100 + I, Continents[I]]) + LineEnding, Diagnostics) > 0,
          'Historical continent membership differs for territory ' +
          IntToStr(I) + ': ' + Diagnostics);
      for I := Low(Bonuses) to High(Bonuses) do
        Check(Pos(Format('Buffer %d: input 0, output %d',
          [200 + I, Bonuses[I]]) + LineEnding, Diagnostics) > 0,
          'Historical continent bonus differs: ' + Diagnostics);
      Check((Pos('Buffer 1: input 10, output 2', Diagnostics) > 0) and
        (Pos('Buffer 4: input 0, output 17', Diagnostics) > 0) and
        (Pos('Buffer 5: input 0, output 3', Diagnostics) > 0) and
        (Pos('Buffer 6: input 0, output 10', Diagnostics) > 0) and
        (Pos('Buffer 7: input 0, output 333', Diagnostics) > 0) and
        (Context.Buffers[1] = 10) and (Context.Buffers[500] = 333),
        'Historical player/card/shared-buffer state differs: ' + Diagnostics);
      Context.CardTradeByCombination := True;
      Context.Conquest := True;
      Check(RunTRCompTestRoutine('scalars.trp', Source.Text, 'StateConstants',
        Context, Parameters, ReturnValue, Diagnostics, nil, nil, Mode) and
        (Pos('Buffer 2: input 0, output 1', Diagnostics) > 0) and
        (Pos('Buffer 3: input 0, output 1', Diagnostics) > 0) and
        (Pos('Buffer 4:', Diagnostics) = 0),
        'Combination rule must mask imported CTIV without clearing conquest: ' +
        Diagnostics);
      Context.CardTradeByCombination := False;
      Context.Conquest := False;
    end;
  finally
    Source.Free;
  end;
end;

procedure TestPerPlayerBuffers;
var
  Form: TfTRCompContext;
  Context: TTRCompContext;
  Grid: TStringGrid;
  Player: TComboBox;
  Mode: TCheckBox;
  ClearButton: TButton;
  Parameters: array of Variant;
  ReturnValue, Diagnostics: string;
  I: Integer;
begin
  InitializeContext(Context);
  Context.PlayerActive[2] := True;
  Context.Buffers[MAXBUFFER] := 4;
  Form := TfTRCompContext.Create(nil);
  try
    Form.LoadContext(Context);
    Grid := nil;
    Player := nil;
    Mode := nil;
    ClearButton := nil;
    for I := 0 to Form.ComponentCount - 1 do begin
      if (Form.Components[I] is TStringGrid) and
         (TStringGrid(Form.Components[I]).Cells[0, 0] = 'Buffer') then
        Grid := TStringGrid(Form.Components[I])
      else if (Form.Components[I] is TComboBox) and
        (Form.Components[I].Name = 'CurrentPlayer') then
        Player := TComboBox(Form.Components[I])
      else if (Form.Components[I] is TCheckBox) and
        (Form.Components[I].Name = 'PerPlayerBuffers') then
        Mode := TCheckBox(Form.Components[I])
      else if (Form.Components[I] is TButton) and
        (TButton(Form.Components[I]).Caption = 'Clear all IN buffers') then
        ClearButton := TButton(Form.Components[I]);
    end;
    Check((Grid <> nil) and (Player <> nil) and (Mode <> nil) and
      (ClearButton <> nil) and not Mode.Checked,
      'Shared input mode is not the default.');
    Grid.Cells[1, 1] := '12';
    Player.ItemIndex := 1;
    Player.OnChange(Player);
    Check(Grid.Cells[1, 1] = '12',
      'Shared input changed when switching players.');
    Player.ItemIndex := 0;
    Player.OnChange(Player);
    Mode.Checked := True;
    Mode.OnChange(Mode);
    Grid.Cells[1, 1] := '21';
    Grid.Cells[1, MAXBUFFER] := '50';
    Player.ItemIndex := 1;
    Player.OnChange(Player);
    Check((Grid.Cells[1, 1] = '12') and (Grid.Cells[1, MAXBUFFER] = '4'),
      'Per-player inputs did not start from the shared input.');
    Grid.Cells[1, 1] := '32';
    ClearButton.Click;
    Check((Grid.Cells[1, 1] = '0') and (Grid.Cells[1, MAXBUFFER] = '0'),
      'Clear did not reset the selected player input.');
    Grid.Cells[1, 1] := '32';
    Player.ItemIndex := 0;
    Player.OnChange(Player);
    Check((Grid.Cells[1, 1] = '21') and (Grid.Cells[1, MAXBUFFER] = '50'),
      'Switching players lost another player''s inputs.');
    Mode.Checked := False;
    Mode.OnChange(Mode);
    Check((Grid.Cells[1, 1] = '12') and (Grid.Cells[1, MAXBUFFER] = '4'),
      'Returning to shared mode lost shared inputs.');
    Mode.Checked := True;
    Mode.OnChange(Mode);
    Check((Grid.Cells[1, 1] = '21') and (Context.Buffers[1] = 10) and
      not Context.UsePerPlayerBuffers, 'Switching modes changed saved inputs.');
    Check(Form.SaveContext(Context) and Context.UsePerPlayerBuffers and
      Context.PlayerBuffersInitialized and (Context.Buffers[1] = 12) and
      (Context.PlayerBuffers[1, 1] = 21) and
      (Context.PlayerBuffers[1, MAXBUFFER] = 50) and
      (Context.PlayerBuffers[2, 1] = 32) and
      (Context.PlayerBuffers[2, MAXBUFFER] = 0),
      'Per-player inputs were not saved independently.');
    Form.LoadContext(Context);
    Check(Mode.Checked and (Grid.Cells[1, 1] = '21'),
      'Reopening context did not restore the selected player''s inputs.');
  finally
    Form.Free;
  end;
  SetLength(Parameters, 0);
  Check(RunTRCompTestRoutine('player-buffers.trp', ValidScript, 'IncrementBuffer',
    Context, Parameters, ReturnValue, Diagnostics) and
    (Pos('Buffer 1: input 21, output 22', Diagnostics) > 0),
    'Runner did not use player 1 input: ' + Diagnostics);
  Check(RunTRCompTestRoutine('player-buffers.trp', ValidScript, 'CheckBufferBounds',
    Context, Parameters, ReturnValue, Diagnostics) and (ReturnValue = '1') and
    (Pos('Buffer 500: input 50, output 51', Diagnostics) > 0) and
    (Context.PlayerBuffers[1, MAXBUFFER] = 50),
    'Buffer boundaries or last input were incorrect: ' + Diagnostics);
  Context.CurrentPlayer := 2;
  Check(RunTRCompTestRoutine('player-buffers.trp', ValidScript, 'IncrementBuffer',
    Context, Parameters, ReturnValue, Diagnostics) and
    (Pos('Buffer 1: input 32, output 33', Diagnostics) > 0) and
    (Context.PlayerBuffers[1, 1] = 21) and
    (Context.PlayerBuffers[2, 1] = 32),
    'Runner did not preserve player 2 input: ' + Diagnostics);
end;

procedure TestContextEditing;
var
  Form: TfTRCompContext;
  EditedContext: TTRCompContext;
  Grid: TStringGrid;
  BufferGrid: TStringGrid;
  MessageMemo: TMemo;
  ScheduleGrid: TStringGrid;
  ClearButton: TButton;
  CellBounds: TRect;
  CardRule: TRadioGroup;
  Conquest: TCheckBox;
  GameStatePanel: TPanel;
  OriginalMessage: string;
  I: Integer;
  bFoundPlayerGrid, bFoundTerritoryGrid, bFoundBufferGrid: Boolean;
begin
  InitializeContext(EditedContext);
  SetupTerritories;
  OriginalMessage := 'Imported error message' + LineEnding + 'Second line';
  EditedContext.Message := OriginalMessage;
  for I := 1 to 9 do
    EditedContext.TerritoryOwner[I] := 1;
  EditedContext.PlayerColor[1] := clRed;
  EditedContext.PlayerKeepLog[1] := True;
  EditedContext.PlayerCardsHandling[1] := chAuto;
  Form := TfTRCompContext.Create(nil);
  try
    Form.LoadContext(EditedContext);
    MessageMemo := TMemo(Form.FindComponent('ContextMessage'));
    Check(MessageMemo <> nil,
      'The original Message tab field is missing.');
    Check(MessageMemo.ReadOnly and (MessageMemo.Parent is TTabSheet) and
      (TTabSheet(MessageMemo.Parent).Caption = 'Message') and
      (MessageMemo.Lines.Count = 2) and
      (MessageMemo.Lines[0] = 'Imported error message') and
      (MessageMemo.Lines[1] = 'Second line'),
      'The Message tab does not display its context text read-only.');
    bFoundPlayerGrid := False;
    bFoundTerritoryGrid := False;
    bFoundBufferGrid := False;
    BufferGrid := nil;
    ScheduleGrid := TStringGrid(Form.FindComponent('CardTradeSchedule'));
    ClearButton := nil;
    CardRule := TRadioGroup(Form.FindComponent('CardTradeValue'));
    Conquest := TCheckBox(Form.FindComponent('Conquest'));
    GameStatePanel := TPanel(Form.FindComponent('GameStateValue'));
    Check((CardRule <> nil) and (Conquest <> nil) and
      (GameStatePanel <> nil) and
      (ScheduleGrid <> nil) and (ScheduleGrid.ColCount = 2) and
      (ScheduleGrid.RowCount = 14) and
      (CardRule.Items[0] = 'Based on combination') and
      (CardRule.Items[1] = 'Based on progression') and
      (GameStatePanel.Caption = 'Assigning'),
      'Original game-state or card-rule controls are missing.');
    CardRule.ItemIndex := 0;
    Conquest.Checked := True;
    ScheduleGrid.Cells[1, 1] := '17';
    ScheduleGrid.Cells[1, 5] := '23';
    ScheduleGrid.Cells[1, 13] := '3';
    for I := 0 to Form.ComponentCount - 1 do
      if Form.Components[I] is TStringGrid then begin
        Grid := TStringGrid(Form.Components[I]);
        if Grid.Cells[0, 0] = 'Player' then begin
          Check((Grid.ColCount >= 17) and (Grid.Cells[4, 0] = 'Color') and
            (Grid.Cells[5, 0] = 'Cards') and
            (Grid.Cells[6, 0] = 'CTIV') and
            (Grid.Cells[7, 0] = 'New') and
            (Grid.Cells[8, 0] = 'Armies') and
            (Grid.Cells[9, 0] = 'Territories') and
            (Grid.Cells[10, 0] = 'Continents'),
            'Original player-grid fields are missing or out of order.');
          CellBounds := Grid.CellRect(1, 2);
          Grid.OnMouseUp(Grid, mbLeft, [], CellBounds.Left + 1,
            CellBounds.Top + 1);
          Check(Grid.Cells[1, 2] = '1',
            'Clicking the Active cell did not toggle the player state.');
          Check((Grid.Cells[3, 1] = 'test.trp') and
            (Grid.Cells[15, 1] = '1'),
            'Loading context changed the player computer override.');
          Grid.Cells[3, 1] := '';
          Grid.OnSetEditText(Grid, 3, 1, '');
          Check(Grid.Cells[15, 1] = '0',
            'Clearing the program did not select a human player.');
          Grid.Cells[3, 1] := 'other.trp';
          Grid.OnSetEditText(Grid, 3, 1, 'other.trp');
          Check(Grid.Cells[15, 1] = '1',
            'Entering a program did not select a computer player.');
          Grid.Cells[2, 1] := 'Edited player';
          Grid.Cells[4, 1] := ColorToString(clLime);
          Grid.Cells[7, 1] := '7';
          Grid.Cells[11, 1] := '1';
          Grid.Cells[12, 1] := '2';
          Grid.Cells[13, 1] := '3';
          Grid.Cells[14, 1] := '4';
          Grid.Cells[15, 1] := '0';
          Grid.Cells[16, 1] := '2';
          Grid.Cells[6, 1] := '42';
          Grid.OnSetEditText(Grid, 14, 1, '4');
          Check(Grid.Cells[5, 1] = '10',
            'Total card count did not update after a card edit.');
          bFoundPlayerGrid := True;
        end
        else if Grid.Cells[0, 0] = 'Territory' then begin
          Grid.Cells[1, 1] := '1';
          Grid.Cells[2, 1] := '4';
          bFoundTerritoryGrid := True;
        end
        else if Grid.Cells[0, 0] = 'Buffer' then begin
          Grid.Cells[1, 1] := FloatToStr(19.5);
          BufferGrid := Grid;
          bFoundBufferGrid := True;
        end;
      end;
    for I := 0 to Form.ComponentCount - 1 do
      if (Form.Components[I] is TButton) and
         (TButton(Form.Components[I]).Caption = 'Clear all IN buffers') then
        ClearButton := TButton(Form.Components[I]);
    Check(bFoundPlayerGrid and bFoundTerritoryGrid and bFoundBufferGrid,
      'Execution-context editor did not expose all editable grids.');
    Check(Form.SaveContext(EditedContext),
      'Execution-context editor rejected valid edited values.');
    Check((EditedContext.PlayerName[1] = 'Edited player') and
      (EditedContext.PlayerNewArmies[1] = 7) and
      (EditedContext.PlayerProgram[1] = 'other.trp') and
      not EditedContext.PlayerComputer[1] and
      EditedContext.PlayerActive[2] and
      (EditedContext.PlayerColor[1] = clLime) and
      (EditedContext.PlayerCards[1, caInf] = 1) and
      (EditedContext.PlayerCards[1, caArt] = 2) and
      (EditedContext.PlayerCards[1, caCav] = 3) and
      (EditedContext.PlayerCards[1, caJok] = 4) and
      EditedContext.CardTradeByCombination and EditedContext.Conquest and
      EditedContext.HasCustomCardTradeSchedule and
      (EditedContext.CardSetValues[csInf] = 17) and
      (EditedContext.ProgressiveTradeValues[1] = 23) and
      (EditedContext.ProgressiveTradeIncrement = 3) and
      EditedContext.PlayerKeepLog[1] and
      (EditedContext.PlayerCardsHandling[1] = chAuto) and
      (EditedContext.PlayerCardTrades[1] = 2) and
      EditedContext.PlayerHasSnapshotTradeValue[1] and
      (EditedContext.PlayerSnapshotTradeValue[1] = 42),
      'Execution-context editor did not save player edits.');
    Check(EditedContext.Message = OriginalMessage,
      'Saving the context changed its read-only message.');
    Check((EditedContext.TerritoryOwner[1] = 1) and
      (EditedContext.TerritoryArmies[1] = 4),
      'Execution-context editor did not save territory edits.');
    Check(Abs(EditedContext.Buffers[1] - 19.5) < 0.001,
      'Execution-context editor did not save buffer edits.');
    Form.LoadContext(EditedContext);
    Check(MessageMemo.ReadOnly and
      (MessageMemo.Lines[0] = 'Imported error message') and
      (MessageMemo.Lines[1] = 'Second line'),
      'Reopening the context changed its message text.');
    for I := 0 to Form.ComponentCount - 1 do
      if (Form.Components[I] is TStringGrid) and
         (TStringGrid(Form.Components[I]).Cells[0, 0] = 'Player') then begin
        Grid := TStringGrid(Form.Components[I]);
        Check((Grid.Cells[3, 1] = 'other.trp') and
          (Grid.Cells[15, 1] = '0'),
          'Reopening context did not preserve the explicit computer override.');
        Grid.OnSetEditText(Grid, 3, 1, 'other.trp');
        Check(Grid.Cells[15, 1] = '0',
          'An unchanged program replaced the explicit computer override.');
        Grid.Cells[3, 1] := '';
        Grid.OnSetEditText(Grid, 3, 1, '');
        Grid.Cells[3, 1] := 'other.trp';
        Grid.OnSetEditText(Grid, 3, 1, 'other.trp');
        Check(Grid.Cells[15, 1] = '0',
          'Reverting a program edit did not restore the computer override.');
        Check((Grid.Cells[5, 1] = '10') and
          (Grid.Cells[8, 1] = '12') and (Grid.Cells[9, 1] = '9') and
          (Grid.Cells[10, 1] = '1'),
          'Original player-grid card or map statistics were not calculated.');
        Grid.Cells[7, 1] := '8';
        Break;
      end;
    Check(Form.SaveContext(EditedContext),
      'Execution-context editor rejected a second edit to the same context.');
    Check((EditedContext.PlayerName[1] = 'Edited player') and
      (EditedContext.PlayerNewArmies[1] = 8) and
      not EditedContext.PlayerComputer[1] and
      (EditedContext.PlayerCardTrades[1] = 2) and
      (EditedContext.PlayerSnapshotTradeValue[1] = 42) and
      (EditedContext.TerritoryArmies[1] = 4) and
      (Abs(EditedContext.Buffers[1] - 19.5) < 0.001),
      'Editing the context a second time discarded existing inputs.');
    Check((BufferGrid <> nil) and (ClearButton <> nil),
      'Clear input buffers control is missing.');
    BufferGrid.Cells[1, 2] := 'invalid';
    BufferGrid.Cells[1, MAXBUFFER] := '123';
    ClearButton.Click;
    Check((BufferGrid.Cells[1, 1] = '0') and
      (BufferGrid.Cells[1, 2] = '0') and
      (BufferGrid.Cells[1, MAXBUFFER] = '0') and
      (Abs(EditedContext.Buffers[1] - 19.5) < 0.001),
      'Clearing buffers changed the saved context or missed an input.');
    Check(Form.SaveContext(EditedContext),
      'Cleared input buffers were not accepted.');
    for I := 1 to MAXBUFFER do
      Check(EditedContext.Buffers[I] = 0, 'An input buffer was not cleared.');
    Check((EditedContext.PlayerName[1] = 'Edited player') and
      (EditedContext.TerritoryArmies[1] = 4),
      'Clearing buffers changed unrelated context.');
    for I := 1 to MAXTERRITORIES do
      EditedContext.TerritoryOwner[I] := 1;
    Form.LoadContext(EditedContext);
    Check(GameStatePanel.Caption = 'Playing',
      'Game state did not update after every territory was assigned.');
  finally
    Form.Free;
  end;
end;

procedure TestContextLifecycle;
var
  Context: TTRCompContext;
  Driver: TContextLifecycleDriver;
  Timer: TTimer;
  Accepted: Boolean;
begin
  InitializeContext(Context);
  SetupTerritories;
  Context.PlayerName[1] := 'Initial player';
  Context.TerritoryArmies[1] := 4;
  Context.Message := 'Keep this message';
  Driver := TContextLifecycleDriver.Create;
  Timer := TTimer.Create(nil);
  try
    Timer.Interval := 25;
    Timer.OnTimer := Driver.HandleTimer;

    Driver.ModalResultValue := mrCancel;
    Driver.ExpectedPlayerName := 'Initial player';
    Driver.ExpectedTerritoryArmies := '4';
    Driver.NewPlayerName := 'Discarded player';
    Driver.NewTerritoryArmies := '9';
    Timer.Enabled := True;
    try
      Accepted := EditTRCompContext(Context, False);
    finally
      Timer.Enabled := False;
    end;
    Check(Driver.SawContext, 'Cancel: context dialog was not seen by the driver.');
    Check(Driver.Failure = '', 'Cancel: context driver failed: ' + Driver.Failure);
    Check(not Accepted, 'Cancel: context dialog unexpectedly returned OK.');
    Check(Context.PlayerName[1] = 'Initial player',
      'Cancel changed the player name to "' + Context.PlayerName[1] + '".');
    Check(Context.TerritoryArmies[1] = 4,
      'Cancel changed territory armies to ' + IntToStr(Context.TerritoryArmies[1]) + '.');
    Check(Context.Message = 'Keep this message',
      'Cancel changed the context message to "' + Context.Message + '".');

    Driver.SawContext := False;
    Driver.Failure := '';
    Driver.ExpectedPlayerName := 'Initial player';
    Driver.ExpectedTerritoryArmies := '4';
    Driver.NewPlayerName := 'Accepted player';
    Driver.NewTerritoryArmies := '7';
    Driver.ModalResultValue := mrOk;
    Timer.Enabled := True;
    try
      Accepted := EditTRCompContext(Context, False);
    finally
      Timer.Enabled := False;
    end;
    Check(Driver.SawContext, 'Accept: context dialog was not seen by the driver.');
    Check(Driver.Failure = '', 'Accept: context driver failed: ' + Driver.Failure);
    Check(Accepted, 'Accept: context dialog did not return OK.');
    Check(Context.PlayerName[1] = 'Accepted player',
      'Accept left player name as "' + Context.PlayerName[1] + '".');
    Check(Context.TerritoryArmies[1] = 7,
      'Accept left territory armies as ' + IntToStr(Context.TerritoryArmies[1]) + '.');
    Check(Context.Message = 'Keep this message',
      'Accept changed the context message to "' + Context.Message + '".');

    Driver.SawContext := False;
    Driver.Failure := '';
    Driver.ExpectedPlayerName := 'Accepted player';
    Driver.ExpectedTerritoryArmies := '7';
    Driver.NewPlayerName := '';
    Driver.NewTerritoryArmies := '';
    Driver.ModalResultValue := mrCancel;
    Timer.Enabled := True;
    try
      Accepted := EditTRCompContext(Context, False);
    finally
      Timer.Enabled := False;
    end;
    Check(Driver.SawContext, 'Reopen: context dialog was not seen by the driver.');
    Check(Driver.Failure = '', 'Reopen: context driver failed: ' + Driver.Failure);
    Check(not Accepted, 'Reopen: context dialog unexpectedly returned OK.');
    Check(Context.PlayerName[1] = 'Accepted player',
      'Reopen changed the player name to "' + Context.PlayerName[1] + '".');
    Check(Context.TerritoryArmies[1] = 7,
      'Reopen changed territory armies to ' + IntToStr(Context.TerritoryArmies[1]) + '.');

    Context.PlayerProgram[1] := '';
    Context.PlayerComputer[1] := False;
    Driver.SawContext := False;
    Driver.Failure := '';
    Driver.EditProgram := True;
    Driver.NewProgram := 'edited.trp';
    Driver.ModalResultValue := mrOk;
    Timer.Enabled := True;
    try
      Accepted := EditTRCompContext(Context, False);
    finally
      Timer.Enabled := False;
    end;
    Check(Accepted and Driver.SawContext and (Driver.Failure = '') and
      (Context.PlayerProgram[1] = 'edited.trp') and Context.PlayerComputer[1],
      'Accepting a program edit did not update player type: ' + Driver.Failure +
      ' accepted=' + BoolToStr(Accepted, True) + ' program="' +
      Context.PlayerProgram[1] + '" computer=' +
      BoolToStr(Context.PlayerComputer[1], True));
    Context.PlayerComputer[1] := False;
    Driver.SawContext := False;
    Driver.Failure := '';
    Timer.Enabled := True;
    try
      Accepted := EditTRCompContext(Context, False);
    finally
      Timer.Enabled := False;
    end;
    Check(Accepted and Driver.SawContext and (Driver.Failure = '') and
      (Context.PlayerProgram[1] = 'edited.trp') and not Context.PlayerComputer[1],
      'Opening an unchanged program reset its computer override: ' +
      Driver.Failure);
  finally
    Timer.Free;
    Driver.Free;
  end;
end;

procedure TestCustomTradeSchedule;
const
  ScriptSource =
    'function ReadTradeValue: integer; begin' +
    ' Result := PCardTurnInValue(PMe); end; begin end.';
var
  Context: TTRCompContext;
  Parameters: array of Variant;
  SavedSetValues: TCardSetValues;
  SavedTradeValues: TProgressiveTradeValues;
  SavedIncrement: Integer;
  CardSet: TCardsSet;
  I: Integer;
  ReturnValue, Diagnostics: string;
begin
  InitializeContext(Context);
  Context.CardTradeByCombination := False;
  Context.HasCustomCardTradeSchedule := True;
  Context.ProgressiveTradeIncrement := 3;
  for CardSet := Low(TCardsSet) to High(TCardsSet) do
    Context.CardSetValues[CardSet] := 40 + Ord(CardSet);
  for I := 1 to 8 do
    Context.ProgressiveTradeValues[I] := 20 + I;
  Context.PlayerHasSnapshotTradeValue[1] := False;
  SavedSetValues := RSetValue;
  SavedTradeValues := RTradeValue;
  SavedIncrement := RValueInc;
  try
    RSetValue[csInf] := 99;
    RTradeValue[1] := 98;
    RValueInc := 97;
    SetLength(Parameters, 0);
    Check(RunTRCompTestRoutine('card-schedule.trp', ScriptSource, 'ReadTradeValue',
      Context, Parameters, ReturnValue, Diagnostics) and
      (ReturnValue = '21') and (RSetValue[csInf] = 99) and
      (RTradeValue[1] = 98) and (RValueInc = 97),
      'Custom first progressive trade value or rule restoration failed: ' +
      Diagnostics);
    Context.PlayerCardTrades[1] := 9;
    Check(RunTRCompTestRoutine('card-schedule.trp', ScriptSource, 'ReadTradeValue',
      Context, Parameters, ReturnValue, Diagnostics) and
      (ReturnValue = '34') and (RTradeValue[1] = 98) and
      (RValueInc = 97),
      'Custom progressive increment or repeated-run restoration failed: ' +
      Diagnostics);
    Context.ProgressiveTradeValues[1] := -1;
    Check(not RunTRCompTestRoutine('card-schedule.trp', ScriptSource, 'ReadTradeValue',
      Context, Parameters, ReturnValue, Diagnostics) and
      (Pos('nonnegative', Diagnostics) > 0),
      'Negative custom trade schedule value was not rejected.');
  finally
    RSetValue := SavedSetValues;
    RTradeValue := SavedTradeValues;
    RValueInc := SavedIncrement;
  end;
end;

procedure TestContextMap;
var
  Form: TfTRCompContext;
  Context: TTRCompContext;
  Image: TImage;
  Grid: TStringGrid;
  QuickPlayer: TComboBox;
  QuickArmies: TEdit;
  BaseMap: TBitmap;
  Driver: TCallbackDialogDriver;
  Timer: TTimer;
  I, X, Y: Integer;
  Failed: Boolean;
  HasArmyOverlay: Boolean;
  MapFile: string;
begin
  InitializeContext(Context);
  MapFile := ExpandFileName('maps' + PathDelim + 'std_map_small.trm');
  Context.MapFile := MapFile;
  Context.PlayerColor[1] := clLime;
  Context.PlayerColor[2] := clAqua;
  Context.PlayerColor[3] := clYellow;
  Context.TerritoryOwner[1] := 1;
  Context.TerritoryArmies[1] := 9;
  Context.TerritoryArmies[2] := 5;
  Form := TfTRCompContext.Create(nil);
  BaseMap := TBitmap.Create;
  Driver := TCallbackDialogDriver.Create;
  Timer := TTimer.Create(nil);
  try
    BaseMap.LoadFromFile(ChangeFileExt(MapFile, '.bmp'));
    Form.LoadContext(Context);
    Image := nil;
    Grid := nil;
    for I := 0 to Form.ComponentCount - 1 do begin
      if Form.Components[I] is TImage then
        Image := TImage(Form.Components[I])
      else if (Form.Components[I] is TStringGrid) and
        (TStringGrid(Form.Components[I]).Cells[0, 0] = 'Territory') then
        Grid := TStringGrid(Form.Components[I]);
    end;
    Check((Image <> nil) and (Grid <> nil) and
      (Image.Picture.Bitmap.Width > 0), 'Map artwork was not displayed.');
    Check(ColorToRGB(Image.Picture.Bitmap.Canvas.Pixels[16, 53]) =
      ColorToRGB(clLime),
      'Territory owner color was not drawn over the map artwork.');
    HasArmyOverlay := False;
    for Y := 74 to 92 do
      for X := 72 to 100 do
        if Image.Picture.Bitmap.Canvas.Pixels[X, Y] <>
           BaseMap.Canvas.Pixels[X, Y] then
          HasArmyOverlay := True;
    Check(HasArmyOverlay, 'Territory army counts were not drawn on the map.');
    QuickPlayer := Form.FindComponent('QuickAssignPlayer') as TComboBox;
    QuickArmies := Form.FindComponent('QuickAssignArmies') as TEdit;
    Check((QuickPlayer <> nil) and (QuickArmies <> nil),
      'Quick-assignment controls are missing.');
    QuickPlayer.ItemIndex := 2;
    QuickArmies.Text := '7';
    Grid.Row := 2;
    Image.OnMouseDown(Image, mbLeft, [], 16, 53);
    Check((Grid.Row = 1) and (Grid.Cells[1, 1] = '2') and
      (Grid.Cells[2, 1] = '7'),
      'Clicking Alaska did not apply the quick assignment.');
    Check(ColorToRGB(Image.Picture.Bitmap.Canvas.Pixels[16, 53]) =
      ColorToRGB(clAqua),
      'Quick assignment did not refresh the map owner color.');
    QuickPlayer.ItemIndex := 0;
    Image.OnMouseDown(Image, mbLeft, [], 16, 53);
    Check((Grid.Cells[1, 1] = '0') and (Grid.Cells[2, 1] = '0'),
      'Quick unassignment did not clear the owner and armies.');
    Check(Image.Picture.Bitmap.Canvas.Pixels[16, 53] =
      BaseMap.Canvas.Pixels[16, 53],
      'Quick unassignment did not restore the map artwork.');
    Driver.TerritoryOwner := 3;
    Driver.TerritoryArmies := 11;
    Timer.Interval := 50;
    Timer.OnTimer := Driver.HandleTerritoryTimer;
    Timer.Enabled := True;
    try
      Image.OnMouseDown(Image, mbRight, [], 16, 53);
    finally
      Timer.Enabled := False;
    end;
    Check(Driver.SawTerritory and (Driver.Failure = '') and
      (Grid.Cells[1, 1] = '3') and (Grid.Cells[2, 1] = '11') and
      (ColorToRGB(Image.Picture.Bitmap.Canvas.Pixels[16, 53]) =
        ColorToRGB(clYellow)),
      'The right-click territory dialog did not apply and render its edits: ' +
      Driver.Failure);
    Grid.Cells[1, 1] := '1';
    Grid.Cells[2, 1] := '9';
    Check(Form.SaveContext(Context), 'Map context could not be saved.');
    Check((Context.MapFile = MapFile) and
      (Context.TerritoryOwner[1] = 1) and (Context.TerritoryArmies[1] = 9),
      'Map selection or territory edits were not saved.');
    Failed := False;
    try
      Form.LoadMapFile(MapFile + '.missing.trm');
    except
      on E: Exception do Failed := True;
    end;
    Check(Failed and Form.SaveContext(Context) and (Context.MapFile = MapFile),
      'A failed map load changed the selected map.');
    Form.LoadContext(Context);
    Check(Image.Picture.Bitmap.Width > 0, 'Selected map was not retained.');
  finally
    Timer.Free;
    Driver.Free;
    BaseMap.Free;
    Form.Free;
  end;
  Form := TfTRCompContext.Create(nil);
  try
    Form.LoadContext(Context);
    Image := nil;
    for I := 0 to Form.ComponentCount - 1 do
      if Form.Components[I] is TImage then
        Image := TImage(Form.Components[I]);
    Check((Image <> nil) and (Image.Picture.Bitmap.Width > 0),
      'Selected map was not restored in a new context editor.');
  finally
    Form.Free;
  end;
end;

procedure TestVectorContextMap;
var
  Form: TfTRCompContext;
  Context: TTRCompContext;
  Source: TStringList;
  Image: TImage;
  Grid: TStringGrid;
  Bitmap: TBitmap;
  TempName, MapName, SVGName, BMPName: string;
  I: Integer;
begin
  TempName := GetTempFileName(GetTempDir, 'trm');
  if FileExists(TempName) and not DeleteFile(TempName) then
    raise Exception.Create('Could not prepare vector map fixture.');
  MapName := TempName + '.trm';
  SVGName := TempName + '.svg';
  BMPName := TempName + '.bmp';
  Source := TStringList.Create;
  Form := TfTRCompContext.Create(nil);
  Bitmap := TBitmap.Create;
  try
    Source.Text := '<svg xmlns="http://www.w3.org/2000/svg" width="100" ' +
      'height="80" viewBox="0 0 100 80">' +
      '<path d="M 5,5 L 95,5 L 95,75 L 5,75 Z" fill="#cc2211"/></svg>';
    Source.SaveToFile(SVGName);
    Source.Text := '[Map]' + LineEnding + 'VectorFile=' +
      ExtractFileName(SVGName) + LineEnding + '[Territory_1]' + LineEnding +
      'Color=1123020' + LineEnding;
    Source.SaveToFile(MapName);
    InitializeContext(Context);
    Form.LoadContext(Context);
    Form.LoadMapFile(MapName);
    Image := nil;
    Grid := nil;
    for I := 0 to Form.ComponentCount - 1 do begin
      if Form.Components[I] is TImage then
        Image := TImage(Form.Components[I])
      else if (Form.Components[I] is TStringGrid) and
        (TStringGrid(Form.Components[I]).Cells[0, 0] = 'Territory') then
        Grid := TStringGrid(Form.Components[I]);
    end;
    Check((Image <> nil) and (Grid <> nil) and
      (Image.Picture.Bitmap.Width > 0), 'Vector map was not displayed.');
    Grid.Row := 2;
    Image.OnMouseDown(Image, mbLeft, [], 30, 30);
    Check(Grid.Row = 1, 'Clicking a vector territory did not select its row.');

    Bitmap.SetSize(100, 80);
    Bitmap.Canvas.Brush.Color := clWhite;
    Bitmap.Canvas.FillRect(0, 0, 100, 80);
    Bitmap.SaveToFile(BMPName);
    Source.Text := '[Map]' + LineEnding + 'VectorFile=' +
      ExtractFileName(SVGName) + LineEnding + 'BackgroundFile=' +
      ExtractFileName(BMPName) + LineEnding + '[Territory_1]' + LineEnding +
      'Color=1123020' + LineEnding;
    Source.SaveToFile(MapName);
    Form.LoadMapFile(MapName);
    Check((Image.Picture.Bitmap.Width = 100) and
      (Image.Picture.Bitmap.Height = 80),
      'Vector map with bitmap background was not displayed.');
    Grid.Row := 2;
    Image.OnMouseDown(Image, mbLeft, [], 30, 30);
    Check(Grid.Row = 1, 'Vector overlay territory could not be selected.');
  finally
    Bitmap.Free;
    Form.Free;
    Source.Free;
    if FileExists(MapName) then DeleteFile(MapName);
    if FileExists(SVGName) then DeleteFile(SVGName);
    if FileExists(BMPName) then DeleteFile(BMPName);
  end;
end;

procedure TestRandomTerritoryAssignment;
var
  Form: TfTRCompContext;
  Context: TTRCompContext;
  Players, Territories, Grid: TStringGrid;
  I, Owner, Armies: Integer;
  SavedSeed: Cardinal;
  Notice, BeforeOwner, BeforeArmies: string;
begin
  InitializeContext(Context);
  Context.PlayerActive[1] := False;
  Context.PlayerActive[2] := True;
  Context.PlayerActive[10] := True;
  Form := TfTRCompContext.Create(nil);
  try
    Form.LoadContext(Context);
    Players := nil;
    Territories := nil;
    for I := 0 to Form.ComponentCount - 1 do
      if Form.Components[I] is TStringGrid then begin
        Grid := TStringGrid(Form.Components[I]);
        if Grid.Cells[0, 0] = 'Player' then
          Players := Grid
        else if Grid.Cells[0, 0] = 'Territory' then
          Territories := Grid;
      end;
    Check((Players <> nil) and (Territories <> nil), 'Map grids are missing.');
    SavedSeed := RandSeed;
    RandSeed := 1729;
    Check(Form.RandomizeTerritories('8', Notice) and (Notice = ''),
      'Random assignment rejected valid input.');
    Check(RandSeed <> 1729,
      'Random assignment did not consume the shared random-number stream.');
    RandSeed := SavedSeed;
    for I := 1 to MAXTERRITORIES do begin
      Owner := StrToInt(Territories.Cells[1, I]);
      Armies := StrToInt(Territories.Cells[2, I]);
      Check((Owner in [2, 10]) and (Armies >= 1) and (Armies <= 8),
        'Random assignment chose an inactive player or an invalid army count.');
    end;
    Players.Cells[1, 2] := '0';
    Check(Form.RandomizeTerritories('0', Notice) and (Notice <> ''),
      'Random assignment did not report its minimum army default.');
    for I := 1 to MAXTERRITORIES do
      Check((Territories.Cells[1, I] = '10') and
        (Territories.Cells[2, I] = '1'),
        'Single-player or minimum-army assignment failed.');
    BeforeOwner := Territories.Cells[1, 1];
    BeforeArmies := Territories.Cells[2, 1];
    Players.Cells[1, 10] := '0';
    Check(not Form.RandomizeTerritories('8', Notice) and (Notice <> '') and
      (Territories.Cells[1, 1] = BeforeOwner) and
      (Territories.Cells[2, 1] = BeforeArmies),
      'No-active-player assignment did not report an error or changed the map.');
    Players.Cells[1, 2] := 'invalid';
    Check(not Form.RandomizeTerritories('8', Notice) and (Notice <> '') and
      (Territories.Cells[1, 1] = BeforeOwner),
      'Invalid player state did not reject random assignment.');
  finally
    Form.Free;
  end;
end;

procedure TestSnapshotImport;
var
  TempName, FileName, SnapshotRoot, DumpDirectory, SnapshotFileName,
    OldAppPath, SnapshotMessage, Limitations, ErrorMessage,
    ExpectedMapFile: string;
  OldFormatSettings: TFormatSettings;
  Source: TStringList;
  Context: TTRCompContext;
  RoundTripContext: TTRCompContext;
  Form: TfTRCompContext;
  Parameters: array of Variant;
  ReturnValue, Diagnostics, ScriptSource: string;
  bSuccess: Boolean;
  Search: TSearchRec;
begin
  TempName := GetTempFileName(GetTempDir(False), 'trd');
  FileName := ChangeFileExt(TempName, '.trd');
  SnapshotRoot := ChangeFileExt(TempName, '.snapshots');
  DumpDirectory := IncludeTrailingPathDelimiter(SnapshotRoot) + 'Dump';
  OldAppPath := sG_AppPath;
  Source := TStringList.Create;
  try
    if FileExists(TempName) and not DeleteFile(TempName) then
      raise Exception.Create('Could not prepare a temporary TRD snapshot.');
    if not CreateDir(SnapshotRoot) then
      raise Exception.Create('Could not create temporary snapshot output.');
    sG_AppPath := SnapshotRoot;
    InitializeContext(Context);
    ExpectedMapFile := ExpandFileName(IncludeTrailingPathDelimiter(
      ExtractFilePath(ParamStr(0))) + '..\maps\std_map_small.trm');
    Context.MapFile := ExpectedMapFile;
    Context.Conquest := True;
    Source.Text := '[Status]' + LineEnding + 'Turn=2' + LineEnding +
      'FirstTurn=7' + LineEnding + 'Rank=8' + LineEnding +
      'TurnList2=3' + LineEnding +
      'ErrorMsg=first\nsecond' + LineEnding +
      '[Map]' + LineEnding + 'File=ignored-map.trm' + LineEnding +
      '[Rules]' + LineEnding + 'CardUsage=1' + LineEnding +
      'InitArmies2=99' + LineEnding + 'ArtSetValue=88' + LineEnding +
      '[Player1]' + LineEnding + 'Color=255' + LineEnding +
      'Log=1' + LineEnding + 'AutoCards=2' + LineEnding +
      'Computer=1' + LineEnding + 'PrgFile=computer.trp' + LineEnding +
      'ULog=1' + LineEnding +
      '[Player2]' + LineEnding + 'Name=Tester' + LineEnding +
      'Active=1' + LineEnding + 'Computer=0' + LineEnding +
      'Color=' + IntToStr(Integer(clGreen)) + LineEnding + 'Log=0' +
      LineEnding +
      'AutoCards=0' + LineEnding +
      'PrgFile=human.trp' + LineEnding + 'NewArmy=3' + LineEnding +
      'Rank=6' + LineEnding +
      'Cards=1234' + LineEnding + 'CardTrades=3' + LineEnding +
      'CTIV=42' + LineEnding + 'Buffer1=2.5' + LineEnding +
      'USnapShot=1' + LineEnding + 'ULog=1' + LineEnding +
      'UMessage=1' + LineEnding + 'UDialog=1' + LineEnding +
      '[Territory]' + LineEnding + 'Owner1=2' + LineEnding + 'Army1=7';
    Source.SaveToFile(FileName);

    Check(LoadTRCompSnapshot(FileName, Context, SnapshotMessage, Limitations,
      ErrorMessage), 'Valid TRD snapshot was rejected: ' + ErrorMessage);
    Check((Context.PlayerColor[1] = clRed) and Context.PlayerKeepLog[1] and
      (Context.PlayerCardsHandling[1] = chAuto) and
      (Context.PlayerColor[2] = clGreen) and
      not Context.PlayerKeepLog[2] and
      (Context.PlayerCardsHandling[2] = chManual),
      'Snapshot player color/log/card handling were not imported.');
    Check((Context.CurrentPlayer = 2) and
      not Context.CardTradeByCombination and Context.PlayerActive[2] and
      not Context.PlayerComputer[2] and
      (Context.PlayerName[2] = 'Tester') and
      (Context.PlayerProgram[1] = 'computer.trp') and
      (Context.PlayerProgram[2] = '') and
      (Context.PlayerNewArmies[2] = 3) and
      (Context.PlayerCardTrades[2] = 3) and
      Context.PlayerHasSnapshotTradeValue[2] and
      (Context.PlayerSnapshotTradeValue[2] = 42) and
      Context.PlayerLogEnabled[1] and not Context.PlayerMessageEnabled[1] and
      Context.PlayerSnapshotEnabled[2] and Context.PlayerLogEnabled[2] and
      Context.PlayerMessageEnabled[2] and Context.PlayerDialogEnabled[2] and
      (Context.MapFile = ExpectedMapFile),
      'Snapshot player or card-rule values were not imported.');
    Check((Context.PlayerCards[2, caInf] = 1) and
      (Context.PlayerCards[2, caArt] = 2) and
      (Context.PlayerCards[2, caCav] = 3) and
      (Context.PlayerCards[2, caJok] = 4) and
      (Context.Buffers[1] = 2.5) and
      (Context.TerritoryOwner[1] = 2) and
      (Context.TerritoryArmies[1] = 7) and Context.Conquest,
      'Snapshot cards, buffer, territory, or unchanged context were incorrect.');
    Check((SnapshotMessage = 'first' + LineEnding + 'second') and
      (Context.Message = SnapshotMessage) and (Limitations <> ''),
      'Snapshot message or import limitations were not reported.');

    Form := TfTRCompContext.Create(nil);
    try
      Form.LoadContext(Context);
      Check(Form.SaveContext(Context) and Context.PlayerLogEnabled[1] and
        Context.PlayerSnapshotEnabled[2] and Context.PlayerLogEnabled[2] and
        Context.PlayerMessageEnabled[2] and Context.PlayerDialogEnabled[2],
        'Editing context lost imported utility flags.');
    finally
      Form.Free;
    end;
    ScriptSource := ValidScript;
    SetLength(Context.ActionEvents, 1);
    Context.ActionEvents[0][AF_KIND] := AK_TURN_START;
    Context.ActionEvents[0][AF_PLAYER] := 2;
    Context.ActionHistoryGameID := 'snapshot-history';
    Context.ActionHistoryFromStart := True;
    SetLength(Parameters, 0);
    bSuccess := RunTRCompTestRoutine('snapshot-test.trp', ScriptSource,
      'ImportedUtilityFlags', Context, Parameters, ReturnValue, Diagnostics);
    Check(bSuccess and (Pos('Message: imported-message', Diagnostics) > 0) and
      (Pos('Log: imported-log', Diagnostics) > 0) and
      (Pos('Dialog requested: imported-dialog', Diagnostics) > 0) and
      (Pos('Snapshot saved: ', Diagnostics) > 0) and
      Context.PlayerSnapshotEnabled[2] and Context.PlayerMessageEnabled[2],
      'Imported utility flags or snapshot creation failed: ' + Diagnostics);
    SnapshotFileName := Trim(Copy(Diagnostics,
      Pos('Snapshot saved: ', Diagnostics) + Length('Snapshot saved: '),
      MaxInt));
    Check(FileExists(SnapshotFileName),
      'Snapshot output file was not created: ' + SnapshotFileName);
    InitializeContext(RoundTripContext);
    Check(LoadTRCompSnapshot(SnapshotFileName, RoundTripContext,
      SnapshotMessage, Limitations, ErrorMessage) and
      (RoundTripContext.CurrentPlayer = 2) and
      (RoundTripContext.PlayerName[2] = 'Tester') and
      (RoundTripContext.TerritoryOwner[1] = 2) and
      (RoundTripContext.TerritoryArmies[1] = 7) and
      (RoundTripContext.Buffers[1] = 2.5) and
      (Length(RoundTripContext.ActionEvents) = 1) and
      (RoundTripContext.ActionEvents[0][AF_KIND] = AK_TURN_START) and
      (RoundTripContext.ActionHistoryGameID = 'snapshot-history') and
      RoundTripContext.ActionHistoryFromStart and
      (SnapshotMessage = 'imported-snapshot'),
      'Created TRD snapshot did not round-trip: ' + ErrorMessage);
    Context.CurrentPlayer := 1;
    bSuccess := RunTRCompTestRoutine('snapshot-test.trp', ScriptSource,
      'ImportedUtilityFlags', Context, Parameters, ReturnValue, Diagnostics);
    Check(bSuccess and (Pos('Log: imported-log', Diagnostics) > 0) and
      (Pos('Message: imported-message', Diagnostics) = 0) and
      (Pos('Dialog requested: imported-dialog', Diagnostics) = 0) and
      (Pos('Snapshot saved: ', Diagnostics) = 0),
      'Utility flags did not follow the current player: ' + Diagnostics);
    Context.CurrentPlayer := 2;
    bSuccess := RunTRCompTestRoutine('snapshot-test.trp', ScriptSource,
      'SnapshotContextValue', Context, Parameters, ReturnValue, Diagnostics);
    Check(bSuccess and (ReturnValue = '42'),
      'Imported human status or CTIV was not available to the script: ' +
      Diagnostics);
    Context.CardTradeByCombination := True;
    bSuccess := RunTRCompTestRoutine('snapshot-test.trp', ScriptSource,
      'SnapshotContextValue', Context, Parameters, ReturnValue, Diagnostics);
    Check(bSuccess and (ReturnValue = '0'),
      'Snapshot CTIV overrode combination-based card rules: ' + Diagnostics);
    Context.CardTradeByCombination := False;
    Context.PlayerComputer[2] := True;
    bSuccess := RunTRCompTestRoutine('snapshot-test.trp', ScriptSource,
      'SnapshotContextValue', Context, Parameters, ReturnValue, Diagnostics);
    Check(bSuccess and (ReturnValue = '-1'),
      'Edited player computer status was not reflected in the script: ' + Diagnostics);
    Context.PlayerComputer[2] := False;
    Context.UsePerPlayerBuffers := True;
    Context.PlayerBuffersInitialized := True;
    Context.PlayerBuffers[1, 1] := 11;
    Context.PlayerBuffers[2, 1] := 99;
    Check(LoadTRCompSnapshot(FileName, Context, SnapshotMessage, Limitations,
      ErrorMessage) and (Context.PlayerBuffers[1, 1] = 11) and
      (Context.PlayerBuffers[2, 1] = 2.5) and (Context.Buffers[1] = 2.5),
      'Snapshot did not update only the current player''s input: ' + ErrorMessage);
    Context.UsePerPlayerBuffers := False;

    Context.Buffers[1] := 17.5;
    Source.Text := '[Status]' + LineEnding + 'Turn=2' + LineEnding +
      '[Player2]' + LineEnding + 'Buffer1=not-a-number' + LineEnding +
      '[Territory]' + LineEnding + 'Owner1=0';
    Source.SaveToFile(FileName);
    Check(not LoadTRCompSnapshot(FileName, Context, SnapshotMessage,
      Limitations, ErrorMessage) and
      (Pos('Invalid buffer 1 in [Player2]', ErrorMessage) > 0) and
      (Context.Buffers[1] = 17.5),
      'Malformed snapshot buffer was accepted or partially imported.');

    Source.Text := '[Status]' + LineEnding + 'Turn=2' + LineEnding +
      '[Territory]' + LineEnding + 'Owner1=99';
    Source.SaveToFile(FileName);
    Check(not LoadTRCompSnapshot(FileName, Context, SnapshotMessage,
      Limitations, ErrorMessage) and
      (Pos('Invalid snapshot territory', ErrorMessage) > 0) and
      (Context.PlayerName[2] = 'Tester') and
      (Context.TerritoryOwner[1] = 2) and (Context.Buffers[1] = 17.5),
      'Invalid snapshot data was not rejected atomically.');

    Source.Text := '[Status]' + LineEnding + 'Turn=2' + LineEnding +
      '[Player2]' + LineEnding + 'UMessage=invalid' + LineEnding +
      '[Territory]' + LineEnding + 'Owner1=0';
    Source.SaveToFile(FileName);
    Check(not LoadTRCompSnapshot(FileName, Context, SnapshotMessage,
      Limitations, ErrorMessage) and
      (Pos('Invalid boolean in [Player2] UMessage', ErrorMessage) > 0) and
      Context.PlayerMessageEnabled[2] and Context.PlayerLogEnabled[1],
      'Invalid utility flag did not reject the import atomically: ' +
      ErrorMessage);

    Source.Text := '[Status]' + LineEnding + 'Turn=2' + LineEnding +
      '[Player2]' + LineEnding + 'AutoCards=99' + LineEnding +
      '[Territory]' + LineEnding + 'Owner1=0';
    Source.SaveToFile(FileName);
    Check(not LoadTRCompSnapshot(FileName, Context, SnapshotMessage,
      Limitations, ErrorMessage) and
      (Pos('Invalid card-handling value in [Player2]', ErrorMessage) > 0) and
      (Context.PlayerCardsHandling[2] = chManual) and
      (Context.PlayerColor[2] = clGreen),
      'Invalid card-handling value did not reject the import atomically.');

    Check(not LoadTRCompSnapshot(ChangeFileExt(FileName, '.txt'), Context,
      SnapshotMessage, Limitations, ErrorMessage) and
      (Pos('Only .trd', ErrorMessage) > 0),
      'Unsupported saved-game format was not reported.');

    Source.Text := '[Status]' + LineEnding + 'Turn=2' + LineEnding +
      '[Player2]' + LineEnding + 'Cards=12' + LineEnding +
      '[Territory]' + LineEnding + 'Owner1=0';
    Source.SaveToFile(FileName);
    Check(not LoadTRCompSnapshot(FileName, Context, SnapshotMessage,
      Limitations, ErrorMessage) and
      (Pos('Cards in [Player2]', ErrorMessage) > 0) and
      (Context.PlayerName[2] = 'Tester'),
      'Malformed snapshot cards were not reported atomically.');

    OldFormatSettings := DefaultFormatSettings;
    try
      DefaultFormatSettings.DecimalSeparator := ',';
      Source.Text := '[Status]' + LineEnding + 'Turn=2' + LineEnding +
        '[Player2]' + LineEnding + 'Buffer1=2,5' + LineEnding +
        '[Territory]' + LineEnding + 'Owner1=2';
      Source.SaveToFile(FileName);
      Check(LoadTRCompSnapshot(FileName, Context, SnapshotMessage,
        Limitations, ErrorMessage) and (Context.Buffers[1] = 2.5),
        'Locale-formatted snapshot buffers were not imported: ' + ErrorMessage);
    finally
      DefaultFormatSettings := OldFormatSettings;
    end;
  finally
    sG_AppPath := OldAppPath;
    if FindFirst(IncludeTrailingPathDelimiter(DumpDirectory) + '*.trd',
      faAnyFile, Search) = 0 then begin
      try
        repeat
          if (Search.Attr and faDirectory) = 0 then
            if not DeleteFile(IncludeTrailingPathDelimiter(DumpDirectory) +
              Search.Name) then
              raise Exception.Create('Could not delete test snapshot: ' +
                Search.Name);
        until FindNext(Search) <> 0;
      finally
        FindClose(Search);
      end;
    end;
    if DirectoryExists(DumpDirectory) and not RemoveDir(DumpDirectory) then
      raise Exception.Create('Could not remove temporary snapshot output.');
    if DirectoryExists(SnapshotRoot) and not RemoveDir(SnapshotRoot) then
      raise Exception.Create('Could not remove temporary snapshot directory.');
    Source.Free;
    if FileExists(FileName) and not DeleteFile(FileName) then
      raise Exception.Create('Could not delete test snapshot: ' + FileName);
    if FileExists(TempName) and not DeleteFile(TempName) then
      raise Exception.Create('Could not delete temporary file: ' + TempName);
  end;
end;

procedure TestSavedGameImport;
var
  TempName, DirectoryName, SavedFileName, GameFileName: string;
  MessageText, Limitations, ErrorMessage, ReturnValue, Diagnostics: string;
  OldPlayers: TPlayerArray;
  OldTerritories: TTerritoryArray;
  OldCardType: TCardValueType;
  OldSetValues: TCardSetValues;
  OldTradeValues: TProgressiveTradeValues;
  OldIncrement, OldTurn, I: Integer;
  Context, EditedContext: TTRCompContext;
  SavedEvents: TActionEvents;
  LiveHistoryCount: Integer;
  Params: array of Variant;
  Ini: TMemIniFile;
  Form: TfTRCompContext;
  FoundFilter, FoundButton: Boolean;
begin
  TempName := GetTempFileName(GetTempDir(False), 'tsv');
  DirectoryName := TempName + '.saved';
  if FileExists(TempName) and not DeleteFile(TempName) then
    raise Exception.Create('Could not prepare saved-game fixture directory.');
  if not CreateDir(DirectoryName) then
    raise Exception.Create('Could not create saved-game fixture directory.');
  SavedFileName := IncludeTrailingPathDelimiter(DirectoryName) + 'game.trg';
  GameFileName := IncludeTrailingPathDelimiter(DirectoryName) + 'game.trs';
  OldPlayers := arPlayer;
  OldTerritories := arTerritory;
  OldCardType := RCardsValueType;
  OldSetValues := RSetValue;
  OldTradeValues := RTradeValue;
  OldIncrement := RValueInc;
  OldTurn := iTurn;
  try
    iTurn := 2;
    RCardsValueType := cvProgressive;
    RSetValue[csInf] := 12;
    RSetValue[csArt] := 14;
    RSetValue[csCav] := 16;
    RSetValue[csDif] := 18;
    for I := 1 to 8 do
      RTradeValue[I] := 20 + I;
    RValueInc := 3;
    for I := 1 to MAXPLAYERS do begin
      arPlayer[I].Name := 'Player ' + IntToStr(I);
      arPlayer[I].Active := I <= 2;
      arPlayer[I].Computer := False;
      arPlayer[I].PrgFile := '';
      arPlayer[I].NewArmy := 0;
      arPlayer[I].CardTrades := 0;
      arPlayer[I].CardsHandling := chSmart;
      FillChar(arPlayer[I].Cards, SizeOf(arPlayer[I].Cards), 0);
      FillChar(arPlayer[I].Buffer, SizeOf(arPlayer[I].Buffer), 0);
    end;
    arPlayer[1].Buffer[1] := 11.5;
    arPlayer[2].Buffer[1] := 22.5;
    arPlayer[2].Buffer[MAXBUFFER] := 33.5;
    arPlayer[2].CardTrades := 2;
    arPlayer[2].Cards[caInf] := 3;
    for I := 1 to MAXTERRITORIES do begin
      arTerritory[I].Owner := 0;
      arTerritory[I].Army := 0;
    end;
    arTerritory[1].Owner := 2;
    arTerritory[1].Army := 7;
    arTerritory[2].Owner := 1;
    arTerritory[2].Army := 3;
    SaveGame(GameFileName, '');
    SaveGame(SavedFileName, '');
    SetLength(SavedEvents, 2);
    SavedEvents[0][AF_KIND] := AK_TURN_START;
    SavedEvents[0][AF_PLAYER] := 2;
    SavedEvents[1][AF_KIND] := AK_ATTACK;
    SavedEvents[1][AF_PLAYER] := 2;
    SavedEvents[1][AF_OPPONENT] := 1;
    SavedEvents[1][AF_FROM] := 1;
    SavedEvents[1][AF_TO] := 2;
    Ini := TMemIniFile.Create(SavedFileName);
    try
      SaveActionEvents(Ini, SavedEvents, 'saved-game-id', True);
      Ini.UpdateFile;
    finally
      Ini.Free;
    end;
    LiveHistoryCount := ActionCount;

    InitializeContext(Context);
    Context.MapFile := 'kept-map.trm';
    Check(LoadTRCompSnapshot(SavedFileName, Context, MessageText, Limitations,
      ErrorMessage), 'Saved game was rejected: ' + ErrorMessage);
    Check((Context.CurrentPlayer = 2) and Context.UsePerPlayerBuffers and
      Context.PlayerBuffersInitialized and
      (Context.PlayerBuffers[1, 1] = 11.5) and
      (Context.PlayerBuffers[2, 1] = 22.5) and
      (Context.PlayerBuffers[2, MAXBUFFER] = 33.5) and
      (Context.Buffers[1] = 22.5) and (Context.MapFile = 'kept-map.trm'),
      'Saved-game player buffers or retained map were incorrect.');
    Check(Context.HasCustomCardTradeSchedule and
      (Context.CardSetValues[csInf] = 12) and
      (Context.CardSetValues[csArt] = 14) and
      (Context.ProgressiveTradeValues[3] = 23) and
      (Context.ProgressiveTradeIncrement = 3) and
      (Context.PlayerCardTrades[2] = 2) and
      (Context.PlayerCards[2, caInf] = 3) and
      (Context.TerritoryOwner[1] = 2) and
      (Context.TerritoryArmies[1] = 7),
      'Saved-game player, territory or card rules were incorrect.');
    Check((Length(Context.ActionEvents) = 2) and
      (Context.ActionEvents[1][AF_KIND] = AK_ATTACK) and
      (Context.ActionHistoryGameID = 'saved-game-id') and
      Context.ActionHistoryFromStart,
      'Saved-game action history was not imported.');
    SetLength(Params, 0);
    Check(RunTRCompTestRoutine('saved-game-test.trp',
      'function SavedState: boolean; begin Result := ' +
      '(UBufferGet(1) = 22.5) and (PCardTurnInValue(2) = 23) and ' +
      '(HCount = 2) and (HGet(2, AF_KIND) = AK_ATTACK) and ' +
      '(HGet(2, AF_OPPONENT) = 1); end; begin end.',
      'SavedState', Context, Params, ReturnValue, Diagnostics) and
      SameText(ReturnValue, 'True'),
      'Saved-game context was not used by the runner: ' + Diagnostics);
    Check(ActionCount = LiveHistoryCount,
      'Importing or running a saved context modified live game history.');
    Check(RunTRCompTestRoutine('saved-game-test.trp',
      'function Again: integer; begin Result := HCount; end; begin end.',
      'Again', Context, Params, ReturnValue, Diagnostics) and
      (ReturnValue = '2'),
      'Imported history was not retained for a repeated run: ' + Diagnostics);
    Check(not RunTRCompTestRoutine('saved-game-test.trp',
      'function InvalidIndex: integer; begin Result := HGet(3, AF_KIND); end; begin end.',
      'InvalidIndex', Context, Params, ReturnValue, Diagnostics) and
      (Pos('outside 1..2', Diagnostics) > 0),
      'Invalid imported-history index did not report an error: ' + Diagnostics);
    Check(not RunTRCompTestRoutine('saved-game-test.trp',
      'function InvalidField: integer; begin Result := HGet(1, 99); end; begin end.',
      'InvalidField', Context, Params, ReturnValue, Diagnostics) and
      (Pos('Action field 99', Diagnostics) > 0),
      'Invalid imported-history field did not report an error: ' + Diagnostics);

    Ini := TMemIniFile.Create(SavedFileName);
    try
      Ini.EraseSection('ActionHistory');
      Ini.UpdateFile;
    finally
      Ini.Free;
    end;
    InitializeContext(EditedContext);
    Check(LoadTRCompSnapshot(SavedFileName, EditedContext, MessageText,
      Limitations, ErrorMessage) and (Length(EditedContext.ActionEvents) = 0),
      'Older saved game without history was not imported: ' + ErrorMessage);
    Ini := TMemIniFile.Create(SavedFileName);
    try
      SaveActionEvents(Ini, SavedEvents, 'saved-game-id', True);
      Ini.UpdateFile;
    finally
      Ini.Free;
    end;

    Ini := TMemIniFile.Create(SavedFileName);
    try
      Ini.WriteString('ActionHistory', 'Event2', '{broken');
      Ini.UpdateFile;
    finally
      Ini.Free;
    end;
    Check(not LoadTRCompSnapshot(SavedFileName, Context, MessageText,
      Limitations, ErrorMessage) and
      (Pos('Invalid saved action 2', ErrorMessage) > 0) and
      (Length(Context.ActionEvents) = 2) and
      (Context.ActionEvents[1][AF_KIND] = AK_ATTACK) and
      (ActionCount = LiveHistoryCount),
      'Malformed history was not rejected atomically: ' + ErrorMessage);
    Ini := TMemIniFile.Create(SavedFileName);
    try
      SaveActionEvents(Ini, SavedEvents, 'saved-game-id', True);
      Ini.UpdateFile;
    finally
      Ini.Free;
    end;

    Ini := TMemIniFile.Create(SavedFileName);
    try
      Ini.WriteString('Player1', 'Buffer1', 'invalid');
      Ini.UpdateFile;
    finally
      Ini.Free;
    end;
    Check(not LoadTRCompSnapshot(SavedFileName, Context, MessageText,
      Limitations, ErrorMessage) and
      (Pos('Invalid buffer 1 in [Player1]', ErrorMessage) > 0) and
      (Context.PlayerBuffers[1, 1] = 11.5) and
      (Context.ProgressiveTradeValues[3] = 23),
      'Invalid non-current player buffer was not rejected atomically.');
    SaveGame(SavedFileName, '');
    Ini := TMemIniFile.Create(SavedFileName);
    try
      Ini.WriteInteger('Rules', 'TradeValue3', -1);
      Ini.UpdateFile;
    finally
      Ini.Free;
    end;
    Check(not LoadTRCompSnapshot(SavedFileName, Context, MessageText,
      Limitations, ErrorMessage) and
      (Pos('negative trade value', ErrorMessage) > 0) and
      (Context.ProgressiveTradeValues[3] = 23),
      'An invalid saved card schedule was not rejected atomically.');
    SaveGame(SavedFileName, '');
    Ini := TMemIniFile.Create(SavedFileName);
    try
      Ini.EraseSection('Player3');
      Ini.UpdateFile;
    finally
      Ini.Free;
    end;
    Check(not LoadTRCompSnapshot(SavedFileName, Context, MessageText,
      Limitations, ErrorMessage) and
      (Pos('missing [Player3]', ErrorMessage) > 0) and
      (Context.PlayerBuffers[1, 1] = 11.5),
      'An incomplete saved game was not rejected atomically.');
    Check(not LoadTRCompSnapshot(GameFileName, Context, MessageText,
      Limitations, ErrorMessage) and
      (Pos('Unsupported context format', ErrorMessage) > 0),
      'TRS should not be silently treated as a supported TRG file.');

    Form := TfTRCompContext.Create(nil);
    try
      FoundFilter := False;
      FoundButton := False;
      for I := 0 to Form.ComponentCount - 1 do begin
        if (Form.Components[I] is TOpenDialog) and
          (Pos('*.trg', TOpenDialog(Form.Components[I]).Filter) > 0) then
          FoundFilter := True;
        if (Form.Components[I] is TButton) and
          (TButton(Form.Components[I]).Caption = 'Load TRD/TRG...') then
          FoundButton := True;
      end;
      Check(FoundFilter and FoundButton,
        'The context dialog does not offer TRG import.');
      Context.MapFile := '';
      Form.LoadContext(Context);
      EditedContext := Context;
      Check(Form.SaveContext(EditedContext) and
        EditedContext.UsePerPlayerBuffers and
        (EditedContext.PlayerBuffers[1, 1] = 11.5) and
        (EditedContext.PlayerBuffers[2, MAXBUFFER] = 33.5) and
        (EditedContext.ProgressiveTradeValues[3] = 23) and
        (Length(EditedContext.ActionEvents) = 2) and
        (EditedContext.ActionEvents[1][AF_KIND] = AK_ATTACK),
        'The context editor did not retain the imported saved-game state.');
    finally
      Form.Free;
    end;
  finally
    arPlayer := OldPlayers;
    arTerritory := OldTerritories;
    RCardsValueType := OldCardType;
    RSetValue := OldSetValues;
    RTradeValue := OldTradeValues;
    RValueInc := OldIncrement;
    iTurn := OldTurn;
    if FileExists(SavedFileName) and not DeleteFile(SavedFileName) then
      raise Exception.Create('Could not delete the TRG fixture.');
    if FileExists(GameFileName) and not DeleteFile(GameFileName) then
      raise Exception.Create('Could not delete the TRS fixture.');
    if not RemoveDir(DirectoryName) then
      raise Exception.Create('Could not delete the saved-game fixture directory.');
  end;
end;

procedure TestSnapshotFile(const FileName: string);
var
  Context: TTRCompContext;
  SnapshotMessage, Limitations, ErrorMessage: string;
begin
  InitializeContext(Context);
  Check(LoadTRCompSnapshot(FileName, Context, SnapshotMessage, Limitations,
    ErrorMessage), 'Could not load TRD fixture: ' + ErrorMessage);
  Check((Context.CurrentPlayer = 2) and
    (Context.Buffers[1] = 222.0) and (Context.Buffers[500] = 333.0) and
    (Context.TerritoryOwner[1] = 1) and (Context.TerritoryArmies[1] = 3),
    'TRD fixture fields were not imported.');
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

procedure TestGameBufferChaining;
var
  Context: TTRCompContext;
  Parameters: array of Variant;
  Diagnostics, ReturnValue: string;
  I: Integer;
begin
  InitializeContext(Context);
  Context.Buffers[1] := 222;
  Context.Buffers[500] := 333;
  SetLength(Parameters, 0);
  for I := 1 to 2 do begin
    Check(RunTRPRoutine('game-buffers.trp', ValidScript, 'IncrementBuffers',
      Context, Parameters, ReturnValue, Diagnostics),
      'Game buffer chaining failed: ' + Diagnostics);
    Check((Context.Buffers[1] = 222 + I) and
      (Context.Buffers[500] = 333 + 2 * I),
      'The game-oriented runner did not return buffers for the next call.');
  end;
  Context.UsePerPlayerBuffers := True;
  Context.PlayerBuffersInitialized := True;
  Context.PlayerBuffers[Context.CurrentPlayer, 1] := 17;
  Check(RunTRPRoutine('game-buffers.trp', ValidScript, 'IncrementBuffer',
    Context, Parameters, ReturnValue, Diagnostics),
    'Per-player game buffer execution failed: ' + Diagnostics);
  Check((Context.PlayerBuffers[Context.CurrentPlayer, 1] = 18) and
    (Context.Buffers[1] = 224),
    'Game execution did not keep per-player and shared buffers distinct.');
end;

procedure TestRoutineExecution;
var
  Context: TTRCompContext;
  Parameters: array of Variant;
  Diagnostics, ReturnValue, TemporaryName, SnapshotRoot, DumpDirectory,
    SnapshotFileName, OldAppPath: string;
  Source, InitFailureSource, InitSource: string;
  ExistingExec: TPSExec;
  ExpectedRandom, ActualRandom: Integer;
  bSuccess: Boolean;
  Event: TActionEvent;
  Search: TSearchRec;
  DebugProbe: TTRCompDebugProbe;
begin
  BeginActionHistory('{}');
  FillChar(Event, SizeOf(Event), 0);
  Event[AF_KIND] := AK_TURN_START;
  RecordAction(Event);
  Source := ValidScript;
  bSuccess := ValidateTRPSource('workflow-test.trp', Source, Diagnostics);
  Check(bSuccess,
    'Known-good TRP source was rejected: ' + Diagnostics);
  bSuccess := ValidateTRPSource('historical-apis.trp',
    HistoricalApiScript, Diagnostics);
  Check(bSuccess,
    'A historical TRComp API declaration was not registered: ' + Diagnostics);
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

  TemporaryName := GetTempFileName(GetTempDir(False), 'trc');
  if FileExists(TemporaryName) and not DeleteFile(TemporaryName) then
    raise Exception.Create('Could not prepare temporary snapshot directory.');
  SnapshotRoot := ChangeFileExt(TemporaryName, '.snapshots');
  DumpDirectory := IncludeTrailingPathDelimiter(SnapshotRoot) + 'Dump';
  OldAppPath := sG_AppPath;
  if not CreateDir(SnapshotRoot) then
    raise Exception.Create('Could not create temporary snapshot directory.');
  sG_AppPath := SnapshotRoot;
  try
    SetLength(Parameters, 0);
    bSuccess := RunTRCompTestRoutine('workflow-test.trp', Source, 'CheckRandomBounds',
      Context, Parameters, ReturnValue, Diagnostics);
    Check(bSuccess and (ReturnValue = '1'),
      'Script random values were outside their documented bounds: ' + Diagnostics);
    bSuccess := RunTRCompTestRoutine('workflow-test.trp', Source, 'Mutate', Context,
      Parameters, ReturnValue, Diagnostics);
    Check(bSuccess,
      'TRP procedure execution failed: ' + Diagnostics);
    Check(Context.Buffers[1] = 10,
      'Routine execution changed the buffer input context.');
    Check(Pos('Buffer 1: input 10, output 123', Diagnostics) > 0,
      'Routine execution did not report the changed buffer output.');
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

    SetURandomSeed(1729);
    SetLength(Parameters, 1);
    Parameters[0] := 7;
    bSuccess := RunTRCompTestRoutine('workflow-test.trp', Source, 'FailAfterMutation',
      Context, Parameters, ReturnValue, Diagnostics);
    Check(not bSuccess and (Pos('TRComp test contexts have no action history',
      Diagnostics) > 0) and (Pos('Message: before failure', Diagnostics) > 0),
      'Routine failure or preceding output was not reported: ' + Diagnostics);
    Check((Parameters[0] = 7) and (Context.Buffers[1] = 10) and
      (ReturnValue = ''), 'Failed routine changed its inputs or returned a value.');
    Check((ScriptExec = ExistingExec) and not bTRCompRunning and
      (arTerritory[1].Owner = 9) and (arTerritory[1].Army = 77) and
      (arPlayer[1].Buffer[1] = 999) and not arPlayer[1].UMessageEnabled and
      not bStopASAP and (iTurn = 4) and
      (sTRCompRuntimeLog = 'existing runtime output') and (ActionCount = 1),
      'Routine failure leaked runtime or game state.');
    Check(Random(1000) = ExpectedRandom,
      'Routine failure changed the game random-number sequence.');

    SetLength(Parameters, 0);
    bSuccess := RunTRCompTestRoutine('workflow-test.trp', Source, 'UtilityFlags',
      Context, Parameters, ReturnValue, Diagnostics);
    Check(bSuccess and (Pos('Message: enabled-message', Diagnostics) > 0) and
      (Pos('Log: enabled-log', Diagnostics) > 0) and
      (Pos('Dialog requested: enabled-dialog', Diagnostics) > 0) and
      (Pos('Snapshot saved: ', Diagnostics) > 0) and
      (Pos('disabled-before', Diagnostics) = 0) and
      (Pos('disabled-after', Diagnostics) = 0),
      'Utility flags did not control captured requests: ' + Diagnostics);
    SnapshotFileName := Trim(Copy(Diagnostics,
      Pos('Snapshot saved: ', Diagnostics) + Length('Snapshot saved: '),
      MaxInt));
    Check(FileExists(SnapshotFileName),
      'Utility snapshot file was not created: ' + SnapshotFileName);
    Check(not arPlayer[1].UMessageEnabled and not arPlayer[1].ULogEnabled and
      not arPlayer[1].UDialogEnabled and not arPlayer[1].USnapShotEnabled,
      'Utility flag test leaked its changes into the game state.');

    bSuccess := RunTRCompTestRoutine('workflow-test.trp', Source, 'CapturedDialogResult',
      Context, Parameters, ReturnValue, Diagnostics);
    Check(bSuccess and (ReturnValue = '0') and
      (Pos('Dialog requested: choice [Yes;No]', Diagnostics) > 0),
      'Captured dialog did not report its request and zero result: ' +
      Diagnostics);
    sG_AppPath := '';
    try
      bSuccess := RunTRCompTestRoutine('workflow-test.trp', Source, 'UtilityFlags',
        Context, Parameters, ReturnValue, Diagnostics);
      Check(not bSuccess and
        (Pos('Cannot create snapshot without an application path', Diagnostics) > 0),
        'Unavailable snapshot output was not reported: ' + Diagnostics);
      Check((ScriptExec = ExistingExec) and not bTRCompRunning and
        (arPlayer[1].Buffer[1] = 999) and (Context.Buffers[1] = 10),
        'Snapshot failure leaked runtime or game state.');
      DebugProbe := TTRCompDebugProbe.Create;
      try
        bSuccess := RunTRCompTestRoutine('workflow-test.trp', Source, 'UtilityFlags',
          Context, Parameters, ReturnValue, Diagnostics, DebugProbe.SourceLine,
          DebugProbe.Idle);
        Check(not bSuccess and
          (Pos('Cannot create snapshot without an application path', Diagnostics) > 0),
          'Debug-enabled snapshot failure was not reported: ' + Diagnostics);
        Check((ScriptExec = ExistingExec) and not bTRCompRunning and
          (arPlayer[1].Buffer[1] = 999) and (Context.Buffers[1] = 10),
          'Debug-enabled snapshot failure leaked runtime or game state.');
      finally
        DebugProbe.Free;
      end;
    finally
      sG_AppPath := SnapshotRoot;
    end;

    InitFailureSource := Copy(Source, 1, Length(Source) - Length('begin end.')) +
      'begin UBufferSet(1, 789); if HGet(1, 1) = 0 then UAbortGame; end.';
    SetLength(Parameters, 0);
    bSuccess := RunTRCompTestRoutine('initialization-failure.trp', InitFailureSource,
      'IncrementBuffer', Context, Parameters, ReturnValue, Diagnostics);
    Check(not bSuccess and
      (Pos('TRComp test contexts have no action history', Diagnostics) > 0) and
      (Context.Buffers[1] = 10) and (ScriptExec = ExistingExec) and
      (arPlayer[1].Buffer[1] = 999) and not bTRCompRunning and not bStopASAP,
      'Initialization failure was not reported or leaked state: ' + Diagnostics);

    bSuccess := RunTRCompTestRoutine('workflow-test.trp', Source, 'IncrementBuffer',
      Context, Parameters, ReturnValue, Diagnostics);
    Check(bSuccess and (Context.Buffers[1] = 10) and
      (Pos('Buffer 1: input 10, output 11', Diagnostics) > 0),
      'Routine execution did not report output while preserving buffer input: ' +
      Diagnostics);
    bSuccess := RunTRCompTestRoutine('workflow-test.trp', Source, 'IncrementBuffer',
      Context, Parameters, ReturnValue, Diagnostics);
    Check(bSuccess and (Context.Buffers[1] = 10) and
      (Pos('Buffer 1: input 10, output 11', Diagnostics) > 0),
      'A repeated run did not restart from the same buffer input: ' +
      Diagnostics);

    InitSource := 'var RunCount: integer;' + LineEnding +
      Copy(Source, 1, Length(Source) - Length('begin end.')) +
      'function InitializationState: integer;' + LineEnding +
      'begin RunCount := RunCount + 1; Result := RunCount; end;' + LineEnding +
      'begin RunCount := RunCount + 1; UBufferSet(1, UBufferGet(1) + 2); end.';
    bSuccess := RunTRCompTestRoutine('initialization-test.trp', InitSource,
      'InitializationState', Context, Parameters, ReturnValue, Diagnostics);
    Check(bSuccess and (ReturnValue = '2') and (Context.Buffers[1] = 10) and
      (Pos('Buffer 1: input 10, output 12', Diagnostics) > 0),
      'Script initialization did not use the buffer input: ' + Diagnostics);
    bSuccess := RunTRCompTestRoutine('initialization-test.trp', InitSource,
      'InitializationState', Context, Parameters, ReturnValue, Diagnostics,
      nil, nil, tcmGame, nil, False, False);
    Check(bSuccess and (ReturnValue = '1') and
      (Pos('Buffer 1: input 10, output 12', Diagnostics) = 0),
      'Historical routine run did not skip initialization: ' + Diagnostics +
      ' (result ' + ReturnValue + ')');
    bSuccess := RunTRCompTestRoutine('initialization-test.trp', InitSource,
      'InitializationState', Context, Parameters, ReturnValue, Diagnostics);
    Check(bSuccess and (ReturnValue = '2') and (Context.Buffers[1] = 10) and
      (Pos('Buffer 1: input 10, output 12', Diagnostics) > 0),
      'Repeated execution did not reinitialize script state: ' + Diagnostics);
    Context.Buffers[1] := 20;
    bSuccess := RunTRCompTestRoutine('initialization-test.trp', InitSource,
      'InitializationState', Context, Parameters, ReturnValue, Diagnostics);
    Check(bSuccess and (ReturnValue = '2') and (Context.Buffers[1] = 20) and
      (Pos('Buffer 1: input 20, output 22', Diagnostics) > 0),
      'Script initialization did not use the changed input: ' + Diagnostics);
    Context.Buffers[1] := 10;

    SetLength(Parameters, 1);
    Parameters[0] := 77;
    bSuccess := RunTRCompTestRoutine('workflow-test.trp', Source, 'Assignment',
      Context, Parameters, ReturnValue, Diagnostics);
    Check(bSuccess and (Parameters[0] = 1),
      'Assignment callback did not return its parameter: ' + Diagnostics);
    Parameters[0] := 77;
    bSuccess := RunTRCompTestRoutine('workflow-test.trp', Source, 'Placement',
      Context, Parameters, ReturnValue, Diagnostics);
    Check(bSuccess and (Parameters[0] = 1),
      'Placement callback did not return its parameter: ' + Diagnostics);
    SetLength(Parameters, 2);
    Parameters[0] := 1;
    Parameters[1] := 2;
    bSuccess := RunTRCompTestRoutine('workflow-test.trp', Source, 'Attack',
      Context, Parameters, ReturnValue, Diagnostics);
    Check(bSuccess and (Parameters[0] = 0) and (Parameters[1] = 0),
      'Attack callback did not return its parameters: ' + Diagnostics);
    SetLength(Parameters, 3);
    Parameters[0] := 1;
    Parameters[1] := 2;
    Parameters[2] := 9;
    bSuccess := RunTRCompTestRoutine('workflow-test.trp', Source, 'Occupation',
      Context, Parameters, ReturnValue, Diagnostics);
    Check(bSuccess and (Parameters[0] = 1) and (Parameters[1] = 2) and
      (Parameters[2] = 1),
      'Occupation callback parameters were incorrect: ' + Diagnostics);
    Parameters[0] := 1;
    Parameters[1] := 2;
    Parameters[2] := 9;
    bSuccess := RunTRCompTestRoutine('workflow-test.trp', Source, 'Fortification',
      Context, Parameters, ReturnValue, Diagnostics);
    Check(bSuccess and (Parameters[0] = 1) and (Parameters[1] = 2) and
      (Parameters[2] = 0),
      'Fortification callback did not return its parameters: ' + Diagnostics);
    SetLength(Parameters, 0);

    bSuccess := RunTRCompTestRoutine('workflow-test.trp', Source, 'ReturnAnswer',
      Context, Parameters, ReturnValue, Diagnostics);
    Check(bSuccess,
      'TRP function execution failed: ' + Diagnostics);
    Check(ReturnValue = '42', 'TRP function return value was not captured.');

    bSuccess := RunTRCompTestRoutine('workflow-test.trp', Source, 'HistoryCount',
      Context, Parameters, ReturnValue, Diagnostics);
    Check(bSuccess and (ReturnValue = '0'),
      'Synthetic context exposed a live game action history: ' + Diagnostics);
    bSuccess := RunTRCompTestRoutine('workflow-test.trp', Source, 'ReadHistory',
      Context, Parameters, ReturnValue, Diagnostics);
    Check(not bSuccess, 'Synthetic context allowed reading a live game action');
    Check(ActionCount = 1, 'Synthetic routine changed the live action history');

    bSuccess := RunTRCompTestRoutine('workflow-test.trp', Source, 'TestArrayPassing',
      Context, Parameters, ReturnValue, Diagnostics);
    Check(bSuccess,
      'Static/dynamic array routine execution failed: ' + Diagnostics);
    Check(ReturnValue = '36666',
      'Static/dynamic array parameters returned unexpected values: ' +
      ReturnValue);

    SetLength(Parameters, 1);
    Parameters[0] := 8;
    bSuccess := RunTRCompTestRoutine('workflow-test.trp', Source, 'AddFive', Context,
      Parameters, ReturnValue, Diagnostics);
    Check(bSuccess,
      'TRP var-parameter execution failed: ' + Diagnostics);
    Check(Parameters[0] = 13,
      'TRP routine did not return its updated var parameter.');

    Parameters[0] := 21;
    bSuccess := RunTRCompTestRoutine('workflow-test.trp', Source, 'AddFive', Context,
      Parameters, ReturnValue, Diagnostics);
    Check(bSuccess,
      'Second TRP routine execution failed: ' + Diagnostics);
    Check(Parameters[0] = 26,
      'Second routine execution did not use its newly supplied input.');
    Check(Context.Buffers[1] = 10,
      'A later routine execution changed the buffer input context.');

    Context.TerritoryOwner[1] := 1;
    Context.TerritoryOwner[2] := 2;
    Context.TerritoryArmies[2] := 4;
    SetLength(Parameters, 5);
    Parameters[0] := 1;
    Parameters[1] := 2;
    Parameters[2] := 0;
    Parameters[3] := 0;
    Parameters[4] := 0;
    bSuccess := RunTRCompTestRoutine('workflow-test.trp', Source, 'MyWeakestPath',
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
    bSuccess := RunTRCompTestRoutine('workflow-test.trp', Source, 'MyWeakestPath',
      Context, Parameters, ReturnValue, Diagnostics);
    Check(bSuccess,
      'Wrapper routine failed for invalid territory input: ' + Diagnostics);
    Check((ReturnValue = 'False') and (Parameters[2] = 0) and
      (Parameters[3] = 0) and (Parameters[4] = 0),
      'TWeakestPath did not safely reject invalid territory input.');

    SetLength(Parameters, 0);
    bSuccess := RunTRCompTestRoutine('instruction-limit-test.trp',
      'procedure LoopForever; begin while True do begin end; end; begin end.',
      'LoopForever', Context, Parameters, ReturnValue, Diagnostics);
    Check(not bSuccess and
      (Pos('TRComp instruction limit of 10000000 instructions exceeded',
        Diagnostics) > 0),
      'TRComp did not stop a routine that exceeded its instruction limit: ' +
      Diagnostics);
    Check((ScriptExec = ExistingExec) and not bTRCompRunning and
      (Context.Buffers[1] = 10) and (arPlayer[1].Buffer[1] = 999),
      'Instruction-limit failure leaked runtime state.');
    bSuccess := RunTRCompTestRoutine('workflow-test.trp', Source, 'ReturnAnswer',
      Context, Parameters, ReturnValue, Diagnostics);
    Check(bSuccess and (ReturnValue = '42'),
      'A routine could not run after an instruction-limit failure: ' + Diagnostics);
  finally
    ScriptExec := nil;
    ExistingExec.Free;
    sG_AppPath := OldAppPath;
    if FindFirst(IncludeTrailingPathDelimiter(DumpDirectory) + '*.trd',
      faAnyFile, Search) = 0 then begin
      try
        repeat
          if (Search.Attr and faDirectory) = 0 then
            if not DeleteFile(IncludeTrailingPathDelimiter(DumpDirectory) +
              Search.Name) then
              raise Exception.Create('Could not delete test snapshot: ' +
                Search.Name);
        until FindNext(Search) <> 0;
      finally
        FindClose(Search);
      end;
    end;
    if DirectoryExists(DumpDirectory) and not RemoveDir(DumpDirectory) then
      raise Exception.Create('Could not remove temporary snapshot output.');
    if DirectoryExists(SnapshotRoot) and not RemoveDir(SnapshotRoot) then
      raise Exception.Create('Could not remove temporary snapshot directory.');
    if FileExists(TemporaryName) and not DeleteFile(TemporaryName) then
      raise Exception.Create('Could not delete temporary file: ' + TemporaryName);
  end;
end;

procedure TestRepresentativeScriptRuntime;
const
  ProbeSource =
    'function Probe: integer;' + LineEnding +
    'var T, N, A: integer;' + LineEnding +
    'begin Result := 0;' + LineEnding +
    ' if (PMe = 1) and (PName(1) = ''Tester'') and PActive(2) and' +
    ' (TOwner(1) = 1) and (TArmies(1) = 3) and' +
    ' TIsBordering(1,2) and TIsMine(1) and TIsFront(1) and' +
    ' (TPressure(1) = 25) and (SPlayersCount = 2) and' +
    ' TWeakestFront(1,T,A) and (T = 2) and (A = 5) then Result := 1;' +
    ' N := PTerritoriesCount(1); if N <> 1 then Result := 0; end;' +
    LineEnding + 'begin end.';
var
  Context: TTRCompContext;
  Parameters: array of Variant;
  ReturnValue, Diagnostics: string;
begin
  InitializeContext(Context);
  Context.PlayerName[1] := 'Tester';
  Context.PlayerActive[2] := True;
  Context.TerritoryArmies[1] := 3;
  Context.TerritoryOwner[2] := 2;
  Context.TerritoryArmies[2] := 5;
  Context.TerritoryOwner[4] := 2;
  Context.TerritoryOwner[37] := 2;
  Context.TerritoryArmies[4] := 10;
  Context.TerritoryArmies[37] := 10;
  SetLength(Parameters, 0);
  Check(RunTRCompTestRoutine('api-probe.trp', ProbeSource, 'Probe', Context,
    Parameters, ReturnValue, Diagnostics) and (ReturnValue = '1'),
    'Representative game APIs returned unexpected values: ' + Diagnostics +
    ' (result ' + ReturnValue + ')');
end;

procedure TestCurrentScriptAndModernApis;
const
  NativeProbeSource =
    'function RelaxProbe: integer;' + LineEnding +
    'var Values: TA09ArmyMap; I: integer;' + LineEnding +
    'begin SetArrayLength(Values,43); Values[0] := 777;' + LineEnding +
    ' for I := 1 to 42 do Values[I] := 100; Values[1] := 0;' + LineEnding +
    ' A09RelaxValues(Values); Result := 0;' + LineEnding +
    ' if (Values[0] = 777) and (Values[1] = 0) and (Values[2] = 4)' +
    ' then Result := 1; end;' + LineEnding +
    'procedure InvalidRelax;' + LineEnding +
    'var Values: TA09ArmyMap;' + LineEnding +
    'begin SetArrayLength(Values,42); A09RelaxValues(Values); end;' +
    LineEnding +
    'function VulnerabilityProbe: integer;' + LineEnding +
    'var Armies, Attacks: TA09ArmyMap; Mine: TA09MineMap; I: integer;' +
    LineEnding +
    'begin SetArrayLength(Armies,43); SetArrayLength(Mine,43);' +
    ' Armies[0] := 777;' + LineEnding +
    ' for I := 1 to 42 do begin Armies[I] := TArmies(I);' +
    ' Mine[I] := TIsMine(I); end;' + LineEnding +
    ' Result := 0;' +
    ' if A09Vulnerability(Armies,Mine,1,2,0,0,0,Attacks) then' +
    ' if (GetArrayLength(Attacks) = 43) and (Attacks[1] = 11) and' +
    ' (Armies[0] = 777) and (Armies[1] = 1) and Mine[1] then Result := 1; end;' +
    LineEnding +
    'procedure InvalidArmyMap;' + LineEnding +
    'var Armies, Attacks: TA09ArmyMap; Mine: TA09MineMap; B: boolean;' +
    LineEnding +
    'begin SetArrayLength(Armies,42); SetArrayLength(Mine,43);' +
    ' B := A09Vulnerability(Armies,Mine,1,2,0,0,0,Attacks); end;' +
    LineEnding +
    'procedure InvalidMineMap;' + LineEnding +
    'var Armies, Attacks: TA09ArmyMap; Mine: TA09MineMap; B: boolean;' +
    LineEnding +
    'begin SetArrayLength(Armies,43); SetArrayLength(Mine,42);' +
    ' B := A09Vulnerability(Armies,Mine,1,2,0,0,0,Attacks); end;' +
    LineEnding +
    'function ScalarProbe: integer;' + LineEnding +
    'var Value,T,N,Match,B,BI,FromT,ToT,Last: integer; Lone,Attack: double;' +
    LineEnding +
    'begin Result := 0; Value := 0;' +
    ' A09AddContinentThreat(1,Value,T,N,Match,B,BI);' +
    ' if (Value = 13) and (T = 43) then Result := Result + 1;' +
    ' Last := 0; Lone := A09LoneTerritoryValue(1,100,Last);' +
    ' if (SCardsBasedOnCombo and (Lone = 1307)) or' +
    ' (not SCardsBasedOnCombo and (Lone = 99) and (Last = 37))' +
    ' then Result := Result + 2;' +
    ' FromT := 0; ToT := 0; Attack := 0;' +
    ' A09ConquestAttack(0,100,FromT,ToT,Last,Attack);' +
    ' if (FromT = 1) and TIsBordering(1,ToT) and (TArmies(ToT) = 1)' +
    ' then Result := Result + 4;' +
    ' if Attack > 0 then Result := Result + 8;' +
    ' UBufferSet(42,1000); UPropagateEnemyCosts;' +
    ' if UBufferGet(42) = 2 then Result := Result + 16; end;' +
    LineEnding + 'begin end.';
var
  Context: TTRCompContext;
  Source: TStringList;
  Parameters: array of Variant;
  FileName, ReturnValue, Diagnostics: string;
begin
  InitializeContext(Context);
  Context.PlayerActive[2] := True;
  Context.TerritoryOwner[2] := 2;
  Context.TerritoryArmies[1] := 5;
  Context.TerritoryArmies[2] := 1;
  FileName := ExpandFileName(IncludeTrailingPathDelimiter(
    ExtractFilePath(ParamStr(0))) + '..\players\tortoise.trp');
  Source := TStringList.Create;
  try
    Source.LoadFromFile(FileName);
    Check(ValidateTRPSource(FileName, Source.Text, Diagnostics),
      'Current Tortoise script did not compile: ' + Diagnostics);
    SetLength(Parameters, 1);
    Parameters[0] := 99;
    Check(RunTRCompTestRoutine(FileName, Source.Text, 'Placement', Context,
      Parameters, ReturnValue, Diagnostics) and (Parameters[0] = 1),
      'Tortoise placement failed in an empty-history context: ' + Diagnostics);
    Context.Buffers[1] := -1;
    Parameters[0] := 99;
    Check(not RunTRCompTestRoutine(FileName, Source.Text, 'Placement', Context,
      Parameters, ReturnValue, Diagnostics) and
      (Pos('TRComp test contexts have no action history', Diagnostics) > 0),
      'Tortoise did not report unavailable action history: ' + Diagnostics);

    InitializeContext(Context);
    Context.PlayerActive[2] := True;
    Context.TerritoryOwner[2] := 2;
    Context.TerritoryArmies[2] := 3;
    SetLength(Parameters, 0);
    Check(RunTRCompTestRoutine('modern-api-probe.trp', NativeProbeSource, 'RelaxProbe',
      Context, Parameters, ReturnValue, Diagnostics) and (ReturnValue = '1'),
      'A09RelaxValues returned unexpected values: ' + Diagnostics +
      ' (result ' + ReturnValue + ')');
    Check(not RunTRCompTestRoutine('modern-api-probe.trp', NativeProbeSource,
      'InvalidRelax', Context, Parameters, ReturnValue, Diagnostics) and
      (Pos('A09RelaxValues requires a 43-element value map', Diagnostics) > 0),
      'A09RelaxValues did not reject an invalid map: ' + Diagnostics);
    Check(RunTRCompTestRoutine('modern-api-probe.trp', NativeProbeSource, 'RelaxProbe',
      Context, Parameters, ReturnValue, Diagnostics) and (ReturnValue = '1'),
      'Modern API error prevented a subsequent run: ' + Diagnostics);
    Check(RunTRCompTestRoutine('modern-api-probe.trp', NativeProbeSource,
      'VulnerabilityProbe', Context, Parameters, ReturnValue, Diagnostics) and
      (ReturnValue = '1'),
      'A09Vulnerability array inputs/outputs differed: ' + Diagnostics +
      ' (result ' + ReturnValue + ')');
    Check(not RunTRCompTestRoutine('modern-api-probe.trp', NativeProbeSource,
      'InvalidArmyMap', Context, Parameters, ReturnValue, Diagnostics) and
      (Pos('requires 43-element army and ownership maps', Diagnostics) > 0),
      'A09Vulnerability accepted a short army map: ' + Diagnostics);
    Check(not RunTRCompTestRoutine('modern-api-probe.trp', NativeProbeSource,
      'InvalidMineMap', Context, Parameters, ReturnValue, Diagnostics) and
      (Pos('requires 43-element army and ownership maps', Diagnostics) > 0),
      'A09Vulnerability accepted a short ownership map: ' + Diagnostics);
    Check(RunTRCompTestRoutine('modern-api-probe.trp', NativeProbeSource,
      'VulnerabilityProbe', Context, Parameters, ReturnValue, Diagnostics) and
      (ReturnValue = '1'),
      'Invalid native arrays prevented a subsequent run: ' + Diagnostics);
    Context.TerritoryArmies[1] := 5;
    Check(RunTRCompTestRoutine('modern-api-probe.trp', NativeProbeSource, 'ScalarProbe',
      Context, Parameters, ReturnValue, Diagnostics) and (ReturnValue = '31'),
      'Modern scalar/by-reference APIs differed: ' + Diagnostics +
      ' (result ' + ReturnValue + ')');
    Context.CardTradeByCombination := True;
    Check(RunTRCompTestRoutine('modern-api-probe.trp', NativeProbeSource, 'ScalarProbe',
      Context, Parameters, ReturnValue, Diagnostics) and (ReturnValue = '31'),
      'Modern combination-card APIs differed: ' + Diagnostics +
      ' (result ' + ReturnValue + ')');
  finally
    Source.Free;
  end;
end;

procedure TestRunnerSourceEdits;
var
  Source: TStringList;
  Context: TTRCompContext;
  Parameters: array of Variant;
  ReturnValue, Diagnostics, ChangedSource: string;
  Mode: TTRCompCompilerMode;
  I, ExpectedCalls: Integer;
begin
  Source := TStringList.Create;
  try
    Source.LoadFromFile(ExpandFileName(IncludeTrailingPathDelimiter(
      ExtractFilePath(ParamStr(0))) + 'TRCompFollowups.trp'));
    ChangedSource := StringReplace(Source.Text, 'UBufferSet(1, 101)',
      'UBufferSet(1, 202)', []);
    InitializeContext(Context);
    Context.Buffers[1] := 0;
    SetLength(Parameters, 0);
    for Mode := Low(TTRCompCompilerMode) to High(TTRCompCompilerMode) do
      for ExpectedCalls in [1, 71] do begin
        for I := 1 to 2 do begin
          Check(RunTRCompTestRoutine('edited.trp', Source.Text, 'SourceEditProbe',
            Context, Parameters, ReturnValue, Diagnostics, nil, nil, Mode,
            nil, False, ExpectedCalls = 71),
            'Source lifecycle probe failed: ' + Diagnostics);
          Check((Pos('Buffer 1: input 0, output 101', Diagnostics) > 0) and
            (Pos('Buffer 2: input 0, output ' + IntToStr(ExpectedCalls),
              Diagnostics) > 0), 'Routine globals were not fresh for each run (' +
              IntToStr(ExpectedCalls) + ' expected): ' + Diagnostics);
        end;
        Check(RunTRCompTestRoutine('edited.trp', ChangedSource, 'SourceEditProbe',
          Context, Parameters, ReturnValue, Diagnostics, nil, nil, Mode,
          nil, False, ExpectedCalls = 71) and
          (Pos('Buffer 1: input 0, output 202', Diagnostics) > 0),
          'Running an edited source used stale compiled code: ' + Diagnostics);
      end;
  finally
    Source.Free;
  end;
end;

procedure TestImportedPlayerStatus;
const
  PlayingFlags: array[1..MAXPLAYERS] of Integer = (7, 3, 1, 4, 4, 4, 4, 4, 4, 5);
var
  Source: TStringList;
  Ini: TIniFile;
  Form: TfTRCompContext;
  Context, EditedContext: TTRCompContext;
  Parameters: array of Variant;
  FileName, SnapshotName, MessageText, Limitations, ErrorMessage,
    ReturnValue, Diagnostics, Section: string;
  I, Assigning, Expected: Integer;
begin
  Source := TStringList.Create;
  FileName := GetTempFileName(GetTempDir(False), 'trc');
  SnapshotName := FileName + '.trd';
  try
    Check(not FileExists(SnapshotName), 'Status snapshot already exists.');
    Source.LoadFromFile(ExpandFileName(IncludeTrailingPathDelimiter(
      ExtractFilePath(ParamStr(0))) + 'TRCompFollowups.trp'));
    Ini := TIniFile.Create(SnapshotName);
    try
      Ini.WriteInteger('Status', 'Turn', 1);
      Ini.WriteInteger('Rules', 'CardUsage', 1);
      for I := 1 to 9 do begin
        Section := 'Player' + IntToStr(I);
        Ini.WriteBool(Section, 'Active', I <= 3);
        Ini.WriteBool(Section, 'Computer', I in [2, 3]);
        Ini.WriteString(Section, 'PrgFile', 'Ghost.TRP');
      end;
      Ini.WriteString('Player1', 'Name', 'Human One');
      Ini.WriteString('Player2', 'PrgFile', 'Mixed.TRP');
      Ini.WriteString('Player3', 'PrgFile', '');
      for I := 1 to MAXTERRITORIES do begin
        Ini.WriteInteger('Territory', 'Owner' + IntToStr(I), 1);
        Ini.WriteInteger('Territory', 'Army' + IntToStr(I), 3);
      end;
      Ini.WriteInteger('Territory', 'Owner2', 2);
      Ini.WriteInteger('Territory', 'Owner3', 4);
    finally
      Ini.Free;
    end;
    SetLength(Parameters, 0);
    for Assigning := 0 to 1 do begin
      Ini := TIniFile.Create(SnapshotName);
      try
        Ini.WriteInteger('Territory', 'Owner42', 1 - Assigning);
      finally
        Ini.Free;
      end;
      InitializeContext(Context);
      Check(LoadTRCompSnapshot(SnapshotName, Context, MessageText, Limitations,
        ErrorMessage), 'Could not import status snapshot: ' + ErrorMessage);
      Check(Context.PlayerComputer[3] and (Context.PlayerProgram[3] = '') and
        (Context.PlayerProgram[1] = '') and Context.PlayerActive[10],
        'Snapshot import lost explicit computer or default active status.');
      Context.MapFile := '';
      Form := TfTRCompContext.Create(nil);
      try
        Form.LoadContext(Context);
        EditedContext := Context;
        Check(Form.SaveContext(EditedContext) and EditedContext.PlayerComputer[3],
          'Context editing discarded imported computer status.');
      finally
        Form.Free;
      end;
      Check(RunTRCompTestRoutine(SnapshotName, Source.Text, 'StatusProbe',
        EditedContext, Parameters, ReturnValue, Diagnostics),
        'Imported status probe failed: ' + Diagnostics);
      for I := 1 to MAXPLAYERS do begin
        Expected := PlayingFlags[I];
        if (Assigning = 1) and (I in [3, 10]) then
          Inc(Expected, 2);
        Check(Pos(Format('Buffer %d: input 0, output %d', [I, Expected]),
          Diagnostics) > 0, 'Imported player flags differ: ' + Diagnostics);
      end;
      Check((Pos('Buffer 21: input 0, output 4', Diagnostics) > 0) and
        (Pos('Buffer 22: input 0, output ' + IntToStr(2 + 2 * Assigning),
          Diagnostics) > 0) and
        (Pos('Buffer 24: input 0, output 31', Diagnostics) > 0),
        'Imported player counts, names or programs differ: ' + Diagnostics);
    end;
  finally
    Source.Free;
    if FileExists(FileName) and not DeleteFile(FileName) then
      raise Exception.Create('Could not delete the status snapshot temporary file.');
    if FileExists(SnapshotName) and not DeleteFile(SnapshotName) then
      raise Exception.Create('Could not delete the status snapshot.');
  end;
end;

procedure TestIsolatedRandomGenerator;
var
  Generator: TTRCompRandom;
  I, Bound: Integer;
  Expected: Double;
begin
  SetURandomSeed(1729);
  Generator := TTRCompRandom.Create(1729);
  try
    for I := 1 to 1300 do begin
      case I mod 4 of
        0: Bound := 0;
        1: Bound := -1;
        2: Bound := MaxInt;
      else
        Bound := 1;
      end;
      if Bound > 0 then
        Expected := Random(Bound)
      else
        Expected := Random;
      Check(Generator.Next(Bound) = Expected,
        'Isolated random generation differs from the seeded game generator.');
    end;
  finally
    Generator.Free;
  end;
end;

procedure TestAdvancedRandomStreamIsolation;
var
  Source: TStringList;
  Context: TTRCompContext;
  Parameters: array of Variant;
  Expected: array[1..8] of Integer;
  ReturnValue, Diagnostics, Routine: string;
  Mode: TTRCompCompilerMode;
  I, Attempt: Integer;
  Succeeded: Boolean;
  RandomState: TURandomState;
begin
  Source := TStringList.Create;
  try
    Source.LoadFromFile(ExpandFileName(IncludeTrailingPathDelimiter(
      ExtractFilePath(ParamStr(0))) + 'TRCompFollowups.trp'));
    Source.Text := StringReplace(Source.Text, 'begin' + LineEnding +
      '  ProbeCalls := 70;', 'function RandomFailure: Integer;' + LineEnding +
      'begin RandomProbe; Result := HGet(1, 1); end;' + LineEnding +
      'begin' + LineEnding + '  ProbeCalls := 70;', []);
    InitializeContext(Context);
    SetLength(Parameters, 0);
    for Mode := Low(TTRCompCompilerMode) to High(TTRCompCompilerMode) do
      for Attempt := 0 to 3 do begin
        SetURandomSeed(1729);
        for I := 1 to 620 do
          Random(1000000);
        for I := Low(Expected) to High(Expected) do
          Expected[I] := Random(1000000);
        SetURandomSeed(1729);
        for I := 1 to 620 do
          Random(1000000);
        if Attempt >= 2 then begin
          RandomState := CaptureURandomState;
          RandomState.Initialized := False;
          RestoreURandomState(RandomState);
        end;
        if not Odd(Attempt) then
          Routine := 'RandomProbe'
        else
          Routine := 'RandomFailure';
        Succeeded := RunTRCompTestRoutine('random-isolation.trp', Source.Text,
          Routine, Context, Parameters, ReturnValue, Diagnostics, nil, nil, Mode);
        Check(Succeeded = not Odd(Attempt),
          'Unexpected random isolation probe outcome: ' + Diagnostics);
        if Odd(Attempt) then
          Check(Pos('TRComp test contexts have no action history', Diagnostics) > 0,
            'Random failure probe did not reach its intended runtime error.');
        for I := Low(Expected) to High(Expected) do
          Check(Random(1000000) = Expected[I],
            'Routine execution changed an already-advanced game random stream.');
        RandomState := CaptureURandomState;
        Check(RandomState.Initialized = (Attempt < 2),
          'Routine execution changed random initialization state.');
      end;
  finally
    Source.Free;
  end;
end;

procedure TestContextGameApiValues;
const
  ProbeSource =
    'function Probe: integer;' + LineEnding +
    'begin Result := 0;' + LineEnding +
    ' if (PName(1) = ''Alice'') and (PProgram(1) = ''mixed.trp'') and' +
    ' not PHuman(1) and (PProgram(2) = ''human'') and PHuman(2) then' +
    ' Result := Result + 1;' + LineEnding +
    ' if PActive(1) and PActive(2) and PActive(3) and not PActive(4) and' +
    ' PAlive(1) and PAlive(2) and not PAlive(3) and' +
    ' (SPlayersCount = 3) and (SAlivePlayersCount = 2) then' +
    ' Result := Result + 2;' + LineEnding +
    ' if (TOwner(1) = 1) and (TArmies(1) = 3) and' +
    ' (PArmiesCount(1) = 23) and (PTerritoriesCount(1) = 5) and' +
    ' (PNewArmies(1) = 7) then Result := Result + 4;' + LineEnding +
    ' if (PCardCount(1) = 6) and (PCardTurnInValue(1) = 15) and' +
    ' not SCardsBasedOnCombo then Result := Result + 8;' + LineEnding +
    ' if (COwner(2) = 1) and (COwner(1) = 0) then' +
    ' Result := Result + 16; end;' + LineEnding +
    'function ComboValue: integer; begin if SCardsBasedOnCombo then' +
    ' Result := PCardTurnInValue(1) else Result := -1; end;' +
    LineEnding +
    'function AssignmentAlive: integer; begin' +
    ' if PAlive(3) and (SAlivePlayersCount = 3) then Result := 1' +
    ' else Result := 0; end;' +
    LineEnding + 'begin end.';
var
  Context: TTRCompContext;
  Parameters: array of Variant;
  ReturnValue, Diagnostics: string;
  I: Integer;
  SavedGameState: TGameState;
begin
  InitializeContext(Context);
  Context.PlayerName[1] := 'Alice';
  Context.PlayerProgram[1] := 'Mixed.TRP';
  Context.PlayerComputer[2] := False;
  Context.PlayerActive[2] := True;
  Context.PlayerActive[3] := True;
  Context.PlayerNewArmies[1] := 7;
  Context.PlayerCards[1, caInf] := 1;
  Context.PlayerCards[1, caCav] := 2;
  Context.PlayerCards[1, caArt] := 3;
  Context.HasCustomCardTradeSchedule := True;
  for I := Low(Context.ProgressiveTradeValues) to
    High(Context.ProgressiveTradeValues) do
    Context.ProgressiveTradeValues[I] := 5 * I;
  Context.ProgressiveTradeIncrement := 5;
  Context.PlayerCardTrades[1] := 2;
  Context.TerritoryArmies[1] := 3;
  Context.TerritoryOwner[2] := 2;
  Context.TerritoryArmies[2] := 7;
  for I := 10 to 12 do begin
    Context.TerritoryOwner[I] := 1;
    Context.TerritoryArmies[I] := 5;
  end;
  Context.TerritoryOwner[13] := 1;
  Context.TerritoryArmies[13] := 5;
  for I := 1 to MAXTERRITORIES do
    if Context.TerritoryOwner[I] = 0 then
      Context.TerritoryOwner[I] := 2;
  SavedGameState := GameState;
  SetLength(Parameters, 0);
  Check(RunTRCompTestRoutine('context-apis.trp', ProbeSource, 'Probe', Context,
    Parameters, ReturnValue, Diagnostics) and (ReturnValue = '31'),
    'Context API values did not match the test state: ' + Diagnostics +
    ' (result ' + ReturnValue + ')');
  Check(GameState = SavedGameState, 'Playing test leaked game state.');
  Context.TerritoryOwner[2] := 0;
  Check(RunTRCompTestRoutine('context-apis.trp', ProbeSource, 'AssignmentAlive', Context,
    Parameters, ReturnValue, Diagnostics) and (ReturnValue = '1'),
    'Assigning state did not keep active players alive: ' + Diagnostics +
    ' (result ' + ReturnValue + ')');
  Check(GameState = SavedGameState, 'Assignment test leaked game state.');
  Context.CardTradeByCombination := True;
  Check(RunTRCompTestRoutine('context-apis.trp', ProbeSource, 'ComboValue', Context,
    Parameters, ReturnValue, Diagnostics) and (ReturnValue = '0'),
    'Combination card rules were not exposed to the script: ' + Diagnostics);
end;

procedure TestInvalidScriptAndContext;
var
  Context: TTRCompContext;
  Parameters: array of Variant;
  ReturnValue, Diagnostics: string;
begin
  InitializeContext(Context);
  SetLength(Parameters, 0);
  Check(not RunTRCompTestRoutine('invalid.trp', 'procedure Broken; begin := ; end.',
    'Broken', Context, Parameters, ReturnValue, Diagnostics) and
    (Diagnostics <> ''), 'Malformed source did not report a compile failure.');
  Context.PlayerActive[1] := False;
  Check(not RunTRCompTestRoutine('valid.trp', ValidScript, 'ReturnAnswer',
    Context, Parameters, ReturnValue, Diagnostics) and
    (Pos('current player must be active', Diagnostics) > 0),
    'An inactive current player was not rejected.');
  Context.PlayerActive[1] := True;
  Context.TerritoryOwner[1] := MAXPLAYERS + 1;
  Check(not RunTRCompTestRoutine('valid.trp', ValidScript, 'ReturnAnswer',
    Context, Parameters, ReturnValue, Diagnostics) and
    (Pos('invalid owner', Diagnostics) > 0),
    'An invalid territory owner was not reported.');
  Context.TerritoryOwner[1] := 1;
  Check(RunTRCompTestRoutine('valid.trp', ValidScript, 'ReturnAnswer',
    Context, Parameters, ReturnValue, Diagnostics) and (ReturnValue = '42'),
    'A valid run did not recover after invalid input: ' + Diagnostics);
end;

procedure TestSimpleAssignmentAndPlacement(const FileName: string);
var
  Context: TTRCompContext;
  Source: TStringList;
  Parameters: array of Variant;
  ReturnValue, Diagnostics: string;
  I: Integer;
begin
  Source := TStringList.Create;
  try
    Source.LoadFromFile(FileName);
    Check(ValidateTRPSource(FileName, Source.Text, Diagnostics),
      'Simple script did not compile: ' + Diagnostics);
    InitializeContext(Context);
    SetLength(Parameters, 1);
    Parameters[0] := 99;
    Check(RunTRCompTestRoutine(FileName, Source.Text, 'Assignment', Context,
      Parameters, ReturnValue, Diagnostics) and (Parameters[0] = 2),
      'Simple assignment did not select the first free territory: ' + Diagnostics);
    for I := 1 to MAXTERRITORIES do begin
      Context.TerritoryOwner[I] := 1;
      Context.TerritoryArmies[I] := 100;
    end;
    Context.PlayerActive[2] := True;
    Context.TerritoryOwner[2] := 2;
    Context.TerritoryArmies[2] := 5;
    Context.TerritoryArmies[1] := 1;
    Parameters[0] := 99;
    Check(RunTRCompTestRoutine(FileName, Source.Text, 'Placement', Context,
      Parameters, ReturnValue, Diagnostics) and (Parameters[0] = 1),
      'Simple placement did not select the most threatened front: ' + Diagnostics);
  finally
    Source.Free;
  end;
end;

procedure TestHistoricalAssignment(const FileName: string);
var
  Context: TTRCompContext;
  Source: TStringList;
  Parameters: array of Variant;
  ReturnValue, Diagnostics: string;
  Territory: Integer;
begin
  Source := TStringList.Create;
  try
    Source.LoadFromFile(FileName);
    Check(ValidateTRPSource(FileName, Source.Text, Diagnostics),
      'Historical script did not compile: ' + Diagnostics);
    InitializeContext(Context);
    Context.PlayerActive[2] := True;
    Context.TerritoryOwner[2] := 2;
    SetLength(Parameters, 1);
    Parameters[0] := 0;
    Check(RunTRCompTestRoutine(FileName, Source.Text, 'Assignment', Context,
      Parameters, ReturnValue, Diagnostics),
      'Historical assignment failed: ' + Diagnostics);
    Territory := Parameters[0];
    Check((Territory >= 1) and (Territory <= MAXTERRITORIES),
      'Historical assignment returned an invalid territory: ' +
      IntToStr(Territory));
    Check(Context.TerritoryOwner[Territory] = 0,
      'Historical assignment selected an occupied territory: ' +
      IntToStr(Territory));
  finally
    Source.Free;
  end;
end;

procedure TestHistoricalBufferProbe(const FileName: string);
var
  Context: TTRCompContext;
  Source: TStringList;
  Parameters: array of Variant;
  ReturnValue, Diagnostics: string;
  I: Integer;
begin
  Source := TStringList.Create;
  try
    Source.LoadFromFile(FileName);
    InitializeContext(Context);
    Context.Buffers[1] := 222;
    Context.Buffers[500] := 333;
    SetLength(Parameters, 0);
    for I := 1 to 2 do begin
      Check(RunTRCompTestRoutine(FileName, Source.Text, 'IncrementBuffer', Context,
        Parameters, ReturnValue, Diagnostics),
        'Historical buffer probe failed: ' + Diagnostics);
      Check((Context.Buffers[1] = 222) and (Context.Buffers[500] = 333) and
        (Pos('Buffer 1: input 222, output 223', Diagnostics) > 0),
        'Historical buffer probe returned different values: ' + Diagnostics);
    end;
  finally
    Source.Free;
  end;
end;

procedure TestRuntimeDebuggerIntegration;
var
  Context: TTRCompContext;
  Parameters: array of Variant;
  Probe: TTRCompDebugProbe;
  ScriptSource, Diagnostics, ReturnValue: string;
  Succeeded: Boolean;
begin
  InitializeContext(Context);
  SetLength(Parameters, 1);
  Parameters[0] := 4;
  ScriptSource := 'procedure Assignment(var Territory: integer);' +
    LineEnding + 'var LocalValue: integer;' + LineEnding +
    'begin' + LineEnding +
    '  LocalValue := Territory + 1;' + LineEnding +
    '  Territory := LocalValue;' + LineEnding +
    '  LocalValue := LocalValue + 1;' + LineEnding +
    'end;' + LineEnding + 'begin end.';
  Probe := TTRCompDebugProbe.Create;
  try
    Probe.BreakpointLine := 4;
    Succeeded := RunTRCompTestRoutine('debug-test.trp', ScriptSource, 'Assignment',
      Context, Parameters, ReturnValue, Diagnostics, Probe.SourceLine,
      Probe.Idle);
    Check(Succeeded,
      'Debug-enabled routine execution failed: ' + Diagnostics);
    Check((Probe.BreakpointHits > 0) and (Probe.IdleCalls >= 3) and
      Probe.SawParameters and
      Probe.SawLocalVariables,
      'PascalScript did not pause with routine variables available.');
    Check(Parameters[0] = 5,
      'The debugger did not resume routine execution after the breakpoint.');
    Probe.IdleCalls := 0;
    Probe.BreakpointHits := 0;
    Parameters[0] := 4;
    Succeeded := RunTRCompTestRoutine('debug-historical.trp', ScriptSource, 'Assignment',
      Context, Parameters, ReturnValue, Diagnostics, Probe.SourceLine, Probe.Idle,
      tcmHistorical);
    Check(Succeeded and (Probe.BreakpointHits > 0) and (Parameters[0] = 5),
      'Historical-mode debugger did not pause and resume: ' + Diagnostics);
    Probe.StopAtPause := True;
    Probe.IdleCalls := 0;
    Probe.BreakpointHits := 0;
    Probe.BreakpointLine := 6;
    Parameters[0] := 4;
    Succeeded := RunTRCompTestRoutine('debug-stop-test.trp', ScriptSource, 'Assignment',
      Context, Parameters, ReturnValue, Diagnostics, Probe.SourceLine,
      Probe.Idle);
    Check((Probe.BreakpointHits > 0) and (Probe.IdleCalls > 0) and
      not Succeeded and (Parameters[0] = 4) and (Diagnostics <> ''),
      'Stopping the debugger did not report an interrupted routine: ' +
      Diagnostics);
    Probe.StopAtPause := False;
    Probe.BreakpointLine := 0;
    Succeeded := RunTRCompTestRoutine('debug-retry-test.trp', ScriptSource, 'Assignment',
      Context, Parameters, ReturnValue, Diagnostics, Probe.SourceLine,
      Probe.Idle);
    Check(Succeeded and (Parameters[0] = 5),
      'A routine did not recover after stopping the debugger: ' + Diagnostics);
    ScriptSource := 'var InitValue: integer;' + LineEnding +
      'procedure Assignment(var Territory: integer);' + LineEnding +
      'begin Territory := 9; end;' + LineEnding +
      'begin' + LineEnding +
      '  InitValue := 1;' + LineEnding +
      'end.';
    Probe.StopAtPause := True;
    Probe.BreakpointLine := 5;
    Probe.IdleCalls := 0;
    Probe.BreakpointHits := 0;
    Parameters[0] := 4;
    Succeeded := RunTRCompTestRoutine('debug-stop-init.trp', ScriptSource, 'Assignment',
      Context, Parameters, ReturnValue, Diagnostics, Probe.SourceLine,
      Probe.Idle);
    Check((Probe.BreakpointHits > 0) and not Succeeded and
      (Parameters[0] = 4) and (Pos('Execution stopped by debugger', Diagnostics) > 0),
      'Stopping during initialization was not reported: ' + Diagnostics);
  finally
    Probe.Free;
  end;
end;

begin
  try
    if (ParamCount = 2) and (ParamStr(1) = '--restore') then begin
      with TStringList.Create do
        try
          Add(ParamStr(1));
          Add(ParamStr(2));
          SaveToFile(ChangeFileExt(ParamStr(2), '.args'));
        finally
          Free;
        end;
      Halt(0);
    end;
    Application.Initialize;
    if (ParamCount = 1) and (ParamStr(1) = '--buffer-reset-tests') then begin
      TestIsolatedBufferInputs;
      TestGameBufferChaining;
      WriteLn('TRComp isolated inputs and game buffer chaining passed.');
      Halt(0);
    end;
    if (ParamCount = 1) and (ParamStr(1) = '--trcomp-core-tests') then begin
      TestContextEditing;
      TestRoutineExecution;
      TestIsolatedBufferInputs;
      TestGameBufferChaining;
      WriteLn('TRComp core workflow tests passed.');
      Halt(0);
    end;
    if (ParamCount = 1) and (ParamStr(1) = '--trcomp-mode-persistence') then begin
      TestCompilerModePersistence;
      WriteLn('Compiler mode default and persistence passed.');
      Halt(0);
    end;
    if (ParamCount = 2) and (ParamStr(1) = '--trcomp-snapshot') then begin
      TestSnapshotFile(ParamStr(2));
      WriteLn('TRD snapshot fixture import passed.');
      Halt(0);
    end;
    if (ParamCount = 2) and (ParamStr(1) = '--trcomp-simple') then begin
      TestSimpleAssignmentAndPlacement(ExpandFileName(ParamStr(2)));
      WriteLn('Simple assignment and placement checks passed.');
      Halt(0);
    end;
    if (ParamCount = 2) and (ParamStr(1) = '--trcomp-historical-script') then begin
      TestHistoricalAssignment(ExpandFileName(ParamStr(2)));
      WriteLn('Historical script assignment check passed.');
      Halt(0);
    end;
    if (ParamCount = 2) and (ParamStr(1) = '--trcomp-buffer-probe') then begin
      TestHistoricalBufferProbe(ExpandFileName(ParamStr(2)));
      WriteLn('Historical buffer probe passed.');
      Halt(0);
    end;
    if (ParamCount = 1) and (ParamStr(1) = '--trcomp-workflow-tests') then begin
      TestDefaultSnapshotPath;
      TestDarkMode;
      TestTRCompPreferences;
      TestTRCompLogWindow;
      TestCodeFolding;
      TestMainWindowLayout;
      TestSavedGameLauncher;
      TestMenuCommandStates;
      TestHistoricalEditingShortcuts;
      TestIndentationAndBookmarks;
      TestSearchCommands;
      TestNewFileAction;
      TestReopenCurrentFile;
      TestSaveMultipleDocumentsOnClose;
      TestExternalFileChangeProtection;
      TestSaveAsOpenDocument;
      TestDocumentEditingState;
      TestPascalSourceFormatting;
      TestApiTreeInsertion;
      TestApiCompletion;
      TestContextualApiHelp;
      TestCompileDiagnostics;
      TestHistoricalCompilerComparison;
      TestCompilerApiCompatibility;
      TestScriptSymbolNavigation;
      TestCallbackRunnerUI;
      TestScalarRunnerUI;
      TestCallbackAbi;
      TestStateConstants;
      TestCompilerModeUI;
      TestContextEditing;
      TestContextLifecycle;
      TestCustomTradeSchedule;
      TestUserDialogLayoutAndResults;
      TestPerPlayerBuffers;
      TestContextMap;
      TestVectorContextMap;
      TestRandomTerritoryAssignment;
      TestSnapshotImport;
      TestSavedGameImport;
      TestRoutineExecution;
      TestRepresentativeScriptRuntime;
      TestCurrentScriptAndModernApis;
      TestContextGameApiValues;
      TestRunnerSourceEdits;
      TestImportedPlayerStatus;
      TestIsolatedRandomGenerator;
      TestAdvancedRandomStreamIsolation;
      TestInvalidScriptAndContext;
      TestSimpleAssignmentAndPlacement(ExpandFileName(IncludeTrailingPathDelimiter(
        ExtractFilePath(ParamStr(0))) + '..\players\simple.trp'));
      TestRuntimeDebuggerIntegration;
      WriteLn('TRComp context lifecycle, parameter-grid, card-schedule, snapshot-import, routine-execution, and debugger tests passed.');
      Halt(0);
    end;
    if (ParamCount = 1) and (ParamStr(1) = '--trcomp-compatibility-tests') then begin
      TestHistoricalCompilerComparison;
      TestCompilerApiCompatibility;
      TestCurrentScriptAndModernApis;
      TestContextGameApiValues;
      TestSavedGameImport;
      WriteLn('TRComp compiler/API compatibility checks passed.');
      Halt(0);
    end;
    if (ParamCount = 1) and (ParamStr(1) = '--trcomp-scalar-state-tests') then begin
      TestCallbackRunnerUI;
      TestCompilerModeUI;
      TestScalarRunnerUI;
      TestStateConstants;
      TestCustomTradeSchedule;
      TestPerPlayerBuffers;
      TestContextMap;
      TestSnapshotImport;
      TestRoutineExecution;
      TestInvalidScriptAndContext;
      WriteLn('TRComp scalar conversion and state compatibility checks passed.');
      Halt(0);
    end;
    if (ParamCount = 1) and (ParamStr(1) = '--trcomp-abi-tests') then begin
      TestCallbackAbi;
      TestCompilerApiCompatibility;
      TestCurrentScriptAndModernApis;
      TestCallbackRunnerUI;
      TestUserDialogLayoutAndResults;
      TestContextualApiHelp;
      TestSearchCommands;
      TestSaveMultipleDocumentsOnClose;
      TestContextMap;
      WriteLn('TRComp callback, native-binding and event ABI checks passed.');
      Halt(0);
    end;
    if (ParamCount = 1) and (ParamStr(1) = '--trcomp-followup-tests') then begin
      TestRunnerSourceEdits;
      TestImportedPlayerStatus;
      TestIsolatedRandomGenerator;
      TestAdvancedRandomStreamIsolation;
      TestSearchCommands;
      TestApiCompletion;
      TestContextualApiHelp;
      TestRandomTerritoryAssignment;
      TestSavedGameImport;
      TestCompilerApiCompatibility;
      TestCallbackAbi;
      TestRoutineExecution;
      TestRuntimeDebuggerIntegration;
      WriteLn('TRComp conditional follow-up checks passed.');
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
    TestDarkMode;
    TestCodeFolding;
    TestCallbackRunnerUI;
    TestContextEditing;
    TestContextLifecycle;
    TestPerPlayerBuffers;
    TestContextMap;
    TestVectorContextMap;
    TestRandomTerritoryAssignment;
    TestRoutineExecution;
    TestIsolatedBufferInputs;
    TestGameBufferChaining;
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
