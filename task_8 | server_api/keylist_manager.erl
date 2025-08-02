%%% @doc A manager (server) that implements the dynamic creation of new processes at the user's request.
%%%
%%% @author Stepakin Matvey
-module(keylist_manager).

-include("keylist.hrl").

-export([loop/1, start/0, init/0]).
-export([start_child/1, stop_child/1, stop/0, get_state/0]).

%% @doc Starts the keylist manager server.
%%
%% @returns A tuple containing:
%%   - 'ok' atom
%%   - Server PID
%%   - Monitor reference for the server process
-spec start() -> {ok, pid(), reference()}.
start() ->
  ServerPid = spawn(?MODULE, init, []),
  register(?MODULE, ServerPid),
  MonitorRef = erlang:monitor(process, ServerPid),
  {ok, ServerPid, MonitorRef}.

%% @doc Initializes the manager process.
%%
%% Configures the process to trap exit signals and enters the main loop.
%% This function is not meant to be called directly - use 'start/0' instead.
%% @private
-spec init() -> no_return().
init() ->
  process_flag(trap_exit, true),
  loop(#state{}).

%% @doc Main server loop maintaining the process state.
%%
%% Handles the following messages:
%% - Start new child process
%% - Stop existing child process
%% - Get current state
%% - Process termination notifications
%% - Server shutdown
%%
%% @param State Current server state
%% @private
-spec loop(state()) -> no_return().
loop(State = #state{}) ->
  receive
    {From, start_child, Params} when is_map(Params) ->
      Name = maps:get(name, Params),
      Restart = maps:get(restart, Params, temporary),
      case whereis(Name) of
        undefined ->
          {ok, Pid} = keylist:start_link(Name),
          NewChildren = [{Name, Pid} | State#state.children],
          NewPermanent =
            case Restart of
              permanent ->
                [Pid | State#state.permanent];
              temporary -> State#state.permanent
            end,
          NewState = State#state{children = NewChildren, permanent = NewPermanent},
          From ! {ok, Pid},
          loop(NewState);
        Pid when is_pid(Pid)->
          NewChildren = [{Name, Pid} | State#state.children],
          NewPermanent =
            case Restart of
              permanent ->
                [Pid | State#state.permanent];
              temporary -> State#state.permanent
            end,
          NewState = State#state{children = NewChildren, permanent = NewPermanent},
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
          NewPermanent = lists:delete(Pid, State#state.permanent),
          NewState = State#state{children = NewChildren, permanent = NewPermanent},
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
      case lists:keyfind(Pid, 2, State#state.children) of
        {Name, Pid} ->
          NewChildren = lists:keydelete(Name, 1, State#state.children),
          case lists:member(Pid, State#state.permanent) of
            true ->
              {ok, NewPid} = keylist:start_link(Name),
              NewPermanent = [NewPid | lists:delete(Pid, State#state.permanent)],
              NewState = State#state{children = [{Name, NewPid} | NewChildren], permanent = NewPermanent},
              loop(NewState);
            false ->
              io:format("Process ~p exited, Reason: ~p~n", [Pid, Reason]),
              NewState = State#state{children = NewChildren, permanent = lists:delete(Pid, State#state.permanent)},
              loop(NewState)
          end;
        false ->
          loop(State)
      end
  end.

%%% Client API %%%

%% @doc Starts a new child process with certain parameters.
%%
%% @param Params Map with process parameters:
%%   - name: atom() - Registered name of the process
%%   - restart: permanent | temporary - Restart strategy
%%
%% @returns ok (the actual PID is sent as a message reply)
-spec start_child(#{name => atom(), restart => permanent | temporary}) -> ok.
start_child(Params) ->
  ?MODULE ! {self(), start_child, Params},
  ok.

%% @doc Stops a child process by name.
%%
%% @param Registered name of the process.
%%
%% @returns ok (Sends a message to the loop)
-spec stop_child(atom()) -> ok.
stop_child(Name) ->
  ?MODULE ! {self(), stop_child, Name},
  ok.

%% @doc terminates the server process (manager).
%%
%% @returns Sends a completion message to the loop
-spec stop() -> ok.
stop() ->
  ?MODULE ! stop,
  ok.

%% @doc Returns the list of names and PIDs of running child processes.
%%
%% The result is sent as a message {ok, Names} where Names is
%% a list of {Name, Pid} tuples.
%%
%% @returns ok (the state is sent as a message reply)
-spec get_state() -> ok.
get_state() ->
  ?MODULE ! {self(), get_state},
  ok.