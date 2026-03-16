:- module(bt_apply, [
    apply_move/3
]).

:- use_module('state.pl').
:- use_module('moves.pl').
:- use_module('utils.pl').

apply_move(State, Move, NewState) :-
    moves:legal_move(State, Move),
    State = state(Size, Turn, White, Black),
    Move = move(From, To),
    (   Turn = white
    ->  update_player_positions(White, From, To, WhiteAfterMove),
        maybe_capture_black(Black, To, BlackAfterCapture),
        state:opponent(Turn, NextTurn),
        state:normalize_state(
            state(Size, NextTurn, WhiteAfterMove, BlackAfterCapture),
            NewState
        )
    ;   update_player_positions(Black, From, To, BlackAfterMove),
        maybe_capture_white(White, To, WhiteAfterCapture),
        state:opponent(Turn, NextTurn),
        state:normalize_state(
            state(Size, NextTurn, WhiteAfterCapture, BlackAfterMove),
            NewState
        )
    ).

update_player_positions(Pieces, From, To, Updated) :-
    select(From, Pieces, Rest),
    Updated = [To|Rest].

maybe_capture_black(Black, To, BlackAfter) :-
    (   select(To, Black, Rest)
    ->  BlackAfter = Rest
    ;   BlackAfter = Black
    ).

maybe_capture_white(White, To, WhiteAfter) :-
    (   select(To, White, Rest)
    ->  WhiteAfter = Rest
    ;   WhiteAfter = White
    ).
