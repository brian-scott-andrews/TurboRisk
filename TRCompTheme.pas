unit TRCompTheme;

{$MODE Delphi}

interface

uses Forms, IniFiles, SynEdit, SynHighlighterPas;

function ReadTRCompDarkMode(Ini: TCustomIniFile): Boolean;
procedure ApplyTRCompTheme(Form: TCustomForm; Dark: Boolean);
procedure ApplyTRCompEditorTheme(Editor: TSynEdit; Highlighter: TSynPasSyn;
  Dark: Boolean);

implementation

uses Classes, Controls, Graphics, StdCtrls, ExtCtrls, ComCtrls, Grids;

const
  DarkSurface = TColor($00302D2B);
  DarkInput = TColor($00211F1E);
  DarkText = TColor($00E7E4E1);
  DarkBorder = TColor($0056504D);
  DarkSelection = TColor($00805032);

type
  TThemeControl = class(TControl);
  TThemeGrid = class(TCustomGrid);

function ReadTRCompDarkMode(Ini: TCustomIniFile): Boolean;
begin
  Result := Ini.ReadBool('Appearance', 'DarkMode', True);
end;

procedure ApplyTRCompTheme(Form: TCustomForm; Dark: Boolean);
var
  I: Integer;
  Control: TControl;
  Surface, Input, Text, Border, Selection: TColor;
begin
  if Dark then begin
    Surface := DarkSurface;
    Input := DarkInput;
    Text := DarkText;
    Border := DarkBorder;
    Selection := DarkSelection;
  end
  else begin
    Surface := clBtnFace;
    Input := clWindow;
    Text := clWindowText;
    Border := clSilver;
    Selection := clHighlight;
  end;
  Form.Color := Surface;
  Form.Font.Color := Text;
  for I := 0 to Form.ComponentCount - 1 do begin
    if not (Form.Components[I] is TControl) then
      Continue;
    Control := TControl(Form.Components[I]);
    if (Control is TCustomButton) or (Control is TCustomComboBox) or
       (Control is TPageControl) then begin
      TThemeControl(Control).Font.Color := clWindowText;
      Continue;
    end;
    if Control is TImage then
      Continue;
    if Control is TSynEdit then
      Continue;
    TThemeControl(Control).Font.Color := Text;
    if Control is TCustomGrid then begin
      TThemeGrid(Control).Color := Input;
      TThemeGrid(Control).FixedColor := Surface;
      TThemeGrid(Control).GridLineColor := Border;
      TThemeGrid(Control).SelectedColor := Selection;
    end
    else if Control is TPanel then begin
      TPanel(Control).ParentBackground := not Dark;
      TPanel(Control).Color := Surface;
    end
    else if Control is TTreeView then begin
      TTreeView(Control).Color := Input;
      if Dark then
        TTreeView(Control).Options := TTreeView(Control).Options - [tvoThemedDraw]
      else
        TTreeView(Control).Options := TTreeView(Control).Options + [tvoThemedDraw];
    end
    else if (Control is TCustomEdit) or (Control is TCustomListBox) then
      TThemeControl(Control).Color := Input
    else if (Control is TSplitter) or
      (Control is TScrollBox) or (Control is TTabSheet) then
      TThemeControl(Control).Color := Surface;
  end;
end;

procedure ApplyTRCompEditorTheme(Editor: TSynEdit; Highlighter: TSynPasSyn;
  Dark: Boolean);
begin
  if Dark then begin
    Editor.Color := DarkInput;
    Editor.Font.Color := DarkText;
    Editor.Gutter.Color := DarkSurface;
    Editor.Gutter.LineNumberPart(0).MarkupInfo.Foreground := DarkText;
    Editor.Gutter.CodeFoldPart(0).MarkupInfo.Foreground := DarkText;
    Editor.RightEdgeColor := DarkBorder;
    Editor.SelectedColor.Background := DarkSelection;
    Editor.SelectedColor.Foreground := DarkText;
    Editor.LineHighlightColor.Background := DarkSurface;
    Editor.LineHighlightColor.Foreground := clNone;
    Highlighter.KeyAttri.Foreground := TColor($00F2B783);
    Highlighter.ModifierAttri.Foreground := TColor($00F2B783);
    Highlighter.CommentAttri.Foreground := TColor($0099B48C);
    Highlighter.StringAttri.Foreground := TColor($008ACBE8);
    Highlighter.NumberAttri.Foreground := TColor($00B0D5B5);
    Highlighter.DirectiveAttri.Foreground := TColor($0099B48C);
  end
  else begin
    Editor.Color := clWindow;
    Editor.Font.Color := clWindowText;
    Editor.Gutter.Color := clBtnFace;
    Editor.Gutter.LineNumberPart(0).MarkupInfo.Foreground := clNone;
    Editor.Gutter.CodeFoldPart(0).MarkupInfo.Foreground := clNone;
    Editor.RightEdgeColor := clSilver;
    Editor.SelectedColor.Background := clHighlight;
    Editor.SelectedColor.Foreground := clHighlightText;
    Editor.LineHighlightColor.Background := TColor($00F2F4F7);
    Editor.LineHighlightColor.Foreground := clNone;
    Highlighter.KeyAttri.Foreground := clNone;
    Highlighter.ModifierAttri.Foreground := clNone;
    Highlighter.CommentAttri.Foreground := clNone;
    Highlighter.StringAttri.Foreground := clNone;
    Highlighter.NumberAttri.Foreground := clNone;
    Highlighter.DirectiveAttri.Foreground := clNone;
  end;
end;

end.
