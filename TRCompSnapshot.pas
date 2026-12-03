unit TRCompSnapshot;

{$MODE Delphi}

interface

uses Globals;

function LoadTRCompSnapshot(const FileName: string;
  var Context: TTRCompContext; out SnapshotMessage, Limitations,
  ErrorMessage: string): Boolean;

implementation

uses Classes, SysUtils, IniFiles, Math, Graphics, ActionHistory;

function LoadTRCompSnapshot(const FileName: string;
  var Context: TTRCompContext; out SnapshotMessage, Limitations,
  ErrorMessage: string): Boolean;
var
  Ini: TMemIniFile;
  Candidate: TTRCompContext;
  Section, Cards, Text, Extension: string;
  I, J, Value: Integer;
  BufferValue: Double;
  IsSavedGame: Boolean;

  function ReadInt(const ASection, Key: string;
    DefaultValue: Integer): Integer;
  var
    S: string;
  begin
    if not Ini.ValueExists(ASection, Key) then
      Exit(DefaultValue);
    S := Trim(Ini.ReadString(ASection, Key, ''));
    if not TryStrToInt(S, Result) then
      raise EConvertError.CreateFmt('Invalid integer in [%s] %s.',
        [ASection, Key]);
  end;

  function ReadFlag(const ASection, Key: string;
    DefaultValue: Boolean): Boolean;
  var
    S: string;
  begin
    if not Ini.ValueExists(ASection, Key) then
      Exit(DefaultValue);
    S := Trim(Ini.ReadString(ASection, Key, ''));
    if (S = '1') or SameText(S, 'true') then
      Exit(True);
    if (S = '0') or SameText(S, 'false') then
      Exit(False);
    raise EConvertError.CreateFmt('Invalid boolean in [%s] %s.',
      [ASection, Key]);
  end;

begin
  Result := False;
  SnapshotMessage := '';
  Limitations := '';
  ErrorMessage := '';
  Extension := ExtractFileExt(FileName);
  IsSavedGame := SameText(Extension, '.trg');
  if not SameText(Extension, '.trd') and not IsSavedGame then begin
    ErrorMessage := 'Unsupported context format. Only .trd error snapshots ' +
      'and .trg saved games in TurboRisk INI format are supported.';
    Exit;
  end;
  if not FileExists(FileName) then begin
    ErrorMessage := 'Context file not found: ' + FileName;
    Exit;
  end;

  Ini := nil;
  try
    try
      Ini := TMemIniFile.Create(FileName);
      if not Ini.SectionExists('Status') or
         not Ini.SectionExists('Territory') then
        raise EConvertError.Create(
          'Snapshot must contain Status and Territory sections.');
      if IsSavedGame and
         (not Ini.ValueExists('Status', 'Turn') or
          not Ini.ValueExists('Rules', 'CardUsage') or
          not Ini.SectionExists('Player1') or
          not Ini.ValueExists('Territory', 'Owner1') or
          not Ini.ValueExists('Territory', 'Army1')) then
        raise EConvertError.Create(
          'Saved game is not a supported TurboRisk INI save.');

      Candidate := Context;
      Candidate.ActionEvents := ReadActionEvents(Ini);
      Candidate.ActionHistoryGameID := Ini.ReadString('ActionHistory', 'GameID', '');
      Candidate.ActionHistoryFromStart :=
        Ini.ReadBool('ActionHistory', 'FromStart', False);
      Candidate.CurrentPlayer := ReadInt('Status', 'Turn', 1);
      if (Candidate.CurrentPlayer < 1) or
         (Candidate.CurrentPlayer > MAXPLAYERS) then
        raise EConvertError.CreateFmt(
          'Snapshot current player must be between 1 and %d.',
          [MAXPLAYERS]);

      SnapshotMessage := StringReplace(
        Ini.ReadString('Status', 'ErrorMsg', ''), '\n', LineEnding,
        [rfReplaceAll]);
      Candidate.Message := SnapshotMessage;

      Value := ReadInt('Rules', 'CardUsage', 0);
      if (Value <> 0) and (Value <> 1) then
        raise EConvertError.Create('Snapshot CardUsage must be 0 or 1.');
      Candidate.CardTradeByCombination := Value = 0;
      if IsSavedGame then begin
        Candidate.CardSetValues[csArt] := ReadInt('Rules', 'ArtSetValue', 4);
        Candidate.CardSetValues[csInf] := ReadInt('Rules', 'InfSetValue', 6);
        Candidate.CardSetValues[csCav] := ReadInt('Rules', 'CavSetValue', 8);
        Candidate.CardSetValues[csDif] := ReadInt('Rules', 'DifSetValue', 10);
        for I := 1 to 8 do
          Candidate.ProgressiveTradeValues[I] :=
            ReadInt('Rules', 'TradeValue' + IntToStr(I), I + 3);
        Candidate.ProgressiveTradeIncrement :=
          ReadInt('Rules', 'TradeValueInc', 1);
        for I := Ord(Low(TCardsSet)) to Ord(High(TCardsSet)) do
          if Candidate.CardSetValues[TCardsSet(I)] < 0 then
            raise EConvertError.Create('Saved game has a negative card-set value.');
        for I := 1 to 8 do
          if Candidate.ProgressiveTradeValues[I] < 0 then
            raise EConvertError.Create('Saved game has a negative trade value.');
        if Candidate.ProgressiveTradeIncrement < 0 then
          raise EConvertError.Create('Saved game has a negative trade increment.');
        Candidate.HasCustomCardTradeSchedule := True;
        Candidate.UsePerPlayerBuffers := True;
        Candidate.PlayerBuffersInitialized := True;
      end;

      for I := 1 to MAXPLAYERS do begin
        Section := 'Player' + IntToStr(I);
        if IsSavedGame and not Ini.SectionExists(Section) then
          raise EConvertError.CreateFmt(
            'Saved game is missing [%s].', [Section]);
        Candidate.PlayerName[I] := Ini.ReadString(Section, 'Name', Section);
        Candidate.PlayerActive[I] := ReadFlag(Section, 'Active', True);
        Candidate.PlayerComputer[I] := ReadFlag(Section, 'Computer', False);
        Candidate.PlayerColor[I] := TColor(ReadInt(Section, 'Color', clBlue));
        Candidate.PlayerKeepLog[I] := ReadFlag(Section, 'Log', False);
        Value := ReadInt(Section, 'AutoCards', Ord(chSmart));
        if (Value < Ord(Low(TCardsHandling))) or
           (Value > Ord(High(TCardsHandling))) then
          raise EConvertError.CreateFmt(
            'Invalid card-handling value in [%s].', [Section]);
        Candidate.PlayerCardsHandling[I] := TCardsHandling(Value);
        if Candidate.PlayerComputer[I] then
          Candidate.PlayerProgram[I] :=
            Ini.ReadString(Section, 'PrgFile', '')
        else
          Candidate.PlayerProgram[I] := '';
        Candidate.PlayerSnapshotEnabled[I] :=
          ReadFlag(Section, 'USnapShot', False);
        Candidate.PlayerLogEnabled[I] := ReadFlag(Section, 'ULog', False);
        Candidate.PlayerMessageEnabled[I] :=
          ReadFlag(Section, 'UMessage', False);
        Candidate.PlayerDialogEnabled[I] := ReadFlag(Section, 'UDialog', False);
        Candidate.PlayerNewArmies[I] := ReadInt(Section, 'NewArmy', 0);
        Candidate.PlayerCardTrades[I] := ReadInt(Section, 'CardTrades', 0);
        if (Candidate.PlayerNewArmies[I] < 0) or
           (Candidate.PlayerCardTrades[I] < 0) then
          raise EConvertError.CreateFmt(
            'Negative player value in [%s].', [Section]);

        Candidate.PlayerHasSnapshotTradeValue[I] :=
          Ini.ValueExists(Section, 'CTIV');
        Candidate.PlayerSnapshotTradeValue[I] :=
          ReadInt(Section, 'CTIV', 0);
        if Candidate.PlayerSnapshotTradeValue[I] < 0 then
          raise EConvertError.CreateFmt(
            'Negative CTIV value in [%s].', [Section]);

        Cards := Ini.ReadString(Section, 'Cards', '0000');
        if Length(Cards) <> 4 then
          raise EConvertError.CreateFmt(
            'Cards in [%s] must have four digits.', [Section]);
        for J := 1 to 4 do begin
          if not (Cards[J] in ['0'..'9']) then
            raise EConvertError.CreateFmt(
              'Cards in [%s] must have four digits.', [Section]);
          Candidate.PlayerCards[I, TCard(J - 1)] :=
            Ord(Cards[J]) - Ord('0');
        end;

        if IsSavedGame or (I = Candidate.CurrentPlayer) then
          for J := 1 to MAXBUFFER do begin
            Text := Ini.ReadString(Section, 'Buffer' + IntToStr(J), '0');
            if not TryStrToFloat(Text, BufferValue) or IsNan(BufferValue) or
               IsInfinite(BufferValue) then
              raise EConvertError.CreateFmt(
                'Invalid buffer %d in [%s].', [J, Section]);
            if Candidate.UsePerPlayerBuffers then
              Candidate.PlayerBuffers[I, J] := BufferValue
            else if I = Candidate.CurrentPlayer then
              Candidate.Buffers[J] := BufferValue;
          end;
      end;
      if IsSavedGame then
        Candidate.Buffers := Candidate.PlayerBuffers[Candidate.CurrentPlayer];

      for I := 1 to MAXTERRITORIES do begin
        if IsSavedGame and
          (not Ini.ValueExists('Territory', 'Owner' + IntToStr(I)) or
           not Ini.ValueExists('Territory', 'Army' + IntToStr(I))) then
          raise EConvertError.CreateFmt(
            'Saved game is missing territory %d.', [I]);
        Candidate.TerritoryOwner[I] :=
          ReadInt('Territory', 'Owner' + IntToStr(I), 0);
        Candidate.TerritoryArmies[I] :=
          ReadInt('Territory', 'Army' + IntToStr(I), 0);
        if (Candidate.TerritoryOwner[I] < 0) or
           (Candidate.TerritoryOwner[I] > MAXPLAYERS) or
           (Candidate.TerritoryArmies[I] < 0) then
          raise EConvertError.CreateFmt(
            'Invalid snapshot territory %d.', [I]);
      end;
      Result := True;
    except
      on E: EConvertError do
        ErrorMessage := E.Message;
      on E: EFOpenError do
        ErrorMessage := E.Message;
      on E: EInOutError do
        ErrorMessage := E.Message;
    end;
  finally
    Ini.Free;
  end;

  if Result then begin
    Context := Candidate;
    if IsSavedGame then
      Limitations := 'This imports TRP test-context fields from a TurboRisk ' +
        'INI-format saved game, not a complete game. Map selection, player ' +
        'rank, first-player and turn order, and starting-army rules are not restored.'
    else
      Limitations := 'This imports TRP test-context fields only. Map selection, ' +
        'player rank, first-player and turn order, starting-army and custom ' +
        'card-trade rules, and non-current-player buffers are not restored. ' +
        'The replacement retains per-card counts and saved card-trade counts ' +
        'where present; the historical context held total cards and CTIV. ' +
        'Snapshot creation records the current runner state, not a full game simulation.';
  end;
end;

end.
