%% Device
-type dev_id() :: number() | atom() | <<>>.
-type name() :: atom() | <<>>.
-type location() :: atom() | <<>>.
-type temperature() :: number().
-type metrics() :: [map()].

-record(device, {
    id,            
    name,          
    location,      
    temperature,   
    metrics = []        
}).