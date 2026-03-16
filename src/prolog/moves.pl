:- module(moves, [
    legal_move/2,
    legal_moves/2,
    legal_moves_for_player/3,
    piece_moves/3,
    piece_moves_for_player/4,
    move_kind/3
]).

:- use_module('state.pl').
:- use_module('rules.pl').

legal_move(State, Move) :-
    state:current_turn(State, Player),
    legal_move_for_player(State, Player, Move).

legal_moves(State, Moves) :-
    state:current_turn(State, Player),
    legal_moves_for_player(State, Player, Moves).

legal_moves_for_player(State, Player, Moves) :-
    findall(Move, legal_move_for_player(State, Player, Move), Moves).

piece_moves(State, FromPos, Moves) :-
    state:current_turn(State, Player),
    piece_moves_for_player(State, Player, FromPos, Moves).

piece_moves_for_player(State, Player, FromPos, Moves) :-
    findall(Move, legal_move_from_for_player(State, Player, FromPos, Move), Moves).

move_kind(State, move(_, To), capture) :-
    state:current_turn(State, Player),
    state:opponent(Player, Opponent),
    state:occupied_by(State, Opponent, To),
    !.
move_kind(_State, _Move, quiet).

legal_move_for_player(State, Player, move(From, To)) :-
    legal_move_from_for_player(State, Player, From, move(From, To)).

legal_move_from_for_player(State, Player, From, move(From, To)) :-
    state:player_pieces(State, Player, Pieces),
    member(From, Pieces),
    forward_candidate(Player, From, To),
    move_is_legal_target(State, Player, From, To).

forward_candidate(Player, From, To) :-
    rules:forward_step(Player, From, To).
forward_candidate(Player, From, To) :-
    rules:diagonal_forward_step(Player, From, To).

move_is_legal_target(State, Player, From, To) :-
    state:board_size(State, Size),
    rules:inside_board(Size, To),
    (   same_column(From, To)
    ->  state:empty_cell(State, To)
    ;   diagonal_step(From, To),
        diagonal_target_ok(State, Player, To)
    ).

same_column(pos(_, Col), pos(_, Col)).
diagonal_step(pos(_, FromCol), pos(_, ToCol)) :-
    Diff is abs(ToCol - FromCol),
    Diff =:= 1.

diagonal_target_ok(State, Player, To) :-
    (   state:empty_cell(State, To)
    ->  true
    ;   state:opponent(Player, Opponent),
        state:occupied_by(State, Opponent, To)
    ).
