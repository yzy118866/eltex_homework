% 1 задание

-module(persons).
-export([get_persons/0]).

-record(person, {id, name, age, gender}).

get_persons() -> [

  #person{id = 1, name = "Mike", age = 23, gender = male},
  #person{id = 2, name = "Kate", age = 17, gender = female},
  #person{id = 3, name = "John", age = 19, gender = male},
  #person{id = 4, name = "Ivan", age = 29, gender = male}

].

% 2 задание

% Erlang/OTP 27 [erts-15.2] [source] [64-bit] [smp:4:4] [ds:4:4:10] [async-threads:1] [jit:ns]

% Eshell V15.2 (press Ctrl+G to abort, type help(). for help)
% 1> c(persons).
% {ok,persons}

% 2> l(persons).
% {module,persons}

% 3> Persons = persons:get_persons().
% [{person,1,"Mike",23,male},
%  {person,2,"Kate",17,female},
%  {person,3,"John",19,male},
%  {person,4,"Ivan",29,male}]

% 3 задание

% NewPerson = {person, 5, "Carl", 41, male}.
% {person,5,"Carl",41,male}

% 4 задание

% [Persons | [NewPerson]].
% [[{person,1,"Mike",23,male},
%   {person,2,"Kate",17,female},
%   {person,3,"John",19,male},
%   {person,4,"Ivan",29,male}],
%  {person,5,"Carl",41,male}]

% мы получили новый список со списком внутри, где head это Persons, а NewPerson хвост

% 6> [NewPerson | Persons].
% [{person,5,"Carl",41,male},
%  {person,1,"Mike",23,male},
%  {person,2,"Kate",17,female},
%  {person,3,"John",19,male},
%  {person,4,"Ivan",29,male}]

% список где head это NewPerson, а Persons хвост

% 7> NewPerson ++ Persons.
% ** exception error: bad argument
%      in operator  ++/2
%         called as {person,5,"Carl",41,male} ++ [{person,1,"Mike",23,male},
%                                                 {person,2,"Kate",17,female},
%                                                 {person,3,"John",19,male},
%                                                 {person,4,"Ivan",29,male}]

% получили ошибку потому что NewPerson это кортеж, конкатенация работает только если оба типа данных список

% 8> [NewPerson] ++ Persons.
% [{person,5,"Carl",41,male},
%  {person,1,"Mike",23,male},
%  {person,2,"Kate",17,female},
%  {person,3,"John",19,male},
%  {person,4,"Ivan",29,male}]

% получили список, т.к записали NewPerson в виде списка, конкатенация сработала

% 9> [NewPerson] + Persons.
% ** exception error: an error occurred when evaluating an arithmetic expression
%      in operator  +/2
%         called as [{person,5,"Carl",41,male}] + [{person,1,"Mike",23,male},
%                                                  {person,2,"Kate",17,female},
%                                                  {person,3,"John",19,male},
%                                                  {person,4,"Ivan",29,male}]

% в пятом получили ошибку, потому что оператор + используется для типов number

% 10> Persons.
% [{person,1,"Mike",23,male},
%  {person,2,"Kate",17,female},
%  {person,3,"John",19,male},
%  {person,4,"Ivan",29,male}]

% просто получили значение присвоенное переменной Persons

% задание 5

% 11> +10.
% 10

% 12> -10.
% -10

% 13> 1+11.
% 12

% 14> 8 / 2.
% 4.0

% 15> 9 div 2.
% 4

% 16> 7 rem 2.
% 1

% 17> 2#10 band 2#01.
% 0

% 18> a + 10.
% ** exception error: an error occurred when evaluating an arithmetic expression
%      in operator  +/2
%         called as a + 10

% получили ошибку, оператор + только для типов number

% 19> 1 bsl (1 bsl 64).
% ** exception error: a system limit has been reached
%      in operator  bsl/2
%         called as 1 bsl 18446744073709551616

% получили ошибку, слишком большое число на выводе, займёт очень много памяти

% 20> 100 < false.
% true

% задание 6

% 21> "Night".
% "Night"

% 22> [$N, $i, $g, $h, $t].
% "Night"

% 23> <<"Night">>.
% <<"Night">>

% 24> [78,105,103,104,116].
% "Night"

% 25> q().
% ok