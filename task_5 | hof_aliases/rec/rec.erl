-module(rec).
-export([fac/1, test/0]).

fac(N) when N >= 0 ->
  fac_tail(N, 1).

fac_tail(0, Acc) -> Acc;
fac_tail(N, Acc) when N > 0 -> fac_tail(N - 1, N * Acc).

test() ->
  io:format("Result 1: ~p~n", [fac(10)]),
  io:format("Result 2: ~p~n", [fac(0)]).