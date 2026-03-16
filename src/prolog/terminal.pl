:- module(terminal, [
    winner/2,
    terminal/1,
    status/3,
    terminal_reason/2
]).

:- use_module('state.pl').
:- use_module('rules.pl').
:- use_module('moves.pl').

winner(State, white) :-
    reaches_promotion_row(State, white),
    !.
winner(State, black) :-
    reaches_promotion_row(State, black),
    !.
winner(state(_, _, White, _), black) :-
    White == [],
    !.
winner(state(_, _, _, Black), white) :-
    Black == [],
    !.
winner(State, Winner) :-
    state:current_turn(State, Turn),
    moves:legal_moves(State, Moves),
    Moves == [],
    !,
    state:opponent(Turn, Winner).

terminal(State) :-
    winner(State, _).

status(State, finished, Winner) :-
    winner(State, Winner),
    !.
status(_State, playing, null).

terminal_reason(State, reached_back_rank) :-
    ( reaches_promotion_row(State, white)
    ; reaches_promotion_row(State, black)
    ),
    !.
terminal_reason(state(_, _, White, _), no_pieces) :-
    White == [],
    !.
terminal_reason(state(_, _, _, Black), no_pieces) :-
    Black == [],
    !.
terminal_reason(State, no_legal_moves) :-
    state:current_turn(State, _),
    moves:legal_moves(State, Moves),
    Moves == [],
    !.

reaches_promotion_row(State, Player) :-
    state:player_pieces(State, Player, Pieces),
    rules:promotion_row(Player, PromotionRow),
    member(pos(PromotionRow, _), Pieces).
