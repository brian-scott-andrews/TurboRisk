unit Move;

{$MODE Delphi}

interface

uses
  LCLIntf, LCLType, LMessages, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  Buttons, StdCtrls, ExtCtrls;

type
  TfMove = class(TForm)
    panFromTerr: TPanel;
    Label1: TLabel;
    Label2: TLabel;
    panFromArmies: TPanel;
    panToTerr: TPanel;
    panToArmies: TPanel;
    cmdOk: TBitBtn;
    cmdCancel: TBitBtn;
    SpeedButton1: TSpeedButton;
    SpeedButton2: TSpeedButton;
    SpeedButton3: TSpeedButton;
    SpeedButton4: TSpeedButton;
    SpeedButton6: TSpeedButton;
    SpeedButton7: TSpeedButton;
    SpeedButton8: TSpeedButton;
    SpeedButton9: TSpeedButton;
    cmdAll: TBitBtn;
    cmdBalance: TBitBtn;
    procedure FormShow(Sender: TObject);
    procedure MoveArmiesClick(Sender: TObject);
    procedure cmdOkClick(Sender: TObject);
    procedure cmdAllClick(Sender: TObject);
    procedure cmdBalanceClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure cmdCancelClick(Sender: TObject);
  private
    procedure UpdateDisplay;
  public
    iSourceArmies, iDestinationArmies, iMinDest,
    iTf, iTt: integer;        // Territories to attack from and to
  end;

var
  fMove: TfMove;

implementation

{$R *.lfm}

uses Globals, Main, Territ, Log;

procedure TfMove.FormShow(Sender: TObject);
begin
  // Position the window dynamically
  if arTerritory[iTf].Coord.X > fMain.Width div 2 then
    Left := fMain.Left + 18
  else
    Left := fMain.Left + 338;
  if arTerritory[iTf].Coord.Y > fMain.Height div 2 then
    Top := fMain.Top + 70
  else
    Top := fMain.Top + 290;
  // Initialize the controls
  iSourceArmies := arTerritory[iTf].Army;
  iDestinationArmies := arTerritory[iTt].Army;
  iMinDest := iDestinationArmies;
  panFromTerr.Caption := arTerritory[iTf].Name;
  panToTerr.Caption   := arTerritory[iTt].Name;
  UpdateDisplay;
end;

procedure TfMove.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  if (ModalResult<>mrCancel) and arPlayer[iTurn].KeepLog then
    WriteGameLog('Troops move (' + IntToStr(arTerritory[iTt].Army-iMinDest)
              + ') from ' + arTerritory[iTf].Name + ' to ' + arTerritory[iTt].Name);
end;

procedure TfMove.UpdateDisplay;
begin
  panFromArmies.Caption := IntToStr(iSourceArmies);
  panToArmies.Caption   := IntToStr(iDestinationArmies);
end;

procedure TfMove.MoveArmiesClick(Sender: TObject);
var
  iMove: integer;
begin
 iMove := (Sender as TControl).Tag;
 if iSourceArmies-iMove<1 then iMove := iSourceArmies - 1;
 if iDestinationArmies+iMove<iMinDest then iMove := iMinDest - iDestinationArmies;
 dec(iSourceArmies,iMove);
 inc(iDestinationArmies,iMove);
 UpdateDisplay;
end;

procedure TfMove.cmdOkClick(Sender: TObject);
begin
  arTerritory[iTf].Army := iSourceArmies;
  arTerritory[iTt].Army := iDestinationArmies;
  DisplayTerritory(iTf);
  DisplayTerritory(iTt);
  if arTerritory[iTt].Army=iMinDest then  // If the armies are unchanged
    ModalResult := mrCancel              // Do not treat this as a completed move
  else
    ModalResult := mrOK;
end;

procedure TfMove.cmdAllClick(Sender: TObject);
begin
  arTerritory[iTf].Army := 1;
  arTerritory[iTt].Army := iDestinationArmies + iSourceArmies - 1;
  DisplayTerritory(iTf);
  DisplayTerritory(iTt);
  if arTerritory[iTt].Army=iMinDest then  // If the armies are unchanged
    ModalResult := mrCancel              // Do not treat this as a completed move
  else
    ModalResult := mrOK;
end;

procedure TfMove.cmdBalanceClick(Sender: TObject);
var
  iBal, iRemainder: integer;
begin
  iBal := (iSourceArmies + iDestinationArmies) div 2;
  iRemainder := (iSourceArmies + iDestinationArmies) mod 2;
  iSourceArmies := iBal;
  iDestinationArmies := iBal + iRemainder;
  while iDestinationArmies<iMinDest do begin
    inc(iDestinationArmies);
    dec(iSourceArmies);
  end;
  arTerritory[iTf].Army := iSourceArmies;
  arTerritory[iTt].Army := iDestinationArmies;
  DisplayTerritory(iTf);
  DisplayTerritory(iTt);
  if arTerritory[iTt].Army=iMinDest then  // If the armies are unchanged
    ModalResult := mrCancel;              // Do not treat this as a completed move
end;

procedure TfMove.cmdCancelClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

end.
