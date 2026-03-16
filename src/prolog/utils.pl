:- module(utils, [
    sort_positions/2,
    remove_one/3,
    replace_one/4,
    pairs_to_positions/2,
    positions_to_pairs/2,
    dict_get_required/3,
    ensure_member/3
]).

sort_positions(Positions, Sorted) :-
    sort(Positions, Sorted).

remove_one(Element, List, Rest) :-
    select(Element, List, Rest).

replace_one(Old, New, List, NewList) :-
    select(Old, List, Temp),
    NewList = [New|Temp].

pairs_to_positions([], []).
pairs_to_positions([[Row, Col]|Rest], [pos(Row, Col)|Positions]) :-
    integer(Row),
    integer(Col),
    pairs_to_positions(Rest, Positions).

positions_to_pairs([], []).
positions_to_pairs([pos(Row, Col)|Rest], [[Row, Col]|Pairs]) :-
    positions_to_pairs(Rest, Pairs).

dict_get_required(Dict, Key, Value) :-
    (   get_dict(Key, Dict, Value)
    ->  true
    ;   throw(error(missing_key(Key), _))
    ).

ensure_member(Value, Allowed, Context) :-
    (   memberchk(Value, Allowed)
    ->  true
    ;   throw(error(domain_error(Context, Value), _))
    ).
