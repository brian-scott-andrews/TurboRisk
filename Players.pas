unit Players;

{$MODE Delphi}

interface

uses
  LCLIntf, LCLType, LMessages, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs, ColorBox,
  StdCtrls, Buttons, ExtCtrls{, EdisCustom};

type
  TfPlayers = class(TForm)
    txtName: TEdit;
    optPlayerType: TRadioGroup;
    lblName: TLabel;
    Label3: TLabel;
    cmdOK: TBitBtn;
    optCards: TRadioGroup;
    chkLog: TCheckBox;
    cboPrgFile: TEdit;
    cboPrgFileSelect: TButton;
    cboColor: TColorBox;
    BitBtn1: TBitBtn;
    procedure FormShow(Sender: TObject);
    procedure optPlayerTypeClick(Sender: TObject);
    procedure cboPrgFileCustomDlg(Sender: TObject);
    procedure cboColorChange(Sender: TObject);
    procedure cmdOKClick(Sender: TObject);
    procedure cmdCancel(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  fPlayers: TfPlayers;

implementation

{$R *.lfm}

uses Globals, Stats, Programs;

procedure TfPlayers.FormShow(Sender: TObject);
begin
  optPlayerTypeClick(Sender);
end;

procedure TfPlayers.cboColorChange(Sender: TObject);
begin
  if cboColor.Selected = clBlack then
    cboColor.Selected := clGray;
  if cboColor.Selected = clWhite then
    cboColor.Selected := clCream;
end;

procedure TfPlayers.optPlayerTypeClick(Sender: TObject);
begin
  case optPlayerType.ItemIndex of
    0: begin
        cboPrgFile.Visible := false;
        cboPrgFileSelect.Visible := false;
        txtName.Visible := true;
        lblName.Caption := 'Name';
        optCards.Enabled := true;
      end;
    1: begin
        cboPrgFile.Visible := true;
        cboPrgFileSelect.Visible := true;
        txtName.Visible := false;
        lblName.Caption := 'Program';
        optCards.Enabled := false;
      end;
  end;
end;

procedure TfPlayers.cboPrgFileCustomDlg(Sender: TObject);
begin
  if fPrograms.ShowModal = mrOK then begin
  end;
end;

procedure TfPlayers.cmdOKClick(Sender: TObject);
begin
  if (optPlayerType.ItemIndex = 1) and (trim(cboPrgFile.Text) = '') then begin
    MessageDlg('Specify a program.', mtError, [mbOK], 0);
    cboPrgFile.SetFocus;
    ModalResult := mrNone;
  end;
  ModalResult := mrOK;
end;

procedure TfPlayers.cmdCancel(Sender:TObject);
begin
  ModalResult := mrCancel;
end;

end.
