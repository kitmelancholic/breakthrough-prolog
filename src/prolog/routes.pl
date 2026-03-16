:- module(routes, []).

:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_server_files)).
:- use_module(library(http/http_path)).
:- use_module('api.pl').

:- multifile http:location/3.
:- dynamic http:location/3.
http:location(static, root(static), []).

:- multifile user:file_search_path/2.
:- dynamic user:file_search_path/2.
:- prolog_load_context(directory, Dir),
   directory_file_path(Dir, '..', SrcRoot),
   directory_file_path(SrcRoot, 'web', WebRoot),
   retractall(user:file_search_path(web, _)),
   asserta(user:file_search_path(web, WebRoot)).

:- http_handler(root(.),                  api:home_page,          []).
:- http_handler(root('api/ping'),         api:ping_handler,       [method(get)]).
:- http_handler(root('api/new-game'),     api:new_game_handler,   [method(get)]).
:- http_handler(root('api/piece-moves'),  api:piece_moves_handler,[method(post)]).
:- http_handler(root('api/apply-move'),   api:apply_move_handler, [method(post)]).
:- http_handler(root('api/best-move'),    api:best_move_handler,  [method(post)]).
:- http_handler(root('api/status'),       api:status_handler,     [method(post)]).
:- http_handler(root('api/surrender'),    api:surrender_handler,  [method(post)]).
:- http_handler(root(static), serve_files_in_directory(web), [prefix]).
