%%% @doc A child server for storing key-value pairs with optional comments.
%%%
%%% This module implements a simple key-value store process that can be managed
%%% by a supervisor. Each key maps to a {Value, Comment} tuple.
%%%
%%% @author Stepakin Matvey
-module(keylist).
 
-include("keylist.hrl").

-export([start_link/1, init/1, loop/1]).
-export([add/4, is_member/2, take/2, find/2, delete/2]).

%% @doc Starts the child server.
%%
%% This function is not meant to be called directly - use 'start/0' instead in 'keylist_manager' module.
%%
%% @param Name is child process.
%% @returns A tuple containing:
%% - 'ok' atom
%% - child server PID
%% @private
-spec start_link(atom()) -> {ok, pid()}.
start_link(Name) ->
  Pid = spawn_link(?MODULE, init, [Name]),
  {ok, Pid}.

%% @doc Initializes the child server process.
%%
%% @param Name is child process.
%% @private
-spec init(atom()) -> no_return().
init(Name) ->
  register(Name, self()),
  loop(#proc_data{}).

%% @doc Main child server loop.
%%
%% Handles the following messages:
%% - Add new key-value-comment entries
%% - Check if key exists
%% - Retrieve and remove values
%% - Find values by key
%% - Delete entries
%% - Termination
%%
%% @param ProcData The current process state containing the data map
%% @private
-spec loop(proc_data()) -> no_return().
loop(ProcData = #proc_data{data = Data}) ->
  receive
    {From, add, Key, Value, Comment} ->
      case maps:is_key(Key, Data) of
        true ->
          From ! {error, key_exists},
          loop(ProcData);
        false ->
          NewData = Data#{Key => {Value, Comment}},
          From ! {ok, added},
          loop(ProcData#proc_data{data = NewData})
      end;
    {From, is_member, Key} ->
      From ! maps:is_member(Key, Data),
      loop(ProcData);
    {From, take, Key} ->
      case maps:take(Key, Data) of
        {Value, NewData} ->
          From ! {ok, Value},
          loop(ProcData#proc_data{data = NewData});
        error ->
          From ! {error, no_such_key},
          loop(ProcData)
    end;
    {From, find, Key} ->
      From ! maps:find(Key, Data),
      loop(ProcData);
    {From, delete, Key} ->
      case maps:is_key(Key, Data) of
        true ->
          NewData = maps:remove(Key, Data),
          From ! {ok, NewData},
          loop(ProcData#proc_data{data = NewData});
        false ->
          From ! {error, not_found},
          loop(ProcData)
      end;
    stop ->
      ok
  end.

%%% Client API %%%

%% @doc Adds a new key-value pair with comment to the store.
%%
%% @param Name The registered name of the process
%% @param Key The key to add (any Erlang term)
%% @param Value The value to store (any Erlang term)
%% @param Comment String description of the entry
%%
%% @returns ok Returns immediately, check process mailbox for {ok, added} 
%% or {error, key_exists} response
-spec add(atom(), key(), value(), comment()) -> ok.
add(Name, Key, Value, Comment) ->
  Name !  {self(), add, Key, Value, Comment},
  ok.

%% @doc Checks if a key exists in the store.
%%
%% @param Name The registered name of the process
%% @param Key The key to check
%%
%% @returns ok Returns immediately, check process mailbox for boolean response
-spec is_member(atom(), key()) -> ok.
is_member(Name, Key) ->
  Name ! {self(), is_member, Key},
  ok.

%% @doc Retrieves and removes a value by key.
%%
%% @param Name The registered name of the process
%% @param Key The key to retrieve
%%
%% @returns ok Returns immediately, check process mailbox for:
%% {ok, {Value, Comment}} | {error, no_such_key}
-spec take(atom(), key()) -> ok.
take(Name, Key) ->
  Name ! {self(), take, Key},
  ok.

%% @doc Finds a value by key without removal.
%%
%% @param Name The registered name of the process
%% @param Key The key to find
%%
%% @returns ok Returns immediately, check process mailbox for:
%% {ok, {Value, Comment}} | error
-spec find(atom(), key()) -> ok.
find(Name, Key) ->
  Name ! {self(), find, Key},
  ok.

%% @doc Deletes a key-value pair from the store.
%%
%% @param Name The registered name of the process
%% @param Key The key to delete
%%
%% @returns ok Returns immediately, check process mailbox for:
%% {ok, NewData} | {error, not_found}
-spec delete(atom(), key()) -> ok.
delete(Name, Key) ->
  Name ! {self(), delete, Key},
  ok.