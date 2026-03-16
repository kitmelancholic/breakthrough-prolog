:- module(state, [
    initial_state/1,
    board_size/2,
    current_turn/2,
    white_pieces/2,
    black_pieces/2,
    player_pieces/3,
    opponent_pieces/3,
    opponent/2,
    occupied/2,
    occupied_by/3,
    empty_cell/2,
    normalize_state/2
]).

:- use_module('utils.pl').

initial_state(state(8, white, White, Black)) :-
    White = [
        pos(0,0), pos(0,1), pos(0,2), pos(0,3), pos(0,4), pos(0,5), pos(0,6), pos(0,7),
        pos(1,0), pos(1,1), pos(1,2), pos(1,3), pos(1,4), pos(1,5), pos(1,6), pos(1,7)
    ],
    Black = [
        pos(6,0), pos(6,1), pos(6,2), pos(6,3), pos(6,4), pos(6,5), pos(6,6), pos(6,7),
        pos(7,0), pos(7,1), pos(7,2), pos(7,3), pos(7,4), pos(7,5), pos(7,6), pos(7,7)
    ].

board_size(state(Size, _, _, _), Size).
current_turn(state(_, Turn, _, _), Turn).
white_pieces(state(_, _, White, _), White).
black_pieces(state(_, _, _, Black), Black).

player_pieces(state(_, _, White, _), white, White).
player_pieces(state(_, _, _, Black), black, Black).

opponent_pieces(state(_, _, _, Black), white, Black).
opponent_pieces(state(_, _, White, _), black, White).

opponent(white, black).
opponent(black, white).

occupied(State, Pos) :-
    occupied_by(State, white, Pos);
    occupied_by(State, black, Pos).

occupied_by(State, Player, Pos) :-
    player_pieces(State, Player, Pieces),
    memberchk(Pos, Pieces).

empty_cell(State, Pos) :-
    \+ occupied(State, Pos).

normalize_state(state(Size, Turn, White, Black), state(Size, Turn, WhiteSorted, BlackSorted)) :-
    utils:sort_positions(White, WhiteSorted),
    utils:sort_positions(Black, BlackSorted).
