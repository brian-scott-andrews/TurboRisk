unit TRCompRandom;

{$MODE Delphi}

interface

type
  TTRCompRandom = class
  private
    FState: array[0..623] of Cardinal;
    FIndex: Integer;
    function NextUInt32: Cardinal;
  public
    constructor Create(Seed: Cardinal);
    function Next(R: Integer): Double;
  end;

implementation

// MT19937, adapted from the public-domain generator in FPC rtl/inc/system.inc.
// Owning its full state avoids changing System.Random's private MT state.
constructor TTRCompRandom.Create(Seed: Cardinal);
var
  I: Integer;
begin
  inherited Create;
  FState[0] := Seed;
  for I := 1 to High(FState) do
    FState[I] := Cardinal(QWord(1812433253) *
      (FState[I - 1] xor (FState[I - 1] shr 30)) + Cardinal(I));
  FIndex := Length(FState);
end;

function TTRCompRandom.NextUInt32: Cardinal;
var
  I: Integer;
  Y: Cardinal;
begin
  if FIndex = Length(FState) then begin
    for I := 0 to High(FState) do begin
      Y := (FState[I] and $80000000) or
        (FState[(I + 1) mod Length(FState)] and $7FFFFFFF);
      FState[I] := FState[(I + 397) mod Length(FState)] xor (Y shr 1);
      if Odd(Y) then
        FState[I] := FState[I] xor $9908B0DF;
    end;
    FIndex := 0;
  end;
  Y := FState[FIndex];
  Inc(FIndex);
  Y := Y xor (Y shr 11);
  Y := Y xor ((Y shl 7) and $9D2C5680);
  Y := Y xor ((Y shl 15) and $EFC60000);
  Result := Y xor (Y shr 18);
end;

function TTRCompRandom.Next(R: Integer): Double;
var
  Value: Cardinal;
begin
  Value := NextUInt32;
  if R > 0 then
    Result := (QWord(Value) * Cardinal(R)) shr 32
  else
    Result := Value / Double(4294967296.0);
end;

end.
