unit Cards;

{$MODE Delphi}

interface

uses
  LCLIntf, LCLType, LMessages, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ExtCtrls, StdCtrls, Buttons, checklst;

type
  TfCards = class(TForm)
    lstCards: TCheckListBox;
    cmdTrade: TBitBtn;
    cmdHold: TBitBtn;
    panArmies: TPanel;
    procedure FormShow(Sender: TObject);
    procedure lstCardsClickCheck(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure cmdTradeClick(Sender: TObject);
    procedure cmdCancel(Sender: TObject);
  private
    { Private declarations }
    bReady: boolean;
    iPBenefit,
    iPInf, iPCav, iPArt, iPJok: integer;
    function PrepareForm: boolean;
  public
    { Public declarations }
  end;

var
  fCards: TfCards;

// Assign a new card to the current player
procedure DrawCard;

// Check the validity and value of a card combination
function EvaluateCardCombination(iInf, iCav, iArt, iJok: integer): integer;

// Evaluate the best combination for the current player
function FindBestCardCombination(var iInf, iCav, iArt, iJok: integer): boolean;

implementation

{$R *.lfm}

uses Globals, Stats, ActionHistory;

procedure TfCards.FormShow(Sender: TObject);
begin
  PrepareForm;
  UpdateGridPos;
end;

procedure TfCards.lstCardsClickCheck(Sender: TObject);
var
  i: integer;
begin
  if not bReady then exit;
  iPInf:=0; iPCav:=0; iPArt:=0; iPJok:=0;
  with arPlayer[iTurn], lstCards do begin
    for i:=0 to Items.Count-1 do begin
      if Checked[i] then begin
        if Items[i]='Infantry' then inc(iPInf)
        else if Items[i]='Cavalry' then inc(iPCav)
        else if Items[i]='Artillery' then inc(iPArt)
        else if Items[i]='Joker' then inc(iPJok);
      end;
    end;
    iPBenefit := EvaluateCardCombination(iPInf, iPCav, iPArt, iPJok);
    if iPBenefit<=0 then begin
      cmdTrade.Enabled := false;
      panArmies.Caption := '';
    end else begin
      cmdTrade.Enabled := true;
      panArmies.Caption := IntToStr(iPBenefit)+' armies';
    end;
  end;
end;

procedure TfCards.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  CanClose := cmdHold.Enabled or (ModalResult = mrOK);
end;

procedure TfCards.cmdTradeClick(Sender: TObject);
begin
  with arPlayer[iTurn] do begin
    if iPBenefit > 0 then begin
      inc(NewArmy,iPBenefit);
      dec(Cards[caInf],iPInf); dec(Cards[caCav],iPCav);
      dec(Cards[caArt],iPArt); dec(Cards[caJok],iPJok);
      inc(CardTrades);
      RecordGameAction(AK_CARD_TRADE, iTurn, 0, 0, 0, iPBenefit);
      UpdateStats;
    end;
    // Exit when there are no more combinations in semi-automatic mode
    if not PrepareForm and (CardsHandling=chSmart) then
      ModalResult := mrOK;
  end;
end;

function TfCards.PrepareForm: boolean;
var
  i,
  iInf, iCav, iArt, iJok: integer;
begin
  bReady := false;
  with arPlayer[iTurn], lstCards do begin
    // Find the combination to offer by default
    Result := FindBestCardCombination(iInf, iCav, iArt, iJok);
    // Load the card list
    Items.Clear;
    for i:=1 to Cards[caInf] do begin
      Items.Add('Infantry');
      if iInf>0 then begin
        Checked[Items.Count-1] := true;
        dec(iInf);
      end;
    end;
    for i:=1 to Cards[caCav] do begin
      Items.Add('Cavalry');
      if iCav>0 then begin
        Checked[Items.Count-1] := true;
        dec(iCav);
      end;
    end;
    for i:=1 to Cards[caArt] do begin
      Items.Add('Artillery');
      if iArt>0 then begin
        Checked[Items.Count-1] := true;
        dec(iArt);
      end;
    end;
    for i:=1 to Cards[caJok] do begin
      Items.Add('Joker');
      if iJok>0 then begin
        Checked[Items.Count-1] := true;
        dec(iJok);
      end;
    end;
    cmdHold.Enabled := (Items.Count<=RMaxHeldCards);
    bReady := true;
    lstCardsClickCheck(self);
  end;
end;

// Assign a new card to the current player
procedure DrawCard;
begin
  with arPlayer[iTurn] do begin
    case Random(44)+1 of
      1..14:  inc(Cards[caInf]);
      15..28: inc(Cards[caArt]);
      29..42: inc(Cards[caCav]);
      43..44: inc(Cards[caJok]);
    end;
  end;
end;

// Check the validity and value of a card combination
function EvaluateCardCombination(iInf, iCav, iArt, iJok: integer): integer;
begin
  Result := -1;  // Invalid combination
  if iInf+iCav+iArt+iJok<>3 then exit;

  with arPlayer[iTurn] do begin
    // Check whether the combination is possible
    if (iInf>Cards[caInf]) or (iCav>Cards[caCav])
    or (iArt>Cards[caArt]) or (iJok>Cards[caJok]) then exit;
    // Combination value
    if ((iInf=1) and (iCav=1) and (iArt=1))
    or ((iInf=1) and (iCav=1) and (iJok=1))
    or ((iInf=1) and (iJok=1) and (iArt=1))
    or ((iJok=1) and (iCav=1) and (iArt=1))
    or ((iInf=1) and (iJok=2))
    or ((iCav=1) and (iJok=2))
    or ((iArt=1) and (iJok=2))
    or (iJok=3) then begin
      Result := RSetValue[csDif];
    end else
    if (iInf=3)
    or ((iInf=2) and (iJok=1)) then begin
      Result := RSetValue[csInf];
    end else
    if (iCav=3)
    or ((iCav=2) and (iJok=1)) then begin
      Result := RSetValue[csCav];
    end else
    if (iArt=3)
    or ((iArt=2) and (iJok=1)) then begin
      Result := RSetValue[csArt];
    end else begin
      Result := 0;
    end;
    if (Result > 0) and (RCardsValueType = cvProgressive) then begin
      if CardTrades<8 then
        Result := RTradeValue[CardTrades+1]
      else
        Result := RTradeValue[8] + (CardTrades-7) * RValueInc;
    end;
  end;
end;

// Evaluate the best combination for the current player
function FindBestCardCombination(var iInf, iCav, iArt, iJok: integer): boolean;
var
  iMaxBenefit: integer;
  procedure EvaluateCombination(iInf2, iCav2, iArt2, iJok2: integer);
  var
    iBenefit: integer;
  begin
    iBenefit := EvaluateCardCombination(iInf2, iCav2, iArt2, iJok2);
    if iBenefit>iMaxBenefit then begin
      iInf := iInf2; iCav := iCav2;
      iArt := iArt2; iJok := iJok2;
      iMaxBenefit := iBenefit;
    end;
  end;
begin
  iInf:=0; iCav:=0; iArt:=0; iJok:=0;
  iMaxBenefit := 0;
  EvaluateCombination(1,1,1,0);
  EvaluateCombination(1,1,0,1);
  EvaluateCombination(1,0,1,1);
  EvaluateCombination(0,1,1,1);
  EvaluateCombination(1,0,0,2);
  EvaluateCombination(0,1,0,2);
  EvaluateCombination(0,0,1,2);
  EvaluateCombination(0,0,0,3);
  EvaluateCombination(3,0,0,0);
  EvaluateCombination(0,3,0,0);
  EvaluateCombination(0,0,3,0);
  EvaluateCombination(2,0,0,1);
  EvaluateCombination(0,2,0,1);
  EvaluateCombination(0,0,2,1);
  Result := (iMaxBenefit>0);
end;


procedure TfCards.cmdCancel(Sender: TObject);
begin
  ModalResult := mrCancel
end;

end.
