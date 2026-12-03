unit CounterVexerTests;

{$MODE Delphi}

interface

procedure RunCounterVexerTests;

implementation

uses Classes, SysUtils, Variants, Globals, Territ;

procedure RunCounterVexerTests;
var
  Source: TStringList;
  Context: TTRCompContext;
  Params: array of Variant;
  Name, Diagnostics, ReturnValue: string;
  I, Neighbor, Destination: Integer;

  procedure ResetContext;
  var
    I, P: Integer;
    Card: TCard;
  begin
    Context.CurrentPlayer := 1;
    Context.Conquest := False;
    Context.CardTradeByCombination := False;
    Context.Message := '';
    for I := 1 to MAXTERRITORIES do begin
      Context.TerritoryOwner[I] := 2;
      Context.TerritoryArmies[I] := 1;
    end;
    for P := 1 to MAXPLAYERS do begin
      Context.PlayerActive[P] := P <= 2;
      Context.PlayerName[P] := 'Player ' + IntToStr(P);
      Context.PlayerProgram[P] := 'backfield.trp';
      Context.PlayerNewArmies[P] := 0;
      for Card := Low(TCard) to High(TCard) do
        Context.PlayerCards[P, Card] := 0;
    end;
    for I := 1 to MAXBUFFER do Context.Buffers[I] := 0;
  end;

  procedure RunRoutine(const Routine: string; ParamCount: Integer);
  var
    J: Integer;
  begin
    SetLength(Params, ParamCount);
    for J := 0 to ParamCount - 1 do Params[J] := 0;
    if not RunTRPRoutine(Name, Source.Text, Routine, Context, Params,
      ReturnValue, Diagnostics) then
      raise Exception.Create(Routine + ': ' + Diagnostics);
  end;

  procedure Check(Condition: Boolean; const MessageText: string);
  begin
    if not Condition then raise Exception.Create(MessageText);
  end;

begin
  SetupTerritories;
  Name := 'players' + PathDelim + 'backfield.trp';
  Source := TStringList.Create;
  try
    for I := 1 to 2 do begin
      if I = 1 then
        Name := 'players' + PathDelim + 'spoilsguard.trp'
      else
        Name := 'players' + PathDelim + 'redoubt.trp';
      Source.LoadFromFile(Name);
      if not ValidateTRPSource(Name, Source.Text, Diagnostics) then
        raise Exception.Create(Name + ' compile: ' + Diagnostics);
    end;
    Name := 'players' + PathDelim + 'backfield.trp';
    Source.LoadFromFile(Name);
    if not ValidateTRPSource(Name, Source.Text, Diagnostics) then
      raise Exception.Create('Backfield compile: ' + Diagnostics);

    ResetContext;
    for I := 1 to MAXTERRITORIES do Context.TerritoryOwner[I] := 1;
    Context.TerritoryArmies[1] := 5;
    RunRoutine('Placement', 1);
    Check(Integer(Params[0]) = 1, 'Zero-pressure placement failed');

    ResetContext;
    for I := 1 to MAXTERRITORIES do begin
      Context.TerritoryOwner[I] := 0;
      Context.TerritoryArmies[I] := 0;
    end;
    Context.TerritoryOwner[1] := 1;
    Context.TerritoryArmies[1] := 5;
    RunRoutine('Placement', 1);
    Check(Integer(Params[0]) = 1, 'Placement selected an unowned territory');
    RunRoutine('Attack', 2);
    Destination := Params[1];
    Check((Integer(Params[0]) = 1) and (Destination > 0) and
      (Destination <= MAXTERRITORIES), 'Zero-defender attack failed');
    Check(AreTerritoriesAdjacent(1, Destination), 'Attack target is not adjacent');
    Context.Conquest := True;
    RunRoutine('Attack', 2);
    Check((Integer(Params[0]) = 0) and (Integer(Params[1]) = 0),
      'Attack did not stop after conquest');

    ResetContext;
    for I := 1 to MAXTERRITORIES do Context.TerritoryOwner[I] := 1;
    Context.TerritoryArmies[1] := 8;
    RunRoutine('Fortification', 3);
    Check((Integer(Params[0]) = 0) and (Integer(Params[1]) = 0) and
      (Integer(Params[2]) = 0), 'Fortification selected an unreachable front');

    ResetContext;
    Context.TerritoryOwner[1] := 1;
    Context.TerritoryArmies[1] := 2;
    for I := 1 to arTerritory[1].NBord do begin
      Neighbor := arTerritory[1].Bord[I];
      Context.TerritoryOwner[Neighbor] := 1;
    end;
    RunRoutine('Fortification', 3);
    Destination := Params[1];
    Check((Integer(Params[0]) = 1) and (Destination > 0) and
      (Destination <= MAXTERRITORIES) and (Integer(Params[2]) = 1),
      'Two-army fortification did not select a valid move');
    Check((Context.TerritoryOwner[Destination] = 1) and
      AreTerritoriesAdjacent(1, Destination), 'Fortification target is invalid');

    ResetContext;
    Context.TerritoryOwner[1] := 1;
    Context.TerritoryOwner[2] := 1;
    Context.TerritoryArmies[1] := 2;
    Context.TerritoryArmies[2] := 10;
    SetLength(Params, 3);
    Params[0] := 1;
    Params[1] := 2;
    Params[2] := 0;
    if not RunTRPRoutine(Name, Source.Text, 'Occupation', Context, Params,
      ReturnValue, Diagnostics) then
      raise Exception.Create('Occupation: ' + Diagnostics);
    Check(Integer(Params[2]) = 0, 'Occupation requested negative armies');
    WriteLn('PASS: Named player compilation and Backfield placement, attack, fortification and occupation.');
  finally
    Source.Free;
  end;
end;

end.
