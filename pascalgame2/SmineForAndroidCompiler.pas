program smine;

uses Crt;

const
    MaxRows = 52;
    MaxCols = 54;
    MaxCells = MaxRows * MaxCols;

    Empty = 0;
    Mine = 1;

type
    Cell = Integer;

    Field = record
        Rows: Integer;
        Cols: Integer;
        CursorRow: Integer;
        CursorCol: Integer;
    end;

var
    BoardCells: array[0..MaxCells-1] of Cell;
    Opened: array[0..MaxCells-1] of Boolean;
    Flagged: array[0..MaxCells-1] of Boolean;


// Get cell
function FieldGet(F: Field; Row, Col: Integer): Cell;
begin
    FieldGet := BoardCells[Row * F.Cols + Col];
end;


// Check flag
function FieldIsFlagged(F: Field; Row, Col: Integer): Boolean;
begin
    FieldIsFlagged := Flagged[Row * F.Cols + Col];
end;


// Check opened cell
function FieldIsOpen(F: Field; Row, Col: Integer): Boolean;
begin
    FieldIsOpen := Opened[Row * F.Cols + Col];
end;


// Flag cell at cursor
procedure FieldFlagAtCursor(var F: Field);
var
    Index: Integer;
begin
    Index := F.CursorRow * F.Cols + F.CursorCol;

    if not Opened[Index] then
        Flagged[Index] := not Flagged[Index];
end;


// Open cell at cursor
function FieldOpenAtCursor(var F: Field): Cell;
var
    Index: Integer;
begin
    Index := F.CursorRow * F.Cols + F.CursorCol;

    if Flagged[Index] then
    begin
        FieldOpenAtCursor := Empty;
        Exit;
    end;

    Opened[Index] := True;
    FieldOpenAtCursor := BoardCells[Index];
end;


// Open all mines
procedure FieldOpenEverything(var F: Field);
var
    Index: Integer;
begin
    for Index := 0 to F.Rows * F.Cols - 1 do
        if BoardCells[Index] = Mine then
            Opened[Index] := True;
end;


// Checked cell access
function FieldCheckedGet(
    F: Field;
    Row, Col: Integer;
    var C: Cell
): Boolean;
begin
    FieldCheckedGet :=
        (Row >= 0) and
        (Row < F.Rows) and
        (Col >= 0) and
        (Col < F.Cols);

    if FieldCheckedGet then
        C := FieldGet(F, Row, Col);
end;


// Set cell
procedure FieldSet(
    var F: Field;
    Row, Col: Integer;
    C: Cell
);
begin
    BoardCells[Row * F.Cols + Col] := C;
end;


// Initialize field
procedure FieldResize(
    var F: Field;
    Rows, Cols: Integer
);
var
    Index: Integer;
begin
    if (Rows < 1) or (Rows > MaxRows) or
       (Cols < 1) or (Cols > MaxCols) then
        Exit;

    F.Rows := Rows;
    F.Cols := Cols;

    F.CursorRow := 0;
    F.CursorCol := 0;

    for Index := 0 to Rows * Cols - 1 do
    begin
        BoardCells[Index] := Empty;
        Opened[Index] := False;
        Flagged[Index] := False;
    end;
end;


// Randomize field
procedure FieldRandomize(
    var F: Field;
    MinesPercentage: Integer
);
var
    Index, MinesCount: Integer;
    Row, Col: Integer;
begin
    if MinesPercentage > 100 then
        MinesPercentage := 100;

    if MinesPercentage < 0 then
        MinesPercentage := 0;

    // Initialize board
    for Index := 0 to F.Rows * F.Cols - 1 do
    begin
        BoardCells[Index] := Empty;
        Opened[Index] := False;
        Flagged[Index] := False;
    end;

    MinesCount :=
        (F.Rows * F.Cols * MinesPercentage + 99) div 100;

    // Place mines
    for Index := 1 to MinesCount do
    begin
        repeat
            Row := Random(F.Rows);
            Col := Random(F.Cols);
        until FieldGet(F, Row, Col) = Empty;

        FieldSet(F, Row, Col, Mine);
    end;
end;


// Count neighboring mines
function FieldCountNbors(
    F: Field;
    Row, Col: Integer
): Integer;
var
    DRow, DCol: Integer;
    C: Cell;
begin
    FieldCountNbors := 0;

    for DRow := -1 to 1 do
        for DCol := -1 to 1 do
            if (DRow <> 0) or (DCol <> 0) then
                if FieldCheckedGet(
                    F,
                    Row + DRow,
                    Col + DCol,
                    C
                ) then
                    if C = Mine then
                        Inc(FieldCountNbors);
end;


// Check cursor position
function FieldAtCursor(
    F: Field;
    Row, Col: Integer
): Boolean;
begin
    FieldAtCursor :=
        (F.CursorRow = Row) and
        (F.CursorCol = Col);
end;


// Draw board
procedure FieldWrite(F: Field);
var
    Row, Col, Nbors: Integer;
begin
    for Row := 0 to F.Rows - 1 do
    begin
        for Col := 0 to F.Cols - 1 do
        begin
            if FieldAtCursor(F, Row, Col) then
                Write('[')
            else
                Write(' ');

            if FieldIsOpen(F, Row, Col) then
            begin
                case FieldGet(F, Row, Col) of
                    Mine:
                        Write('#');

                    Empty:
                    begin
                        Nbors := FieldCountNbors(F, Row, Col);

                        if Nbors > 0 then
                            Write(Nbors)
                        else
                            Write(' ');
                    end;
                end;
            end
            else if FieldIsFlagged(F, Row, Col) then
                Write('?')
            else
                Write('.');

            if FieldAtCursor(F, Row, Col) then
                Write(']')
            else
                Write(' ');
        end;

        WriteLn;
    end;
end;


// Main program
var
    MainField: Field;
    Quit: Boolean;
    Cmd: Char;

begin
    Randomize;

    Quit := False;

    FieldResize(MainField, 10, 10);
    FieldRandomize(MainField, 20);

    ClrScr;

    while not Quit do
    begin
        GotoXY(1, 1);

        FieldWrite(MainField);

        WriteLn;
        WriteLn('WASD: Move');
        WriteLn('F: Flag');
        WriteLn('SPACE: Open');
        WriteLn('ESC: Quit');

        Cmd := ReadKey;

        case Cmd of

            'w', 'W':
                if MainField.CursorRow > 0 then
                    Dec(MainField.CursorRow);

            's', 'S':
                if MainField.CursorRow < MainField.Rows - 1 then
                    Inc(MainField.CursorRow);

            'a', 'A':
                if MainField.CursorCol > 0 then
                    Dec(MainField.CursorCol);

            'd', 'D':
                if MainField.CursorCol < MainField.Cols - 1 then
                    Inc(MainField.CursorCol);

            'f', 'F':
                FieldFlagAtCursor(MainField);

            ' ':
            begin
                if FieldOpenAtCursor(MainField) = Mine then
                begin
                    FieldOpenEverything(MainField);

                    ClrScr;
                    FieldWrite(MainField);

                    WriteLn;
                    WriteLn('Next time BETTER!');

                    ReadKey;
                    Quit := True;
                end;
            end;

            #27:
                Quit := True;

        end;
    end;

    ClrScr;
end.
