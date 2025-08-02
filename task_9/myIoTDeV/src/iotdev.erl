-module(iotdev).

-export([start_link/0, stop/0]).
-export([init/1, terminate/2, handle_call/3, handle_cast/2]).
-export([add_device/1, delete_device/1, update_device/1, lookup_device/1]).

-behaivor(gen_server).

-include("iotdev.hrl").

-spec start_link() -> {ok, pid()}.
start_link() ->
  gen_server:start_link({local, ?MODULE}, ?MODULE, [], []).

stop() ->
    gen_server:cast(?MODULE, stop).

%% Client API

-spec add_device(#device{}) -> ok | {error, term()}.
add_device(Device = #device{}) ->
  gen_server:call(?MODULE, {add_device, Device}).

-spec delete_device(dev_id()) -> ok | {error, term()}.
delete_device(Id) ->
  gen_server:call(?MODULE, {delete_device, Id}).

-spec update_device(#device{}) -> ok | {error, term()}.
update_device(Device = #device{}) ->
  gen_server:call(?MODULE, {update_device, Device}).

-spec lookup_device(dev_id()) -> {ok, #device{}} | {error, not_found}.
lookup_device(Id) ->
  gen_server:call(?MODULE, {lookup_device, Id}).

%% Callback Func

-spec init([]) -> {ok, #{}}.
init([]) ->
    Config = conf_reader:read_config("config/config.json"),
    DetsPath = conf_reader:dev_conf_dets_path(Config),
    iotdev_db:create_tables(DetsPath),
    iotdev_db:restore_backup(),
    {ok, #{}}.

terminate(_Reason, _State) ->
  iotdev_db:close_tables().

handle_cast(stop, State) ->
  {stop, normal, State}.

handle_call({add_device, Device}, _From, State) ->
  Reply = iotdev_db:add_device(Device),
  {reply, Reply, State};

handle_call({delete_device, Id}, _From, State) ->
  Reply = iotdev_db:delete_device(Id),
  {reply, Reply, State};

handle_call({update_device, Device}, _From, State) ->
    Reply = iotdev_db:update_device(Device),
    {reply, Reply, State};

handle_call({lookup_device, Id}, _From, State) ->
    Reply = iotdev_db:lookup_id(Id),
    {reply, Reply, State}.