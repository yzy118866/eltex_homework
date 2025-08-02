-module(converter).
-include("currency_rate.hrl").
-export([rec_to_rub/1, map_to_rub/1, test/0]).

-ifdef(DEBUG).
-define(LOG_ERROR(Error), io:format("Can't convert to rub, error ~p~n", [Error])).
-else.
-define(LOG_ERROR(Error), ok).
-endif.

rec_to_rub(#conv_info{type=Type, amount=Amount, commission=Commission}) ->
    case Type of
      usd when is_integer(Amount), Amount > 0 ->
        ConvAmount = ?RATE_USD_RUB * Amount,
        CommissionResult = ConvAmount * Commission,
        {ok, ConvAmount - CommissionResult};
      peso when is_integer(Amount), Amount > 0 ->
        ConvAmount = ?RATE_PESO_RUB * Amount,
        CommissionResult = ConvAmount * Commission,
        {ok, ConvAmount - CommissionResult};
      yene when is_integer(Amount), Amount > 0 ->
        ConvAmount = ?RATE_YENE_RUB * Amount,
        CommissionResult = ConvAmount * Commission,
        {ok, ConvAmount - CommissionResult};
      euro when is_integer(Amount), Amount > 0 ->
        ConvAmount = ?RATE_EURO_RUB * Amount,
        CommissionResult = ConvAmount * Commission,
        {ok, ConvAmount - CommissionResult};
      _ ->
        ?LOG_ERROR(Type),
        {error, badarg}
    end.

test() ->
  ResultsRec = lists:map(fun rec_to_rub/1, [
      #conv_info{type = usd, amount = 100, commission = 0.01},
      #conv_info{type = peso, amount = 12, commission = 0.02},
      #conv_info{type = yene, amount = 30, commission = 0.02},
      #conv_info{type = euro, amount = -15, commission = 0.02}
  ]),
  ResultsMap = lists:map(fun map_to_rub/1, [
      #{type => usd, amount => 100, commission => 0.01},
      #{type => peso, amount => 12, commission => 0.02},
      #{type => yene, amount => 30, commission => 0.02},
      #{type => euro, amount => -15, commission => 0.02}
  ]),
  io:format("Results with records:~n~p~n~n", [ResultsRec]),
  io:format("Results with maps:~n~p~n", [ResultsMap]).

map_to_rub(#{type := Type, amount := Amount, commission := Commission}) ->
  case Type of
    usd when is_integer(Amount), Amount > 0 ->
      ConvAmount = ?RATE_USD_RUB * Amount,
      CommissionResult = ConvAmount * Commission,
      {ok, ConvAmount - CommissionResult};
    peso when is_integer(Amount), Amount > 0 ->
      ConvAmount = ?RATE_PESO_RUB * Amount,
      CommissionResult = ConvAmount * Commission,
      {ok, ConvAmount - CommissionResult};
    yene when is_integer(Amount), Amount > 0 ->
      ConvAmount = ?RATE_YENE_RUB * Amount,
      CommissionResult = ConvAmount * Commission,
      {ok, ConvAmount - CommissionResult};
    euro when is_integer(Amount), Amount > 0 ->
      ConvAmount = ?RATE_EURO_RUB * Amount,
      CommissionResult = ConvAmount * Commission,
      {ok, ConvAmount - CommissionResult};
    _ ->
      ?LOG_ERROR(Type),
      {error, badarg}
  end.