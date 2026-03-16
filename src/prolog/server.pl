:- module(server, [start_server/1, stop_server/1]).

:- use_module(library(http/thread_httpd)).
:- use_module(library(http/http_dispatch)).
:- use_module('routes.pl').

start_server(Port) :-
    http_server(http_dispatch, [port(Port)]).

stop_server(Port) :-
    http_stop_server(Port, []).

main :-
    current_prolog_flag(argv, Argv),
    (   Argv = [PortAtom|_]
    ->  atom_number(PortAtom, Port)
    ;   Port = 8080
    ),
    format("Starting Breakthrough on http://localhost:~w/~n", [Port]),
    flush_output,
    start_server(Port),
    keep_running.

keep_running :-
    repeat,
    sleep(3600),
    fail.

:- initialization(main).
