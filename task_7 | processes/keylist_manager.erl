-module(keylist_manager).

-include("keylist.hrl").

-export([loop/1, start/0, init/0]).

start() ->
  ServerPid = spawn(?MODULE, init, []),
  register(?MODULE, ServerPid),
  MonitorRef = erlang:monitor(process, ServerPid),
  {ok, ServerPid, MonitorRef}.

init() ->
  process_flag(trap_exit, true),
  loop(#state{}).

loop(State = #state{}) ->
  receive
    {From, start_child, Name} ->
      case whereis(Name) of
        undefined ->
          {ok, Pid} = keylist:start_link(Name),
          NewChildren = [{Name, Pid} | State#state.children],
          NewState = State#state{children = NewChildren},
          From ! {ok, Pid},
          loop(NewState);
        Pid when is_pid(Pid)->
          NewChildren = [{Name, Pid} | State#state.children],
          NewState = State#state{children = NewChildren},
          From ! {ok, Pid},
          loop(NewState)
      end;
    {From, stop_child, Name} ->
      case proplists:get_value(Name, State#state.children) of
        undefined ->
          From ! {error, not_found},
          loop(State);
        Pid when is_pid(Pid) ->
          Pid ! stop,
          NewChildren = lists:keydelete(Name, 1, State#state.children),
          NewState = State#state{children = NewChildren},
          From ! ok,
          loop(NewState)
      end;
    stop ->
      ok;
    {From, get_state} ->
      Names = [{Name, Pid} || {Name, Pid} <- State#state.children],
      From ! {ok, Names},
      loop(State);
    {'EXIT', Pid, Reason} ->
      io:format("Process ~p exited, Reason: ~p~n", [Pid, Reason]),
      NewChildren = lists:keydelete(Pid, 2, State#state.children),
      NewState = State#state{children = NewChildren},
      loop(NewState)
  end.