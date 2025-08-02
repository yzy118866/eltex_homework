-module(iotdev_db).

-export([create_tables/1, close_tables/0, add_device/1, update_device/1,
        delete_device/1, lookup_id/1, restore_backup/0]).

-include("iotdev.hrl").

-spec create_tables(binary()) -> {ok, dets:table()} | {error, term()}.
create_tables(FileName) ->
    ets:new(iotRam, [named_table, {keypos, #device.id}]),
    FileNameStr = binary_to_list(FileName),
    dets:open_file(iotDisk, [{file, FileNameStr}, {keypos, #device.id}]).

-spec close_tables() -> ok.
close_tables() ->
  ets:delete(iotRam),
  dets:close(iotDisk).

-spec add_device(#device{}) -> ok.
add_device(Dev) ->
  update_device(Dev).

-spec update_device(#device{}) -> ok.
update_device(Dev) ->
  ets:insert(iotRam, Dev),
  dets:insert(iotDisk, Dev),
  ok.

-spec delete_device(dev_id()) -> ok.
delete_device(Id) ->
  ets:delete(iotRam, Id),
  dets:delete(iotDisk, Id),
  ok.

-spec lookup_id(dev_id()) -> {ok, #device{}} | {error, not_found}.
lookup_id(Id) ->
  case ets:lookup(iotRam, Id) of
    [Dev] ->
      {ok, Dev};
      [] ->
        {error, not_found}
  end.

-spec restore_backup() -> ok | {error, term()}.
restore_backup() ->
    Insert = fun(#device{id = _Id} = Dev) ->
                 ets:insert(iotRam, Dev),
                 continue
             end,
    dets:traverse(iotDisk, Insert).