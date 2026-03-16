:- module(evaluate, [
    evaluate/3
]).

:- use_module('state.pl').
:- use_module('moves.pl').
:- use_module('terminal.pl').

evaluate(State, PerspectivePlayer, Score) :-
    (   terminal:winner(State, Winner)
    ->  terminal_score(Winner, PerspectivePlayer, Score)
    ;   heuristic_score(State, PerspectivePlayer, Score)
    ).

terminal_score(Winner, Winner, 1000000) :- !.
terminal_score(_Winner, _PerspectivePlayer, -1000000).

heuristic_score(State, PerspectivePlayer, Score) :-
    material_score(State, PerspectivePlayer, Material),
    advancement_score(State, PerspectivePlayer, Advancement),
    mobility_score(State, PerspectivePlayer, Mobility),
    threat_score(State, PerspectivePlayer, Threats),
    Score is
        100 * Material +
         20 * Advancement +
          5 * Mobility +
         15 * Threats.

material_score(State, PerspectivePlayer, Score) :-
    piece_count(State, PerspectivePlayer, Mine),
    state:opponent(PerspectivePlayer, Opponent),
    piece_count(State, Opponent, Theirs),
    Score is Mine - Theirs.

piece_count(State, Player, Count) :-
    state:player_pieces(State, Player, Pieces),
    length(Pieces, Count).

advancement_score(State, PerspectivePlayer, Score) :-
    advancement_for(State, PerspectivePlayer, MyAdv),
    state:opponent(PerspectivePlayer, Opponent),
    advancement_for(State, Opponent, OppAdv),
    Score is MyAdv - OppAdv.

advancement_for(State, white, Score) :-
    state:player_pieces(State, white, Pieces),
    findall(Row, member(pos(Row, _), Pieces), Rows),
    sum_list(Rows, Score).
advancement_for(State, black, Score) :-
    state:board_size(State, Size),
    state:player_pieces(State, black, Pieces),
    MaxRow is Size - 1,
    findall(Adv, (member(pos(Row, _), Pieces), Adv is MaxRow - Row), Values),
    sum_list(Values, Score).

mobility_score(State, PerspectivePlayer, Score) :-
    moves:legal_moves_for_player(State, PerspectivePlayer, MyMoves),
    length(MyMoves, MyCount),
    state:opponent(PerspectivePlayer, Opponent),
    moves:legal_moves_for_player(State, Opponent, OppMoves),
    length(OppMoves, OppCount),
    Score is MyCount - OppCount.

threat_score(State, PerspectivePlayer, Score) :-
    capture_count(State, PerspectivePlayer, MyCaps),
    state:opponent(PerspectivePlayer, Opponent),
    capture_count(State, Opponent, OppCaps),
    Score is MyCaps - OppCaps.

capture_count(State, Player, Count) :-
    moves:legal_moves_for_player(State, Player, Moves),
    include(capture_move_for(State, Player), Moves, Captures),
    length(Captures, Count).

capture_move_for(State, Player, move(From, To)) :-
    % evaluate captures relative to the supplied player, not necessarily current turn
    (   state:current_turn(State, Player)
    ->  moves:move_kind(State, move(From, To), capture)
    ;   synthetic_state_with_turn(State, Player, Synthetic),
        moves:move_kind(Synthetic, move(From, To), capture)
    ).

synthetic_state_with_turn(state(Size, _Turn, White, Black), Player, state(Size, Player, White, Black)).
