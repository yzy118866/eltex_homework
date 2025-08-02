-module(dup).
-export([dup/1, dup_tail/1, test/0]).

dup([]) -> [];
dup([H | T]) -> [H, H | dup(T)].

dup_tail(List) -> dup_tail(List, []).

dup_tail([], Acc) -> lists:reverse(Acc);
dup_tail([H | T], Acc) -> dup_tail(T, [H, H | Acc]).

test() ->
  io:format("Result 1: ~p~n", [dup([1, 2, 3])]),
  io:format("Result 2: ~p~n", [dup_tail([1, 2, 3])]).