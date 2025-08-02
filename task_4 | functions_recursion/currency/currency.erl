-module(currency).
-export([to_rub_2/1, to_rub_3/1, test/0]).

-include("currency_rate.hrl").

test() ->
  Currencies = [{usd, 100}, {peso, 12}, {yene, 30}, {euro, -15}],
  lists:map(fun to_rub_2/1, Currencies).

to_rub_2({Type, Amount} = Arg) ->
  Result = 
    case Arg of
      {usd, Amount} ->
        io:format("Convert ~p to rub, amount ~p~n", [usd, Amount]),
          {ok, ?RATE_USD_RUB * Amount};
      {peso, Amount} ->
        io:format("Convert ~p to rub, amount ~p~n", [peso, Amount]),
          {ok, ?RATE_PESO_RUB * Amount};
      {yene, Amount} ->
        io:format("Convert ~p to rub, amount ~p~n", [yene, Amount]),
          {ok, ?RATE_YENE_RUB * Amount};
      {euro, Amount} ->
        io:format("Convert ~p to rub, amount ~p~n", [euro, Amount]),
          {ok, ?RATE_EURO_RUB * Amount};
      Error ->
        io:format("Can't convert to rub, error ~p~n", [Error]),
        {error, badarg}
      end,
    io:format("Converted ~p to rub, amount ~p, Result ~p~n",
      [Type, Amount, Result]),
    Result.

to_rub_3(Arg) ->
  case Arg of
    {usd, Amount} when is_integer(Amount), Amount > 0 ->
      io:format("Convert ~p to rub, amount ~p~n", [usd, Amount]),
      {ok, ?RATE_USD_RUB * Amount};
    {peso, Amount} when is_integer(Amount), Amount > 0 ->
      io:format("Convert ~p to rub, amount ~p~n", [peso, Amount]),
      {ok, ?RATE_PESO_RUB * Amount};
    {yene, Amount} when is_integer(Amount), Amount > 0 ->
      io:format("Convert ~p to rub, amount ~p~n", [yene, Amount]),
      {ok, ?RATE_YENE_RUB * Amount};
    {euro, Amount} when is_integer(Amount), Amount > 0 ->
      io:format("Convert ~p to rub, amount ~p~n", [euro, Amount]),
      {ok, ?RATE_EURO_RUB * Amount};
    Error ->
      io:format("Can't convert to rub, error ~p~n", [Error]),
      {error, badarg}
    end.