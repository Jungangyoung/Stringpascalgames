program smine;

uses Crt;

type
    Cell = (Empty, Mine);//the unit
    Field = record
        Cells: array of Cell;
        Open: array of boolean;
        Flagged: array of boolean;
        Rows: Integer;
        Cols: Integer;
        CursorRow: Integer;
        CursorCol: Integer;        
    end;

    function FieldGet(Field: Field; Row, Col: Integer): Cell;
    begin
        FieldGet := Field.Cells[Row*Field.Cols + Col];
    end;

    function FieldIsFlagged(Field: Field; Row, Col: Integer): Boolean;
    begin
        FieldIsFlagged := Field.Flagged[Row*Field.Cols + Col];
    end;

    function FieldIsOpen(Field: Field; Row, Col: Integer): Boolean;
    begin
        FieldIsOpen := Field.Open[Row*Field.Cols + Col];
    end;

    procedure FieldFlagAtCursor(var Field: Field);
    var
        Index : Integer;
    begin
        Index := Field.CursorRow*Field.Cols + Field.CursorCol;
        if not Field.Open[Index] then
            Field.Flagged[Index] := not Field.Flagged[Index];
    end;

    function FieldOpenAtCursor(var Field: Field): Cell;
    var
        Index : Integer;
    begin
        Index := Field.CursorRow*Field.Cols + Field.CursorCol;
        Field.Open[Index] := True;
        FieldOpenAtCursor := Field.Cells[Index];
    end;

    procedure FieldOpenEverything(var Field: Field);
    var
        Index: Integer;
    begin
        for Index := 0 to Field.Rows*Field.Cols - 1 do
            if Field.Cells[Index] = Mine then 
                Field.Open[Index] := True;
    end;

    function FieldCheckedGet(Field: Field; Row, Col: Integer; var Cell: Cell): Boolean;
    begin
        FieldCheckedGet := (0 <= Row) and (Row < Field.Rows) and (0 <= Col) and (Col < Field.Cols);
        if FieldCheckedGet then Cell := FieldGet(Field, Row, Col);
    end;

    procedure FieldSet(var Field: Field; Row, Col: Integer; Cell: Cell);
    begin
        Field.Cells[Row*Field.Cols + Col] := Cell; 
    end;

    procedure FieldResize(var Field: Field; Rows, Cols: Integer);
    begin
        SetLength(Field.Cells, Rows*Cols);
        SetLength(Field.Open, Rows*Cols);
        SetLength(Field.Flagged, Rows*Cols);
        Field.Rows := Rows;
        Field.Cols := Cols;
        Field.CursorRow := 0;
        Field.CursorCol := 0;
    end;

    function FieldRandomCell(Field: Field; var Row, Col: Integer): Cell;
    begin
        Row := Random(Field.Rows);
        Col := Random(Field.Cols);
        FieldRandomCell := FieldGet(Field, Row, Col);
    end;

    procedure FieldRandomize(var Field: Field; MinesPercentage: Integer);
    var
        Index, MinesCount: Integer;
        Row, Col: Integer;
    begin
        for Index := 0 to Field.Rows*Field.Cols - 1 do
        begin 
            Field.Cells[Index] := Empty;//Initialize
            Field.Open[Index] := False;
        end;
        if MinesPercentage > 100 then MinesPercentage := 100;
        MinesCount := (Field.Rows*Field.Cols*MinesPercentage + 99) div 100;
        for Index := 1 to MinesCount do
        begin
            {TODO Prevent this Loop to go indefinitely}
            while FieldRandomCell(Field, Row, Col) = Mine do;
            FieldSet(Field, Row, Col, Mine);
        end;
    end;

    function FieldCountNbors(Field: Field; Row, Col: Integer): Integer;
    var
        DRow, DCol: Integer;
        C: Cell;
    begin
        FieldCountNbors := 0;
        for DRow := -1 to 1 do
            for Dcol := -1 to 1 do
                if (DRow <> 0) or (Dcol <> 0) then
                    if FieldCheckedGet(Field, Row + DRow, Col + DCol, C) then
                        if C = Mine then
                            inc(FieldCountNbors);//increment
                    
    end;

    function FieldAtCursor(Field: Field; Row, Col: Integer): Boolean;
    begin
        FieldAtCursor := (Field.CursorRow = Row) and (Field.CursorCol = Col)
    end;

    procedure FieldWrite(Field: Field);   
    var
        Row, Col, Nbors: Integer;
    begin
        for Row := 0 to Field.Rows-1 do
        begin
            for Col := 0 to Field.Cols-1 do
            begin
                if FieldAtCursor(Field, Row, Col) then Write('[') else Write(' ');
                if FieldIsOpen(Field, Row, Col) then
                begin
                    case FieldGet(Field, Row, Col) of
                        Mine: 
                            Write('#');
                        Empty:  
                        begin
                            Nbors := FieldCountNbors(Field, Row, Col);
                            if Nbors > 0 then 
                                Write(Nbors)
                            else 
                                Write(' ');
                        end;
                    end;
                end
                else if FieldIsFlagged(Field, Row, Col) then
                    Write('?')
                else
                    Write('.');            
               if FieldAtCursor(Field, Row, Col) then Write(']') else Write(' ');
            end;
            WriteLn;
        end;
    end;

var
    MainField: Field;

    Quit: Boolean = False;

    //TAttr: DWORD;

    Cmd: char;

begin
    Randomize;
    FieldResize(MainField, 10, 10);
    FieldRandomize(MainField, 20);
    ClrScr;
    while not Quit do
    begin
        GotoXY(1, 1);   
        FieldWrite(MainField);     
        Cmd := ReadKey;
        case Cmd of
            'w': if MainField.CursorRow > 0 then dec(MainField.CursorRow);
            's': if MainField.CursorRow < MainField.Rows - 1 then  inc(MainField.CursorRow);
            'a': if MainField.CursorCol > 0 then dec(MainField.CursorCol);
            'd': if MainField.CursorCol < MainField.Cols - 1 then  inc(MainField.CursorCol);
            'f': FieldFlagAtCursor(MainField);
            ' ':  
            if FieldOpenAtCursor(MainField) = Mine then
                begin
                    FieldOpenEverything(MainField);
                    ClrScr;
                    //GotoXY(1, 1);
                    FieldWrite(MainField);
                    WriteLn('Next time BETTER!');
                    ReadKey;
                    Quit := True;
                end;
            #27: Quit := True;//press esc to quit the game
        end;        
    end;
    ClrScr;
end.

