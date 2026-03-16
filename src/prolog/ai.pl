:- module(ai, [
    best_move/5,
    minimax_best_move/4,
    alphabeta_best_move/4
]).

:- use_module('state.pl').
:- use_module('moves.pl').
:- use_module('bt_apply.pl').
:- use_module('evaluate.pl').
:- use_module('terminal.pl').

best_move(State, minimax, PlyDepth, Move, Score) :-
    minimax_best_move(State, PlyDepth, Move, Score).
best_move(State, alphabeta, PlyDepth, Move, Score) :-
    alphabeta_best_move(State, PlyDepth, Move, Score).

minimax_best_move(State, PlyDepth, BestMove, BestScore) :-
    state:current_turn(State, PerspectivePlayer),
    moves:legal_moves(State, Moves),
    Moves \== [],
    choose_best_minimax(Moves, State, PlyDepth, PerspectivePlayer, none, -1000000000, BestMove, BestScore).

choose_best_minimax([], _State, _Depth, _Perspective, BestMove, BestScore, BestMove, BestScore).
choose_best_minimax([Move|Rest], State, Depth, Perspective, CurrentBestMove, CurrentBestScore, BestMove, BestScore) :-
    bt_apply:apply_move(State, Move, NextState),
    Depth1 is Depth - 1,
    minimax_value(NextState, Depth1, Perspective, Score),
    (   CurrentBestMove == none
    ->  NewBestMove = Move,
        NewBestScore = Score
    ;   Score > CurrentBestScore
    ->  NewBestMove = Move,
        NewBestScore = Score
    ;   NewBestMove = CurrentBestMove,
        NewBestScore = CurrentBestScore
    ),
    choose_best_minimax(Rest, State, Depth, Perspective, NewBestMove, NewBestScore, BestMove, BestScore).

minimax_value(State, Depth, Perspective, Score) :-
    (   Depth =< 0
    ;   terminal:terminal(State)
    ),
    !,
    evaluate:evaluate(State, Perspective, Score).
minimax_value(State, Depth, Perspective, Score) :-
    moves:legal_moves(State, Moves),
    Moves \== [],
    state:current_turn(State, Turn),
    Depth1 is Depth - 1,
    findall(ChildScore,
        ( member(Move, Moves),
          bt_apply:apply_move(State, Move, NextState),
          minimax_value(NextState, Depth1, Perspective, ChildScore)
        ),
        Scores
    ),
    (   Turn == Perspective
    ->  max_list(Scores, Score)
    ;   min_list(Scores, Score)
    ).

alphabeta_best_move(State, PlyDepth, BestMove, BestScore) :-
    state:current_turn(State, Perspective),
    moves:legal_moves(State, Moves),
    Moves \== [],
    choose_best_alphabeta(Moves, State, PlyDepth, Perspective, -1000000000, 1000000000, none, -1000000000, BestMove, BestScore).

choose_best_alphabeta([], _State, _Depth, _Perspective, _Alpha, _Beta, BestMove, BestScore, BestMove, BestScore).
choose_best_alphabeta([Move|Rest], State, Depth, Perspective, Alpha, Beta, CurrentBestMove, CurrentBestScore, BestMove, BestScore) :-
    bt_apply:apply_move(State, Move, NextState),
    Depth1 is Depth - 1,
    alphabeta_value(NextState, Depth1, Perspective, Alpha, Beta, Score),
    (   CurrentBestMove == none
    ->  TempBestMove = Move,
        TempBestScore = Score
    ;   Score > CurrentBestScore
    ->  TempBestMove = Move,
        TempBestScore = Score
    ;   TempBestMove = CurrentBestMove,
        TempBestScore = CurrentBestScore
    ),
    NewAlpha is max(Alpha, TempBestScore),
    (   NewAlpha >= Beta
    ->  BestMove = TempBestMove,
        BestScore = TempBestScore
    ;   choose_best_alphabeta(Rest, State, Depth, Perspective, NewAlpha, Beta, TempBestMove, TempBestScore, BestMove, BestScore)
    ).

alphabeta_value(State, Depth, Perspective, _Alpha, _Beta, Score) :-
    (   Depth =< 0
    ;   terminal:terminal(State)
    ),
    !,
    evaluate:evaluate(State, Perspective, Score).
alphabeta_value(State, Depth, Perspective, Alpha, Beta, Score) :-
    moves:legal_moves(State, Moves),
    Moves \== [],
    state:current_turn(State, Turn),
    Depth1 is Depth - 1,
    (   Turn == Perspective
    ->  max_value(Moves, State, Depth1, Perspective, Alpha, Beta, -1000000000, Score)
    ;   min_value(Moves, State, Depth1, Perspective, Alpha, Beta, 1000000000, Score)
    ).

max_value([], _State, _Depth, _Perspective, _Alpha, _Beta, Value, Value).
max_value([Move|Rest], State, Depth, Perspective, Alpha, Beta, Current, Value) :-
    bt_apply:apply_move(State, Move, NextState),
    alphabeta_value(NextState, Depth, Perspective, Alpha, Beta, Score),
    NewCurrent is max(Current, Score),
    NewAlpha is max(Alpha, NewCurrent),
    (   NewAlpha >= Beta
    ->  Value = NewCurrent
    ;   max_value(Rest, State, Depth, Perspective, NewAlpha, Beta, NewCurrent, Value)
    ).

min_value([], _State, _Depth, _Perspective, _Alpha, _Beta, Value, Value).
min_value([Move|Rest], State, Depth, Perspective, Alpha, Beta, Current, Value) :-
    bt_apply:apply_move(State, Move, NextState),
    alphabeta_value(NextState, Depth, Perspective, Alpha, Beta, Score),
    NewCurrent is min(Current, Score),
    NewBeta is min(Beta, NewCurrent),
    (   Alpha >= NewBeta
    ->  Value = NewCurrent
    ;   min_value(Rest, State, Depth, Perspective, Alpha, NewBeta, NewCurrent, Value)
    ).
