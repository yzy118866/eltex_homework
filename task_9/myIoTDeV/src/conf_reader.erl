-module(conf_reader).

-export([read_config/1, dev_conf_dets_path/1]).

%% https://github.com/talentdeficit/jsx

-spec read_config(string()) -> map() | {error, invalid_json | file_read_error}.
read_config(Filename) ->
    case file:read_file(Filename) of
        {ok, Binary} ->
            try jsx:decode(Binary, [return_maps]) of
                ConfigJson ->
                    ConfigJson
            catch
                _:_Error ->
                    io:format("Ошибка при парсинге JSON.~n"),
                    {error, invalid_json}
            end;
        {error, Reason} ->
            io:format("Ошибка при чтении файла: ~p~n", [Reason]),
            {error, file_read_error}
    end.

-spec dev_conf_dets_path(map()) -> binary().
dev_conf_dets_path(#{<<"dets_path">> := Path}) -> Path.