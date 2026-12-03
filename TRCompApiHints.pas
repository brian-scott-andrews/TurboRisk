unit TRCompApiHints;

{$MODE Delphi}

interface

function TRCompApiDescription(const Name: string): string;

implementation

uses Classes, SysUtils;

const
  Descriptions =
    'TName=Returns a territory name.' + LineEnding +
    'TOwner=Returns the player owning a territory.' + LineEnding +
    'TArmies=Returns the armies on a territory.' + LineEnding +
    'TContinent=Returns the continent containing a territory.' + LineEnding +
    'TBordersCount=Counts the territories bordering a territory.' + LineEnding +
    'TBorder=Returns a bordering territory by index.' + LineEnding +
    'TIsBordering=Tests whether two territories border each other.' + LineEnding +
    'TIsFront=Tests whether a current-player territory borders an opponent.' + LineEnding +
    'TIsMine=Tests whether a territory belongs to the current player.' + LineEnding +
    'TIsEntry=Tests whether a territory is a continent entry.' + LineEnding +
    'TFrontsCount=Counts opposing territories bordering a territory.' + LineEnding +
    'TFront=Returns an opposing bordering territory by index.' + LineEnding +
    'TStrongestFront=Finds the strongest opposing territory bordering a territory.' + LineEnding +
    'TWeakestFront=Finds the weakest opposing territory bordering a territory.' + LineEnding +
    'TPressure=Totals the opposing armies bordering a territory.' + LineEnding +
    'TDistance=Returns the number of borders on the shortest route between territories.' + LineEnding +
    'TShortestPath=Finds a shortest route between territories.' + LineEnding +
    'TWeakestPath=Finds a weakest route between territories.' + LineEnding +
    'TPathToFront=Finds a shortest route to a front territory.' + LineEnding +
    'COwner=Returns the owner when one player controls a whole continent.' + LineEnding +
    'CBonus=Returns the army bonus for controlling a continent.' + LineEnding +
    'CTerritoriesCount=Counts the territories in a continent.' + LineEnding +
    'CTerritory=Returns a continent territory by index.' + LineEnding +
    'CBordersCount=Counts a continent''s border territories.' + LineEnding +
    'CBorder=Returns a continent border territory by index.' + LineEnding +
    'CEntriesCount=Counts a continent''s entry territories.' + LineEnding +
    'CEntry=Returns a continent entry territory by index.' + LineEnding +
    'CAnalysis=Reports current-player and enemy territory and army counts in a continent.' + LineEnding +
    'CLeader=Reports the leading player and their holdings in a continent.' + LineEnding +
    'PMe=Returns the current player''s ID.' + LineEnding +
    'PName=Returns a player''s name.' + LineEnding +
    'PProgram=Returns a computer player''s program name or identifies a human player.' + LineEnding +
    'PActive=Tests whether a player was active at the start of the game.' + LineEnding +
    'PAlive=Tests whether a player is still alive.' + LineEnding +
    'PHuman=Tests whether a player is human.' + LineEnding +
    'PArmiesCount=Counts a player''s armies across all territories.' + LineEnding +
    'PNewArmies=Returns the player''s armies still to be placed.' + LineEnding +
    'PTerritoriesCount=Counts the territories controlled by a player.' + LineEnding +
    'PCardCount=Counts the cards held by a player.' + LineEnding +
    'PCardTurnInValue=Returns the player''s next progressive card-trade value.' + LineEnding +
    'SConquest=Tests whether the current player has conquered this turn.' + LineEnding +
    'SPlayersCount=Counts players active at the start of the game.' + LineEnding +
    'SAlivePlayersCount=Counts players still alive.' + LineEnding +
    'SCardsBasedOnCombo=Tests whether card trades use combination values.' + LineEnding +
    'UMessage=Displays a message when messages are enabled.' + LineEnding +
    'ULog=Writes a message to the log when logging is enabled.' + LineEnding +
    'UBufferSet=Sets a value in the current player''s buffer.' + LineEnding +
    'UBufferGet=Reads a value from the current player''s buffer.' + LineEnding +
    'URandom=Returns a random integer or floating-point value.' + LineEnding +
    'UTakeSnapshot=Saves a game snapshot when snapshots are enabled.' + LineEnding +
    'UDialog=Displays a message and buttons when dialogs are enabled.' + LineEnding +
    'UAbortGame=Requests that the current game stop.' + LineEnding +
    'ULogOff=Disables log messages.' + LineEnding +
    'ULogOn=Enables log messages.' + LineEnding +
    'UMessageOff=Disables message dialogs.' + LineEnding +
    'UMessageOn=Enables message dialogs.' + LineEnding +
    'UDialogOff=Disables button dialogs.' + LineEnding +
    'UDialogOn=Enables button dialogs.' + LineEnding +
    'USnapShotOff=Disables game snapshots.' + LineEnding +
    'USnapShotOn=Enables game snapshots.';

function TRCompApiDescription(const Name: string): string;
var
  Lines: TStringList;
begin
  Lines := TStringList.Create;
  try
    Lines.Text := Descriptions;
    Result := Lines.Values[Name];
  finally
    Lines.Free;
  end;
end;

end.
