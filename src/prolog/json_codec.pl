:- module(json_codec, [
    dict_to_state/2,
    state_to_dict/2,
    dict_to_move/2,
    move_to_dict/3,
    status_to_dict/4,
    parse_algorithm/2,
    parse_player/2,
    parse_from/2
]).

:- use_module('state.pl').
:- use_module('moves.pl').
:- use_module('utils.pl').

dict_to_state(Dict, State) :-
    utils:dict_get_required(Dict, size, Size),
    utils:dict_get_required(Dict, turn, Turn0),
    utils:dict_get_required(Dict, white, WhitePairs),
    utils:dict_get_required(Dict, black, BlackPairs),
    parse_player_atom(Turn0, Turn),
    utils:pairs_to_positions(WhitePairs, WhitePositions),
    utils:pairs_to_positions(BlackPairs, BlackPositions),
    state:normalize_state(
        state(Size, Turn, WhitePositions, BlackPositions),
        State
    ).

state_to_dict(state(Size, Turn, WhitePositions, BlackPositions), Dict) :-
    utils:positions_to_pairs(WhitePositions, WhitePairs),
    utils:positions_to_pairs(BlackPositions, BlackPairs),
    atom_string(Turn, TurnString),
    Dict = _{
        size: Size,
        turn: TurnString,
        white: WhitePairs,
        black: BlackPairs
    }.

dict_to_move(Dict, Move) :-
    utils:dict_get_required(Dict, from, [FromRow, FromCol]),
    utils:dict_get_required(Dict, to, [ToRow, ToCol]),
    Move = move(pos(FromRow, FromCol), pos(ToRow, ToCol)).

parse_from(Dict, pos(Row, Col)) :-
    utils:dict_get_required(Dict, from, [Row, Col]).

move_to_dict(State, move(pos(FromRow, FromCol), pos(ToRow, ToCol)), Dict) :-
    moves:move_kind(State, move(pos(FromRow, FromCol), pos(ToRow, ToCol)), Kind),
    atom_string(Kind, KindString),
    Dict = _{
        from: [FromRow, FromCol],
        to: [ToRow, ToCol],
        kind: KindString
    }.

status_to_dict(State, Status, Winner0, Dict) :-
    (   Winner0 == null
    ->  WinnerValue = @(null)
    ;   atom_string(Winner0, WinnerValue)
    ),
    state:current_turn(State, Turn),
    atom_string(Turn, TurnString),
    atom_string(Status, StatusString),
    Dict = _{
        status: StatusString,
        winner: WinnerValue,
        turn: TurnString
    }.

parse_algorithm(Algorithm0, Algorithm) :-
    (   string(Algorithm0) -> atom_string(Algorithm, Algorithm0)
    ;   atom(Algorithm0)   -> Algorithm = Algorithm0
    ),
    utils:ensure_member(Algorithm, [minimax, alphabeta], algorithm).

parse_player(Player0, Player) :-
    parse_player_atom(Player0, Player).

parse_player_atom(Player0, Player) :-
    (   string(Player0)
    ->  atom_string(Player, Player0)
    ;   atom(Player0)
    ->  Player = Player0
    ),
    utils:ensure_member(Player, [white, black], player).
