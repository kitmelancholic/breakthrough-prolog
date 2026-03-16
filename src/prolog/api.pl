:- module(api, [
    home_page/1,
    ping_handler/1,
    new_game_handler/1,
    piece_moves_handler/1,
    apply_move_handler/1,
    best_move_handler/1,
    status_handler/1,
    surrender_handler/1
]).

:- use_module(library(http/http_json)).
:- use_module(library(http/html_write)).

:- use_module('state.pl').
:- use_module('moves.pl').
:- use_module('bt_apply.pl').
:- use_module('terminal.pl').
:- use_module('ai.pl').
:- use_module('json_codec.pl').
:- use_module('utils.pl').

home_page(_Request) :-
    reply_html_page(
        title('Breakthrough'),
        [ link([rel(stylesheet), href('/static/css/app.css')], []),
          div([id(app)], [
              h1('Breakthrough'),
              p('Завантаження інтерфейсу...'),
              p('Якщо сторінка лишається порожньою, перевірте в браузері /static/js/game.js та /static/css/app.css.')
          ]),
          noscript(p('Для гри потрібен увімкнений JavaScript.')),
          script([type('module'), src('/static/js/game.js')], [])
        ]).

ping_handler(_Request) :-
    reply_json_dict(_{ ok: true, message: "pong" }).

new_game_handler(_Request) :-
    catch(
        (
            handle_new_game(_{}, Response),
            reply_json_dict(Response)
        ),
        Error,
        json_error_reply(Error)
    ).

piece_moves_handler(Request) :-
    with_json_body(Request, handle_piece_moves).

apply_move_handler(Request) :-
    with_json_body(Request, handle_apply_move).

best_move_handler(Request) :-
    with_json_body(Request, handle_best_move).

status_handler(Request) :-
    with_json_body(Request, handle_status).

surrender_handler(Request) :-
    with_json_body(Request, handle_surrender).

handle_new_game(_BodyDict, Response) :-
    state:initial_state(State),
    terminal:status(State, Status, Winner),
    json_codec:state_to_dict(State, StateDict),
    atom_string(Status, StatusString),
    winner_json(Winner, WinnerJson),
    Response = _{
        ok: true,
        state: StateDict,
        status: StatusString,
        winner: WinnerJson
    }.

handle_piece_moves(Body, Response) :-
    get_required_state(Body, State),
    json_codec:parse_from(Body, From),
    moves:piece_moves(State, From, MoveTerms),
    maplist(json_codec:move_to_dict(State), MoveTerms, MoveDicts),
    Response = _{
        ok: true,
        moves: MoveDicts
    }.

handle_apply_move(Body, Response) :-
    get_required_state(Body, State),
    utils:dict_get_required(Body, move, MoveDict),
    json_codec:dict_to_move(MoveDict, Move),
    bt_apply:apply_move(State, Move, NewState),
    terminal:status(NewState, Status, Winner),
    json_codec:state_to_dict(NewState, StateDict),
    winner_json(Winner, WinnerJson),
    json_codec:move_to_dict(State, Move, MoveDict),
    atom_string(Status, StatusString),
    Response = _{
        ok: true,
        state: StateDict,
        lastMove: MoveDict,
        status: StatusString,
        winner: WinnerJson
    }.

handle_best_move(Body, Response) :-
    get_required_state(Body, State),
    utils:dict_get_required(Body, algorithm, Algorithm0),
    utils:dict_get_required(Body, plyDepth, PlyDepth),
    json_codec:parse_algorithm(Algorithm0, Algorithm),
    ai:best_move(State, Algorithm, PlyDepth, Move, Score),
    json_codec:move_to_dict(State, Move, MoveDict),
    atom_string(Algorithm, AlgorithmString),
    Response = _{
        ok: true,
        move: MoveDict,
        score: Score,
        searchedPly: PlyDepth,
        algorithm: AlgorithmString
    }.

handle_status(Body, Response) :-
    get_required_state(Body, State),
    terminal:status(State, Status, Winner),
    atom_string(Status, StatusString),
    winner_json(Winner, WinnerJson),
    (   Status == finished
    ->  terminal:terminal_reason(State, Reason),
        atom_string(Reason, ReasonString),
        Response = _{
            ok: true,
            status: StatusString,
            winner: WinnerJson,
            reason: ReasonString
        }
    ;   Response = _{
            ok: true,
            status: StatusString,
            winner: WinnerJson
        }
    ).

handle_surrender(Body, Response) :-
    get_required_state(Body, State),
    utils:dict_get_required(Body, player, Player0),
    json_codec:parse_player(Player0, Player),
    state:opponent(Player, Winner),
    json_codec:state_to_dict(State, StateDict),
    atom_string(Winner, WinnerString),
    Response = _{
        ok: true,
        state: StateDict,
        status: finished,
        winner: WinnerString,
        reason: "surrender"
    }.

get_required_state(Body, State) :-
    utils:dict_get_required(Body, state, StateDict),
    json_codec:dict_to_state(StateDict, State).

winner_json(null, "") :- !.
winner_json(Winner, WinnerString) :-
    atom_string(Winner, WinnerString).

with_json_response(_Request, Goal) :-
    catch(
        (
            safe_goal(Goal, _{}, Response),
            reply_json_dict(Response)
        ),
        Error,
        json_error_reply(Error)
    ).

with_json_body(Request, Goal) :-
    catch(
        (
            http_read_json_dict(Request, Body),
            safe_goal(Goal, Body, Response),
            reply_json_dict(Response)
        ),
        Error,
        json_error_reply(Error)
    ).

safe_goal(Goal, Body, Response) :-
    (   call(Goal, Body, Response)
    ->  true
    ;   throw(error(domain_error(request, goal_failed(Goal)), _))
    ).

json_error_reply(Error) :-
    error_payload(Error, Payload),
    reply_json_dict(Payload, [status(400)]).

error_payload(error(missing_key(Key), _), _{
    ok: false,
    error: _{ code: "missing_key", message: Message }
}) :-
    format(string(Message), "Missing required key: ~w", [Key]).
error_payload(error(domain_error(request, goal_failed(Goal)), _), _{
    ok: false,
    error: _{ code: "request_failed", message: Message }
}) :-
    format(string(Message), "Request could not be completed for goal: ~w", [Goal]).
error_payload(error(domain_error(Context, Value), _), _{
    ok: false,
    error: _{ code: "domain_error", message: Message }
}) :-
    format(string(Message), "Invalid value for ~w: ~w", [Context, Value]).
error_payload(error(type_error(Expected, Found), _), _{
    ok: false,
    error: _{ code: "type_error", message: Message }
}) :-
    format(string(Message), "Invalid JSON payload type. Expected ~w, got ~w.", [Expected, Found]).
error_payload(error(existence_error(_, _), _), _{
    ok: false,
    error: _{ code: "invalid_state", message: "Malformed state or missing data." }
}).
error_payload(error(_, _), _{
    ok: false,
    error: _{ code: "illegal_move", message: "Move is not legal in the current state." }
}).
