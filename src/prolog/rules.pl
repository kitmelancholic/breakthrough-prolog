:- module(rules, [
    inside_board/2,
    forward_dir/2,
    forward_step/3,
    diagonal_forward_step/3,
    promotion_row/2
]).

inside_board(Size, pos(Row, Col)) :-
    integer(Size),
    integer(Row),
    integer(Col),
    Row >= 0,
    Col >= 0,
    Row < Size,
    Col < Size.

forward_dir(white, 1).
forward_dir(black, -1).

forward_step(Player, pos(Row, Col), pos(NewRow, Col)) :-
    forward_dir(Player, Dir),
    NewRow is Row + Dir.

diagonal_forward_step(Player, pos(Row, Col), pos(NewRow, NewCol)) :-
    forward_dir(Player, Dir),
    member(DeltaCol, [-1, 1]),
    NewRow is Row + Dir,
    NewCol is Col + DeltaCol.

promotion_row(white, 7).
promotion_row(black, 0).
