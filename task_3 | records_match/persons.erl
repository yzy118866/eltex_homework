-module(persons).
-export([get_persons/0]).

-record(person, {id, name, age, gender}).

get_persons() -> [

  #person{id = 1, name = "Mike", age = 23, gender = male},
  #person{id = 2, name = "Kate", age = 17, gender = female},
  #person{id = 3, name = "John", age = 19, gender = male},
  #person{id = 4, name = "Ivan", age = 29, gender = male}

].
% задание 1 // как и сказано, беру данные из прошлого задания

% Eshell V15.2 (press Ctrl+G to abort, type help(). for help)

% 1> c(persons).
% {ok,persons}

% 2> Persons = persons:get_persons().
% [{person,1,"Mike",23,male},
%  {person,2,"Kate",17,female},
%  {person,3,"John",19,male},
%  {person,4,"Ivan",29,male}]

% 3> [First | Rest] = Persons.
% [{person,1,"Mike",23,male},
%  {person,2,"Kate",17,female},
%  {person,3,"John",19,male},
%  {person,4,"Ivan",29,male}]

% 4> First.
% {person,1,"Mike",23,male}       // извлекли(применили pattern mathing) голову как First

% 5> Rest.
% [{person,2,"Kate",17,female},
%  {person,3,"John",19,male},
%  {person,4,"Ivan",29,male}]     // заматчили хвост как Rest

% 6> [Second | Rest1] = Rest.
% [{person,2,"Kate",17,female},
%  {person,3,"John",19,male},
%  {person,4,"Ivan",29,male}]

% 7> Second.
% {person,2,"Kate",17,female}     // новый список из хвоста Persons, извлекли голову как Second

% 8> Rest.
% [{person,2,"Kate",17,female},
%  {person,3,"John",19,male},
%  {person,4,"Ivan",29,male}]     // заматчили новый список из хвоста Persons

% 9> Rest1.
% [{person,3,"John",19,male},{person,4,"Ivan",29,male}]     // заматчили хвост как Rest1 

% 5> [Third, Fourth | Rest2] = Rest1.
% [{person,3,"John",19,male},{person,4,"Ivan",29,male}]     // Rest1 это новый список, в котором у нас осталось 2 элемента, мы их извлекли и заматчили

% 6> Third.
% {person,3,"John",19,male}       // извлекли то, что присвоили

% 7> Fourth.
% {person,4,"Ivan",29,male}       // извлекли то, что присвоили

% 8> Rest2.
% []                              // в списке больше не осталось элементов, поэтому хвост пустой

% 6> Persons.
% [{person,1,"Mike",23,male},
%  {person,2,"Kate",17,female},
%  {person,3,"John",19,male},
%  {person,4,"Ivan",29,male}]