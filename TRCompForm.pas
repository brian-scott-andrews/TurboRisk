unit TRCompForm;

{$MODE Delphi}

interface

uses
  Classes, SysUtils, Variants, Forms, Controls, Graphics, StdCtrls, ExtCtrls, Dialogs,
  Buttons, ImgList,
  LCLType,
  ComCtrls, Menus, Grids, IniFiles, SynEdit, SynEditTypes, SynEditFoldedView,
  SynEditKeyCmds, SynHighlighterPas, SynCompletion, SynEditMiscClasses,
  uPSDebugger, Globals;

type
  TTRCompDocument = class
    Tab: TTabSheet;
    Buffer: TSynEdit;
    FileName: string;
    DiskText: RawByteString;
    Modified: Boolean;
    Caret: TPoint;
    SelectionBegin, SelectionEnd: TPoint;
    Breakpoints: TStringList;
    destructor Destroy; override;
  end;

  TfTRComp = class(TForm)
  private
    fCurrentFile: string;
    fCurrentDocument: TTRCompDocument;
    fDocuments: TList;
    fEditorPages: TPageControl;
    fSwitchingDocument: Boolean;
    fLoading: Boolean;
    fModified: Boolean;
    fLogForm: TForm;
    fLogMemo: TMemo;
    fSource: TSynEdit;
    fDiagnostics: TMemo;
    fResultsPanel: TPanel;
    fSearchPanel: TPanel;
    fFindEdit: TComboBox;
    fReplaceEdit: TComboBox;
    fMatchCase: TCheckBox;
    fWholeWord: TCheckBox;
    fSearchBackwards: TCheckBox;
    fSearchSelectionOnly: TCheckBox;
    fSearchRegEx: TCheckBox;
    fSearchStatus: TLabel;
    fSearchSelectionScopeValid: Boolean;
    fSearchSelectionHasMatch: Boolean;
    fSearchSelectionText: string;
    fSearchSelectionBackwards: Boolean;
    fSearchSelectionStart: TPoint;
    fSearchSelectionEnd: TPoint;
    fSearchSelectionOriginalStart: TPoint;
    fSearchSelectionOriginalEnd: TPoint;
    fSearchSelectionMatchStart: TPoint;
    fSearchSelectionMatchEnd: TPoint;
    fLeftPanel: TPanel;
    fStatus: TLabel;
    fCursorStatus: TLabel;
    fApiTree: TTreeView;
    fToolbarImages: TImageList;
    fSaveButton, fUndoButton, fRedoButton, fCutButton, fCopyButton,
      fPasteButton, fCompileButton, fRunButton: TBitBtn;
    fRoutineList: TListBox;
    fContext: TTRCompContext;
    fOpenDialog: TOpenDialog;
    fSaveDialog: TSaveDialog;
    fPascalHighlighter: TSynPasSyn;
    fApiCompletion: TSynCompletion;
    fApiSignatures: TStringList;
    fCompileErrorLines: TStringList;
    fBreakpointLines: TStringList;
    fDebugPausedLine: Integer;
    fRefreshingRoutines: Boolean;
    fDarkMode: Boolean;
    fCompilerMode: TTRCompCompilerMode;
    fDarkModeItem: TMenuItem;
    fSaveMenuItem: TMenuItem;
    fUndoMenuItem: TMenuItem;
    fRedoMenuItem: TMenuItem;
    fCutMenuItem: TMenuItem;
    fCopyMenuItem: TMenuItem;
    fPasteMenuItem: TMenuItem;
    fSelectAllMenuItem: TMenuItem;
    fDeleteWordMenuItem: TMenuItem;
    fDeleteLineMenuItem: TMenuItem;
    fSelectionModeItems: array[0..2] of TMenuItem;
    fFindNextMenuItem: TMenuItem;
    fFindPreviousMenuItem: TMenuItem;
    fCompileMenuItem: TMenuItem;
    fRunMenuItem: TMenuItem;
    fHistoricalRunMenuItem: TMenuItem;
    fGoToBookmarkItems: array[0..9] of TMenuItem;
    fClearBookmarkItems: array[0..9] of TMenuItem;
    fReopenMenuItem: TMenuItem;
    procedure DoIndent(Sender: TObject);
    procedure DoUnindent(Sender: TObject);
    procedure DoFormatSource(Sender: TObject);
    procedure DoSetBookmark(Sender: TObject);
    procedure DoGoToBookmark(Sender: TObject);
    procedure DoClearBookmark(Sender: TObject);
    procedure SearchTextChanged(Sender: TObject);
    procedure RoutineSelectionChanged(Sender: TObject);
    procedure UpdateMenuState;
    procedure DoShowFind(Sender: TObject);
    procedure DoShowReplace(Sender: TObject);
    procedure DoFindNext(Sender: TObject);
    procedure DoFindPrevious(Sender: TObject);
    procedure DoGoToDefinition(Sender: TObject);
    procedure DoFindReferences(Sender: TObject);
    procedure DoToggleBreakpoint(Sender: TObject);
    procedure DoReplace(Sender: TObject);
    procedure DoReplaceAll(Sender: TObject);
    procedure DoHideFind(Sender: TObject);
    procedure RunSearch(bReplace, bReplaceAll, bBackward: Boolean);
    procedure RememberSearchText(Combo: TComboBox; const SearchText: string);
    function AddButton(Parent: TWinControl; const sHint: string;
      OnClick: TNotifyEvent; ImageIndex: Integer): TBitBtn;
    procedure AddApiCategory(const sCategory, sNames: string);
    procedure DoNew(Sender: TObject);
    procedure DoOpen(Sender: TObject);
    procedure DoOpenGameInTurboRisk(Sender: TObject);
    procedure DoReopen(Sender: TObject);
    procedure DoSave(Sender: TObject);
    procedure DoSaveAs(Sender: TObject);
    procedure DoCompile(Sender: TObject);
    procedure DoRun(Sender: TObject);
    procedure DoContext(Sender: TObject);
    procedure DoAppExit(Sender: TObject);
    procedure DoUndo(Sender: TObject);
    procedure DoRedo(Sender: TObject);
    procedure DoCut(Sender: TObject);
    procedure DoCopy(Sender: TObject);
    procedure DoPaste(Sender: TObject);
    procedure DoSelectAll(Sender: TObject);
    procedure DoDeleteWord(Sender: TObject);
    procedure DoDeleteLine(Sender: TObject);
    procedure DoSetSelectionMode(Sender: TObject);
    procedure DoPreferences(Sender: TObject);
    procedure DoShowLog(Sender: TObject);
    procedure DoClearLog(Sender: TObject);
    procedure LogWindowClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure DoFoldAll(Sender: TObject);
    procedure DoUnfoldAll(Sender: TObject);
    procedure DoToggleDarkMode(Sender: TObject);
    procedure DoApiHelp(Sender: TObject);
    procedure DoUserGuide(Sender: TObject);
    procedure DoTRPGuide(Sender: TObject);
    procedure OpenHelpTopic(const ATopic: string);
    function ApiHelpTopic(const Identifier: string): string;
    procedure ApiTreeShowHint(Sender: TObject; HintInfo: PHintInfo);
    procedure EnsureApiSignatures;
    procedure ApiTreeKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure ApiDoubleClick(Sender: TObject);
    procedure RoutineDoubleClick(Sender: TObject);
    procedure DiagnosticDoubleClick(Sender: TObject);
    procedure ParameterGridSelectEditor(Sender: TObject; ACol, ARow: Longint;
      var Editor: TWinControl);
    procedure ReportRunInputError(const sMessage: string);
    procedure SourceChanged(Sender: TObject);
    procedure SourceStatusChanged(Sender: TObject; Changes: TSynStatusChanges);
    procedure UpdateCursorStatus;
    procedure RefreshRoutineList;
    procedure RefreshApiCompletionList(Sender: TObject);
    procedure ApiCompletionCodeCompletion(var Value: string;
      SourceValue: string; var SourceStart, SourceEnd: TPoint;
      KeyChar: TUTF8Char; Shift: TShiftState);
    procedure SourceSpecialLineMarkup(Sender: TObject; Line: Integer;
      var Special: Boolean; Markup: TSynSelectedColor);
    procedure UpdateCompileDiagnosticLines(const sDiagnostics: string);
    procedure DebugSourceLine(Sender: TPSDebugExec; const FileName: string;
      Position, Row, Col: Cardinal);
    procedure DebugIdle(Sender: TPSDebugExec);
    function DebugVariableText(Exec: TPSDebugExec): string;
    function GetCurrentIdentifier: string;
    function GetSelectedRoutine: string;
    procedure UpdateCaption;
    procedure EditorPageChanged(Sender: TObject);
    procedure SelectEditorDocument(Document: TTRCompDocument);
    function FindDocument(Tab: TTabSheet): TTRCompDocument;
    procedure CreateEditorDocument;
    function ConfirmDiscardChanges: Boolean;
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
  protected
    procedure ConfirmReplaceText(Sender: TObject; const ASearch, AReplace: string;
      Line, Column: Integer; var ReplaceAction: TSynReplaceAction); virtual;
    function ConfirmExternalFileChange(const FileName: string): Boolean; virtual;
    function ConfirmCloseDocument(const DocumentName: string): Integer; virtual;
    procedure ReportFileAlreadyOpen(const FileName: string); virtual;
    procedure OpenHelpTarget(const ATarget, AHelpFile: string); virtual;
    function ShowScriptDialog(const Msg, Buttons: string): Integer; virtual;
    function TurboRiskExecutable: string; virtual;
    function SelectSavedGame(out FileName: string): Boolean; virtual;
    function LoadTRPFile(const sFileName: string): Boolean;
    function SaveCurrentFile: Boolean;
    function SaveFileAs(const FileName: string): Boolean;
    procedure AppendRuntimeLog(const sRuntimeOutput: string);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  end;

var
  fTRComp: TfTRComp;

implementation

uses LCLIntf, LResources, Math, Process, RegExpr, Territ, TRCompApiHints, TRCompContextForm, TRCompTheme,
  UDialog, uPSRuntime, uPSUtils;

type
  TTRoutineParameter = record
    Name: string;
    DataType: string;
    ByReference: Boolean;
  end;
  TTRoutineParameters = array of TTRoutineParameter;

destructor TTRCompDocument.Destroy;
begin
  Breakpoints.Free;
  Buffer.Free;
  inherited Destroy;
end;

procedure AddMenuCommand(Parent: TMenuItem; const sCaption: string;
  iKey: Word; OnClick: TNotifyEvent);
var
  Item: TMenuItem;
begin
  Item := TMenuItem.Create(Parent.Owner);
  Item.Caption := sCaption;
  Item.OnClick := OnClick;
  if iKey = VK_F1 then
    Item.ShortCut := Menus.ShortCut(iKey, [])
  else if iKey <> 0 then
    Item.ShortCut := Menus.ShortCut(iKey, [ssCtrl]);
  Parent.Add(Item);
end;

procedure AddMenuCommandWithModifiers(Parent: TMenuItem; const sCaption: string;
  iKey: Word; Modifiers: TShiftState; OnClick: TNotifyEvent);
var
  Item: TMenuItem;
begin
  Item := TMenuItem.Create(Parent.Owner);
  Item.Caption := sCaption;
  Item.OnClick := OnClick;
  Item.ShortCut := Menus.ShortCut(iKey, Modifiers);
  Parent.Add(Item);
end;

function IsPascalIdentifierChar(c: Char): Boolean;
begin
  Result := (c in ['A'..'Z']) or (c in ['a'..'z']) or
    (c in ['0'..'9']) or (c = '_');
end;

function ReadFileBytes(const FileName: string): RawByteString;
var
  Stream: TFileStream;
begin
  Stream := TFileStream.Create(FileName, fmOpenRead or fmShareDenyNone);
  try
    SetLength(Result, Stream.Size);
    if Length(Result) > 0 then
      Stream.ReadBuffer(Result[1], Length(Result));
  finally
    Stream.Free;
  end;
end;

function StripPascalComments(const sSource: string): string;
var
  i, iLength, iResult: Integer;
  c: Char;
  CommentEnd: Char;
  bInString: Boolean;
begin
  Result := '';
  SetLength(Result, Length(sSource));
  iLength := Length(sSource);
  iResult := 0;
  i := 1;
  CommentEnd := #0;
  bInString := False;
  while i <= iLength do begin
    c := sSource[i];
    if CommentEnd <> #0 then begin
      if ((CommentEnd = '}') and (c = '}')) or
         ((CommentEnd = ')') and (c = '*') and (i < iLength) and
          (sSource[i + 1] = ')')) then begin
        if CommentEnd = ')' then
          Inc(i);
        CommentEnd := #0;
      end
      else if (c = #10) or (c = #13) then begin
        Inc(iResult);
        Result[iResult] := c;
      end;
      Inc(i);
      Continue;
    end;
    if bInString then begin
      Inc(iResult);
      Result[iResult] := c;
      if c = '''' then begin
        if (i < iLength) and (sSource[i + 1] = '''') then begin
          Inc(i);
          Inc(iResult);
          Result[iResult] := sSource[i];
        end
        else
          bInString := False;
      end;
      Inc(i);
      Continue;
    end;
    if c = '''' then begin
      bInString := True;
      Inc(iResult);
      Result[iResult] := c;
    end
    else if c = '{' then begin
      CommentEnd := '}';
      Inc(iResult);
      Result[iResult] := ' ';
    end
    else if (c = '(') and (i < iLength) and (sSource[i + 1] = '*') then begin
      CommentEnd := ')';
      Inc(iResult);
      Result[iResult] := ' ';
      Inc(i);
    end
    else if (c = '/') and (i < iLength) and (sSource[i + 1] = '/') then begin
      while (i <= iLength) and (sSource[i] <> #10) and
        (sSource[i] <> #13) do
        Inc(i);
      Continue;
    end
    else begin
      Inc(iResult);
      Result[iResult] := c;
    end;
    Inc(i);
  end;
  SetLength(Result, iResult);
end;

function PointBefore(const First, Second: TPoint): Boolean;
begin
  Result := (First.Y < Second.Y) or
    ((First.Y = Second.Y) and (First.X < Second.X));
end;

function GetRoutineDeclaration(const sSource, sRoutine: string;
  out sDeclaration: string; out Parameters: TTRoutineParameters;
  out sReturnType: string): Boolean;
var
  Lines, Names, Groups: TStringList;
  i, j, iKeyword, iNameStart, iNameEnd, iOpen, iClose, iColon,
  iGroup, iModifier, iParam, iHeaderEnd: Integer;
  sLine, sHeader, sRoutineName, sGroup, sNames, sType, sModifier: string;
  bByReference: Boolean;
  Parameter: TTRoutineParameter;
  Modifiers: array [0 .. 2] of string;

  function HeaderEnd(const Header: string): Integer;
  var
    k, iDepth: Integer;
  begin
    Result := 0;
    iDepth := 0;
    for k := 1 to Length(Header) do begin
      case Header[k] of
        '(': Inc(iDepth);
        ')': if iDepth > 0 then Dec(iDepth);
        ';': if iDepth = 0 then Exit(k);
      end;
    end;
  end;

begin
  Result := False;
  sDeclaration := '';
  sReturnType := '';
  SetLength(Parameters, 0);
  Lines := TStringList.Create;
  Names := TStringList.Create;
  Groups := TStringList.Create;
  Modifiers[0] := 'var ';
  Modifiers[1] := 'out ';
  Modifiers[2] := 'const ';
  try
    Lines.Text := StripPascalComments(sSource);
    for i := 0 to Lines.Count - 1 do begin
      sLine := TrimLeft(Lines[i]);
      if CompareText(Copy(sLine, 1, 10), 'procedure ') = 0 then
        iKeyword := 11
      else if CompareText(Copy(sLine, 1, 9), 'function ') = 0 then
        iKeyword := 10
      else
        Continue;
      iNameStart := iKeyword;
      iNameEnd := iNameStart;
      while (iNameEnd <= Length(sLine)) and
        IsPascalIdentifierChar(sLine[iNameEnd]) do
        Inc(iNameEnd);
      sRoutineName := Copy(sLine, iNameStart, iNameEnd - iNameStart);
      if CompareText(sRoutineName, sRoutine) <> 0 then
        Continue;
      sHeader := sLine;
      j := i + 1;
      iHeaderEnd := HeaderEnd(sHeader);
      while (iHeaderEnd = 0) and (j < Lines.Count) do begin
        sHeader := sHeader + ' ' + Trim(Lines[j]);
        Inc(j);
        iHeaderEnd := HeaderEnd(sHeader);
      end;
      if iHeaderEnd = 0 then
        Exit;
      sHeader := Copy(sHeader, 1, iHeaderEnd);
      sDeclaration := sHeader;
      iOpen := Pos('(', sHeader);
      iClose := LastDelimiter(')', sHeader);
      if (iOpen > 0) and (iClose > iOpen) then begin
        Groups.StrictDelimiter := True;
        Groups.Delimiter := ';';
        Groups.DelimitedText := Copy(sHeader, iOpen + 1, iClose - iOpen - 1);
        for iGroup := 0 to Groups.Count - 1 do begin
          sGroup := Trim(Groups[iGroup]);
          bByReference := False;
          for iModifier := Low(Modifiers) to High(Modifiers) do begin
            sModifier := Modifiers[iModifier];
            if CompareText(Copy(sGroup, 1, Length(sModifier)), sModifier) = 0 then begin
              bByReference := CompareText(sModifier, 'var ') = 0;
              Delete(sGroup, 1, Length(sModifier));
              Break;
            end;
          end;
          iColon := Pos(':', sGroup);
          if iColon = 0 then
            Continue;
          sNames := Trim(Copy(sGroup, 1, iColon - 1));
          sType := Trim(Copy(sGroup, iColon + 1, MaxInt));
          Names.StrictDelimiter := True;
          Names.Delimiter := ',';
          Names.DelimitedText := sNames;
          for iParam := 0 to Names.Count - 1 do begin
            Parameter.Name := Trim(Names[iParam]);
            Parameter.DataType := sType;
            Parameter.ByReference := bByReference;
            SetLength(Parameters, Length(Parameters) + 1);
            Parameters[High(Parameters)] := Parameter;
          end;
        end;
      end;
      iColon := LastDelimiter(':', sHeader);
      if ((iClose = 0) and (iColon > iNameEnd - iNameStart)) or
         (iColon > iClose) then
        sReturnType := Trim(Copy(sHeader, iColon + 1,
          Pos(';', sHeader) - iColon - 1));
      Result := True;
      Exit;
    end;
  finally
    Groups.Free;
    Names.Free;
    Lines.Free;
  end;
end;

function IsSupportedTRCompValueType(const DataType: string): Boolean;
var
  sTypeName: string;
begin
  sTypeName := LowerCase(Trim(DataType));
  Result :=
    (sTypeName = 'boolean') or (sTypeName = 'longbool') or
    (sTypeName = 'wordbool') or (sTypeName = 'bytebool') or
    (sTypeName = 'string') or (sTypeName = 'ansistring') or
    (sTypeName = 'widestring') or (sTypeName = 'unicodestring') or
    (sTypeName = 'nativestring') or (sTypeName = 'anystring') or
    (sTypeName = 'integer') or (sTypeName = 'longint') or
    (sTypeName = 'smallint') or (sTypeName = 'shortint') or
    (sTypeName = 'byte') or (sTypeName = 'word') or
    (sTypeName = 'longword') or (sTypeName = 'cardinal') or
    (sTypeName = 'int64') or (sTypeName = 'double') or
    (sTypeName = 'single') or (sTypeName = 'real') or
    (sTypeName = 'extended') or (sTypeName = 'currency');
end;

function IsIntegerValueInRange(const sTypeName: string; iValue: Int64): Boolean;
begin
  Result := True;
  if sTypeName = 'shortint' then
    Result := (iValue >= Low(ShortInt)) and (iValue <= High(ShortInt))
  else if sTypeName = 'byte' then
    Result := (iValue >= Low(Byte)) and (iValue <= High(Byte))
  else if sTypeName = 'word' then
    Result := (iValue >= Low(Word)) and (iValue <= High(Word))
  else if sTypeName = 'smallint' then
    Result := (iValue >= Low(SmallInt)) and (iValue <= High(SmallInt))
  else if (sTypeName = 'integer') or (sTypeName = 'longint') then
    Result := (iValue >= Low(LongInt)) and (iValue <= High(LongInt))
  else if (sTypeName = 'longword') or (sTypeName = 'cardinal') then
    Result := (iValue >= Low(LongWord)) and (iValue <= High(LongWord));
end;

function ParameterDefault(const DataType: string): string;
var
  sTypeName: string;
begin
  sTypeName := LowerCase(Trim(DataType));
  if (sTypeName = 'boolean') or (sTypeName = 'longbool') or
     (sTypeName = 'wordbool') or (sTypeName = 'bytebool') then
    Result := 'False'
  else if (sTypeName = 'string') or (sTypeName = 'ansistring') or
    (sTypeName = 'widestring') or (sTypeName = 'unicodestring') or
    (sTypeName = 'nativestring') or (sTypeName = 'anystring') then
    Result := ''
  else
    Result := '0';
end;

constructor TfTRComp.Create(AOwner: TComponent);
var
  Toolbar, ResultsPanel, LeftPanel, ApiPanel, RoutinePanel, LogPanel: TPanel;
  ResultsSplitter, ApiSplitter, MainSplitter: TSplitter;
  MainMenu: TMainMenu;
  MenuItem, BookmarkMenu, BookmarkItem, SelectionModeMenu: TMenuItem;
  BookmarkCommand: TMenuItem;
  PopupMenu: TPopupMenu;
  SearchButton, LogButton: TButton;
  Heading: TLabel;
  IniFile: TIniFile;
  ImageStream: TLazarusResourceStream;
  ToolbarImage: TPortableNetworkGraphic;
  iFontSize, iTabWidth, iBookmark, iSelectionMode, iIcon: Integer;
  bLineNumbers: Boolean;
  iPlayer, iTerritory: Integer;
begin
  inherited CreateNew(AOwner);
  if Trim(sG_AppPath) = '' then
    sG_AppPath := ExtractFilePath(Application.ExeName);
  fDocuments := TList.Create;
  fCompileErrorLines := TStringList.Create;
  fCompileErrorLines.Sorted := True;
  fCompileErrorLines.Duplicates := dupIgnore;
  fBreakpointLines := TStringList.Create;
  fBreakpointLines.Sorted := True;
  fBreakpointLines.Duplicates := dupIgnore;
  Caption := 'TRComp - TRP Editor and Compiler';
  Width := 1000;
  Height := 720;
  Position := poScreenCenter;
  OnCloseQuery := FormCloseQuery;

  MainMenu := TMainMenu.Create(Self);
  MenuItem := TMenuItem.Create(MainMenu);
  MenuItem.Caption := '&File';
  MainMenu.Items.Add(MenuItem);
  AddMenuCommand(MenuItem, '&New', VK_N, DoNew);
  AddMenuCommand(MenuItem, '&Open...', VK_O, DoOpen);
  AddMenuCommand(MenuItem, '&Reopen', 0, DoReopen);
  fReopenMenuItem := MenuItem.Items[MenuItem.Count - 1];
  AddMenuCommand(MenuItem, '&Save', VK_S, DoSave);
  fSaveMenuItem := MenuItem.Items[MenuItem.Count - 1];
  AddMenuCommand(MenuItem, 'Save &As...', 0, DoSaveAs);
  AddMenuCommand(MenuItem, 'Open saved game in TurboRisk...', 0, DoOpenGameInTurboRisk);
  AddMenuCommand(MenuItem, '-', 0, nil);
  AddMenuCommand(MenuItem, 'E&xit', 0, DoAppExit);
  MenuItem := TMenuItem.Create(MainMenu);
  MenuItem.Caption := '&Edit';
  MainMenu.Items.Add(MenuItem);
  AddMenuCommand(MenuItem, '&Undo', VK_Z, DoUndo);
  fUndoMenuItem := MenuItem.Items[MenuItem.Count - 1];
  AddMenuCommandWithModifiers(MenuItem, '&Redo', VK_Z, [ssCtrl, ssShift],
    DoRedo);
  fRedoMenuItem := MenuItem.Items[MenuItem.Count - 1];
  AddMenuCommand(MenuItem, 'Cu&t', VK_X, DoCut);
  fCutMenuItem := MenuItem.Items[MenuItem.Count - 1];
  AddMenuCommand(MenuItem, '&Copy', VK_C, DoCopy);
  fCopyMenuItem := MenuItem.Items[MenuItem.Count - 1];
  AddMenuCommand(MenuItem, '&Paste', VK_V, DoPaste);
  fPasteMenuItem := MenuItem.Items[MenuItem.Count - 1];
  AddMenuCommand(MenuItem, 'Select &All', VK_A, DoSelectAll);
  fSelectAllMenuItem := MenuItem.Items[MenuItem.Count - 1];
  AddMenuCommand(MenuItem, 'Delete &Word', Ord('T'), DoDeleteWord);
  fDeleteWordMenuItem := MenuItem.Items[MenuItem.Count - 1];
  AddMenuCommand(MenuItem, 'Delete Line', Ord('Y'), DoDeleteLine);
  fDeleteLineMenuItem := MenuItem.Items[MenuItem.Count - 1];
  SelectionModeMenu := TMenuItem.Create(MainMenu);
  SelectionModeMenu.Caption := 'Selection &Mode';
  MenuItem.Add(SelectionModeMenu);
  for iSelectionMode := 0 to 2 do begin
    BookmarkCommand := TMenuItem.Create(MainMenu);
    case iSelectionMode of
      0: begin
        BookmarkCommand.Caption := '&Normal';
        BookmarkCommand.ShortCut :=
          Menus.ShortCut(Ord('N'), [ssCtrl, ssShift]);
      end;
      1: begin
        BookmarkCommand.Caption := '&Column';
        BookmarkCommand.ShortCut :=
          Menus.ShortCut(Ord('C'), [ssCtrl, ssShift]);
      end;
      2: begin
        BookmarkCommand.Caption := '&Line';
        BookmarkCommand.ShortCut :=
          Menus.ShortCut(Ord('L'), [ssCtrl, ssShift]);
      end;
    end;
    case iSelectionMode of
      0: BookmarkCommand.Tag := Ord(smNormal);
      1: BookmarkCommand.Tag := Ord(smColumn);
      2: BookmarkCommand.Tag := Ord(smLine);
    end;
    BookmarkCommand.RadioItem := True;
    BookmarkCommand.GroupIndex := 1;
    BookmarkCommand.OnClick := DoSetSelectionMode;
    SelectionModeMenu.Add(BookmarkCommand);
    fSelectionModeItems[BookmarkCommand.Tag] := BookmarkCommand;
  end;
  AddMenuCommand(MenuItem, '-', 0, nil);
  AddMenuCommand(MenuItem, '&Find/Replace...', VK_F, DoShowFind);
  AddMenuCommand(MenuItem, '&Replace...', VK_H, DoShowReplace);
  AddMenuCommandWithModifiers(MenuItem, 'Find &Next', VK_F3, [], DoFindNext);
  fFindNextMenuItem := MenuItem.Items[MenuItem.Count - 1];
  AddMenuCommandWithModifiers(MenuItem, 'Find &Previous', VK_F3, [ssShift],
    DoFindPrevious);
  fFindPreviousMenuItem := MenuItem.Items[MenuItem.Count - 1];
  AddMenuCommand(MenuItem, '-', 0, nil);
  AddMenuCommandWithModifiers(MenuItem, 'Go to &Definition', VK_F12, [],
    DoGoToDefinition);
  AddMenuCommandWithModifiers(MenuItem, 'Find &References', VK_F12, [ssShift],
    DoFindReferences);
  AddMenuCommandWithModifiers(MenuItem, 'Toggle &Breakpoint', VK_F9, [],
    DoToggleBreakpoint);
  AddMenuCommand(MenuItem, '-', 0, nil);
  AddMenuCommandWithModifiers(MenuItem, '&Indent', Ord('I'), [ssCtrl, ssShift],
    DoIndent);
  AddMenuCommandWithModifiers(MenuItem, 'Unindent', Ord('U'),
    [ssCtrl, ssShift], DoUnindent);
  AddMenuCommandWithModifiers(MenuItem, 'Format Source', Ord('F'),
    [ssCtrl, ssShift], DoFormatSource);
  AddMenuCommand(MenuItem, '-', 0, nil);
  BookmarkMenu := TMenuItem.Create(MainMenu);
  BookmarkMenu.Caption := '&Bookmarks';
  MenuItem.Add(BookmarkMenu);
  for iBookmark := 0 to 9 do begin
    BookmarkItem := TMenuItem.Create(MainMenu);
    BookmarkItem.Caption := 'Bookmark ' + IntToStr(iBookmark);
    BookmarkMenu.Add(BookmarkItem);
    BookmarkCommand := TMenuItem.Create(MainMenu);
    BookmarkCommand.Caption := 'Set bookmark ' + IntToStr(iBookmark);
    BookmarkCommand.Tag := iBookmark;
    BookmarkCommand.OnClick := DoSetBookmark;
    if iBookmark > 0 then
      BookmarkCommand.ShortCut :=
        Menus.ShortCut(Ord('0') + iBookmark, [ssCtrl, ssShift]);
    BookmarkItem.Add(BookmarkCommand);
    BookmarkCommand := TMenuItem.Create(MainMenu);
    BookmarkCommand.Caption := 'Go to bookmark ' + IntToStr(iBookmark);
    BookmarkCommand.Tag := iBookmark;
    BookmarkCommand.OnClick := DoGoToBookmark;
    if iBookmark > 0 then
      BookmarkCommand.ShortCut := Menus.ShortCut(Ord('0') + iBookmark, [ssCtrl]);
    BookmarkItem.Add(BookmarkCommand);
    fGoToBookmarkItems[iBookmark] := BookmarkCommand;
    BookmarkCommand := TMenuItem.Create(MainMenu);
    BookmarkCommand.Caption := 'Clear bookmark ' + IntToStr(iBookmark);
    BookmarkCommand.Tag := iBookmark;
    BookmarkCommand.OnClick := DoClearBookmark;
    BookmarkItem.Add(BookmarkCommand);
    fClearBookmarkItems[iBookmark] := BookmarkCommand;
  end;
  AddMenuCommand(MenuItem, 'Fold &all', 0, DoFoldAll);
  AddMenuCommand(MenuItem, 'E&xpand all', 0, DoUnfoldAll);
  AddMenuCommand(MenuItem, '-', 0, nil);
  AddMenuCommand(MenuItem, '&Preferences...', 0, DoPreferences);
  MenuItem := TMenuItem.Create(MainMenu);
  MenuItem.Caption := '&View';
  MainMenu.Items.Add(MenuItem);
  fDarkModeItem := TMenuItem.Create(MainMenu);
  fDarkModeItem.Caption := '&Dark mode';
  fDarkModeItem.OnClick := DoToggleDarkMode;
  MenuItem.Add(fDarkModeItem);
  MenuItem := TMenuItem.Create(MainMenu);
  MenuItem.Caption := '&TRP';
  MainMenu.Items.Add(MenuItem);
  AddMenuCommand(MenuItem, '&Compile', 0, DoCompile);
  fCompileMenuItem := MenuItem.Items[MenuItem.Count - 1];
  AddMenuCommand(MenuItem, '&Run selected routine...', 0, DoRun);
  fRunMenuItem := MenuItem.Items[MenuItem.Count - 1];
  AddMenuCommand(MenuItem, 'Test &context...', 0, DoContext);
  AddMenuCommand(MenuItem, '-', 0, nil);
  AddMenuCommand(MenuItem, '&Log window...', 0, DoShowLog);
  AddMenuCommand(MenuItem, 'Run selected routine without initialization...', 0, DoRun);
  fHistoricalRunMenuItem := MenuItem.Items[MenuItem.Count - 1];
  MenuItem := TMenuItem.Create(MainMenu);
  MenuItem.Caption := '&Help';
  MainMenu.Items.Add(MenuItem);
  AddMenuCommand(MenuItem, 'User''s guide...', 0, DoUserGuide);
  AddMenuCommand(MenuItem, 'TRP Reference guide...', 0, DoTRPGuide);
  AddMenuCommand(MenuItem, 'TRP API reference', VK_F1, DoApiHelp);
  Menu := MainMenu;

  Toolbar := TPanel.Create(Self);
  Toolbar.Parent := Self;
  Toolbar.Align := alTop;
  Toolbar.Height := 34;
  Toolbar.BevelOuter := bvNone;

  fToolbarImages := TImageList.Create(Self);
  fToolbarImages.Width := 16;
  fToolbarImages.Height := 16;
  ImageStream := TLazarusResourceStream.Create('TRCompToolbar', 'PNG');
  try
    ToolbarImage := TPortableNetworkGraphic.Create;
    try
      ToolbarImage.LoadFromStream(ImageStream);
      if (ToolbarImage.Width <> 64) or (ToolbarImage.Height <> 80) then
        raise Exception.Create('Invalid TRComp toolbar image dimensions.');
      for iIcon := 0 to 15 do
        fToolbarImages.AddSlice(ToolbarImage,
          Rect((iIcon mod 4) * 16, (iIcon div 4) * 16,
            ((iIcon mod 4) + 1) * 16, ((iIcon div 4) + 1) * 16));
      fToolbarImages.AddSlice(ToolbarImage, Rect(0, 64, 16, 80));
    finally
      ToolbarImage.Free;
    end;
  finally
    ImageStream.Free;
  end;
  // Left-aligned controls are inserted before existing siblings.
  AddButton(Toolbar, 'Context', DoContext, 10);
  fRunButton := AddButton(Toolbar, 'Run', DoRun, 9);
  fCompileButton := AddButton(Toolbar, 'Compile', DoCompile, 3);
  AddButton(Toolbar, 'Unindent', DoUnindent, 15);
  AddButton(Toolbar, 'Indent', DoIndent, 14);
  AddButton(Toolbar, 'Find', DoShowFind, 11);
  fPasteButton := AddButton(Toolbar, 'Paste', DoPaste, 6);
  fCopyButton := AddButton(Toolbar, 'Copy', DoCopy, 5);
  fCutButton := AddButton(Toolbar, 'Cut', DoCut, 4);
  fRedoButton := AddButton(Toolbar, 'Redo', DoRedo, 12);
  fUndoButton := AddButton(Toolbar, 'Undo', DoUndo, 13);
  AddButton(Toolbar, 'Save As', DoSaveAs, 16);
  fSaveButton := AddButton(Toolbar, 'Save', DoSave, 2);
  AddButton(Toolbar, 'Open', DoOpen, 1);
  AddButton(Toolbar, 'New', DoNew, 0);

  fSearchPanel := TPanel.Create(Self);
  fSearchPanel.Name := 'TRCompSearchPanel';
  fSearchPanel.Parent := Self;
  fSearchPanel.Align := alTop;
  fSearchPanel.Height := 112;
  fSearchPanel.BevelOuter := bvLowered;
  fSearchPanel.Visible := False;

  Heading := TLabel.Create(Self);
  Heading.Parent := fSearchPanel;
  Heading.Caption := 'Find:';
  Heading.SetBounds(8, 10, 74, 20);
  fFindEdit := TComboBox.Create(Self);
  fFindEdit.Name := 'TRCompSearchText';
  fFindEdit.Parent := fSearchPanel;
  fFindEdit.SetBounds(82, 6, 330, 26);
  fFindEdit.Style := csDropDown;
  fFindEdit.Text := '';
  fFindEdit.OnChange := SearchTextChanged;
  fFindEdit.OnSelect := SearchTextChanged;
  Heading := TLabel.Create(Self);
  Heading.Parent := fSearchPanel;
  Heading.Caption := 'Replace:';
  Heading.SetBounds(8, 38, 74, 20);
  fReplaceEdit := TComboBox.Create(Self);
  fReplaceEdit.Name := 'TRCompReplaceText';
  fReplaceEdit.Parent := fSearchPanel;
  fReplaceEdit.SetBounds(82, 34, 330, 26);
  fReplaceEdit.Style := csDropDown;
  fReplaceEdit.Text := '';

  fMatchCase := TCheckBox.Create(Self);
  fMatchCase.Name := 'TRCompMatchCase';
  fMatchCase.Parent := fSearchPanel;
  fMatchCase.Caption := 'Match case';
  fMatchCase.SetBounds(8, 65, 105, 22);
  fWholeWord := TCheckBox.Create(Self);
  fWholeWord.Name := 'TRCompWholeWord';
  fWholeWord.Parent := fSearchPanel;
  fWholeWord.Caption := 'Whole word';
  fWholeWord.SetBounds(118, 65, 108, 22);
  fSearchBackwards := TCheckBox.Create(Self);
  fSearchBackwards.Name := 'TRCompSearchBackwards';
  fSearchBackwards.Parent := fSearchPanel;
  fSearchBackwards.Caption := 'Backwards';
  fSearchBackwards.SetBounds(232, 65, 96, 22);
  fSearchSelectionOnly := TCheckBox.Create(Self);
  fSearchSelectionOnly.Name := 'TRCompSearchSelectionOnly';
  fSearchSelectionOnly.Parent := fSearchPanel;
  fSearchSelectionOnly.Caption := 'Selection only';
  fSearchSelectionOnly.SetBounds(334, 65, 120, 22);
  fSearchRegEx := TCheckBox.Create(Self);
  fSearchRegEx.Name := 'TRCompSearchRegEx';
  fSearchRegEx.Parent := fSearchPanel;
  fSearchRegEx.Caption := 'Regular expression';
  fSearchRegEx.SetBounds(460, 65, 150, 22);

  SearchButton := TButton.Create(Self);
  SearchButton.Name := 'TRCompFindNext';
  SearchButton.Parent := fSearchPanel;
  SearchButton.Caption := 'Find Next';
  SearchButton.SetBounds(424, 6, 90, 26);
  SearchButton.OnClick := DoFindNext;
  SearchButton := TButton.Create(Self);
  SearchButton.Name := 'TRCompFindPrevious';
  SearchButton.Parent := fSearchPanel;
  SearchButton.Caption := 'Previous';
  SearchButton.SetBounds(520, 6, 90, 26);
  SearchButton.OnClick := DoFindPrevious;
  SearchButton := TButton.Create(Self);
  SearchButton.Name := 'TRCompFindClose';
  SearchButton.Parent := fSearchPanel;
  SearchButton.Caption := 'Close';
  SearchButton.SetBounds(616, 6, 76, 26);
  SearchButton.OnClick := DoHideFind;
  SearchButton := TButton.Create(Self);
  SearchButton.Name := 'TRCompReplace';
  SearchButton.Parent := fSearchPanel;
  SearchButton.Caption := 'Replace';
  SearchButton.SetBounds(424, 34, 90, 26);
  SearchButton.OnClick := DoReplace;
  SearchButton := TButton.Create(Self);
  SearchButton.Name := 'TRCompReplaceAll';
  SearchButton.Parent := fSearchPanel;
  SearchButton.Caption := 'Replace All';
  SearchButton.SetBounds(520, 34, 90, 26);
  SearchButton.OnClick := DoReplaceAll;
  fSearchStatus := TLabel.Create(Self);
  fSearchStatus.Name := 'TRCompSearchStatus';
  fSearchStatus.Parent := fSearchPanel;
  fSearchStatus.SetBounds(8, 88, 680, 18);

  fCursorStatus := TLabel.Create(Self);
  fCursorStatus.Parent := Toolbar;
  fCursorStatus.Align := alRight;
  fCursorStatus.Alignment := taRightJustify;
  fCursorStatus.Caption := 'Ln 1, Col 1';
  fCursorStatus.BorderSpacing.Right := 12;

  fStatus := TLabel.Create(Self);
  fStatus.Parent := Toolbar;
  fStatus.Align := alRight;
  fStatus.Alignment := taRightJustify;
  fStatus.Caption := 'Ready';
  fStatus.BorderSpacing.Right := 12;

  ResultsPanel := TPanel.Create(Self);
  ResultsPanel.Parent := Self;
  ResultsPanel.Align := alBottom;
  ResultsPanel.Height := 190;
  ResultsPanel.Caption := '';
  ResultsPanel.BevelOuter := bvNone;
  fResultsPanel := ResultsPanel;

  Heading := TLabel.Create(Self);
  Heading.Parent := ResultsPanel;
  Heading.Align := alTop;
  Heading.Caption := 'Messages';
  fDiagnostics := TMemo.Create(Self);
  fDiagnostics.Parent := ResultsPanel;
  fDiagnostics.Align := alClient;
  fDiagnostics.ReadOnly := True;
  fDiagnostics.ScrollBars := ssBoth;
  fDiagnostics.WordWrap := False;
  fDiagnostics.Font.Name := 'Consolas';
  fDiagnostics.Lines.Add('Compiler messages and routine results will appear here.');
  fDiagnostics.OnDblClick := DiagnosticDoubleClick;

  ResultsSplitter := TSplitter.Create(Self);
  ResultsSplitter.Parent := Self;
  ResultsSplitter.Align := alBottom;
  ResultsSplitter.Height := 6;
  ResultsSplitter.MinSize := 120;

  LeftPanel := TPanel.Create(Self);
  LeftPanel.Parent := Self;
  LeftPanel.Align := alLeft;
  LeftPanel.Width := 260;
  LeftPanel.BevelOuter := bvNone;
  LeftPanel.Caption := '';
  fLeftPanel := LeftPanel;

  ApiPanel := TPanel.Create(Self);
  ApiPanel.Parent := LeftPanel;
  ApiPanel.Align := alClient;
  ApiPanel.BevelOuter := bvNone;
  ApiPanel.BorderSpacing.Around := 2;
  Heading := TLabel.Create(Self);
  Heading.Parent := ApiPanel;
  Heading.Align := alTop;
  Heading.Caption := 'TurboRisk API';
  fApiTree := TTreeView.Create(Self);
  fApiTree.Parent := ApiPanel;
  fApiTree.Align := alClient;
  fApiTree.OnDblClick := ApiDoubleClick;
  fApiTree.OnKeyDown := ApiTreeKeyDown;
  fApiTree.ParentShowHint := False;
  fApiTree.ShowHint := True;
  fApiTree.OnShowHint := ApiTreeShowHint;
  AddApiCategory('Territories',
    'TName TOwner TArmies TContinent TBordersCount TBorder TIsBordering TIsFront TIsMine TIsEntry TFrontsCount TFront TStrongestFront TWeakestFront TPressure TDistance TShortestPath TWeakestPath TPathToFront');
  AddApiCategory('Continents',
    'COwner CBonus CTerritoriesCount CTerritory CBordersCount CBorder CEntriesCount CEntry CAnalysis CLeader');
  AddApiCategory('Players',
    'PMe PName PProgram PActive PAlive PHuman PArmiesCount PNewArmies PTerritoriesCount PCardCount PCardTurnInValue');
  AddApiCategory('Status',
    'SConquest SPlayersCount SAlivePlayersCount SCardsBasedOnCombo');
  AddApiCategory('Evaluators', 'A09Vulnerability');
  AddApiCategory('Utilities',
    'UMessage ULog UBufferSet UBufferGet URandom UTakeSnapshot UDialog UAbortGame ULogOff ULogOn UMessageOff UMessageOn UDialogOff UDialogOn USnapShotOff USnapShotOn');
  fApiTree.FullExpand;

  ApiSplitter := TSplitter.Create(Self);
  ApiSplitter.Parent := LeftPanel;
  ApiSplitter.Align := alBottom;
  ApiSplitter.Height := 5;

  RoutinePanel := TPanel.Create(Self);
  RoutinePanel.Parent := LeftPanel;
  RoutinePanel.Align := alBottom;
  RoutinePanel.Height := 180;
  RoutinePanel.BevelOuter := bvNone;
  RoutinePanel.BorderSpacing.Around := 2;
  Heading := TLabel.Create(Self);
  Heading.Parent := RoutinePanel;
  Heading.Align := alTop;
  Heading.Caption := 'Procedures and functions';
  fRoutineList := TListBox.Create(Self);
  fRoutineList.Parent := RoutinePanel;
  fRoutineList.Align := alClient;
  fRoutineList.OnDblClick := RoutineDoubleClick;
  fRoutineList.OnClick := RoutineSelectionChanged;

  MainSplitter := TSplitter.Create(Self);
  MainSplitter.Parent := Self;
  MainSplitter.Align := alLeft;
  MainSplitter.Width := 6;
  MainSplitter.MinSize := 180;

  fEditorPages := TPageControl.Create(Self);
  fEditorPages.Parent := Self;
  fEditorPages.Align := alClient;
  fEditorPages.OnChange := EditorPageChanged;
  CreateEditorDocument;

  fSource := TSynEdit.Create(Self);
  fSource.ShareTextBufferFrom(fCurrentDocument.Buffer);
  fSource.Parent := fCurrentDocument.Tab;
  fSource.Align := alClient;
  fSource.ScrollBars := ssBoth;
  fSource.BookMarkOptions.EnableKeys := True;
  fSource.Font.Name := 'Consolas';
  fPascalHighlighter := TSynPasSyn.Create(Self);
  fPascalHighlighter.CompilerMode := pcmDelphi;
  fSource.Highlighter := fPascalHighlighter;
  fSource.Gutter.CodeFoldPart(0).Visible := True;
  fSource.OnChange := SourceChanged;
  fSource.OnSpecialLineMarkup := SourceSpecialLineMarkup;
  fSource.OnStatusChange := SourceStatusChanged;
  fApiCompletion := TSynCompletion.Create(Self);
  fApiCompletion.Name := 'TRCompApiCompletion';
  fApiCompletion.Editor := fSource;
  fApiCompletion.ShortCut := Menus.ShortCut(VK_SPACE, [ssCtrl]);
  fApiCompletion.EndOfTokenChr := ' .,;()[]{}+-*/=<>:';
  fApiCompletion.CaseSensitive := False;
  fApiCompletion.OnExecute := RefreshApiCompletionList;
  fApiCompletion.OnCodeCompletion := ApiCompletionCodeCompletion;
  PopupMenu := TPopupMenu.Create(Self);
  AddMenuCommand(PopupMenu.Items, '&Undo', 0, DoUndo);
  AddMenuCommand(PopupMenu.Items, '&Redo', 0, DoRedo);
  AddMenuCommand(PopupMenu.Items, '-', 0, nil);
  AddMenuCommand(PopupMenu.Items, 'Cu&t', 0, DoCut);
  AddMenuCommand(PopupMenu.Items, '&Copy', 0, DoCopy);
  AddMenuCommand(PopupMenu.Items, '&Paste', 0, DoPaste);
  AddMenuCommand(PopupMenu.Items, 'Select &All', 0, DoSelectAll);
  AddMenuCommand(PopupMenu.Items, 'Delete &Word', 0, DoDeleteWord);
  AddMenuCommand(PopupMenu.Items, 'Delete Line', 0, DoDeleteLine);
  AddMenuCommand(PopupMenu.Items, '-', 0, nil);
  AddMenuCommand(PopupMenu.Items, 'Go to Definition', 0,
    DoGoToDefinition);
  AddMenuCommand(PopupMenu.Items, 'Find References', 0, DoFindReferences);
  AddMenuCommand(PopupMenu.Items, 'Toggle Breakpoint', 0,
    DoToggleBreakpoint);
  AddMenuCommand(PopupMenu.Items, '-', 0, nil);
  AddMenuCommand(PopupMenu.Items, '&Indent', 0, DoIndent);
  AddMenuCommand(PopupMenu.Items, 'Unindent', 0, DoUnindent);
  fSource.PopupMenu := PopupMenu;
  fLogForm := TForm.Create(Self);
  fLogForm.Caption := 'Log';
  fLogForm.BorderStyle := bsSizeToolWin;
  fLogForm.Position := poScreenCenter;
  fLogForm.Width := 500;
  fLogForm.Height := 320;
  fLogForm.OnClose := LogWindowClose;
  LogPanel := TPanel.Create(fLogForm);
  LogPanel.Parent := fLogForm;
  LogPanel.Align := alTop;
  LogPanel.Height := 31;
  LogPanel.BevelOuter := bvNone;
  LogButton := TButton.Create(fLogForm);
  LogButton.Name := 'TRCompClearLog';
  LogButton.Parent := LogPanel;
  LogButton.SetBounds(5, 4, 90, 23);
  LogButton.Caption := 'Clear log';
  LogButton.OnClick := DoClearLog;
  fLogMemo := TMemo.Create(fLogForm);
  fLogMemo.Name := 'TRCompLogMemo';
  fLogMemo.Clear;
  fLogMemo.Parent := fLogForm;
  fLogMemo.Align := alClient;
  fLogMemo.ReadOnly := True;
  fLogMemo.ScrollBars := ssBoth;
  fLogMemo.WordWrap := False;
  fLogMemo.TabStop := False;
  fLogForm.Visible := False;
  UpdateCursorStatus;

  fContext.CurrentPlayer := 1;
  fContext.CardTradeByCombination := False;
  fContext.HasCustomCardTradeSchedule := False;
  SetupTerritories;
  for iPlayer := 1 to MAXPLAYERS do begin
    fContext.PlayerActive[iPlayer] := iPlayer <= 2;
    fContext.PlayerComputer[iPlayer] := False;
    fContext.PlayerColor[iPlayer] := clBlue;
    fContext.PlayerKeepLog[iPlayer] := False;
    fContext.PlayerCardsHandling[iPlayer] := chSmart;
    fContext.PlayerName[iPlayer] := 'Player ' + IntToStr(iPlayer);
    fContext.PlayerProgram[iPlayer] := '';
    fContext.PlayerNewArmies[iPlayer] := 3;
    fContext.PlayerCardTrades[iPlayer] := 0;
    fContext.PlayerHasSnapshotTradeValue[iPlayer] := False;
    fContext.PlayerSnapshotTradeValue[iPlayer] := 0;
  end;
  for iTerritory := 1 to MAXTERRITORIES do begin
    fContext.TerritoryOwner[iTerritory] := ((iTerritory - 1) mod 2) + 1;
    fContext.TerritoryArmies[iTerritory] := 2;
  end;

  fOpenDialog := TOpenDialog.Create(Self);
  fOpenDialog.Filter := 'TRP player scripts (*.trp)|*.trp|All files (*.*)|*.*';
  fOpenDialog.DefaultExt := 'trp';
  fOpenDialog.Options := fOpenDialog.Options + [ofFileMustExist, ofPathMustExist];

  fSaveDialog := TSaveDialog.Create(Self);
  fSaveDialog.Filter := fOpenDialog.Filter;
  fSaveDialog.DefaultExt := 'trp';
  fSaveDialog.Options := fSaveDialog.Options + [ofPathMustExist, ofOverwritePrompt];

  IniFile := TIniFile.Create(ChangeFileExt(Application.ExeName, '.ini'));
  try
    iFontSize := IniFile.ReadInteger('Edit', 'FontSize', 10);
    iTabWidth := IniFile.ReadInteger('Edit', 'TabWidth', 2);
    bLineNumbers := IniFile.ReadInteger('Edit', 'LineNumbers', 1) <> 0;
    if IniFile.ReadBool('Compiler', 'HistoricalDirectives', False) then
      fCompilerMode := tcmHistorical
    else
      fCompilerMode := tcmGame;
    fDarkMode := ReadTRCompDarkMode(IniFile);
    Width := IniFile.ReadInteger('Windows', 'MainWidth', Width);
    Height := IniFile.ReadInteger('Windows', 'MainHeight', Height);
    LeftPanel.Width := IniFile.ReadInteger('Windows', 'APIWidth',
      IniFile.ReadInteger('Windows', 'SidebarWidth',
      IniFile.ReadInteger('Edit', 'APIWidth', LeftPanel.Width)));
    ResultsPanel.Height := IniFile.ReadInteger('Windows', 'MsgHeight',
      IniFile.ReadInteger('Windows', 'MessageHeight',
      IniFile.ReadInteger('Edit', 'MsgHeight', ResultsPanel.Height)));
  finally
    IniFile.Free;
  end;
  if (iFontSize < 6) or (iFontSize > 48) then
    iFontSize := 10;
  if (iTabWidth < 1) or (iTabWidth > 16) then
    iTabWidth := 2;
  fSource.Font.Size := iFontSize;
  fSource.TabWidth := iTabWidth;
  fSource.Gutter.LineNumberPart(0).Visible := bLineNumbers;
  fDarkModeItem.Checked := fDarkMode;
  ApplyTRCompTheme(Self, fDarkMode);
  ApplyTRCompEditorTheme(fSource, fPascalHighlighter, fDarkMode);
  ApplyTRCompTheme(fLogForm, fDarkMode);
  RefreshRoutineList;

  fCurrentFile := '';
  fModified := False;
  fLoading := False;
  UpdateCaption;
  UpdateMenuState;
end;

function TfTRComp.AddButton(Parent: TWinControl; const sHint: string;
  OnClick: TNotifyEvent; ImageIndex: Integer): TBitBtn;
begin
  Result := TBitBtn.Create(Self);
  Result.Name := 'TRCompToolbar' + StringReplace(sHint, ' ', '', [rfReplaceAll]);
  Result.Caption := '';
  Result.Parent := Parent;
  Result.Left := Parent.ClientWidth;
  Result.Align := alLeft;
  Result.Width := 28;
  Result.Hint := sHint;
  Result.ParentShowHint := False;
  Result.ShowHint := True;
  Result.Images := fToolbarImages;
  Result.ImageIndex := ImageIndex;
  Result.GlyphShowMode := gsmAlways;
  Result.OnClick := OnClick;
end;

procedure TfTRComp.AddApiCategory(const sCategory, sNames: string);
var
  Root: TTreeNode;
  Names: TStringList;
  i: Integer;
begin
  Root := fApiTree.Items.Add(nil, sCategory);
  Names := TStringList.Create;
  try
    Names.Delimiter := ' ';
    Names.StrictDelimiter := True;
    Names.DelimitedText := sNames;
    for i := 0 to Names.Count - 1 do
      fApiTree.Items.AddChild(Root, Names[i]);
  finally
    Names.Free;
  end;
end;

procedure TfTRComp.RefreshRoutineList;
var
  Lines, Names: TStringList;
  i, iKeyword, iNameEnd: Integer;
  sLine, sName: string;
begin
  if fRefreshingRoutines then
    Exit;
  fRefreshingRoutines := True;
  Lines := TStringList.Create;
  Names := TStringList.Create;
  try
    Names.Sorted := True;
    Names.Duplicates := dupIgnore;
    Lines.Text := StripPascalComments(fSource.Text);
    for i := 0 to Lines.Count - 1 do begin
      sLine := TrimLeft(Lines[i]);
      if CompareText(Copy(sLine, 1, 10), 'procedure ') = 0 then
        iKeyword := 11
      else if CompareText(Copy(sLine, 1, 9), 'function ') = 0 then
        iKeyword := 10
      else
        Continue;
      iNameEnd := iKeyword;
      while (iNameEnd <= Length(sLine)) and
        IsPascalIdentifierChar(sLine[iNameEnd]) do
        Inc(iNameEnd);
      sName := Copy(sLine, iKeyword, iNameEnd - iKeyword);
      if sName <> '' then
        Names.AddObject(sName, TObject(PtrInt(i + 1)));
    end;
    fRoutineList.Items.Assign(Names);
    fRoutineList.Items.Add('[Main program]');
  finally
    Names.Free;
    Lines.Free;
    fRefreshingRoutines := False;
  end;
end;

procedure TfTRComp.EnsureApiSignatures;
var
  Signatures: TStringList;
begin
  if fApiSignatures <> nil then
    Exit;
  Signatures := TStringList.Create;
  try
    GetTRCompApiSignatures(Signatures);
    fApiSignatures := Signatures;
    Signatures := nil;
  finally
    Signatures.Free;
  end;
end;

procedure TfTRComp.RefreshApiCompletionList(Sender: TObject);
var
  Names: TStringList;
  Node: TTreeNode;
  Parameters: TTRoutineParameters;
  i: Integer;
  Prefix, Declaration, ReturnType, Completion, Signature: string;
begin
  Prefix := fApiCompletion.CurrentString;
  EnsureApiSignatures;
  Names := TStringList.Create;
  try
    Names.CaseSensitive := False;
    Names.Sorted := True;
    Names.Duplicates := dupIgnore;
    Node := fApiTree.Items.GetFirstNode;
    while Node <> nil do begin
      if Node.Level > 0 then begin
        Signature := fApiSignatures.Values[UpperCase(Node.Text)];
        if Signature <> '' then
          Names.Add(Signature)
        else
          Names.Add(Node.Text);
      end;
      Node := Node.GetNext;
    end;
    for i := 0 to fRoutineList.Items.Count - 1 do begin
      Completion := fRoutineList.Items[i];
      if Completion = '[Main program]' then
        Continue;
      if GetRoutineDeclaration(fSource.Text, Completion, Declaration,
        Parameters, ReturnType) then begin
        if CompareText(Copy(Declaration, 1, 10), 'procedure ') = 0 then
          Delete(Declaration, 1, 10)
        else if CompareText(Copy(Declaration, 1, 9), 'function ') = 0 then
          Delete(Declaration, 1, 9);
        Completion := Trim(Declaration);
        if (Completion <> '') and
          (Completion[Length(Completion)] = ';') then
          Delete(Completion, Length(Completion), 1);
      end;
      Names.Add(Completion);
    end;
    fApiCompletion.ItemList.Assign(Names);
    fApiCompletion.CurrentString := Prefix;
  finally
    Names.Free;
  end;
end;

procedure TfTRComp.ApiCompletionCodeCompletion(var Value: string;
  SourceValue: string; var SourceStart, SourceEnd: TPoint;
  KeyChar: TUTF8Char; Shift: TShiftState);
var
  i: Integer;
begin
  i := 1;
  while (i <= Length(Value)) and IsPascalIdentifierChar(Value[i]) do
    Inc(i);
  Value := Copy(Value, 1, i - 1);
end;

procedure TfTRComp.SourceSpecialLineMarkup(Sender: TObject; Line: Integer;
  var Special: Boolean; Markup: TSynSelectedColor);
begin
  if fCompileErrorLines.IndexOf(IntToStr(Line)) >= 0 then begin
    Special := True;
    if fDarkMode then
      Markup.Background := RGBToColor(90, 38, 38)
    else
      Markup.Background := RGBToColor(255, 225, 225);
  end
  else if fBreakpointLines.IndexOf(IntToStr(Line)) >= 0 then begin
    Special := True;
    if fDarkMode then
      Markup.Background := RGBToColor(82, 66, 30)
    else
      Markup.Background := RGBToColor(255, 244, 190);
  end;
end;

procedure TfTRComp.DebugSourceLine(Sender: TPSDebugExec;
  const FileName: string; Position, Row, Col: Cardinal);
var
  HasBreakpoint: Boolean;
begin
  if Row = 0 then
    Exit;
  fDebugPausedLine := Row;
  HasBreakpoint := fBreakpointLines.IndexOf(IntToStr(Row)) >= 0;
  if not HasBreakpoint and (Sender.DebugMode <> dmPaused) then
    Exit;
  fSource.CaretXY := Point(Max(1, Col), Row);
  fSource.SetFocus;
  if HasBreakpoint then
    Sender.Pause;
end;

function TfTRComp.DebugVariableText(Exec: TPSDebugExec): string;
var
  Variables: TStringList;
  i: Integer;
  Value: PIFVariant;

  function FormatValue(Value: PIFVariant): string;
  begin
    if Value = nil then
      Result := '<unavailable>'
    else
      Result := PSVariantToString(NewTPSVariantIFC(Value, False), '');
  end;

begin
  Variables := TStringList.Create;
  try
    if (Exec.CurrentProcParams <> nil) and
      (Exec.CurrentProcParams.Count > 0) then begin
      Variables.Add('Parameters');
      for i := 0 to Exec.CurrentProcParams.Count - 1 do begin
        Value := Exec.GetProcParam(i);
        Variables.Add('  ' + Exec.CurrentProcParams[i] + ' = ' +
          FormatValue(Value));
      end;
    end;
    if (Exec.CurrentProcVars <> nil) and
      (Exec.CurrentProcVars.Count > 0) then begin
      Variables.Add('Local variables');
      for i := 0 to Exec.CurrentProcVars.Count - 1 do begin
        Value := Exec.GetProcVar(i);
        Variables.Add('  ' + Exec.CurrentProcVars[i] + ' = ' +
          FormatValue(Value));
      end;
    end;
    if Exec.GlobalVarNames.Count > 0 then begin
      Variables.Add('Global variables');
      for i := 0 to Exec.GlobalVarNames.Count - 1 do begin
        Value := Exec.GetGlobalVar(i);
        Variables.Add('  ' + Exec.GlobalVarNames[i] + ' = ' +
          FormatValue(Value));
      end;
    end;
    if Variables.Count = 0 then
      Variables.Add('No variables are available at this source location.');
    Result := Variables.Text;
  finally
    Variables.Free;
  end;
end;

procedure TfTRComp.DebugIdle(Sender: TPSDebugExec);
var
  Dialog: TForm;
  Heading: TLabel;
  Variables: TMemo;
  ContinueButton, StepIntoButton, StepOverButton, StopButton: TButton;
begin
  Dialog := TForm.Create(Self);
  try
    Dialog.Caption := 'TRComp Debugger';
    Dialog.BorderStyle := bsDialog;
    Dialog.Position := poScreenCenter;
    Dialog.ClientWidth := 620;
    Dialog.ClientHeight := 390;
    Heading := TLabel.Create(Dialog);
    Heading.Parent := Dialog;
    Heading.SetBounds(12, 12, 596, 22);
    Heading.Caption := Format('Paused at line %d. Choose how to continue.',
      [fDebugPausedLine]);
    Variables := TMemo.Create(Dialog);
    Variables.Parent := Dialog;
    Variables.SetBounds(12, 40, 596, 286);
    Variables.ReadOnly := True;
    Variables.ScrollBars := ssVertical;
    Variables.WordWrap := False;
    Variables.Font.Name := 'Consolas';
    Variables.Lines.Text := DebugVariableText(Sender);

    ContinueButton := TButton.Create(Dialog);
    ContinueButton.Parent := Dialog;
    ContinueButton.SetBounds(12, 344, 126, 30);
    ContinueButton.Caption := 'Continue';
    ContinueButton.ModalResult := mrOk;
    StepIntoButton := TButton.Create(Dialog);
    StepIntoButton.Parent := Dialog;
    StepIntoButton.SetBounds(150, 344, 126, 30);
    StepIntoButton.Caption := 'Step into';
    StepIntoButton.ModalResult := mrYes;
    StepOverButton := TButton.Create(Dialog);
    StepOverButton.Parent := Dialog;
    StepOverButton.SetBounds(288, 344, 126, 30);
    StepOverButton.Caption := 'Step over';
    StepOverButton.ModalResult := mrNo;
    StopButton := TButton.Create(Dialog);
    StopButton.Parent := Dialog;
    StopButton.SetBounds(482, 344, 126, 30);
    StopButton.Caption := 'Stop';
    StopButton.ModalResult := mrAbort;

    case Dialog.ShowModal of
      mrOk: Sender.Run;
      mrYes: Sender.StepInto;
      mrNo: Sender.StepOver;
    else
      Sender.Stop;
    end;
  finally
    Dialog.Free;
  end;
end;

procedure TfTRComp.UpdateCompileDiagnosticLines(const sDiagnostics: string);
var
  Lines: TStringList;
  i, iOpen, iClose, iComma, iColon, iErrorLine: Integer;
  sLine, sLocation, sUpperLine: string;
begin
  fCompileErrorLines.Clear;
  Lines := TStringList.Create;
  try
    Lines.Text := sDiagnostics;
    for i := 0 to Lines.Count - 1 do begin
      sLine := Lines[i];
      sUpperLine := UpperCase(sLine);
      if (Pos('[ERROR]', sUpperLine) = 0) and
        (Pos(' ERROR:', sUpperLine) = 0) then
        Continue;
      iOpen := Pos('(', sLine);
      iClose := Pos(')', sLine);
      if (iOpen = 0) or (iClose <= iOpen) then
        Continue;
      sLocation := Copy(sLine, iOpen + 1, iClose - iOpen - 1);
      iComma := Pos(',', sLocation);
      iColon := Pos(':', sLocation);
      if iComma > 0 then
        iErrorLine := StrToIntDef(Trim(Copy(sLocation, 1, iComma - 1)), 0)
      else if iColon > 0 then
        iErrorLine := StrToIntDef(Trim(Copy(sLocation, 1, iColon - 1)), 0)
      else
        iErrorLine := StrToIntDef(Trim(sLocation), 0);
      if (iErrorLine > 0) and (iErrorLine <= fSource.Lines.Count) then
        fCompileErrorLines.Add(IntToStr(iErrorLine));
    end;
  finally
    Lines.Free;
  end;
  fSource.Invalidate;
end;

destructor TfTRComp.Destroy;
var
  I: Integer;
begin
  fApiSignatures.Free;
  fCompileErrorLines.Free;
  fBreakpointLines.Free;
  for I := 0 to fDocuments.Count - 1 do
    TObject(fDocuments[I]).Free;
  fDocuments.Free;
  inherited Destroy;
end;

function TfTRComp.GetSelectedRoutine: string;
begin
  if fRoutineList.ItemIndex < 0 then
    Result := ''
  else
    Result := fRoutineList.Items[fRoutineList.ItemIndex];
end;

procedure TfTRComp.ApiDoubleClick(Sender: TObject);
var
  Node: TTreeNode;
begin
  Node := fApiTree.Selected;
  if (Node = nil) or (Node.Count > 0) then
    Exit;
  fSource.SelText := Node.Text;
  fSource.SetFocus;
end;

procedure TfTRComp.RoutineDoubleClick(Sender: TObject);
var
  iLine: Integer;
begin
  if fRoutineList.ItemIndex < 0 then
    Exit;
  iLine := PtrInt(fRoutineList.Items.Objects[fRoutineList.ItemIndex]);
  if (iLine < 1) or (iLine > fSource.Lines.Count) then
    Exit;
  fSource.CaretXY := Point(1, iLine);
  fSource.SetFocus;
end;

procedure TfTRComp.DiagnosticDoubleClick(Sender: TObject);
var
  sLine: string;
  iOpen, iComma, iClose, iLine: Integer;
begin
  if fDiagnostics.CaretPos.Y >= fDiagnostics.Lines.Count then
    Exit;
  sLine := fDiagnostics.Lines[fDiagnostics.CaretPos.Y];
  iOpen := Pos('(', sLine);
  iComma := Pos(',', sLine);
  iClose := Pos(')', sLine);
  if (iOpen > 0) and (iComma > iOpen) then
    iLine := StrToIntDef(Copy(sLine, iOpen + 1, iComma - iOpen - 1), 0)
  else if (iOpen > 0) and (iClose > iOpen) then
    iLine := StrToIntDef(Copy(sLine, iOpen + 1, iClose - iOpen - 1), 0)
  else
    iLine := 0;
  if (iLine > 0) and (iLine <= fSource.Lines.Count) then begin
    fSource.CaretXY := Point(1, iLine);
    fSource.SetFocus;
  end;
end;

procedure TfTRComp.ParameterGridSelectEditor(Sender: TObject; ACol,
  ARow: Longint; var Editor: TWinControl);
begin
  if (ACol <> 2) or (ARow = 0) then
    Editor := nil;
end;

procedure TfTRComp.ReportRunInputError(const sMessage: string);
begin
  fStatus.Caption := 'Routine not run';
  fDiagnostics.Lines.Text := sMessage;
end;

procedure TfTRComp.DoContext(Sender: TObject);
begin
  EditTRCompContext(fContext, fDarkMode);
end;

procedure TfTRComp.DoRun(Sender: TObject);
var
  Parameters: TTRoutineParameters;
  aParams: array of Variant;
  sRoutine, sDeclaration, sReturnType, sSource, sName, sReturnValue,
  sDiagnostics, sTypeName, sValue: string;
  Dialog: TForm;
  Grid: TStringGrid;
  Button: TButton;
  i, iRow: Integer;
  iInteger: Int64;
  dNumber: Double;
  CurrencyValue: Currency;
  bBoolean, bMainOnly: Boolean;
begin
  sRoutine := GetSelectedRoutine;
  if sRoutine = '' then begin
    MessageDlg('Select a procedure or function in the list first.',
      mtInformation, [mbOk], 0);
    Exit;
  end;
  sSource := fSource.Text;
  bMainOnly := sRoutine = '[Main program]';
  if bMainOnly then begin
    sDeclaration := 'Main program block';
    sReturnType := '';
    SetLength(Parameters, 0);
  end
  else if not GetRoutineDeclaration(sSource, sRoutine, sDeclaration, Parameters,
    sReturnType) then begin
    MessageDlg('Could not read the declaration for ' + sRoutine + '.',
      mtError, [mbOk], 0);
    Exit;
  end;
  for i := 0 to High(Parameters) do
    if not IsSupportedTRCompValueType(Parameters[i].DataType) then begin
      ReportRunInputError('Unsupported parameter type "' +
        Parameters[i].DataType + '" for parameter "' + Parameters[i].Name +
        '" in "' + sRoutine + '".');
      Exit;
    end;
  if (sReturnType <> '') and
     not IsSupportedTRCompValueType(sReturnType) then begin
    ReportRunInputError('Unsupported function result type "' +
      sReturnType + '" in "' + sRoutine + '".');
    Exit;
  end;
  if not EditTRCompContext(fContext, fDarkMode) then
    Exit;

  SetLength(aParams, Length(Parameters));
  if Length(Parameters) > 0 then begin
    Dialog := TForm.Create(Self);
    try
      Dialog.Caption := 'Parameters - ' + sRoutine;
      Dialog.Width := 520;
      Dialog.Height := Min(150 + Length(Parameters) * 34, 600);
      Dialog.Position := poScreenCenter;
      Grid := TStringGrid.Create(Dialog);
      Grid.Parent := Dialog;
      Grid.Align := alClient;
      Grid.FixedRows := 1;
      Grid.FixedCols := 0;
      Grid.ColCount := 3;
      Grid.RowCount := Length(Parameters) + 1;
      Grid.Options := Grid.Options + [goEditing, goAlwaysShowEditor];
      Grid.OnSelectEditor := ParameterGridSelectEditor;
      Grid.Cells[0, 0] := 'Parameter';
      Grid.Cells[1, 0] := 'Type';
      Grid.Cells[2, 0] := 'Value';
      Grid.ColWidths[0] := 160;
      Grid.ColWidths[1] := 120;
      Grid.ColWidths[2] := 180;
      for i := 0 to High(Parameters) do begin
        Grid.Cells[0, i + 1] := Parameters[i].Name;
        Grid.Cells[1, i + 1] := Parameters[i].DataType;
        Grid.Cells[2, i + 1] := ParameterDefault(Parameters[i].DataType);
      end;
      Button := TButton.Create(Dialog);
      Button.Parent := Dialog;
      Button.Align := alBottom;
      Button.Height := 36;
      Button.Caption := 'Run routine';
      Button.Default := True;
      Button.ModalResult := mrOk;
      ApplyTRCompTheme(Dialog, fDarkMode);
      if Dialog.ShowModal <> mrOk then
        Exit;
      for i := 0 to High(Parameters) do begin
        iRow := i + 1;
        sTypeName := LowerCase(Parameters[i].DataType);
        sValue := Trim(Grid.Cells[2, iRow]);
        if (sTypeName = 'string') or (sTypeName = 'ansistring') or
           (sTypeName = 'widestring') or (sTypeName = 'unicodestring') or
           (sTypeName = 'nativestring') or (sTypeName = 'anystring') then
          aParams[i] := Grid.Cells[2, iRow]
        else if (sTypeName = 'boolean') or (sTypeName = 'longbool') or
          (sTypeName = 'wordbool') or (sTypeName = 'bytebool') then begin
          if not TryStrToBool(sValue, bBoolean) then begin
            ReportRunInputError('Enter True or False for parameter ' +
              Parameters[i].Name + '.');
            Exit;
          end;
          aParams[i] := bBoolean;
        end
        else if sTypeName = 'currency' then begin
          if not TryStrToCurr(sValue, CurrencyValue) then begin
            ReportRunInputError('Enter a value within the range of ' +
              Parameters[i].DataType + ' for parameter ' +
              Parameters[i].Name + '.');
            Exit;
          end;
          aParams[i] := CurrencyValue;
        end
        else if (sTypeName = 'double') or (sTypeName = 'single') or
          (sTypeName = 'real') or (sTypeName = 'extended') then begin
          if not TryStrToFloat(sValue, dNumber) then begin
            ReportRunInputError('Enter a number for parameter ' +
              Parameters[i].Name + '.');
            Exit;
          end;
          if IsNan(dNumber) or IsInfinite(dNumber) or
            ((sTypeName = 'single') and (Abs(dNumber) > MaxSingle)) then begin
            ReportRunInputError('Enter a finite value within the range of ' +
              Parameters[i].DataType + ' for parameter ' +
              Parameters[i].Name + '.');
            Exit;
          end;
          aParams[i] := dNumber;
        end
        else begin
          if not TryStrToInt64(sValue, iInteger) then begin
            ReportRunInputError('Enter an integer value for parameter ' +
              Parameters[i].Name + '.');
            Exit;
          end;
          if not IsIntegerValueInRange(sTypeName, iInteger) then begin
            ReportRunInputError('Enter a value within the range of ' +
              Parameters[i].DataType + ' for parameter ' +
              Parameters[i].Name + '.');
            Exit;
          end;
          aParams[i] := iInteger;
        end;
      end;
    finally
      Dialog.Free;
    end;
  end;

  if fCurrentFile = '' then
    sName := IncludeTrailingPathDelimiter(GetCurrentDir) + 'Untitled.trp'
  else
    sName := fCurrentFile;
  try
    if RunTRCompTestRoutine(sName, sSource, sRoutine, fContext, aParams,
      sReturnValue, sDiagnostics, DebugSourceLine, DebugIdle, fCompilerMode,
      ShowScriptDialog, bMainOnly, Sender <> fHistoricalRunMenuItem) then begin
      sDiagnostics := 'Routine: ' + sRoutine + LineEnding +
        'Declaration: ' + sDeclaration + LineEnding +
        'Context message: ' + Trim(fContext.Message) + LineEnding +
        'Return value: ' + sReturnValue + LineEnding +
        sDiagnostics;
      for i := 0 to High(Parameters) do
        sDiagnostics := sDiagnostics + Parameters[i].Name + ' = ' +
          TRCompValueToStr(aParams[i]) + LineEnding;
      fStatus.Caption := 'Routine completed';
    end
    else
      fStatus.Caption := 'Routine failed';
    AppendRuntimeLog(sDiagnostics);
    fDiagnostics.Lines.Text := sDiagnostics;
  except
    on E: Exception do begin
      fDiagnostics.Lines.Text := E.ClassName + ': ' + E.Message;
      fStatus.Caption := 'Routine failed';
    end;
  end;
end;

procedure TfTRComp.DoApiHelp(Sender: TObject);
var
  Node: TTreeNode;
  sTopic, sIdentifier: string;
begin
  sTopic := '';
  Node := fApiTree.Selected;
  if fApiTree.Focused and (Node <> nil) then begin
    if Node.Parent = nil then
      sTopic := 'tp_api.htm'
    else
      sTopic := ApiHelpTopic(Node.Text);
  end
  else if fSource.Focused then begin
    sIdentifier := GetCurrentIdentifier;
    EnsureApiSignatures;
    if (sIdentifier <> '') and
      (fApiSignatures.IndexOfName(UpperCase(sIdentifier)) >= 0) then
      sTopic := ApiHelpTopic(sIdentifier);
  end;
  OpenHelpTopic(sTopic);
end;

function TfTRComp.ApiHelpTopic(const Identifier: string): string;
var
  Node: TTreeNode;
begin
  Result := 'tp_api.htm';
  if SameText(Identifier, 'HCount') or SameText(Identifier, 'HGet') then begin
    Result := 'api_history.htm';
    Exit;
  end;
  if SameText(Identifier, 'A09Vulnerability') then
    Exit;
  Node := fApiTree.Items.GetFirstNode;
  while Node <> nil do begin
    if (Node.Parent <> nil) and SameText(Node.Text, Identifier) then begin
      Result := 'api_' + LowerCase(Node.Text) + '.htm';
      Exit;
    end;
    Node := Node.GetNext;
  end;
end;

procedure TfTRComp.OpenHelpTopic(const ATopic: string);
var
  sHelpFile, sHelpTarget: string;
begin
  sHelpFile := IncludeTrailingPathDelimiter(ExtractFilePath(Application.ExeName)) +
    'Doc' + PathDelim + 'TurboRisk.chm';
  sHelpTarget := sHelpFile;
  if ATopic <> '' then
    sHelpTarget := 'mk:@MSITStore:' + sHelpFile + '::/' + ATopic;
  OpenHelpTarget(sHelpTarget, sHelpFile);
end;

procedure TfTRComp.DoUserGuide(Sender: TObject);
begin
  OpenHelpTopic('tp_trcomp.htm');
end;

procedure TfTRComp.DoTRPGuide(Sender: TObject);
begin
  OpenHelpTopic('tp_api.htm');
end;

function TfTRComp.ShowScriptDialog(const Msg, Buttons: string): Integer;
var
  Dialog: TfUDialog;
begin
  Dialog := TfUDialog.Create(Self);
  try
    Dialog.Caption := arPlayer[iTurn].Name;
    Dialog.sMsg := Msg;
    Dialog.sButtons := Buttons;
    ApplyTRCompTheme(Dialog, fDarkMode);
    Dialog.ShowModal;
    Result := Dialog.iDlgResult;
  finally
    Dialog.Free;
  end;
end;

procedure TfTRComp.ApiTreeShowHint(Sender: TObject; HintInfo: PHintInfo);
var
  Node: TTreeNode;
  Signature, Description: string;
begin
  HintInfo^.HintStr := '';
  Node := fApiTree.GetNodeAt(HintInfo^.CursorPos.X, HintInfo^.CursorPos.Y);
  if (Node = nil) or (Node.Parent = nil) then
    Exit;
  HintInfo^.CursorRect := Node.DisplayRect(False);
  EnsureApiSignatures;
  Signature := fApiSignatures.Values[UpperCase(Node.Text)];
  Description := TRCompApiDescription(Node.Text);
  if Signature = '' then
    Signature := Node.Text;
  HintInfo^.HintStr := Signature;
  if Description <> '' then
    HintInfo^.HintStr := HintInfo^.HintStr + LineEnding + Description;
end;

procedure TfTRComp.OpenHelpTarget(const ATarget, AHelpFile: string);
begin
  if not FileExists(AHelpFile) then begin
      MessageDlg('Doc\TurboRisk.chm was not found beside TRComp.',
        mtError, [mbOk], 0);
      Exit;
  end;
  if not OpenDocument(ATarget) then
    MessageDlg('Could not open the TurboRisk help file.', mtError, [mbOk], 0);
end;

procedure TfTRComp.ApiTreeKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_F1 then begin
    DoApiHelp(Sender);
    Key := 0;
  end;
end;

procedure TfTRComp.DoAppExit(Sender: TObject);
begin
  Close;
end;

procedure TfTRComp.DoUndo(Sender: TObject);
begin
  fSource.Undo;
end;

procedure TfTRComp.DoRedo(Sender: TObject);
begin
  fSource.Redo;
end;

procedure TfTRComp.DoCut(Sender: TObject);
begin
  fSource.CutToClipboard;
end;

procedure TfTRComp.DoCopy(Sender: TObject);
begin
  fSource.CopyToClipboard;
end;

procedure TfTRComp.DoPaste(Sender: TObject);
begin
  fSource.PasteFromClipboard;
end;

procedure TfTRComp.DoSelectAll(Sender: TObject);
begin
  fSource.SelectAll;
end;

procedure TfTRComp.DoDeleteWord(Sender: TObject);
begin
  fSource.ExecuteCommand(ecDeleteWord, '', nil);
end;

procedure TfTRComp.DoDeleteLine(Sender: TObject);
begin
  fSource.ExecuteCommand(ecDeleteLine, '', nil);
end;

procedure TfTRComp.DoSetSelectionMode(Sender: TObject);
begin
  fSource.DefaultSelectionMode :=
    TSynSelectionMode(TMenuItem(Sender).Tag);
  UpdateMenuState;
end;

procedure TfTRComp.DoIndent(Sender: TObject);
begin
  fSource.ExecuteCommand(ecBlockIndent, '', nil);
end;

procedure TfTRComp.DoUnindent(Sender: TObject);
begin
  fSource.ExecuteCommand(ecBlockUnindent, '', nil);
end;

procedure UpdatePascalCommentState(const Line: string; var CommentEnd: Char);
var
  I: Integer;
begin
  I := 1;
  while I <= Length(Line) do begin
    if CommentEnd = '}' then begin
      if Line[I] = '}' then
        CommentEnd := #0;
    end else if CommentEnd = ')' then begin
      if (Line[I] = '*') and (I < Length(Line)) and (Line[I + 1] = ')') then begin
        CommentEnd := #0;
        Inc(I);
      end;
    end else if Line[I] = '''' then begin
      Inc(I);
      while I <= Length(Line) do begin
        if Line[I] = '''' then begin
          if (I < Length(Line)) and (Line[I + 1] = '''') then
            Inc(I, 2)
          else
            Break;
        end else
          Inc(I);
      end;
    end else if Line[I] = '{' then
      CommentEnd := '}'
    else if (Line[I] = '(') and (I < Length(Line)) and (Line[I + 1] = '*') then begin
      CommentEnd := ')';
      Inc(I);
    end else if (Line[I] = '/') and (I < Length(Line)) and
      (Line[I + 1] = '/') then
      Exit;
    Inc(I);
  end;
end;

procedure TfTRComp.DoFormatSource(Sender: TObject);
var
  CodeLines: TStringList;
  FormattedLines: TStringList;
  sLine, sCode, sToken, sFirstToken, sFormatted: string;
  I, J, iDepth, iIndent: Integer;
  CommentEnd: Char;
  bInsideComment: Boolean;
  OldCaret: TPoint;
begin
  CodeLines := TStringList.Create;
  FormattedLines := TStringList.Create;
  try
    CodeLines.Text := StripPascalComments(fSource.Text);
    iDepth := 0;
    CommentEnd := #0;
    for I := 0 to fSource.Lines.Count - 1 do begin
      bInsideComment := CommentEnd <> #0;
      UpdatePascalCommentState(fSource.Lines[I], CommentEnd);
      sLine := TrimLeft(fSource.Lines[I]);
      if I < CodeLines.Count then
        sCode := TrimLeft(CodeLines[I])
      else
        sCode := '';
      if bInsideComment then
        sLine := fSource.Lines[I];
      if sLine = '' then begin
        FormattedLines.Add('');
        Continue;
      end;
      sFirstToken := '';
      J := 1;
      while (J <= Length(sCode)) and IsPascalIdentifierChar(sCode[J]) do begin
        sFirstToken := sFirstToken + sCode[J];
        Inc(J);
      end;
      iIndent := iDepth;
      if (CompareText(sFirstToken, 'end') = 0) or
        (CompareText(sFirstToken, 'until') = 0) or
        (CompareText(sFirstToken, 'except') = 0) or
        (CompareText(sFirstToken, 'finally') = 0) then
        Dec(iIndent);
      if iIndent < 0 then
        iIndent := 0;
      if bInsideComment then
        FormattedLines.Add(sLine)
      else
        FormattedLines.Add(StringOfChar(' ', iIndent * fSource.TabWidth) +
          sLine);

      J := 1;
      while J <= Length(sCode) do begin
        if sCode[J] = '''' then begin
          Inc(J);
          while J <= Length(sCode) do begin
            if (sCode[J] = '''') and (J < Length(sCode)) and
              (sCode[J + 1] = '''') then
              Inc(J, 2)
            else if sCode[J] = '''' then begin
              Inc(J);
              Break;
            end else
              Inc(J);
          end;
        end else if IsPascalIdentifierChar(sCode[J]) then begin
          sToken := '';
          while (J <= Length(sCode)) and
            IsPascalIdentifierChar(sCode[J]) do begin
            sToken := sToken + sCode[J];
            Inc(J);
          end;
          if (CompareText(sToken, 'begin') = 0) or
            (CompareText(sToken, 'case') = 0) or
            (CompareText(sToken, 'class') = 0) or
            (CompareText(sToken, 'record') = 0) or
            (CompareText(sToken, 'repeat') = 0) or
            (CompareText(sToken, 'try') = 0) or
            (CompareText(sToken, 'asm') = 0) then
            Inc(iDepth)
          else if (CompareText(sToken, 'end') = 0) or
            (CompareText(sToken, 'until') = 0) then begin
            if iDepth > 0 then
              Dec(iDepth);
          end;
        end else
          Inc(J);
      end;
    end;
    if FormattedLines.Text <> fSource.Lines.Text then begin
      OldCaret := fSource.CaretXY;
      sFormatted := FormattedLines.Text;
      if (Length(sFormatted) >= Length(LineEnding)) and
        (Copy(sFormatted, Length(sFormatted) - Length(LineEnding) + 1,
          Length(LineEnding)) = LineEnding) then
        Delete(sFormatted, Length(sFormatted) - Length(LineEnding) + 1,
          Length(LineEnding));
      fSource.BeginUndoBlock;
      try
        fSource.SelectAll;
        fSource.SelText := sFormatted;
      finally
        fSource.EndUndoBlock;
      end;
      fSource.CaretXY := OldCaret;
    end;
  finally
    FormattedLines.Free;
    CodeLines.Free;
  end;
end;

procedure TfTRComp.DoSetBookmark(Sender: TObject);
var
  iBookmark: Integer;
begin
  iBookmark := TMenuItem(Sender).Tag;
  fSource.SetBookMark(iBookmark, fSource.CaretX, fSource.CaretY);
  UpdateMenuState;
end;

procedure TfTRComp.DoGoToBookmark(Sender: TObject);
begin
  fSource.GotoBookMark(TMenuItem(Sender).Tag);
  UpdateMenuState;
end;

procedure TfTRComp.DoClearBookmark(Sender: TObject);
begin
  fSource.ClearBookMark(TMenuItem(Sender).Tag);
  UpdateMenuState;
end;

procedure TfTRComp.SearchTextChanged(Sender: TObject);
begin
  UpdateMenuState;
end;

procedure TfTRComp.RoutineSelectionChanged(Sender: TObject);
begin
  UpdateMenuState;
end;

procedure TfTRComp.UpdateMenuState;
var
  iBookmark: Integer;
begin
  if fSource = nil then
    Exit;
  fUndoMenuItem.Enabled := fSource.CanUndo;
  fRedoMenuItem.Enabled := fSource.CanRedo;
  fCutMenuItem.Enabled := fSource.SelAvail and not fSource.ReadOnly;
  fCopyMenuItem.Enabled := fSource.SelAvail;
  fPasteMenuItem.Enabled := not fSource.ReadOnly;
  fSelectAllMenuItem.Enabled := fSource.Text <> '';
  fDeleteWordMenuItem.Enabled := (fSource.Text <> '') and not fSource.ReadOnly;
  fDeleteLineMenuItem.Enabled := (fSource.Text <> '') and not fSource.ReadOnly;
  fSaveMenuItem.Enabled := fModified or (fCurrentFile = '');
  fReopenMenuItem.Enabled := (fCurrentFile <> '') and
    FileExists(fCurrentFile);
  fFindNextMenuItem.Enabled := fFindEdit.Text <> '';
  fFindPreviousMenuItem.Enabled := fFindEdit.Text <> '';
  fCompileMenuItem.Enabled := Trim(fSource.Text) <> '';
  fRunMenuItem.Enabled := fRoutineList.ItemIndex >= 0;
  fHistoricalRunMenuItem.Enabled := fRunMenuItem.Enabled and
    (GetSelectedRoutine <> '[Main program]');
  fSaveButton.Enabled := fSaveMenuItem.Enabled;
  fUndoButton.Enabled := fUndoMenuItem.Enabled;
  fRedoButton.Enabled := fRedoMenuItem.Enabled;
  fCutButton.Enabled := fCutMenuItem.Enabled;
  fCopyButton.Enabled := fCopyMenuItem.Enabled;
  fPasteButton.Enabled := fPasteMenuItem.Enabled;
  fCompileButton.Enabled := fCompileMenuItem.Enabled;
  fRunButton.Enabled := fRunMenuItem.Enabled;
  for iBookmark := 0 to 9 do begin
    fGoToBookmarkItems[iBookmark].Enabled := fSource.IsBookmark(iBookmark);
    fClearBookmarkItems[iBookmark].Enabled := fSource.IsBookmark(iBookmark);
  end;
  for iBookmark := 0 to 2 do
    fSelectionModeItems[iBookmark].Checked :=
      Ord(fSource.DefaultSelectionMode) = iBookmark;
end;

procedure TfTRComp.DoPreferences(Sender: TObject);
var
  Dialog: TForm;
  PageControl: TPageControl;
  EditorTab, CompilerTab: TTabSheet;
  FontLabel, TabLabel, CompilerLabel, CompilerExplanation: TLabel;
  FontSizeEdit, TabWidthEdit: TEdit;
  LineNumbersCheck: TCheckBox;
  CompilerModeChoice: TComboBox;
  OkButton, CancelButton: TButton;
  iFontSize, iTabWidth: Integer;
begin
  Dialog := TForm.Create(Self);
  try
    Dialog.Name := 'TRCompPreferencesDialog';
    Dialog.Caption := 'Preferences';
    Dialog.BorderStyle := bsDialog;
    Dialog.Position := poScreenCenter;
    Dialog.ClientWidth := 341;
    Dialog.ClientHeight := 237;
    PageControl := TPageControl.Create(Dialog);
    PageControl.Parent := Dialog;
    PageControl.SetBounds(0, 0, 341, 191);
    EditorTab := TTabSheet.Create(PageControl);
    EditorTab.PageControl := PageControl;
    EditorTab.Caption := 'Editor';
    PageControl.ActivePage := EditorTab;
    FontLabel := TLabel.Create(Dialog);
    FontLabel.Parent := EditorTab;
    FontLabel.Caption := 'Font size';
    FontLabel.SetBounds(10, 10, 90, 20);
    FontSizeEdit := TEdit.Create(Dialog);
    FontSizeEdit.Name := 'TRCompPreferenceFontSize';
    FontSizeEdit.Parent := EditorTab;
    FontSizeEdit.SetBounds(10, 30, 66, 24);
    FontSizeEdit.Text := IntToStr(fSource.Font.Size);
    TabLabel := TLabel.Create(Dialog);
    TabLabel.Parent := EditorTab;
    TabLabel.Caption := 'Tab width';
    TabLabel.SetBounds(10, 65, 90, 20);
    TabWidthEdit := TEdit.Create(Dialog);
    TabWidthEdit.Name := 'TRCompPreferenceTabWidth';
    TabWidthEdit.Parent := EditorTab;
    TabWidthEdit.SetBounds(10, 85, 66, 24);
    TabWidthEdit.Text := IntToStr(fSource.TabWidth);
    LineNumbersCheck := TCheckBox.Create(Dialog);
    LineNumbersCheck.Name := 'TRCompPreferenceLineNumbers';
    LineNumbersCheck.Parent := EditorTab;
    LineNumbersCheck.Caption := 'Show line numbers';
    LineNumbersCheck.SetBounds(10, 120, 160, 22);
    LineNumbersCheck.Checked := fSource.Gutter.LineNumberPart(0).Visible;
    CompilerTab := TTabSheet.Create(PageControl);
    CompilerTab.PageControl := PageControl;
    CompilerTab.Caption := 'Compiler';
    CompilerLabel := TLabel.Create(Dialog);
    CompilerLabel.Parent := CompilerTab;
    CompilerLabel.Caption := 'Conditional directives';
    CompilerLabel.SetBounds(10, 10, 290, 20);
    CompilerModeChoice := TComboBox.Create(Dialog);
    CompilerModeChoice.Name := 'TRCompPreferenceCompilerMode';
    CompilerModeChoice.Parent := CompilerTab;
    CompilerModeChoice.Style := csDropDownList;
    CompilerModeChoice.SetBounds(10, 32, 300, 24);
    CompilerModeChoice.Items.Add('Game compatible (default)');
    CompilerModeChoice.Items.Add('Historical TRComp');
    CompilerModeChoice.ItemIndex := Ord(fCompilerMode);
    CompilerExplanation := TLabel.Create(Dialog);
    CompilerExplanation.Parent := CompilerTab;
    CompilerExplanation.AutoSize := False;
    CompilerExplanation.WordWrap := True;
    CompilerExplanation.Caption := 'Historical mode treats conditional ' +
      'directives as comments. The game may compile and run the same script differently.';
    CompilerExplanation.SetBounds(10, 70, 300, 70);
    OkButton := TButton.Create(Dialog);
    OkButton.Name := 'TRCompPreferenceOK';
    OkButton.Parent := Dialog;
    OkButton.SetBounds(85, 200, 81, 31);
    OkButton.Caption := 'OK';
    OkButton.Default := True;
    OkButton.ModalResult := mrOk;
    CancelButton := TButton.Create(Dialog);
    CancelButton.Name := 'TRCompPreferenceCancel';
    CancelButton.Parent := Dialog;
    CancelButton.SetBounds(180, 200, 76, 31);
    CancelButton.Caption := 'Cancel';
    CancelButton.Cancel := True;
    CancelButton.ModalResult := mrCancel;
    ApplyTRCompTheme(Dialog, fDarkMode);
    while Dialog.ShowModal = mrOk do begin
      if not TryStrToInt(Trim(FontSizeEdit.Text), iFontSize) or
        (iFontSize < 6) or (iFontSize > 48) then begin
        MessageDlg('Font size must be an integer from 6 to 48.',
          mtError, [mbOk], 0);
        Continue;
      end;
      if not TryStrToInt(Trim(TabWidthEdit.Text), iTabWidth) or
        (iTabWidth < 1) or (iTabWidth > 16) then begin
        MessageDlg('Tab width must be an integer from 1 to 16.',
          mtError, [mbOk], 0);
        Continue;
      end;
      fSource.Font.Size := iFontSize;
      fSource.TabWidth := iTabWidth;
      fSource.Gutter.LineNumberPart(0).Visible := LineNumbersCheck.Checked;
      fCompilerMode := TTRCompCompilerMode(CompilerModeChoice.ItemIndex);
      Break;
    end;
  finally
    Dialog.Free;
  end;
end;

procedure TfTRComp.DoShowLog(Sender: TObject);
begin
  fLogForm.Show;
  fLogForm.BringToFront;
end;

procedure TfTRComp.DoClearLog(Sender: TObject);
begin
  fLogMemo.Clear;
end;

procedure TfTRComp.LogWindowClose(Sender: TObject;
  var CloseAction: TCloseAction);
begin
  CloseAction := caHide;
end;

procedure TfTRComp.AppendRuntimeLog(const sRuntimeOutput: string);
var
  Lines: TStringList;
  iLine: Integer;
begin
  Lines := TStringList.Create;
  try
    Lines.Text := sRuntimeOutput;
    for iLine := 0 to Lines.Count - 1 do
      if Copy(Lines[iLine], 1, 5) = 'Log: ' then
        fLogMemo.Lines.Add(Copy(Lines[iLine], 6, MaxInt));
  finally
    Lines.Free;
  end;
end;

procedure TfTRComp.DoShowFind(Sender: TObject);
begin
  if (fFindEdit.Text = '') and fSource.SelAvail then begin
    fFindEdit.Text := fSource.SelText;
    UpdateMenuState;
  end;
  fSearchPanel.Visible := True;
  fSearchPanel.BringToFront;
  if Visible and HandleAllocated then
    fFindEdit.SetFocus;
  fFindEdit.SelectAll;
end;

procedure TfTRComp.DoShowReplace(Sender: TObject);
begin
  DoShowFind(Sender);
  if Visible and HandleAllocated then
    fReplaceEdit.SetFocus;
  fReplaceEdit.SelectAll;
end;

procedure TfTRComp.DoFindNext(Sender: TObject);
begin
  if fFindEdit.Text = '' then begin
    DoShowFind(Sender);
    Exit;
  end;
  RunSearch(False, False, False);
end;

procedure TfTRComp.DoFindPrevious(Sender: TObject);
begin
  if fFindEdit.Text = '' then begin
    DoShowFind(Sender);
    Exit;
  end;
  RunSearch(False, False, True);
end;

function TfTRComp.GetCurrentIdentifier: string;
var
  sLine: string;
  iStart, iEnd, i: Integer;
begin
  Result := '';
  if fSource.SelAvail then begin
    Result := Trim(fSource.SelText);
    if Result = '' then
      Exit;
    for i := 1 to Length(Result) do
      if not IsPascalIdentifierChar(Result[i]) then begin
        Result := '';
        Exit;
      end;
    if Result[1] in ['0'..'9'] then
      Result := '';
    Exit;
  end;
  if (fSource.CaretY < 1) or (fSource.CaretY > fSource.Lines.Count) then
    Exit;
  sLine := fSource.Lines[fSource.CaretY - 1];
  iStart := fSource.CaretX;
  if iStart > Length(sLine) then
    iStart := Length(sLine);
  if (iStart > 1) and (iStart <= Length(sLine)) and
    not IsPascalIdentifierChar(sLine[iStart]) and
    IsPascalIdentifierChar(sLine[iStart - 1]) then
    Dec(iStart);
  if (iStart < 1) or (iStart > Length(sLine)) or
    not IsPascalIdentifierChar(sLine[iStart]) then
    Exit;
  iEnd := iStart;
  while (iStart > 1) and IsPascalIdentifierChar(sLine[iStart - 1]) do
    Dec(iStart);
  while (iEnd < Length(sLine)) and IsPascalIdentifierChar(sLine[iEnd + 1]) do
    Inc(iEnd);
  Result := Copy(sLine, iStart, iEnd - iStart + 1);
  if Result[1] in ['0'..'9'] then
    Result := '';
end;

procedure TfTRComp.DoGoToDefinition(Sender: TObject);
var
  Lines: TStringList;
  Identifier, sLine: string;
  i, iStart, iName, iLength: Integer;
begin
  Identifier := GetCurrentIdentifier;
  if Identifier = '' then begin
    fStatus.Caption := 'No script symbol at caret';
    Exit;
  end;
  Lines := TStringList.Create;
  try
    Lines.Text := StripPascalComments(fSource.Text);
    for i := 0 to Lines.Count - 1 do begin
      sLine := Lines[i];
      iStart := Length(sLine) - Length(TrimLeft(sLine)) + 1;
      if CompareText(Copy(sLine, iStart, 10), 'procedure ') = 0 then begin
        iName := iStart + 10;
        iLength := 0;
      end
      else if CompareText(Copy(sLine, iStart, 9), 'function ') = 0 then begin
        iName := iStart + 9;
        iLength := 0;
      end
      else
        Continue;
      while (iName + iLength <= Length(sLine)) and
        IsPascalIdentifierChar(sLine[iName + iLength]) do
        Inc(iLength);
      if CompareText(Copy(sLine, iName, iLength), Identifier) = 0 then begin
        fSource.CaretXY := Point(iName, i + 1);
        fSource.SetFocus;
        fStatus.Caption := 'Definition found: ' + Identifier;
        Exit;
      end;
    end;
  finally
    Lines.Free;
  end;
  fStatus.Caption := 'Definition not found: ' + Identifier;
end;

procedure TfTRComp.DoToggleBreakpoint(Sender: TObject);
var
  Line: string;
  Index: Integer;
begin
  Line := IntToStr(fSource.CaretY);
  Index := fBreakpointLines.IndexOf(Line);
  if Index >= 0 then begin
    fBreakpointLines.Delete(Index);
    fStatus.Caption := 'Breakpoint removed from line ' + Line;
  end
  else begin
    fBreakpointLines.Add(Line);
    fStatus.Caption := 'Breakpoint added at line ' + Line;
  end;
  fSource.Invalidate;
end;

procedure TfTRComp.DoFindReferences(Sender: TObject);
var
  Lines, References: TStringList;
  Identifier, sLine, sToken: string;
  i, iCol, iStart, iEnd, iCount: Integer;
begin
  Identifier := GetCurrentIdentifier;
  if Identifier = '' then begin
    fStatus.Caption := 'No script symbol at caret';
    Exit;
  end;
  Lines := TStringList.Create;
  References := TStringList.Create;
  try
    Lines.Text := StripPascalComments(fSource.Text);
    for i := 0 to Lines.Count - 1 do begin
      sLine := Lines[i];
      iCol := 1;
      while iCol <= Length(sLine) do begin
        if sLine[iCol] = '''' then begin
          Inc(iCol);
          while iCol <= Length(sLine) do begin
            if (sLine[iCol] = '''') and (iCol < Length(sLine)) and
              (sLine[iCol + 1] = '''') then
              Inc(iCol, 2)
            else if sLine[iCol] = '''' then begin
              Inc(iCol);
              Break;
            end
            else
              Inc(iCol);
          end;
        end
        else if IsPascalIdentifierChar(sLine[iCol]) then begin
          iStart := iCol;
          while (iCol <= Length(sLine)) and
            IsPascalIdentifierChar(sLine[iCol]) do
            Inc(iCol);
          iEnd := iCol - 1;
          sToken := Copy(sLine, iStart, iEnd - iStart + 1);
          if CompareText(sToken, Identifier) = 0 then
            References.Add(Format('Source(%d,%d): %s',
              [i + 1, iStart, sToken]));
        end
        else
          Inc(iCol);
      end;
    end;
    iCount := References.Count;
    fDiagnostics.Lines.BeginUpdate;
    try
      fDiagnostics.Clear;
      if iCount = 0 then
        fDiagnostics.Lines.Add('No references found for ' + Identifier)
      else begin
        fDiagnostics.Lines.Add(Format('%d reference(s) for %s:',
          [iCount, Identifier]));
        fDiagnostics.Lines.AddStrings(References);
      end;
    finally
      fDiagnostics.Lines.EndUpdate;
    end;
    if iCount = 0 then
      fStatus.Caption := 'No references found'
    else
      fStatus.Caption := Format('Found %d reference(s)', [iCount]);
  finally
    References.Free;
    Lines.Free;
  end;
end;

procedure TfTRComp.DoReplace(Sender: TObject);
begin
  if fFindEdit.Text = '' then begin
    DoShowReplace(Sender);
    Exit;
  end;
  RunSearch(True, False, False);
end;

procedure TfTRComp.DoReplaceAll(Sender: TObject);
begin
  if fFindEdit.Text = '' then begin
    DoShowReplace(Sender);
    Exit;
  end;
  RunSearch(False, True, False);
end;

procedure TfTRComp.DoHideFind(Sender: TObject);
begin
  fSearchPanel.Visible := False;
  if Visible and HandleAllocated then
    fSource.SetFocus;
end;

procedure TfTRComp.RememberSearchText(Combo: TComboBox;
  const SearchText: string);
var
  I: Integer;
begin
  for I := Combo.Items.Count - 1 downto 0 do
    if Combo.Items[I] = SearchText then
      Combo.Items.Delete(I);
  Combo.Items.Insert(0, SearchText);
  Combo.Text := SearchText;
end;

procedure TfTRComp.RunSearch(bReplace, bReplaceAll, bBackward: Boolean);
var
  SearchOptions: TSynSearchOptions;
  SearchText, ReplacementText: string;
  iMatches: Integer;
  PreviousReplaceHandler: TReplaceTextEvent;
  bSelectionOnly, bSearchOnly, bContinueSelection: Boolean;
begin
  SearchText := fFindEdit.Text;
  ReplacementText := fReplaceEdit.Text;
  if SearchText = '' then begin
    fSearchStatus.Caption := 'Enter text to search for.';
    fStatus.Caption := 'Search text required';
    Exit;
  end;

  SearchOptions := [];
  if fMatchCase.Checked then Include(SearchOptions, ssoMatchCase);
  if fWholeWord.Checked then Include(SearchOptions, ssoWholeWord);
  if fSearchRegEx.Checked then Include(SearchOptions, ssoRegExpr);
  bSelectionOnly := fSearchSelectionOnly.Checked;
  bSearchOnly := not bReplace and not bReplaceAll;
  bBackward := bBackward or fSearchBackwards.Checked;
  if bSelectionOnly then begin
    if bSearchOnly then begin
      bContinueSelection := fSearchSelectionScopeValid and
        fSearchSelectionHasMatch and (fSearchSelectionText = SearchText) and
        (fSearchSelectionBackwards = bBackward) and fSource.SelAvail and
        (fSource.BlockBegin.X = fSearchSelectionMatchStart.X) and
        (fSource.BlockBegin.Y = fSearchSelectionMatchStart.Y) and
        (fSource.BlockEnd.X = fSearchSelectionMatchEnd.X) and
        (fSource.BlockEnd.Y = fSearchSelectionMatchEnd.Y);
      if bContinueSelection then begin
        if not PointBefore(fSearchSelectionStart, fSearchSelectionEnd) then begin
          fSearchStatus.Caption := 'No match found.';
          fStatus.Caption := 'Text not found';
          Exit;
        end;
        fSource.BlockBegin := fSearchSelectionStart;
        fSource.BlockEnd := fSearchSelectionEnd;
      end else begin
        if not fSource.SelAvail then begin
          fSearchStatus.Caption := 'Select source text before searching within the selection.';
          fStatus.Caption := 'Select text first';
          Exit;
        end;
        fSearchSelectionScopeValid := True;
        fSearchSelectionHasMatch := False;
        fSearchSelectionText := SearchText;
        fSearchSelectionBackwards := bBackward;
        fSearchSelectionStart := fSource.BlockBegin;
        fSearchSelectionEnd := fSource.BlockEnd;
        fSearchSelectionOriginalStart := fSearchSelectionStart;
        fSearchSelectionOriginalEnd := fSearchSelectionEnd;
      end;
    end else begin
      if not fSource.SelAvail then begin
        fSearchStatus.Caption := 'Select source text before searching within the selection.';
        fStatus.Caption := 'Select text first';
        Exit;
      end;
      if bReplaceAll and fSearchSelectionScopeValid and
        fSearchSelectionHasMatch and
        (fSource.BlockBegin.X = fSearchSelectionMatchStart.X) and
        (fSource.BlockBegin.Y = fSearchSelectionMatchStart.Y) and
        (fSource.BlockEnd.X = fSearchSelectionMatchEnd.X) and
        (fSource.BlockEnd.Y = fSearchSelectionMatchEnd.Y) then begin
        fSource.BlockBegin := fSearchSelectionOriginalStart;
        fSource.BlockEnd := fSearchSelectionOriginalEnd;
      end else
        fSearchSelectionScopeValid := False;
    end;
    Include(SearchOptions, ssoSelectedOnly);
  end else
    fSearchSelectionScopeValid := False;
  if bBackward then Include(SearchOptions, ssoBackwards);
  RememberSearchText(fFindEdit, SearchText);
  if (bReplace or bReplaceAll) and (ReplacementText <> '') then
    RememberSearchText(fReplaceEdit, ReplacementText);

  if bReplace then begin
    Include(SearchOptions, ssoReplace);
    Include(SearchOptions, ssoPrompt);
    if not bSelectionOnly and fSource.SelAvail then
      fSource.CaretXY := fSource.BlockBegin;
  end else if bReplaceAll then begin
    Include(SearchOptions, ssoReplaceAll);
    Include(SearchOptions, ssoPrompt);
    if not bSelectionOnly then
      Include(SearchOptions, ssoEntireScope);
  end else if not bSelectionOnly then
    Include(SearchOptions, ssoFindContinue);

  PreviousReplaceHandler := fSource.OnReplaceText;
  if bReplace or bReplaceAll then
    fSource.OnReplaceText := ConfirmReplaceText;
  try
    try
      iMatches := fSource.SearchReplace(SearchText, ReplacementText,
        SearchOptions);
      if bSelectionOnly and bSearchOnly and (iMatches > 0) then begin
        fSearchSelectionMatchStart := fSource.BlockBegin;
        fSearchSelectionMatchEnd := fSource.BlockEnd;
        fSearchSelectionHasMatch := True;
        if bBackward then
          fSearchSelectionEnd := fSearchSelectionMatchStart
        else
          fSearchSelectionStart := fSearchSelectionMatchEnd;
      end;
      if (iMatches = 0) and not bReplace and not bReplaceAll and
         not bSelectionOnly then begin
        if ssoBackwards in SearchOptions then
          fSource.CaretXY := Point(Length(fSource.Lines[
            fSource.Lines.Count - 1]) + 1, fSource.Lines.Count)
        else
          fSource.CaretXY := Point(1, 1);
        Exclude(SearchOptions, ssoFindContinue);
        iMatches := fSource.SearchReplace(SearchText, ReplacementText,
          SearchOptions);
      end;
    except
      on E: ERegExpr do begin
        fSearchStatus.Caption := 'Search failed: ' + E.Message;
        fStatus.Caption := 'Search failed';
        Exit;
      end;
    end;
  finally
    fSource.OnReplaceText := PreviousReplaceHandler;
  end;

  if iMatches = 0 then begin
    fSearchStatus.Caption := 'No match found.';
    fStatus.Caption := 'Text not found';
  end else if bReplace or bReplaceAll then begin
    fSearchStatus.Caption := Format('Replacement checked for %d match(es).',
      [iMatches]);
    fStatus.Caption := 'Replacement complete';
  end else begin
    fSearchStatus.Caption := 'Match found.';
    fStatus.Caption := 'Text found';
  end;
end;

procedure TfTRComp.ConfirmReplaceText(Sender: TObject;
  const ASearch, AReplace: string; Line, Column: Integer;
  var ReplaceAction: TSynReplaceAction);
begin
  case MessageDlg(Format('Replace the match at line %d, column %d?',
    [Line, Column]), mtConfirmation, [mbYes, mbNo, mbCancel], 0) of
    mrYes: ReplaceAction := raReplace;
    mrNo: ReplaceAction := raSkip;
    else ReplaceAction := raCancel;
  end;
end;

procedure TfTRComp.DoFoldAll(Sender: TObject);
begin
  TSynEditFoldedView(fSource.TextViewsManager.
    SynTextViewByClass[TSynEditFoldedView]).FoldAll;
end;

procedure TfTRComp.DoUnfoldAll(Sender: TObject);
begin
  TSynEditFoldedView(fSource.TextViewsManager.
    SynTextViewByClass[TSynEditFoldedView]).UnfoldAll;
end;

procedure TfTRComp.DoToggleDarkMode(Sender: TObject);
begin
  fDarkMode := not fDarkMode;
  fDarkModeItem.Checked := fDarkMode;
  ApplyTRCompTheme(Self, fDarkMode);
  ApplyTRCompEditorTheme(fSource, fPascalHighlighter, fDarkMode);
  ApplyTRCompTheme(fLogForm, fDarkMode);
end;

procedure TfTRComp.UpdateCaption;
var
  sFileName: string;
begin
  if fCurrentFile = '' then
    sFileName := 'Untitled.trp'
  else
    sFileName := ExtractFileName(fCurrentFile);
  if fModified then
    sFileName := sFileName + '*';
  Caption := sFileName + ' - TRComp';
  if fCurrentDocument <> nil then begin
    fCurrentDocument.FileName := fCurrentFile;
    fCurrentDocument.Modified := fModified;
    fCurrentDocument.Tab.Caption := sFileName;
  end;
end;

function TfTRComp.FindDocument(Tab: TTabSheet): TTRCompDocument;
var
  I: Integer;
begin
  Result := nil;
  for I := 0 to fDocuments.Count - 1 do
    if TTRCompDocument(fDocuments[I]).Tab = Tab then begin
      Result := TTRCompDocument(fDocuments[I]);
      Exit;
    end;
end;

procedure TfTRComp.CreateEditorDocument;
var
  Document: TTRCompDocument;
begin
  Document := TTRCompDocument.Create;
  Document.Tab := TTabSheet.Create(fEditorPages);
  Document.Buffer := TSynEdit.Create(nil);
  Document.Breakpoints := TStringList.Create;
  Document.Tab.Caption := 'Untitled.trp';
  Document.FileName := '';
  Document.DiskText := '';
  Document.Modified := False;
  Document.Caret := Point(1, 1);
  Document.SelectionBegin := Point(1, 1);
  Document.SelectionEnd := Point(1, 1);
  fDocuments.Add(Document);
  fSwitchingDocument := True;
  try
    Document.Tab.PageControl := fEditorPages;
    fEditorPages.ActivePage := Document.Tab;
  finally
    fSwitchingDocument := False;
  end;
  if fSource = nil then begin
    fCurrentDocument := Document;
    fCurrentFile := '';
    fModified := False;
  end else
    EditorPageChanged(fEditorPages);
end;

procedure TfTRComp.EditorPageChanged(Sender: TObject);
var
  Document: TTRCompDocument;
begin
  if fSwitchingDocument or (fEditorPages.ActivePage = nil) then
    Exit;
  Document := FindDocument(fEditorPages.ActivePage);
  if (Document = nil) or (Document = fCurrentDocument) then
    Exit;
  if fCurrentDocument <> nil then begin
    fCurrentDocument.FileName := fCurrentFile;
    fCurrentDocument.Modified := fModified;
    fCurrentDocument.Caret := fSource.CaretXY;
    fCurrentDocument.SelectionBegin := fSource.BlockBegin;
    fCurrentDocument.SelectionEnd := fSource.BlockEnd;
    fCurrentDocument.Breakpoints.Assign(fBreakpointLines);
  end;
  fSwitchingDocument := True;
  fLoading := True;
  try
    fSearchSelectionScopeValid := False;
    fSearchSelectionHasMatch := False;
    fCurrentDocument := Document;
    fCurrentFile := Document.FileName;
    fModified := Document.Modified;
    fSource.Parent := Document.Tab;
    fSource.ShareTextBufferFrom(Document.Buffer);
    fSource.CaretXY := Document.Caret;
    fSource.BlockBegin := Document.SelectionBegin;
    fSource.BlockEnd := Document.SelectionEnd;
    fDiagnostics.Clear;
    fCompileErrorLines.Clear;
    fBreakpointLines.Assign(Document.Breakpoints);
  finally
    fLoading := False;
    fSwitchingDocument := False;
  end;
  UpdateCaption;
  RefreshRoutineList;
  UpdateCursorStatus;
  UpdateMenuState;
end;

procedure TfTRComp.SelectEditorDocument(Document: TTRCompDocument);
begin
  fEditorPages.ActivePage := Document.Tab;
  EditorPageChanged(fEditorPages);
end;

procedure TfTRComp.SourceChanged(Sender: TObject);
begin
  fSearchSelectionScopeValid := False;
  if (fCompileErrorLines.Count > 0) or (fBreakpointLines.Count > 0) then begin
    fCompileErrorLines.Clear;
    fBreakpointLines.Clear;
    fSource.Invalidate;
  end;
  RefreshRoutineList;
  if not fLoading then begin
    fModified := True;
    UpdateCaption;
    fStatus.Caption := 'Modified';
  end;
  UpdateMenuState;
end;

procedure TfTRComp.SourceStatusChanged(Sender: TObject;
  Changes: TSynStatusChanges);
begin
  if (scCaretX in Changes) or (scCaretY in Changes) then
    UpdateCursorStatus;
  UpdateMenuState;
end;

procedure TfTRComp.UpdateCursorStatus;
begin
  fCursorStatus.Caption := Format('Ln %d, Col %d',
    [fSource.CaretY, fSource.CaretX]);
end;

function TfTRComp.ConfirmDiscardChanges: Boolean;
var
  Choice: Integer;
begin
  Result := True;
  if fModified then begin
    Choice := MessageDlg('Save changes to this TRP file before closing?',
      mtConfirmation, [mbYes, mbNo, mbCancel], 0);
    Result := Choice <> mrCancel;
    if Result and (Choice = mrYes) then
      Result := SaveCurrentFile;
  end;
end;

function TfTRComp.SaveCurrentFile: Boolean;
var
  FileName: string;
begin
  FileName := fCurrentFile;
  if FileName = '' then begin
    fSaveDialog.FileName := 'Untitled.trp';
    if not fSaveDialog.Execute then begin
      Result := False;
      Exit;
    end;
    FileName := fSaveDialog.FileName;
  end;
  Result := SaveFileAs(FileName);
end;

function TfTRComp.SaveFileAs(const FileName: string): Boolean;
var
  Lines: TStringList;
  bExternallyChanged: Boolean;
  I: Integer;
  Document: TTRCompDocument;
  TargetFile: string;
begin
  Result := False;
  TargetFile := ExpandFileName(FileName);
  for I := 0 to fDocuments.Count - 1 do begin
    Document := TTRCompDocument(fDocuments[I]);
    if (Document <> fCurrentDocument) and (Document.FileName <> '') and
      SameText(ExpandFileName(Document.FileName), TargetFile) then begin
      ReportFileAlreadyOpen(TargetFile);
      Exit;
    end;
  end;
  Lines := TStringList.Create;
  try
    try
      if (fCurrentDocument <> nil) and
        (fCurrentDocument.FileName <> '') and
        SameText(ExpandFileName(fCurrentDocument.FileName),
          TargetFile) then begin
        bExternallyChanged := not FileExists(TargetFile);
        if not bExternallyChanged then
          bExternallyChanged := ReadFileBytes(TargetFile) <>
            fCurrentDocument.DiskText;
        if bExternallyChanged and not ConfirmExternalFileChange(TargetFile) then
          Exit;
      end;

      Lines.Text := fSource.Text;
      Lines.SaveToFile(TargetFile);
      if fCurrentDocument <> nil then
        fCurrentDocument.DiskText := ReadFileBytes(TargetFile);
      fCurrentFile := TargetFile;
      fModified := False;
      UpdateCaption;
      fStatus.Caption := 'Saved';
      Result := True;
      UpdateMenuState;
    except
      on E: Exception do
        MessageDlg('Could not save ' + TargetFile + ':' + LineEnding +
          E.Message, mtError, [mbOk], 0);
    end;
  finally
    Lines.Free;
  end;
end;

procedure TfTRComp.ReportFileAlreadyOpen(const FileName: string);
begin
  MessageDlg('This TRP file is already open in another tab: ' +
    ExtractFileName(FileName) + '. Choose a different file.', mtWarning,
    [mbOK], 0);
end;

function TfTRComp.ConfirmExternalFileChange(
  const FileName: string): Boolean;
begin
  Result := MessageDlg('This TRP file changed outside TRComp: ' +
    ExtractFileName(FileName) + '. Overwrite the external changes?',
    mtWarning, [mbYes, mbNo], 0) = mrYes;
end;

function TfTRComp.ConfirmCloseDocument(const DocumentName: string): Integer;
begin
  Result := MessageDlg('Save changes to ' + DocumentName + ' before closing?',
    mtConfirmation, [mbYes, mbNo, mbCancel], 0);
end;

function TfTRComp.LoadTRPFile(const sFileName: string): Boolean;
var
  Lines: TStringList;
  DiskText: RawByteString;
begin
  Result := False;
  Lines := TStringList.Create;
  try
    try
      Lines.LoadFromFile(sFileName);
      DiskText := ReadFileBytes(sFileName);
      fLoading := True;
      try
        fSource.Lines.Assign(Lines);
      finally
        fLoading := False;
      end;
      RefreshRoutineList;
      fCurrentFile := ExpandFileName(sFileName);
      fModified := False;
      if fCurrentDocument <> nil then
        fCurrentDocument.DiskText := DiskText;
      fDiagnostics.Clear;
      fStatus.Caption := 'Opened';
      UpdateCaption;
      UpdateMenuState;
      Result := True;
    except
      on E: Exception do begin
        MessageDlg('Could not open ' + sFileName + ':' + LineEnding +
          E.Message, mtError, [mbOk], 0);
        UpdateMenuState;
      end;
    end;
  finally
    Lines.Free;
  end;
end;

procedure TfTRComp.DoOpen(Sender: TObject);
var
  I: Integer;
  FileName: string;
  Document, PreviousDocument: TTRCompDocument;
begin
  if not fOpenDialog.Execute then
    Exit;
  FileName := ExpandFileName(fOpenDialog.FileName);
  for I := 0 to fDocuments.Count - 1 do begin
    Document := TTRCompDocument(fDocuments[I]);
    if (Document.FileName <> '') and
      SameText(ExpandFileName(Document.FileName), FileName) then begin
      SelectEditorDocument(Document);
      Exit;
    end;
  end;
  PreviousDocument := fCurrentDocument;
  CreateEditorDocument;
  Document := fCurrentDocument;
  if not LoadTRPFile(FileName) then begin
    SelectEditorDocument(PreviousDocument);
    fDocuments.Remove(Document);
    Document.Tab.Free;
    Document.Free;
  end;
end;

function TfTRComp.TurboRiskExecutable: string;
begin
  Result := IncludeTrailingPathDelimiter(ExtractFilePath(Application.ExeName)) +
    'TurboRisk' + {$IFDEF WINDOWS}'.exe'{$ELSE}''{$ENDIF};
end;

function TfTRComp.SelectSavedGame(out FileName: string): Boolean;
var
  Dialog: TOpenDialog;
begin
  Dialog := TOpenDialog.Create(Self);
  try
    Dialog.Title := 'Open saved game in TurboRisk';
    Dialog.Filter := 'TurboRisk saved games (*.trg)|*.trg';
    Dialog.InitialDir := ExtractFilePath(TurboRiskExecutable);
    Dialog.Options := Dialog.Options + [ofFileMustExist];
    Result := Dialog.Execute;
    if Result then FileName := ExpandFileName(Dialog.FileName);
  finally
    Dialog.Free;
  end;
end;

procedure TfTRComp.DoOpenGameInTurboRisk(Sender: TObject);
var
  GameProcess: TProcess;
  GameExecutable, GameFileName: string;
begin
  GameExecutable := TurboRiskExecutable;
  if not FileExists(GameExecutable) then begin
    MessageDlg('TurboRisk not found', 'Place TurboRisk beside TRComp: ' +
      GameExecutable, mtError, [mbOK], 0);
    Exit;
  end;
  if not SelectSavedGame(GameFileName) then Exit;
  GameProcess := TProcess.Create(nil);
  try
    GameProcess.Executable := GameExecutable;
    GameProcess.CurrentDirectory := ExtractFilePath(GameExecutable);
    GameProcess.Parameters.Add('--restore');
    GameProcess.Parameters.Add(GameFileName);
    try
      GameProcess.Execute;
    except
      on E: Exception do
        MessageDlg('Unable to launch TurboRisk', E.Message, mtError, [mbOK], 0);
    end;
  finally
    GameProcess.Free;
  end;
end;

procedure TfTRComp.DoReopen(Sender: TObject);
begin
  if (fCurrentFile = '') or
    (fModified and not ConfirmDiscardChanges) then
    Exit;
  LoadTRPFile(fCurrentFile);
end;

procedure TfTRComp.DoNew(Sender: TObject);
const
  NewTRPTemplate =
    'program New;' + LineEnding + LineEnding +
    'procedure Assignment(var ToTerritory: integer);' + LineEnding +
    'begin' + LineEnding + 'end;' + LineEnding + LineEnding +
    'procedure Placement(var ToTerritory: integer);' + LineEnding +
    'begin' + LineEnding + 'end;' + LineEnding + LineEnding +
    'procedure Attack(var FromTerritory, ToTerritory: integer);' + LineEnding +
    'begin' + LineEnding + 'end;' + LineEnding + LineEnding +
    'procedure Occupation(FromTerritory, ToTerritory: integer; ' +
      'var Armies: integer);' + LineEnding +
    'begin' + LineEnding + 'end;' + LineEnding + LineEnding +
    'procedure Fortification(var FromTerritory, ToTerritory, Armies: integer);' +
      LineEnding +
    'begin' + LineEnding + 'end;' + LineEnding + LineEnding +
    'begin' + LineEnding + 'end.';
begin
  CreateEditorDocument;
  fLoading := True;
  try
    fSource.Lines.Text := NewTRPTemplate;
  finally
    fLoading := False;
  end;
  fSource.ClearUndo;
  fCurrentDocument.Modified := False;
  fModified := False;
  fDiagnostics.Clear;
  fStatus.Caption := 'New file';
  UpdateCaption;
  UpdateMenuState;
end;

procedure TfTRComp.DoSave(Sender: TObject);
begin
  SaveCurrentFile;
end;

procedure TfTRComp.DoSaveAs(Sender: TObject);
begin
  if fCurrentFile <> '' then
    fSaveDialog.FileName := fCurrentFile
  else
    fSaveDialog.FileName := 'Untitled.trp';
  if fSaveDialog.Execute then
    SaveFileAs(fSaveDialog.FileName);
end;

procedure TfTRComp.DoCompile(Sender: TObject);
var
  sName, sDiagnostics: string;
  bCompiled: Boolean;
begin
  if fCurrentFile = '' then
    sName := IncludeTrailingPathDelimiter(GetCurrentDir) + 'Untitled.trp'
  else
    sName := fCurrentFile;
  try
    bCompiled := ValidateTRPSource(sName, fSource.Text, sDiagnostics,
      fCompilerMode);
    fDiagnostics.Lines.Text := sDiagnostics;
    UpdateCompileDiagnosticLines(sDiagnostics);
    if bCompiled then
      fStatus.Caption := 'Compile succeeded'
    else
      fStatus.Caption := 'Compile failed';
  except
    on E: Exception do begin
      fDiagnostics.Lines.Text := E.ClassName + ': ' + E.Message;
      UpdateCompileDiagnosticLines('');
      fStatus.Caption := 'Compile failed';
    end;
  end;
end;

procedure TfTRComp.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
var
  IniFile: TIniFile;
  I, Choice: Integer;
  Document: TTRCompDocument;
  sDocumentName: string;
begin
  CanClose := True;
  for I := 0 to fDocuments.Count - 1 do begin
    Document := TTRCompDocument(fDocuments[I]);
    if not Document.Modified then
      Continue;
    SelectEditorDocument(Document);
    if Document.FileName = '' then
      sDocumentName := 'Untitled.trp'
    else
      sDocumentName := ExtractFileName(Document.FileName);
    Choice := ConfirmCloseDocument(sDocumentName);
    if Choice = mrCancel then begin
      CanClose := False;
      Exit;
    end;
    if (Choice = mrYes) and not SaveCurrentFile then begin
      CanClose := False;
      Exit;
    end;
  end;
  if CanClose then begin
    try
      IniFile := TIniFile.Create(ChangeFileExt(Application.ExeName, '.ini'));
      try
        IniFile.WriteInteger('Windows', 'MainWidth', Width);
        IniFile.WriteInteger('Windows', 'MainHeight', Height);
        IniFile.WriteInteger('Windows', 'APIWidth', fLeftPanel.Width);
        IniFile.WriteInteger('Windows', 'MsgHeight', fResultsPanel.Height);
        IniFile.WriteInteger('Edit', 'FontSize', fSource.Font.Size);
        IniFile.WriteInteger('Edit', 'TabWidth', fSource.TabWidth);
        IniFile.WriteBool('Compiler', 'HistoricalDirectives',
          fCompilerMode = tcmHistorical);
        IniFile.WriteBool('Appearance', 'DarkMode', fDarkMode);
        if fSource.Gutter.LineNumberPart(0).Visible then
          IniFile.WriteInteger('Edit', 'LineNumbers', 1)
        else
          IniFile.WriteInteger('Edit', 'LineNumbers', 0);
      finally
        IniFile.Free;
      end;
    except
      on E: Exception do
        MessageDlg('Could not save TRComp settings:' + LineEnding + E.Message,
          mtError, [mbOk], 0);
    end;
  end;
end;

initialization
  {$I TRCompToolbar.lrs}

end.
