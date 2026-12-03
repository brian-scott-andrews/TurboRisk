unit TRCompContextForm;

{$MODE Delphi}

interface

uses
  Classes, SysUtils, Forms, Controls, StdCtrls, ExtCtrls, ComCtrls, Grids, Dialogs, Graphics,
  Globals;

type
  TfTRCompContext = class(TForm)
  private
    fPlayers: TStringGrid;
    fTerritories: TStringGrid;
    fBuffers: TStringGrid;
    fCurrentPlayer: TComboBox;
    fPerPlayerBuffers: TCheckBox;
    fClearBuffers: TButton;
    fTradeSchedule: TStringGrid;
    fBufferPlayer: Integer;
    fBufferMode, fUpdatingBuffers, fUpdatingContext: Boolean;
    fConquest: TCheckBox;
    fCardRule: TRadioGroup;
    fGameStatePanel: TPanel;
    fMessage: TMemo;
    fSnapshotDialog: TOpenDialog;
    fMapDialog: TOpenDialog;
    fProgramDialog: TOpenDialog;
    fPlayerColorDialog: TColorDialog;
    fProgramLastValue, fProgramOriginalValue: array[1..MAXPLAYERS] of string;
    fProgramOriginalComputer: array[1..MAXPLAYERS] of string;
    fProgramChanged: array[1..MAXPLAYERS] of Boolean;
    fMapImage: TImage;
    fMapArtwork: TBitmap;
    fMapLabel: TLabel;
    fMaxArmies: TEdit;
    fQuickPlayer: TComboBox;
    fQuickArmies: TEdit;
    fMapColors: array[1..MAXTERRITORIES] of TColor;
    fMapHasTerritory: array[1..MAXTERRITORIES] of Boolean;
    fMapHasCoord: array[1..MAXTERRITORIES] of Boolean;
    fMapCoords: array[1..MAXTERRITORIES] of TPoint;
    fMapOriginCounts: array[1..MAXTERRITORIES] of Integer;
    fMapOrigins: array[1..MAXTERRITORIES, 1..MAXORIGINS] of TPoint;
    fMapFontName: string;
    fMapFontSize: Integer;
    fMapTextFG, fMapTextBG: TColor;
    fDisplayedMap: string;
    fContextData: TTRCompContext;
    fDarkMode: Boolean;
    procedure LoadSnapshotClick(Sender: TObject);
    procedure LoadMapClick(Sender: TObject);
    procedure RandomizeMapClick(Sender: TObject);
    procedure ClearBuffersClick(Sender: TObject);
    procedure BufferSelectionChanged(Sender: TObject);
    procedure ConquestChanged(Sender: TObject);
    procedure CardRuleChanged(Sender: TObject);
    procedure PlayerGridSelectEditor(Sender: TObject; ACol, ARow: Longint;
      var Editor: TWinControl);
    procedure PlayerGridSetEditText(Sender: TObject; ACol, ARow: Longint;
      const Value: string);
    procedure PlayerGridMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure PlayerGridDblClick(Sender: TObject);
    procedure UpdatePlayerComputerFromProgram(Player: Integer; const ProgramName: string);
    procedure TerritoryGridSetEditText(Sender: TObject; ACol, ARow: Longint;
      const Value: string);
    procedure RefreshMapDisplay;
    procedure ClearMapDisplay;
    function FindMapTerritoryAt(X, Y: Integer): Integer;
    procedure AssignMapTerritory(Territory, Owner, Armies: Integer);
    procedure EditMapTerritory(Territory: Integer);
    procedure RefreshPlayerStats;
    function StoreBufferEdits: Boolean;
    procedure ShowBufferInputs;
    procedure MapMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure LoadContext(const Context: TTRCompContext);
    function SaveContext(var Context: TTRCompContext): Boolean;
    procedure LoadMapFile(const FileName: string);
    function RandomizeTerritories(const MaxArmiesText: string;
      out Notice: string): Boolean;
  end;

function EditTRCompContext(var Context: TTRCompContext;
  DarkMode: Boolean): Boolean;

implementation

uses IniFiles, TRCompSnapshot, VectorMapRenderer, TRCompTheme, Territ;

const
  PLAYER_COL_COLOR = 4;
  PLAYER_COL_CARDS = 5;
  PLAYER_COL_CTIV = 6;
  PLAYER_COL_NEW_ARMIES = 7;
  PLAYER_COL_ARMIES = 8;
  PLAYER_COL_TERRITORIES = 9;
  PLAYER_COL_CONTINENTS = 10;
  PLAYER_COL_FIRST_CARD = 11;
  PLAYER_COL_COMPUTER = 15;
  PLAYER_COL_CARD_TRADES = 16;

constructor TfTRCompContext.Create(AOwner: TComponent);
var
  Pages: TPageControl;
  Tab: TTabSheet;
  Buttons: TPanel;
  PlayerControls: TPanel;
  BufferPanel: TPanel;
  MapControls: TPanel;
  MapScroll: TScrollBox;
  i: Integer;
  CardSet: TCardsSet;
begin
  inherited CreateNew(AOwner);
  Caption := 'TRComp - Execution Context';
  Width := 850;
  Height := 600;
  Position := poScreenCenter;

  Pages := TPageControl.Create(Self);
  Pages.Parent := Self;
  Pages.Align := alClient;

  Tab := TTabSheet.Create(Self);
  Tab.PageControl := Pages;
  Tab.Caption := 'Players';
  fPlayers := TStringGrid.Create(Self);
  fPlayers.Parent := Tab;
  fPlayers.Align := alClient;
  fPlayers.FixedRows := 1;
  fPlayers.FixedCols := 1;
  fPlayers.ColCount := 17;
  fPlayers.RowCount := MAXPLAYERS + 1;
  fPlayers.Options := fPlayers.Options + [goEditing, goAlwaysShowEditor];
  fPlayers.OnSelectEditor := PlayerGridSelectEditor;
  fPlayers.OnSetEditText := PlayerGridSetEditText;
  fPlayers.OnMouseUp := PlayerGridMouseUp;
  fPlayers.OnDblClick := PlayerGridDblClick;
  fPlayers.Cells[0, 0] := 'Player';
  fPlayers.Cells[1, 0] := 'Active (1/0)';
  fPlayers.Cells[2, 0] := 'Name';
  fPlayers.Cells[3, 0] := 'Program';
  fPlayers.Cells[PLAYER_COL_COLOR, 0] := 'Color';
  fPlayers.Cells[PLAYER_COL_CARDS, 0] := 'Cards';
  fPlayers.Cells[PLAYER_COL_CTIV, 0] := 'CTIV';
  fPlayers.Cells[PLAYER_COL_NEW_ARMIES, 0] := 'New';
  fPlayers.Cells[PLAYER_COL_ARMIES, 0] := 'Armies';
  fPlayers.Cells[PLAYER_COL_TERRITORIES, 0] := 'Territories';
  fPlayers.Cells[PLAYER_COL_CONTINENTS, 0] := 'Continents';
  fPlayers.Cells[PLAYER_COL_FIRST_CARD, 0] := 'Infantry';
  fPlayers.Cells[PLAYER_COL_FIRST_CARD + 1, 0] := 'Artillery';
  fPlayers.Cells[PLAYER_COL_FIRST_CARD + 2, 0] := 'Cavalry';
  fPlayers.Cells[PLAYER_COL_FIRST_CARD + 3, 0] := 'Jokers';
  fPlayers.Cells[PLAYER_COL_COMPUTER, 0] := 'Computer (1/0)';
  fPlayers.Cells[PLAYER_COL_CARD_TRADES, 0] := 'Card trades';
  fPlayers.ColWidths[0] := 55;
  fPlayers.ColWidths[1] := 95;
  fPlayers.ColWidths[2] := 140;
  fPlayers.ColWidths[3] := 140;
  fPlayers.ColWidths[PLAYER_COL_COLOR] := 110;
  fPlayers.ColWidths[PLAYER_COL_CARDS] := 55;
  fPlayers.ColWidths[PLAYER_COL_CTIV] := 110;
  fPlayers.ColWidths[PLAYER_COL_NEW_ARMIES] := 55;
  fPlayers.ColWidths[PLAYER_COL_ARMIES] := 65;
  fPlayers.ColWidths[PLAYER_COL_TERRITORIES] := 80;
  fPlayers.ColWidths[PLAYER_COL_CONTINENTS] := 80;
  for i := PLAYER_COL_FIRST_CARD to PLAYER_COL_FIRST_CARD + 3 do
    fPlayers.ColWidths[i] := 75;
  fPlayers.ColWidths[PLAYER_COL_COMPUTER] := 105;
  fPlayers.ColWidths[PLAYER_COL_CARD_TRADES] := 90;
  for i := 1 to MAXPLAYERS do
    fPlayers.Cells[0, i] := IntToStr(i);
  fPlayerColorDialog := TColorDialog.Create(Self);
  fProgramDialog := TOpenDialog.Create(Self);
  fProgramDialog.Filter := 'TurboRisk programs (*.trp)|*.trp';
  fProgramDialog.DefaultExt := 'trp';
  fProgramDialog.InitialDir := IncludeTrailingPathDelimiter(
    ExtractFilePath(Application.ExeName)) + 'players';
  fProgramDialog.Options := fProgramDialog.Options +
    [ofFileMustExist, ofPathMustExist];

  PlayerControls := TPanel.Create(Self);
  PlayerControls.Parent := Tab;
  PlayerControls.Align := alBottom;
  PlayerControls.Height := 76;
  PlayerControls.BevelOuter := bvNone;
  fConquest := TCheckBox.Create(Self);
  fConquest.Name := 'Conquest';
  fConquest.Parent := PlayerControls;
  fConquest.SetBounds(8, 8, 330, 20);
  fConquest.Caption := 'Current player has conquered this turn';
  fConquest.OnChange := ConquestChanged;
  fCardRule := TRadioGroup.Create(Self);
  fCardRule.Name := 'CardTradeValue';
  fCardRule.Parent := PlayerControls;
  fCardRule.SetBounds(8, 30, 330, 42);
  fCardRule.Caption := 'Card trade value';
  fCardRule.Columns := 2;
  fCardRule.Items.Add('Based on combination');
  fCardRule.Items.Add('Based on progression');
  fCardRule.OnClick := CardRuleChanged;
  with TLabel.Create(Self) do begin
    Parent := PlayerControls;
    Caption := 'Game state';
    SetBounds(355, 8, 90, 20);
  end;
  fGameStatePanel := TPanel.Create(Self);
  fGameStatePanel.Name := 'GameStateValue';
  fGameStatePanel.Parent := PlayerControls;
  fGameStatePanel.SetBounds(355, 30, 110, 30);
  fGameStatePanel.BevelOuter := bvLowered;

  Tab := TTabSheet.Create(Self);
  Tab.PageControl := Pages;
  Tab.Caption := 'Map';
  MapControls := TPanel.Create(Self);
  MapControls.Parent := Tab;
  MapControls.Align := alTop;
  MapControls.Height := 95;
  MapControls.BevelOuter := bvNone;
  with TButton.Create(Self) do begin
    Parent := MapControls;
    Caption := 'Load map...';
    SetBounds(8, 4, 105, 28);
    OnClick := LoadMapClick;
  end;
  with TButton.Create(Self) do begin
    Parent := MapControls;
    Caption := 'Random';
    SetBounds(125, 4, 80, 28);
    OnClick := RandomizeMapClick;
  end;
  with TLabel.Create(Self) do begin
    Parent := MapControls;
    Caption := 'Max armies:';
    SetBounds(215, 10, 75, 20);
  end;
  fMaxArmies := TEdit.Create(Self);
  fMaxArmies.Parent := MapControls;
  fMaxArmies.SetBounds(292, 6, 70, 24);
  fMaxArmies.Text := '1';
  with TLabel.Create(Self) do begin
    Parent := MapControls;
    Caption := 'Quick assign player:';
    SetBounds(8, 41, 120, 20);
  end;
  fQuickPlayer := TComboBox.Create(Self);
  fQuickPlayer.Name := 'QuickAssignPlayer';
  fQuickPlayer.Parent := MapControls;
  fQuickPlayer.SetBounds(125, 36, 112, 24);
  fQuickPlayer.Style := csDropDownList;
  fQuickPlayer.Items.Add('0: unassigned');
  for i := 1 to MAXPLAYERS do
    fQuickPlayer.Items.Add(IntToStr(i));
  fQuickPlayer.ItemIndex := 0;
  with TLabel.Create(Self) do begin
    Parent := MapControls;
    Caption := 'Armies:';
    SetBounds(250, 41, 50, 20);
  end;
  fQuickArmies := TEdit.Create(Self);
  fQuickArmies.Name := 'QuickAssignArmies';
  fQuickArmies.Parent := MapControls;
  fQuickArmies.SetBounds(305, 36, 60, 24);
  fQuickArmies.Text := '0';
  fMapLabel := TLabel.Create(Self);
  fMapLabel.Parent := MapControls;
  fMapLabel.SetBounds(8, 72, 500, 20);
  fMapLabel.Caption := 'No map selected';
  fMapDialog := TOpenDialog.Create(Self);
  fMapDialog.Filter := 'TurboRisk maps (*.trm)|*.trm';
  fMapDialog.DefaultExt := 'trm';
  fMapDialog.InitialDir := IncludeTrailingPathDelimiter(
    ExtractFilePath(Application.ExeName)) + 'maps';
  fMapDialog.Options := fMapDialog.Options + [ofFileMustExist, ofPathMustExist];
  fTerritories := TStringGrid.Create(Self);
  fTerritories.Parent := Tab;
  fTerritories.Align := alRight;
  fTerritories.Width := 370;
  fTerritories.FixedRows := 1;
  fTerritories.FixedCols := 0;
  fTerritories.ColCount := 3;
  fTerritories.RowCount := MAXTERRITORIES + 1;
  fTerritories.Options := fTerritories.Options + [goEditing, goAlwaysShowEditor];
  fTerritories.Cells[0, 0] := 'Territory';
  fTerritories.Cells[1, 0] := 'Owner (0-10)';
  fTerritories.Cells[2, 0] := 'Armies';
  fTerritories.ColWidths[0] := 165;
  fTerritories.ColWidths[1] := 90;
  fTerritories.ColWidths[2] := 75;
  fTerritories.OnSetEditText := TerritoryGridSetEditText;
  MapScroll := TScrollBox.Create(Self);
  MapScroll.Parent := Tab;
  MapScroll.Align := alClient;
  fMapImage := TImage.Create(Self);
  fMapImage.Parent := MapScroll;
  fMapImage.AutoSize := True;
  fMapImage.OnMouseDown := MapMouseDown;
  fMapArtwork := TBitmap.Create;

  Tab := TTabSheet.Create(Self);
  Tab.PageControl := Pages;
  Tab.Caption := 'Buffers';
  BufferPanel := TPanel.Create(Self);
  BufferPanel.Parent := Tab;
  BufferPanel.Align := alLeft;
  BufferPanel.Width := 220;
  BufferPanel.BevelOuter := bvNone;
  fPerPlayerBuffers := TCheckBox.Create(Self);
  fPerPlayerBuffers.Name := 'PerPlayerBuffers';
  fPerPlayerBuffers.Parent := BufferPanel;
  fPerPlayerBuffers.Align := alTop;
  fPerPlayerBuffers.Height := 28;
  fPerPlayerBuffers.Caption := 'Separate player inputs';
  fPerPlayerBuffers.OnChange := BufferSelectionChanged;
  fClearBuffers := TButton.Create(Self);
  with fClearBuffers do begin
    Parent := BufferPanel;
    Align := alBottom;
    Height := 30;
    Caption := 'Clear all IN buffers';
    OnClick := ClearBuffersClick;
  end;
  fBuffers := TStringGrid.Create(Self);
  fBuffers.Parent := BufferPanel;
  fBuffers.Align := alClient;
  fBuffers.FixedRows := 1;
  fBuffers.FixedCols := 1;
  fBuffers.ColCount := 2;
  fBuffers.RowCount := MAXBUFFER + 1;
  fBuffers.Options := fBuffers.Options + [goEditing, goAlwaysShowEditor];
  fBuffers.Cells[0, 0] := 'Buffer';
  fBuffers.Cells[1, 0] := 'Value';
  fBuffers.ColWidths[0] := 90;
  fBuffers.ColWidths[1] := 110;
  for i := 1 to MAXBUFFER do
    fBuffers.Cells[0, i] := IntToStr(i);
  Tab := TTabSheet.Create(Self);
  Tab.PageControl := Pages;
  Tab.Caption := 'Message';
  fMessage := TMemo.Create(Self);
  fMessage.Name := 'ContextMessage';
  fMessage.Parent := Tab;
  fMessage.Align := alClient;
  fMessage.ReadOnly := True;

  Tab := TTabSheet.Create(Self);
  Tab.PageControl := Pages;
  Tab.Caption := 'Card trade schedule';
  with TLabel.Create(Self) do begin
    Parent := Tab;
    Caption := 'Combination values by set; progressive values by trade. ' +
      'The increment applies after trade 8.';
    SetBounds(8, 8, 680, 24);
  end;
  fTradeSchedule := TStringGrid.Create(Self);
  fTradeSchedule.Name := 'CardTradeSchedule';
  fTradeSchedule.Parent := Tab;
  fTradeSchedule.SetBounds(8, 36, 380, 300);
  fTradeSchedule.FixedRows := 1;
  fTradeSchedule.FixedCols := 1;
  fTradeSchedule.ColCount := 2;
  fTradeSchedule.RowCount := 14;
  fTradeSchedule.Options :=
    fTradeSchedule.Options + [goEditing, goAlwaysShowEditor];
  fTradeSchedule.Cells[0, 0] := 'Schedule entry';
  fTradeSchedule.Cells[1, 0] := 'Value';
  for CardSet := Low(TCardsSet) to High(TCardsSet) do
    case CardSet of
      csInf: fTradeSchedule.Cells[0, 1 + Ord(CardSet)] :=
        'Combination: Infantry';
      csArt: fTradeSchedule.Cells[0, 1 + Ord(CardSet)] :=
        'Combination: Artillery';
      csCav: fTradeSchedule.Cells[0, 1 + Ord(CardSet)] :=
        'Combination: Cavalry';
      csDif: fTradeSchedule.Cells[0, 1 + Ord(CardSet)] :=
        'Combination: Different';
    end;
  for i := 1 to 8 do
    fTradeSchedule.Cells[0, 4 + i] :=
      'Progressive trade ' + IntToStr(i);
  fTradeSchedule.Cells[0, 13] := 'Increment after trade 8';
  fTradeSchedule.ColWidths[0] := 250;
  fTradeSchedule.ColWidths[1] := 100;

  Buttons := TPanel.Create(Self);
  Buttons.Parent := Self;
  Buttons.Align := alBottom;
  Buttons.Height := 78;
  Buttons.BevelOuter := bvNone;
  fCurrentPlayer := TComboBox.Create(Self);
  fCurrentPlayer.Parent := Buttons;
  fCurrentPlayer.Left := 8;
  fCurrentPlayer.Top := 8;
  fCurrentPlayer.Width := 130;
  fCurrentPlayer.Style := csDropDownList;
  fCurrentPlayer.Name := 'CurrentPlayer';
  fCurrentPlayer.OnChange := BufferSelectionChanged;
  for i := 1 to MAXPLAYERS do
    fCurrentPlayer.Items.Add('Player ' + IntToStr(i));
  fSnapshotDialog := TOpenDialog.Create(Self);
  fSnapshotDialog.Filter :=
    'TRComp contexts (*.trd;*.trg)|*.trd;*.trg|' +
    'TRD error snapshots (*.trd)|*.trd|' +
    'TRG saved games (*.trg)|*.trg|All files (*.*)|*.*';
  fSnapshotDialog.DefaultExt := 'trd';
  fSnapshotDialog.Options := fSnapshotDialog.Options +
    [ofFileMustExist, ofPathMustExist];
  with TButton.Create(Self) do begin
    Parent := Buttons;
    Caption := 'Load TRD/TRG...';
    OnClick := LoadSnapshotClick;
    SetBounds(510, 8, 130, 30);
  end;
  with TButton.Create(Self) do begin
    Parent := Buttons;
    Caption := 'Cancel';
    ModalResult := mrCancel;
    SetBounds(650, 8, 82, 30);
  end;
  with TButton.Create(Self) do begin
    Parent := Buttons;
    Caption := 'Use Context';
    Default := True;
    ModalResult := mrOk;
    SetBounds(740, 8, 92, 30);
  end;
end;

destructor TfTRCompContext.Destroy;
begin
  fMapArtwork.Free;
  inherited Destroy;
end;

procedure TfTRCompContext.ClearBuffersClick(Sender: TObject);
var
  I: Integer;
begin
  for I := 1 to MAXBUFFER do
    fBuffers.Cells[1, I] := '0';
end;

procedure TfTRCompContext.PlayerGridSelectEditor(Sender: TObject;
  ACol, ARow: Longint; var Editor: TWinControl);
begin
  if (ACol = 1) or (ACol = PLAYER_COL_CARDS) or
     (ACol >= PLAYER_COL_ARMIES) and (ACol <= PLAYER_COL_CONTINENTS) then
    Editor := nil;
end;

procedure TfTRCompContext.PlayerGridSetEditText(Sender: TObject;
  ACol, ARow: Longint; const Value: string);
begin
  if not fUpdatingContext and (ARow > 0) and (ARow <= MAXPLAYERS) then begin
    if ACol = 3 then
      UpdatePlayerComputerFromProgram(ARow, Value)
    else if (ACol >= PLAYER_COL_FIRST_CARD) and
      (ACol <= PLAYER_COL_FIRST_CARD + 3) then
      RefreshPlayerStats;
  end;
end;

procedure TfTRCompContext.UpdatePlayerComputerFromProgram(Player: Integer;
  const ProgramName: string);
begin
  if ProgramName = fProgramLastValue[Player] then
    Exit;
  if not fProgramChanged[Player] then begin
    fProgramOriginalValue[Player] := fProgramLastValue[Player];
    fProgramOriginalComputer[Player] :=
      fPlayers.Cells[PLAYER_COL_COMPUTER, Player];
    fProgramChanged[Player] := True;
  end;
  fProgramLastValue[Player] := ProgramName;
  if ProgramName = fProgramOriginalValue[Player] then begin
    fPlayers.Cells[PLAYER_COL_COMPUTER, Player] :=
      fProgramOriginalComputer[Player];
    fProgramChanged[Player] := False;
  end
  else
    fPlayers.Cells[PLAYER_COL_COMPUTER, Player] :=
      IntToStr(Ord(Trim(ProgramName) <> ''));
end;

procedure TfTRCompContext.PlayerGridMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Col, Row: Longint;
begin
  if Button <> mbLeft then
    Exit;
  fPlayers.MouseToCell(X, Y, Col, Row);
  if (Col <> 1) or (Row < 1) or (Row > MAXPLAYERS) then
    Exit;
  if fPlayers.Cells[1, Row] = '1' then
    fPlayers.Cells[1, Row] := '0'
  else if fPlayers.Cells[1, Row] = '0' then
    fPlayers.Cells[1, Row] := '1';
end;

procedure TfTRCompContext.PlayerGridDblClick(Sender: TObject);
var
  Player: Integer;
begin
  Player := fPlayers.Row;
  if (Player < 1) or (Player > MAXPLAYERS) then
    Exit;
  if fPlayers.Col = PLAYER_COL_COLOR then begin
    fPlayerColorDialog.Color := fContextData.PlayerColor[Player];
    if fPlayerColorDialog.Execute then begin
      fContextData.PlayerColor[Player] := fPlayerColorDialog.Color;
      fPlayers.Cells[PLAYER_COL_COLOR, Player] :=
        ColorToString(fPlayerColorDialog.Color);
      RefreshMapDisplay;
    end;
  end
  else if fPlayers.Col = 3 then begin
    fProgramDialog.FileName := fPlayers.Cells[3, Player];
    if fProgramDialog.Execute then begin
      fPlayers.Cells[3, Player] :=
        ExtractFileName(fProgramDialog.FileName);
      UpdatePlayerComputerFromProgram(Player, fPlayers.Cells[3, Player]);
    end;
  end;
end;

procedure TfTRCompContext.TerritoryGridSetEditText(Sender: TObject;
  ACol, ARow: Longint; const Value: string);
begin
  if not fUpdatingContext and (ARow > 0) and (ARow <= MAXTERRITORIES) and
     ((ACol = 1) or (ACol = 2)) then
  begin
    RefreshPlayerStats;
    RefreshMapDisplay;
  end;
end;

procedure TfTRCompContext.RefreshPlayerStats;
var
  PlayerTerritories: array[1..MAXPLAYERS] of Integer;
  PlayerArmies, Cards, Owner, Armies, I, Player: Integer;
  C: TContId;
  HasTerritory, Complete: Boolean;
begin
  for Player := 1 to MAXPLAYERS do begin
    PlayerTerritories[Player] := 0;
    PlayerArmies := 0;
    Cards := 0;
    for I := Ord(Low(TCard)) to Ord(High(TCard)) do
      Inc(Cards, StrToIntDef(
        fPlayers.Cells[PLAYER_COL_FIRST_CARD + I, Player], 0));
    fPlayers.Cells[PLAYER_COL_CARDS, Player] := IntToStr(Cards);
    for I := 1 to MAXTERRITORIES do
      if TryStrToInt(fTerritories.Cells[1, I], Owner) and
         (Owner = Player) then begin
        Inc(PlayerTerritories[Player]);
        if TryStrToInt(fTerritories.Cells[2, I], Armies) then
          Inc(PlayerArmies, Armies);
      end;
    fPlayers.Cells[PLAYER_COL_ARMIES, Player] := IntToStr(PlayerArmies);
    fPlayers.Cells[PLAYER_COL_TERRITORIES, Player] :=
      IntToStr(PlayerTerritories[Player]);
  end;
  fGameStatePanel.Caption := 'Playing';
  for I := 1 to MAXTERRITORIES do
    if not TryStrToInt(fTerritories.Cells[1, I], Owner) or
       (Owner < 1) then begin
      fGameStatePanel.Caption := 'Assigning';
      Break;
    end;
  for Player := 1 to MAXPLAYERS do begin
    PlayerArmies := 0;
    if arTerritory[1].Name <> '' then
      for C := Low(TContId) to High(TContId) do begin
        HasTerritory := False;
        Complete := True;
        for I := 1 to MAXTERRITORIES do
          if arTerritory[I].Contin = C then begin
            HasTerritory := True;
            if not TryStrToInt(fTerritories.Cells[1, I], Owner) or
               (Owner <> Player) then
              Complete := False;
          end;
        if HasTerritory and Complete then
          Inc(PlayerArmies);
      end;
    fPlayers.Cells[PLAYER_COL_CONTINENTS, Player] := IntToStr(PlayerArmies);
  end;
end;

function TfTRCompContext.StoreBufferEdits: Boolean;
var
  I: Integer;
  Values: TPlayerBuffer;
begin
  Result := False;
  for I := 1 to MAXBUFFER do
    if not TryStrToFloat(fBuffers.Cells[1, I], Values[I]) then begin
      MessageDlg('Buffer ' + IntToStr(I) + ' has an invalid value.',
        mtError, [mbOk], 0);
      Exit;
    end;
  if fBufferMode then
    fContextData.PlayerBuffers[fBufferPlayer] := Values
  else
    fContextData.Buffers := Values;
  Result := True;
end;

procedure TfTRCompContext.ShowBufferInputs;
var
  I: Integer;
begin
  if fBufferMode then
    fClearBuffers.Caption := 'Clear this player''s inputs'
  else
    fClearBuffers.Caption := 'Clear all IN buffers';
  for I := 1 to MAXBUFFER do
    if fBufferMode then
      fBuffers.Cells[1, I] :=
        FloatToStr(fContextData.PlayerBuffers[fBufferPlayer, I])
    else
      fBuffers.Cells[1, I] := FloatToStr(fContextData.Buffers[I]);
end;

procedure TfTRCompContext.BufferSelectionChanged(Sender: TObject);
var
  I, NewPlayer: Integer;
begin
  if fUpdatingBuffers then
    Exit;
  NewPlayer := fCurrentPlayer.ItemIndex + 1;
  if (NewPlayer < 1) or (NewPlayer > MAXPLAYERS) then
    Exit;
  if not StoreBufferEdits then begin
    fUpdatingBuffers := True;
    try
      fCurrentPlayer.ItemIndex := fBufferPlayer - 1;
      fPerPlayerBuffers.Checked := fBufferMode;
    finally
      fUpdatingBuffers := False;
    end;
    Exit;
  end;
  if fPerPlayerBuffers.Checked and not fContextData.PlayerBuffersInitialized then begin
    for I := 1 to MAXPLAYERS do
      fContextData.PlayerBuffers[I] := fContextData.Buffers;
    fContextData.PlayerBuffersInitialized := True;
  end;
  fBufferMode := fPerPlayerBuffers.Checked;
  fBufferPlayer := NewPlayer;
  ShowBufferInputs;
end;

procedure TfTRCompContext.ConquestChanged(Sender: TObject);
begin
  if not fUpdatingContext then
    fContextData.Conquest := fConquest.Checked;
end;

procedure TfTRCompContext.CardRuleChanged(Sender: TObject);
begin
  if not fUpdatingContext and (fCardRule.ItemIndex >= 0) then
    fContextData.CardTradeByCombination := fCardRule.ItemIndex = 0;
end;

procedure TfTRCompContext.LoadContext(const Context: TTRCompContext);
var
  i, iTerritory: Integer;
  CardSet: TCardsSet;
begin
  if (Context.CurrentPlayer < 1) or (Context.CurrentPlayer > MAXPLAYERS) then
    raise EArgumentException.Create('The current player is out of range.');
  if Context.UsePerPlayerBuffers and not Context.PlayerBuffersInitialized then
    raise EArgumentException.Create('Per-player buffer inputs have not been initialized.');
  fContextData := Context;
  fBufferPlayer := Context.CurrentPlayer;
  fBufferMode := Context.UsePerPlayerBuffers;
  fUpdatingBuffers := True;
  try
    fCurrentPlayer.ItemIndex := Context.CurrentPlayer - 1;
    fPerPlayerBuffers.Checked := fBufferMode;
  finally
    fUpdatingBuffers := False;
  end;
  if Context.MapFile = '' then begin
    ClearMapDisplay;
    fDisplayedMap := '';
    fMapLabel.Caption := 'No map selected';
  end
  else if not SameFileName(fDisplayedMap, Context.MapFile) then begin
    try
      LoadMapFile(Context.MapFile);
    except
      on E: Exception do begin
        ClearMapDisplay;
        fDisplayedMap := '';
        fMapLabel.Caption := 'Map unavailable: ' + Context.MapFile;
        MessageDlg('Could not load map: ' + E.Message, mtError, [mbOk], 0);
      end;
    end;
  end;
  fUpdatingContext := True;
  try
    fConquest.Checked := Context.Conquest;
    if Context.CardTradeByCombination then
      fCardRule.ItemIndex := 0
    else
      fCardRule.ItemIndex := 1;
    for CardSet := Low(TCardsSet) to High(TCardsSet) do
      if Context.HasCustomCardTradeSchedule then
        fTradeSchedule.Cells[1, 1 + Ord(CardSet)] :=
          IntToStr(Context.CardSetValues[CardSet])
      else
        fTradeSchedule.Cells[1, 1 + Ord(CardSet)] :=
          IntToStr(RSetValue[CardSet]);
    for i := 1 to 8 do
      if Context.HasCustomCardTradeSchedule then
        fTradeSchedule.Cells[1, 4 + i] :=
          IntToStr(Context.ProgressiveTradeValues[i])
      else
        fTradeSchedule.Cells[1, 4 + i] := IntToStr(RTradeValue[i]);
    if Context.HasCustomCardTradeSchedule then
      fTradeSchedule.Cells[1, 13] :=
        IntToStr(Context.ProgressiveTradeIncrement)
    else
      fTradeSchedule.Cells[1, 13] := IntToStr(RValueInc);
    for i := 1 to MAXPLAYERS do begin
      fPlayers.Cells[1, i] := IntToStr(Ord(Context.PlayerActive[i]));
      fPlayers.Cells[2, i] := Context.PlayerName[i];
      fPlayers.Cells[3, i] := Context.PlayerProgram[i];
      fProgramLastValue[i] := Context.PlayerProgram[i];
      fProgramChanged[i] := False;
      fPlayers.Cells[PLAYER_COL_COLOR, i] :=
        ColorToString(Context.PlayerColor[i]);
      fPlayers.Cells[PLAYER_COL_NEW_ARMIES, i] :=
        IntToStr(Context.PlayerNewArmies[i]);
      fPlayers.Cells[PLAYER_COL_FIRST_CARD, i] :=
        IntToStr(Context.PlayerCards[i, caInf]);
      fPlayers.Cells[PLAYER_COL_FIRST_CARD + 1, i] :=
        IntToStr(Context.PlayerCards[i, caArt]);
      fPlayers.Cells[PLAYER_COL_FIRST_CARD + 2, i] :=
        IntToStr(Context.PlayerCards[i, caCav]);
      fPlayers.Cells[PLAYER_COL_FIRST_CARD + 3, i] :=
        IntToStr(Context.PlayerCards[i, caJok]);
      fPlayers.Cells[PLAYER_COL_COMPUTER, i] :=
        IntToStr(Ord(Context.PlayerComputer[i]));
      fPlayers.Cells[PLAYER_COL_CARD_TRADES, i] :=
        IntToStr(Context.PlayerCardTrades[i]);
      if Context.PlayerHasSnapshotTradeValue[i] then
        fPlayers.Cells[PLAYER_COL_CTIV, i] :=
          IntToStr(Context.PlayerSnapshotTradeValue[i])
      else
        fPlayers.Cells[PLAYER_COL_CTIV, i] := 'auto';
    end;
    for iTerritory := 1 to MAXTERRITORIES do begin
      fTerritories.Cells[0, iTerritory] := arTerritory[iTerritory].Name;
      fTerritories.Cells[1, iTerritory] :=
        IntToStr(Context.TerritoryOwner[iTerritory]);
      fTerritories.Cells[2, iTerritory] :=
        IntToStr(Context.TerritoryArmies[iTerritory]);
    end;
  finally
    fUpdatingContext := False;
  end;
  RefreshPlayerStats;
  RefreshMapDisplay;
  ShowBufferInputs;
  fMessage.Lines.Text := Context.Message;
end;

procedure TfTRCompContext.ClearMapDisplay;
var
  I: Integer;
begin
  fMapImage.Picture.Clear;
  fMapArtwork.SetSize(0, 0);
  for I := 1 to MAXTERRITORIES do begin
    fMapHasTerritory[I] := False;
    fMapHasCoord[I] := False;
    fMapOriginCounts[I] := 0;
  end;
end;

procedure TfTRCompContext.RefreshMapDisplay;
var
  I, J, Owner, Armies: Integer;
  OwnerColor: TColor;
  ArmyText: string;
  Point: TPoint;
begin
  if (fMapArtwork = nil) or (fMapArtwork.Width = 0) or
     (fMapArtwork.Height = 0) then
    Exit;
  fMapImage.Picture.Bitmap.Assign(fMapArtwork);
  for I := 1 to MAXTERRITORIES do begin
    if not fMapHasTerritory[I] or
       not TryStrToInt(fTerritories.Cells[1, I], Owner) or
       (Owner < 1) or (Owner > MAXPLAYERS) then
      Continue;
    OwnerColor := ColorToRGB(fContextData.PlayerColor[Owner]);
    for J := 1 to fMapOriginCounts[I] do begin
      Point := fMapOrigins[I, J];
      if (Point.X >= 0) and (Point.X < fMapArtwork.Width) and
         (Point.Y >= 0) and (Point.Y < fMapArtwork.Height) then
        FTFloodFill(fMapImage, Point.X, Point.Y, OwnerColor);
    end;
  end;

  with fMapImage.Picture.Bitmap.Canvas do begin
    Font.Name := fMapFontName;
    Font.Size := fMapFontSize;
    Font.Color := fMapTextFG;
    Brush.Style := bsSolid;
    Brush.Color := fMapTextBG;
    for I := 1 to MAXTERRITORIES do
      if fMapHasTerritory[I] and fMapHasCoord[I] then begin
        if not TryStrToInt(fTerritories.Cells[2, I], Armies) then
          Armies := 0;
        ArmyText := FormatFloat('000', Armies);
        if Length(ArmyText) > 3 then
          ArmyText := Copy(ArmyText, 1, 3);
        TextOut(fMapCoords[I].X, fMapCoords[I].Y, ArmyText);
      end;
  end;
end;

function TfTRCompContext.FindMapTerritoryAt(X, Y: Integer): Integer;
var
  I: Integer;
  PixelColor: TColor;
begin
  Result := 0;
  if (X < 0) or (Y < 0) or (X >= fMapArtwork.Width) or
     (Y >= fMapArtwork.Height) then
    Exit;
  PixelColor := ColorToRGB(fMapArtwork.Canvas.Pixels[X, Y]);
  for I := 1 to MAXTERRITORIES do
    if fMapHasTerritory[I] and
       (ColorToRGB(fMapColors[I]) = PixelColor) then begin
      Result := I;
      Exit;
    end;
end;

procedure TfTRCompContext.AssignMapTerritory(Territory, Owner,
  Armies: Integer);
var
  WasUpdating: Boolean;
begin
  if (Territory < 1) or (Territory > MAXTERRITORIES) then
    raise ERangeError.Create('Territory index is out of range.');
  if (Owner < 0) or (Owner > MAXPLAYERS) then
    raise ERangeError.Create('Territory owner is out of range.');
  if Armies < 0 then
    raise ERangeError.Create('Territory armies cannot be negative.');
  if Owner = 0 then
    Armies := 0;
  WasUpdating := fUpdatingContext;
  fUpdatingContext := True;
  try
    fTerritories.Cells[1, Territory] := IntToStr(Owner);
    fTerritories.Cells[2, Territory] := IntToStr(Armies);
  finally
    fUpdatingContext := WasUpdating;
  end;
  RefreshPlayerStats;
  RefreshMapDisplay;
end;

procedure TfTRCompContext.EditMapTerritory(Territory: Integer);
var
  Dialog: TForm;
  NamePanel: TPanel;
  PlayerLabel, ArmiesLabel: TLabel;
  PlayerChoice: TComboBox;
  ArmiesEdit: TEdit;
  ArmySpinner: TUpDown;
  AcceptButton, CancelButton: TButton;
  I, Owner, Armies: Integer;
  TerritoryName: string;
begin
  if (Territory < 1) or (Territory > MAXTERRITORIES) then
    Exit;
  TerritoryName := Trim(fTerritories.Cells[0, Territory]);
  if TerritoryName = '' then
    TerritoryName := 'Territory ' + IntToStr(Territory);

  if not TryStrToInt(fTerritories.Cells[1, Territory], Owner) or
     (Owner < 0) or (Owner > MAXPLAYERS) then
    Owner := 0;
  if not TryStrToInt(fTerritories.Cells[2, Territory], Armies) or
     (Armies < 0) then
    Armies := 0;
  if Armies > 10000 then
    Armies := 10000;

  Dialog := TForm.Create(Self);
  try
    Dialog.Name := 'AssignTerritoryDialog';
    Dialog.Caption := 'Assign Territory';
    Dialog.BorderStyle := bsDialog;
    Dialog.Position := poScreenCenter;
    Dialog.ClientWidth := 166;
    Dialog.ClientHeight := 178;
    NamePanel := TPanel.Create(Dialog);
    NamePanel.Name := 'TerritoryName';
    NamePanel.Parent := Dialog;
    NamePanel.SetBounds(5, 5, 156, 31);
    NamePanel.BevelOuter := bvLowered;
    NamePanel.Caption := TerritoryName;
    PlayerLabel := TLabel.Create(Dialog);
    PlayerLabel.Parent := Dialog;
    PlayerLabel.SetBounds(5, 45, 70, 13);
    PlayerLabel.Caption := 'Player';
    PlayerChoice := TComboBox.Create(Dialog);
    PlayerChoice.Name := 'TerritoryPlayer';
    PlayerChoice.Parent := Dialog;
    PlayerChoice.SetBounds(5, 60, 156, 21);
    PlayerChoice.Style := csDropDownList;
    PlayerChoice.Items.Add('0: * unassigned *');
    for I := 1 to MAXPLAYERS do
      PlayerChoice.Items.Add(IntToStr(I) + ': ' + fPlayers.Cells[2, I]);
    PlayerChoice.ItemIndex := Owner;
    ArmiesLabel := TLabel.Create(Dialog);
    ArmiesLabel.Parent := Dialog;
    ArmiesLabel.SetBounds(5, 90, 60, 13);
    ArmiesLabel.Caption := 'Armies';
    ArmiesEdit := TEdit.Create(Dialog);
    ArmiesEdit.Name := 'TerritoryArmies';
    ArmiesEdit.Parent := Dialog;
    ArmiesEdit.SetBounds(5, 105, 81, 21);
    ArmiesEdit.Text := IntToStr(Armies);
    ArmySpinner := TUpDown.Create(Dialog);
    ArmySpinner.Parent := Dialog;
    ArmySpinner.SetBounds(86, 105, 15, 21);
    ArmySpinner.Associate := ArmiesEdit;
    ArmySpinner.Min := 0;
    ArmySpinner.Max := 10000;
    ArmySpinner.Position := Armies;
    AcceptButton := TButton.Create(Dialog);
    AcceptButton.Parent := Dialog;
    AcceptButton.SetBounds(5, 140, 76, 31);
    AcceptButton.Caption := 'OK';
    AcceptButton.Default := True;
    AcceptButton.ModalResult := mrOk;
    CancelButton := TButton.Create(Dialog);
    CancelButton.Parent := Dialog;
    CancelButton.SetBounds(90, 140, 71, 31);
    CancelButton.Caption := 'Cancel';
    CancelButton.Cancel := True;
    CancelButton.ModalResult := mrCancel;
    ApplyTRCompTheme(Dialog, fDarkMode);
    while True do begin
      if Dialog.ShowModal <> mrOk then
        Exit;
      if not TryStrToInt(ArmiesEdit.Text, Armies) or
         (Armies < 0) or (Armies > 10000) then begin
        MessageDlg('Armies must be an integer from 0 to 10000.',
          mtError, [mbOk], 0);
        Continue;
      end;
      Owner := PlayerChoice.ItemIndex;
      if (Owner < 0) or (Owner > MAXPLAYERS) then begin
        MessageDlg('Select a player or unassigned.', mtError, [mbOk], 0);
        Continue;
      end;
      AssignMapTerritory(Territory, Owner, Armies);
      Exit;
    end;
  finally
    Dialog.Free;
  end;
end;

procedure TfTRCompContext.LoadMapFile(const FileName: string);
var
  Bitmap: TBitmap;
  IniFile: TIniFile;
  Colors: array[1..MAXTERRITORIES] of TColor;
  HasTerritory, HasCoord: array[1..MAXTERRITORIES] of Boolean;
  Coordinates: array[1..MAXTERRITORIES] of TPoint;
  OriginCounts: array[1..MAXTERRITORIES] of Integer;
  Origins: array[1..MAXTERRITORIES, 1..MAXORIGINS] of TPoint;
  I, J: Integer;
  Section: string;
  MapFontName: string;
  MapFontSize: Integer;
  MapTextFG, MapTextBG: TColor;
begin
  if not SameText(ExtractFileExt(FileName), '.trm') then
    raise Exception.Create('Select a TurboRisk map (.trm).');
  Bitmap := TBitmap.Create;
  try
    LoadMapArtwork(FileName, Bitmap);
    FillChar(HasTerritory, SizeOf(HasTerritory), 0);
    FillChar(HasCoord, SizeOf(HasCoord), 0);
    FillChar(Coordinates, SizeOf(Coordinates), 0);
    FillChar(OriginCounts, SizeOf(OriginCounts), 0);
    FillChar(Origins, SizeOf(Origins), 0);
    IniFile := TIniFile.Create(FileName);
    try
      MapFontName := IniFile.ReadString('Map', 'FontName', 'Courier New');
      MapFontSize := IniFile.ReadInteger('Map', 'FontSize', 8);
      if MapFontSize < 1 then
        MapFontSize := 8;
      MapTextFG := IniFile.ReadInteger('Map', 'TextFG', clBlack);
      MapTextBG := IniFile.ReadInteger('Map', 'TextBG', clWhite);
      for I := 1 to MAXTERRITORIES do begin
        Section := 'Territory_' + IntToStr(I);
        HasTerritory[I] := IniFile.ValueExists(Section, 'Color');
        Colors[I] := IniFile.ReadInteger(Section, 'Color', clBlack);
        HasCoord[I] := IniFile.ValueExists(Section, 'Tx') and
          IniFile.ValueExists(Section, 'Ty');
        Coordinates[I] := Point(IniFile.ReadInteger(Section, 'Tx', 0),
          IniFile.ReadInteger(Section, 'Ty', 0));
        OriginCounts[I] := IniFile.ReadInteger(Section, 'FFCount', 0);
        if (OriginCounts[I] < 0) or (OriginCounts[I] > MAXORIGINS) then
          raise Exception.CreateFmt('Invalid flood-fill count for territory %d.',
            [I]);
        for J := 1 to OriginCounts[I] do begin
          if not IniFile.ValueExists(Section, 'FF' + IntToStr(J) + 'x') or
             not IniFile.ValueExists(Section, 'FF' + IntToStr(J) + 'y') then
            raise Exception.CreateFmt(
              'Missing flood-fill coordinate for territory %d.', [I]);
          Origins[I, J] := Point(
            IniFile.ReadInteger(Section, 'FF' + IntToStr(J) + 'x', 0),
            IniFile.ReadInteger(Section, 'FF' + IntToStr(J) + 'y', 0));
        end;
      end;
    finally
      IniFile.Free;
    end;
    fMapArtwork.Assign(Bitmap);
    fMapImage.Picture.Assign(Bitmap);
    for I := 1 to MAXTERRITORIES do begin
      fMapColors[I] := Colors[I];
      fMapHasTerritory[I] := HasTerritory[I];
      fMapHasCoord[I] := HasCoord[I] and
        (Coordinates[I].X >= 0) and (Coordinates[I].X < Bitmap.Width) and
        (Coordinates[I].Y >= 0) and (Coordinates[I].Y < Bitmap.Height);
      fMapCoords[I] := Coordinates[I];
      fMapOriginCounts[I] := OriginCounts[I];
      for J := 1 to MAXORIGINS do
        fMapOrigins[I, J] := Origins[I, J];
    end;
    fMapFontName := MapFontName;
    fMapFontSize := MapFontSize;
    fMapTextFG := MapTextFG;
    fMapTextBG := MapTextBG;
    fDisplayedMap := ExpandFileName(FileName);
    fContextData.MapFile := fDisplayedMap;
    fMapLabel.Caption := ExtractFileName(FileName);
    RefreshMapDisplay;
  finally
    Bitmap.Free;
  end;
end;

procedure TfTRCompContext.LoadMapClick(Sender: TObject);
begin
  if not fMapDialog.Execute then
    Exit;
  try
    LoadMapFile(fMapDialog.FileName);
  except
    on E: Exception do
      MessageDlg('Could not load map: ' + E.Message, mtError, [mbOk], 0);
  end;
end;

function TfTRCompContext.RandomizeTerritories(const MaxArmiesText: string;
  out Notice: string): Boolean;
var
  Active: array[1..MAXPLAYERS] of Boolean;
  I, Value, Player, MaxArmies: Integer;
  HasActive: Boolean;
  WasUpdating: Boolean;
begin
  Result := False;
  Notice := '';
  HasActive := False;
  for I := 1 to MAXPLAYERS do begin
    if not TryStrToInt(fPlayers.Cells[1, I], Value) or
       not (Value in [0, 1]) then begin
      Notice := 'Player ' + IntToStr(I) + ' Active must be 0 or 1.';
      Exit;
    end;
    Active[I] := Value = 1;
    HasActive := HasActive or Active[I];
  end;
  if not HasActive then begin
    Notice := 'Select at least one active player before assigning territories.';
    Exit;
  end;
  if not TryStrToInt(MaxArmiesText, MaxArmies) or (MaxArmies < 1) then begin
    MaxArmies := 1;
    fMaxArmies.Text := '1';
    Notice := 'Max armies was invalid or less than 1; using 1.';
  end;
  WasUpdating := fUpdatingContext;
  fUpdatingContext := True;
  try
    for I := 1 to MAXTERRITORIES do begin
      repeat
        Player := Random(MAXPLAYERS) + 1;
      until Active[Player];
      fTerritories.Cells[1, I] := IntToStr(Player);
      fTerritories.Cells[2, I] := IntToStr(Random(MaxArmies) + 1);
    end;
  finally
    fUpdatingContext := WasUpdating;
  end;
  RefreshPlayerStats;
  RefreshMapDisplay;
  Result := True;
end;

procedure TfTRCompContext.RandomizeMapClick(Sender: TObject);
var
  Notice: string;
begin
  RandomizeTerritories(fMaxArmies.Text, Notice);
  if Notice <> '' then
    MessageDlg(Notice, mtWarning, [mbOk], 0);
end;

procedure TfTRCompContext.MapMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  Territory, Armies: Integer;
begin
  Territory := FindMapTerritoryAt(X, Y);
  if Territory = 0 then
    Exit;
  fTerritories.Row := Territory;
  fTerritories.Col := 1;
  if Button = mbRight then begin
    EditMapTerritory(Territory);
    Exit;
  end;
  if Button <> mbLeft then
    Exit;
  if fQuickPlayer.ItemIndex = 0 then
    Armies := 0
  else if not TryStrToInt(fQuickArmies.Text, Armies) or (Armies < 1) then begin
    Armies := 1;
    fQuickArmies.Text := '1';
    MessageDlg('Quick assign armies was invalid or less than 1; using 1.',
      mtWarning, [mbOk], 0);
  end;
  AssignMapTerritory(Territory, fQuickPlayer.ItemIndex, Armies);
end;

procedure TfTRCompContext.LoadSnapshotClick(Sender: TObject);
var
  Candidate: TTRCompContext;
  SnapshotMessage, Limitations, ErrorMessage, Notice: string;
begin
  if not fSnapshotDialog.Execute then
    Exit;
  Candidate := fContextData;
  if not SaveContext(Candidate) then
    Exit;
  if not LoadTRCompSnapshot(fSnapshotDialog.FileName, Candidate,
    SnapshotMessage, Limitations, ErrorMessage) then begin
    MessageDlg('Could not load context: ' + ErrorMessage, mtError, [mbOk], 0);
    Exit;
  end;
  LoadContext(Candidate);
  if SameText(ExtractFileExt(fSnapshotDialog.FileName), '.trg') then
    Notice := 'TRG saved-game context loaded.'
  else
    Notice := 'TRD snapshot context loaded.';
  if SnapshotMessage <> '' then
    Notice := Notice + LineEnding + 'Snapshot message: ' + SnapshotMessage;
  if Limitations <> '' then
    Notice := Notice + LineEnding + LineEnding + Limitations;
  MessageDlg(Notice, mtInformation, [mbOk], 0);
end;

function TfTRCompContext.SaveContext(var Context: TTRCompContext): Boolean;
var
  i, iTerritory: Integer;
  iValue, iOwner: Integer;
  CardSet: TCardsSet;
begin
  Result := False;
  Context.MapFile := fContextData.MapFile;
  if fCurrentPlayer.ItemIndex < 0 then begin
    MessageDlg('Select the current player.', mtError, [mbOk], 0);
    Exit;
  end;
  Context.CurrentPlayer := fCurrentPlayer.ItemIndex + 1;
  if fCardRule.ItemIndex < 0 then begin
    MessageDlg('Select a card trade rule.', mtError, [mbOk], 0);
    Exit;
  end;
  Context.CardTradeByCombination := fCardRule.ItemIndex = 0;
  Context.Conquest := fConquest.Checked;
  for i := 1 to MAXPLAYERS do begin
    if not TryStrToInt(fPlayers.Cells[1, i], iValue) or
       not (iValue in [0, 1]) then begin
      MessageDlg('Player ' + IntToStr(i) +
        ' Active must be 0 or 1.', mtError, [mbOk], 0);
      Exit;
    end;
    Context.PlayerActive[i] := iValue = 1;
    Context.PlayerName[i] := fPlayers.Cells[2, i];
    Context.PlayerProgram[i] := fPlayers.Cells[3, i];
    try
      Context.PlayerColor[i] :=
        StringToColor(Trim(fPlayers.Cells[PLAYER_COL_COLOR, i]));
    except
      on E: EConvertError do begin
        MessageDlg('Player ' + IntToStr(i) + ' has an invalid color.',
          mtError, [mbOk], 0);
        Exit;
      end;
    end;
    fContextData.PlayerColor[i] := Context.PlayerColor[i];
    if not TryStrToInt(fPlayers.Cells[PLAYER_COL_NEW_ARMIES, i],
       Context.PlayerNewArmies[i]) then begin
      MessageDlg('Player ' + IntToStr(i) +
        ' has an invalid new-armies value.', mtError, [mbOk], 0);
      Exit;
    end;
    for iValue := Ord(Low(TCard)) to Ord(High(TCard)) do begin
      if not TryStrToInt(
         fPlayers.Cells[PLAYER_COL_FIRST_CARD + iValue, i], iOwner) or
         (iOwner < 0) then begin
        MessageDlg('Player ' + IntToStr(i) +
          ' has an invalid card count.', mtError, [mbOk], 0);
        Exit;
      end;
      Context.PlayerCards[i, TCard(iValue)] := iOwner;
    end;
    if not TryStrToInt(fPlayers.Cells[PLAYER_COL_COMPUTER, i], iValue) or
       not (iValue in [0, 1]) then begin
      MessageDlg('Player ' + IntToStr(i) +
        ' Computer must be 0 or 1.', mtError, [mbOk], 0);
      Exit;
    end;
    Context.PlayerComputer[i] := iValue = 1;
    if not TryStrToInt(fPlayers.Cells[PLAYER_COL_CARD_TRADES, i],
       Context.PlayerCardTrades[i]) or
       (Context.PlayerCardTrades[i] < 0) then begin
      MessageDlg('Player ' + IntToStr(i) +
        ' has an invalid card-trades value.', mtError, [mbOk], 0);
      Exit;
    end;
    Context.PlayerHasSnapshotTradeValue[i] :=
      not SameText(Trim(fPlayers.Cells[PLAYER_COL_CTIV, i]), 'auto');
    if Context.PlayerHasSnapshotTradeValue[i] then begin
      if not TryStrToInt(fPlayers.Cells[PLAYER_COL_CTIV, i],
         Context.PlayerSnapshotTradeValue[i]) or
         (Context.PlayerSnapshotTradeValue[i] < 0) then begin
        MessageDlg('Player ' + IntToStr(i) +
          ' CTIV must be auto or a nonnegative integer.', mtError, [mbOk], 0);
        Exit;
      end;
    end
    else
      Context.PlayerSnapshotTradeValue[i] := 0;
  end;
  for CardSet := Low(TCardsSet) to High(TCardsSet) do begin
    if not TryStrToInt(fTradeSchedule.Cells[1, 1 + Ord(CardSet)], iValue) or
       (iValue < 0) then begin
      MessageDlg('Combination card-set values must be nonnegative integers.',
        mtError, [mbOk], 0);
      Exit;
    end;
    Context.CardSetValues[CardSet] := iValue;
  end;
  for i := 1 to 8 do begin
    if not TryStrToInt(fTradeSchedule.Cells[1, 4 + i], iValue) or
       (iValue < 0) then begin
      MessageDlg('Progressive trade values must be nonnegative integers.',
        mtError, [mbOk], 0);
      Exit;
    end;
    Context.ProgressiveTradeValues[i] := iValue;
  end;
  if not TryStrToInt(fTradeSchedule.Cells[1, 13], iValue) or
     (iValue < 0) then begin
    MessageDlg('Progressive trade increment must be a nonnegative integer.',
      mtError, [mbOk], 0);
    Exit;
  end;
  Context.ProgressiveTradeIncrement := iValue;
  Context.HasCustomCardTradeSchedule := True;
  if not Context.PlayerActive[Context.CurrentPlayer] then begin
    MessageDlg('The current player must be active.', mtError, [mbOk], 0);
    Exit;
  end;
  for iTerritory := 1 to MAXTERRITORIES do begin
    if not TryStrToInt(fTerritories.Cells[1, iTerritory], iOwner) or
       (iOwner < 0) or (iOwner > MAXPLAYERS) then begin
      MessageDlg('Territory ' + fTerritories.Cells[0, iTerritory] +
        ' must have an owner from 0 to ' + IntToStr(MAXPLAYERS) + '.',
        mtError, [mbOk], 0);
      Exit;
    end;
    if not TryStrToInt(fTerritories.Cells[2, iTerritory], iValue) or
       (iValue < 0) then begin
      MessageDlg('Territory ' + fTerritories.Cells[0, iTerritory] +
        ' has an invalid army count.', mtError, [mbOk], 0);
      Exit;
    end;
    Context.TerritoryOwner[iTerritory] := iOwner;
    Context.TerritoryArmies[iTerritory] := iValue;
  end;
  if not StoreBufferEdits then
    Exit;
  Context.Buffers := fContextData.Buffers;
  Context.PlayerBuffers := fContextData.PlayerBuffers;
  Context.UsePerPlayerBuffers := fBufferMode;
  Context.PlayerBuffersInitialized := fContextData.PlayerBuffersInitialized;
  Context.PlayerKeepLog := fContextData.PlayerKeepLog;
  Context.PlayerCardsHandling := fContextData.PlayerCardsHandling;
  Context.PlayerSnapshotEnabled := fContextData.PlayerSnapshotEnabled;
  Context.PlayerLogEnabled := fContextData.PlayerLogEnabled;
  Context.PlayerMessageEnabled := fContextData.PlayerMessageEnabled;
  Context.PlayerDialogEnabled := fContextData.PlayerDialogEnabled;
  Context.ActionEvents := fContextData.ActionEvents;
  Context.ActionHistoryGameID := fContextData.ActionHistoryGameID;
  Context.ActionHistoryFromStart := fContextData.ActionHistoryFromStart;
  Context.Message := fContextData.Message;
  for i := 1 to MAXPLAYERS do begin
    fProgramLastValue[i] := Context.PlayerProgram[i];
    fProgramChanged[i] := False;
  end;
  fContextData := Context;
  Result := True;
end;

function EditTRCompContext(var Context: TTRCompContext;
  DarkMode: Boolean): Boolean;
var
  Form: TfTRCompContext;
  EditedContext: TTRCompContext;
begin
  Form := TfTRCompContext.Create(nil);
  try
    Form.fDarkMode := DarkMode;
    ApplyTRCompTheme(Form, DarkMode);
    Form.LoadContext(Context);
    Result := Form.ShowModal = mrOk;
    if Result then begin
      EditedContext := Context;
      Result := Form.SaveContext(EditedContext);
      if Result then
        Context := EditedContext;
    end;
  finally
    Form.Free;
  end;
end;

end.
