%% Supervisor state
-record(state, {children = [] :: list({atom(), pid()}),
                permanent = [] :: list(pid())}).

%% Process data storage
-record(proc_data, {data = #{} :: #{key() => {value(), comment()}}}).

%% Type aliases
-type state() :: #state{}.
-type key() :: any().
-type value() :: any().
-type comment() :: string(). 
-type proc_data() :: #proc_data{}.