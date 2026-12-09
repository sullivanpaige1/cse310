%%% A terminal Sudoku game demonstrating functional programming in Erlang.
-module(sudoku).
-export([start/0, valid_move/4, update_cell/4, candidates/3]).

-define(NUMBERS, [1, 2, 3, 4, 5, 6, 7, 8, 9]).

%% Start a new game. A zero represents an empty cell.
start() ->
    Board = puzzle(),
    io:format("~nWelcome to Erlang Sudoku!~n"),
    io:format("Fill every row, column, and 3x3 box with 1 through 9.~n"),
    print_help(),
    game_loop(Board).

%% The original puzzle is kept separate from the current immutable board.
puzzle() ->
    [[5, 3, 0, 0, 7, 0, 0, 0, 0],
     [6, 0, 0, 1, 9, 5, 0, 0, 0],
     [0, 9, 8, 0, 0, 0, 0, 6, 0],
     [8, 0, 0, 0, 6, 0, 0, 0, 3],
     [4, 0, 0, 8, 0, 3, 0, 0, 1],
     [7, 0, 0, 0, 2, 0, 0, 0, 6],
     [0, 6, 0, 0, 0, 0, 2, 8, 0],
     [0, 0, 0, 4, 1, 9, 0, 0, 5],
     [0, 0, 0, 0, 8, 0, 0, 7, 9]].

game_loop(Board) ->
    print_board(Board),
    case empty_cells(Board) of
        0 ->
            io:format("Congratulations! You solved the Sudoku!~n");
        _ ->
            case io:get_line("sudoku> ") of
                eof -> io:format("~nGoodbye!~n");
                Line -> handle_command(string:trim(Line), Board)
            end
    end.

handle_command("", Board) -> game_loop(Board);
handle_command("help", Board) -> print_help(), game_loop(Board);
handle_command("quit", _Board) -> io:format("Goodbye!~n");
handle_command("check", Board) ->
    case valid_board(Board) of
        true -> io:format("So far, every filled cell is valid.~n");
        false -> io:format("There is a conflict on the board.~n")
    end,
    game_loop(Board);
handle_command("hint", Board) -> give_hint(Board), game_loop(Board);
handle_command(Line, Board) ->
    %% try/catch is the exception-handling stretch challenge.
    try parse_set_command(Line) of
        {Row, Column, Value} ->
            case valid_move(Board, Row, Column, Value) of
                true ->
                    NewBoard = update_cell(Board, Row, Column, Value),
                    io:format("Placed ~p at row ~p, column ~p.~n", [Value, Row, Column]),
                    game_loop(NewBoard);
                false ->
                    io:format("That move is not valid. Check the row, column, and box.~n"),
                    game_loop(Board)
            end
    catch
        error:badarg ->
            io:format("I could not read that command. Use: set ROW COLUMN VALUE~n"),
            game_loop(Board)
    end.

print_help() ->
    io:format("~nCommands:~n"),
    io:format("  set ROW COLUMN VALUE  place a number (all values are 1-9)~n"),
    io:format("  hint                   show a legal value for an empty cell~n"),
    io:format("  check                  check the current board~n"),
    io:format("  help                   show these commands~n"),
    io:format("  quit                   leave the game~n~n").

parse_set_command(Line) ->
    case string:tokens(Line, " \t") of
        ["set", RowText, ColumnText, ValueText] ->
            {list_to_integer(RowText), list_to_integer(ColumnText), list_to_integer(ValueText)};
        _ -> erlang:error(badarg)
    end.

%% Pattern matching in function parameters and recursion walk each row.
print_board([]) -> ok;
print_board([Row | Rest]) ->
    RowText = lists:map(fun display_cell/1, Row),
    io:format("~s~n", [format_row(RowText)]),
    print_board(Rest).

display_cell(0) -> ".";
display_cell(Value) -> integer_to_list(Value).

format_row([A, B, C, D, E, F, G, H, I]) ->
    A ++ " " ++ B ++ " " ++ C ++ " | " ++ D ++ " " ++ E ++ " " ++ F ++
    " | " ++ G ++ " " ++ H ++ " " ++ I.

%% Guard clauses constrain the accepted row, column, and value ranges.
valid_move(Board, Row, Column, Value)
  when is_list(Board), is_integer(Row), Row >= 1, Row =< 9,
       is_integer(Column), Column >= 1, Column =< 9,
       is_integer(Value), Value >= 1, Value =< 9 ->
    cell_at(Board, Row, Column) =:= 0 andalso
    not lists:member(Value, row(Board, Row)) andalso
    not lists:member(Value, column(Board, Column)) andalso
    not lists:member(Value, box(Board, Row, Column));
valid_move(_Board, _Row, _Column, _Value) -> false.

%% Recursively replace one cell, returning a new board rather than mutating it.
update_cell([CurrentRow | Rest], 1, Column, Value) ->
    [replace_in_row(CurrentRow, Column, Value) | Rest];
update_cell([CurrentRow | Rest], Row, Column, Value) when Row > 1 ->
    [CurrentRow | update_cell(Rest, Row - 1, Column, Value)].

replace_in_row([_Old | Rest], 1, Value) -> [Value | Rest];
replace_in_row([Current | Rest], Column, Value) when Column > 1 ->
    [Current | replace_in_row(Rest, Column - 1, Value)].

cell_at([Row | _], 1, Column) -> lists:nth(Column, Row);
cell_at([_Row | Rest], RowNumber, Column) -> cell_at(Rest, RowNumber - 1, Column).

row(Board, Number) -> lists:nth(Number, Board).

column(Board, Number) ->
    lists:map(fun(Row) -> lists:nth(Number, Row) end, Board).

box(Board, Row, Column) ->
    StartRow = ((Row - 1) div 3) * 3 + 1,
    StartColumn = ((Column - 1) div 3) * 3 + 1,
    lists:append([box_row(lists:nth(RowIndex, Board), StartColumn)
                 || RowIndex <- lists:seq(StartRow, StartRow + 2)]).

box_row(Row, StartColumn) ->
    lists:sublist(lists:nthtail(StartColumn - 1, Row), 3).

candidates(Board, Row, Column) ->
    lists:filter(fun(Value) -> valid_move(Board, Row, Column, Value) end, ?NUMBERS).

give_hint(Board) ->
    case first_empty(Board, 1, 1) of
        none -> io:format("The board is already full.~n");
        {Row, Column} ->
            case candidates(Board, Row, Column) of
                [Value | _] -> io:format("Hint: try ~p at row ~p, column ~p.~n", [Value, Row, Column]);
                [] -> io:format("No legal value exists at row ~p, column ~p.~n", [Row, Column])
            end
    end.

first_empty(_Board, 10, _Column) -> none;
first_empty(Board, Row, 10) -> first_empty(Board, Row + 1, 1);
first_empty(Board, Row, Column) ->
    case cell_at(Board, Row, Column) of
        0 -> {Row, Column};
        _ -> first_empty(Board, Row, Column + 1)
    end.

empty_cells([]) -> 0;
empty_cells([Row | Rest]) -> lists:foldl(fun(0, Count) -> Count + 1; (_, Count) -> Count end, 0, Row) + empty_cells(Rest).

valid_board(Board) ->
    lists:all(fun(Row) -> no_duplicates(Row) end, Board) andalso
    valid_columns(Board) andalso
    lists:all(fun({Row, Column}) -> no_duplicates(box(Board, Row, Column)) end,
              [{Row, Column} || Row <- [1, 4, 7], Column <- [1, 4, 7]]).

valid_columns(Board) -> lists:all(fun(ColumnNumber) -> no_duplicates(column(Board, ColumnNumber)) end, lists:seq(1, 9)).

no_duplicates(Values) ->
    Filled = lists:filter(fun(Value) -> Value =/= 0 end, Values),
    length(Filled) =:= length(lists:usort(Filled)).
