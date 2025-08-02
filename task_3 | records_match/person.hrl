-record(person, {id, name, age, gender}).

% задание 2
% Eshell V15.2 (press Ctrl+G to abort, type help(). for help)

% 1> rr("person.hrl").
% [person]

% 2> Persons = [#person{id = 1,name = "Bob",age = 23,gender = male},
%     #person{id = 2,name = "Kate",age = 20,gender = female},
%     #person{id = 3,name = "Jack",age = 34,gender = male},
%     #person{id = 4,name = "Nata",age = 54,gender = female}].
% [#person{id = 1,name = "Bob",age = 23,gender = male},
%  #person{id = 2,name = "Kate",age = 20,gender = female},
%  #person{id = 3,name = "Jack",age = 34,gender = male},
%  #person{id = 4,name = "Nata",age = 54,gender = female}]

% 3> [FirstPerson | _] = Persons.
% [#person{id = 1,name = "Bob",age = 23,gender = male},
%  #person{id = 2,name = "Kate",age = 20,gender = female},
%  #person{id = 3,name = "Jack",age = 34,gender = male},
%  #person{id = 4,name = "Nata",age = 54,gender = female}]

% 4> FirstPerson.
% #person{id = 1,name = "Bob",age = 23,gender = male}     // извлекли голову и заматчили как FirstPerson

% 5> [_, SecondPerson, _, _] = Persons. 
% [#person{id = 1,name = "Bob",age = 23,gender = male},
%  #person{id = 2,name = "Kate",age = 20,gender = female},
%  #person{id = 3,name = "Jack",age = 34,gender = male},
%  #person{id = 4,name = "Nata",age = 54,gender = female}]

% 6> SecondPerson.
% #person{id = 2,name = "Kate",age = 20,gender = female}   // проигнорировали все элементы кроме второго и заматчили как SecondPerson

% 7> [_, _, SecondPerson | _] = Persons.
% ** exception error: no match of right hand side value 
%                     [#person{id = 1,name = "Bob",age = 23,gender = male},
%                      #person{id = 2,name = "Kate",age = 20,gender = female},    // SecondPerson уже привязан к этой записи
%                      #person{id = 3,name = "Jack",age = 34,gender = male},
%                      #person{id = 4,name = "Nata",age = 54,gender = female}]

% 8> SecondName = SecondPerson#person.name.
% "Kate"                                                    // достали поле name из записи

% 9> SecondAge = SecondPerson#person.age.
% 20                                                        // достали поле age из записи

% 10> SecondName.
% "Kate"

% 11> SecondAge.
% 20

% 12> Persons.
% [#person{id = 1,name = "Bob",age = 23,gender = male},
%  #person{id = 2,name = "Kate",age = 20,gender = female},
%  #person{id = 3,name = "Jack",age = 34,gender = male},
%  #person{id = 4,name = "Nata",age = 54,gender = female}]

% 13> SecondPerson#person{age = 21}.
% #person{id = 2,name = "Kate",age = 21,gender = female}    // создали новую запись на основе SecondPerson

% 14> Persons.
% [#person{id = 1,name = "Bob",age = 23,gender = male},
%  #person{id = 2,name = "Kate",age = 20,gender = female},
%  #person{id = 3,name = "Jack",age = 34,gender = male},
%  #person{id = 4,name = "Nata",age = 54,gender = female}]

% 15> SecondPerson.
% #person{id = 2,name = "Kate",age = 20,gender = female}