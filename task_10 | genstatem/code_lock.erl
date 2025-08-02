-module(code_lock).
-behaviour(gen_statem).

-define(NAME, code_lock_3).

-include_lib("stdlib/include/gen_statem.hrl").

-export([start_link/2,stop/0]).
-export([button/1,set_lock_button/1, change_code/1]).
-export([init/1,callback_mode/0,terminate/3]).
-export([handle_event/4]).

-spec start_link(list(integer()), term()) -> gen_statem:start_ret().
start_link(Code, LockButton) ->
    gen_statem:start_link(
        {local,?NAME}, ?MODULE, {Code,LockButton}, []).

stop() ->
    gen_statem:stop(?NAME).

-spec button(integer()) -> ok.
button(Button) ->
    gen_statem:cast(?NAME, {button,Button}).

-spec set_lock_button(term()) -> term().
set_lock_button(LockButton) ->
    gen_statem:call(?NAME, {set_lock_button,LockButton}).

-spec change_code(list(integer())) -> ok.
change_code(NewCode) ->
    gen_statem:call(?NAME, {change_code, NewCode}).

-spec init(tuple(list(integer), any())) -> gen_statem:init_result({locked, term()}).
init({Code,LockButton}) ->
    process_flag(trap_exit, true),
    Data = #{code => Code, length => length(Code), buttons => [], attempts => 3},
    {ok, {locked,LockButton}, Data}.

-spec callback_mode() -> gen_statem:callback_mode_result().
callback_mode() ->
    [handle_event_function,state_enter].

%% State: locked
-spec handle_event(
    EventType :: enter | state_timeout | cast | {call, From :: term()},
    EventContent :: term(),
    State :: {locked | open | suspended, term()},
    Data :: map()
    ) -> gen_statem:event_handler_result({locked | open | suspended, term()}).

handle_event(enter, _OldState, {locked,_}, Data) ->
    do_lock(),
    {keep_state, Data#{buttons := []}};
handle_event(state_timeout, button, {locked,_}, Data) ->
    {keep_state, Data#{buttons := []}};
handle_event(
  cast, {button,Button}, {locked,LockButton},
  #{code := Code, length := Length, buttons := Buttons, attempts := Attempts} = Data) ->
    NewButtons =
        case length(Buttons) < Length of
            true -> Buttons ++ [Button];
            false -> tl(Buttons) ++ [Button]
        end,
    case length(NewButtons) =:= Length of
        true ->
            case NewButtons =:= Code of
                true ->
                    {next_state, {open,LockButton}, Data#{buttons => [], attempts => 3}};
                false when Attempts =:= 1 ->
                    {next_state, {suspended,LockButton}, Data#{buttons => [], attempts => 3}};
                false ->
                    {keep_state, Data#{buttons => [], attempts => Attempts - 1},
                    [{state_timeout, 30_000, button}]}
            end;
        false ->
            {keep_state, Data#{buttons => NewButtons}}
    end;
    %%

%% State: suspended
handle_event(enter, _OldState, {suspended, _}, _Data) ->
    do_suspended(),
    {keep_state_and_data,
     [{state_timeout, 10_000, lock}]};
handle_event(state_timeout, lock, {suspended,LockButton}, Data) ->
    {next_state, {locked,LockButton}, Data};
handle_event(cast, {button,_}, {suspended,_}, _Data) ->
    io:format("Suspensed, please wait~n"),
    {keep_state, _Data};
%%

%% State: open
handle_event(enter, _OldState, {open,_}, _Data) ->
    do_unlock(),
    {keep_state_and_data,
     [{state_timeout,40_000,lock}]}; % Time in milliseconds
handle_event(state_timeout, lock, {open,LockButton}, Data) ->
    {next_state, {locked,LockButton}, Data};
handle_event(cast, {button,LockButton}, {open,LockButton}, Data) ->
    {next_state, {locked,LockButton}, Data};
handle_event(cast, {button,_}, {open,_}, _Data) ->
    {keep_state_and_data,[postpone]};
handle_event({call,From}, {change_code,NewCode}, {open,_LockButton}, Data) ->
    {keep_state, Data#{code => NewCode, length => length(NewCode)},
     [{reply, From, ok}]};
%%

%% Common events
handle_event(
  {call,From}, {set_lock_button,NewLockButton},
  {StateName,OldLockButton}, Data) ->
    {next_state, {StateName,NewLockButton}, Data,
     [{reply,From,OldLockButton}]}.

do_lock() ->
    io:format("Locked~n", []).
do_unlock() ->
    io:format("Open~n", []).
do_suspended() ->
    io:format("Suspended on 10 seconds~n", []).

-spec terminate(term(), atom(), term()) -> ok.
terminate(_Reason, State, _Data) ->
    State =/= locked andalso do_lock(),
    ok.
