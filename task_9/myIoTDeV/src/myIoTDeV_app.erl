%%%-------------------------------------------------------------------
%% @doc myIoTDeV public API
%% @end
%%%-------------------------------------------------------------------

-module(myIoTDeV_app).

-behaviour(application).

-export([start/2, stop/1]).

start(_StartType, _StartArgs) ->
    conf_reader:read_config("/config/config.json"),
    myIoTDeV_sup:start_link().

stop(_State) ->
    ok.

%% internal functions
