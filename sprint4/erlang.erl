-module(functional_demo).

-export([
    main/0,
    describe_person/1,
    factorial/1,
    sum_list/1,
    double_numbers/1,
    even_numbers/1,
    list_total/1,
    case_example/1,
    start_server/0
]).

%% 1. Pattern matching in function parameters
describe_person({person, Name, Age}) ->
    io:format("~s is ~p years old.~n", [Name, Age]).

%% 2. Recursion
factorial(0) ->
    1;
factorial(Number) ->
    Number * factorial(Number - 1).

sum_list([]) ->
    0;
sum_list([Head | Tail]) ->
    Head + sum_list(Tail).

%% 3. Guards
absolute_value(Number) when Number >= 0 ->
    Number;
absolute_value(Number) when Number < 0 ->
    -Number.

%% 4. Lists and lambda functions with lists:map
double_numbers(Numbers) ->
    lists:map(
        fun(Number) ->
            Number * 2
        end,
        Numbers
    ).

%% 5. Lambda function with lists:filter
even_numbers(Numbers) ->
    lists:filter(
        fun(Number) ->
            Number rem 2 =:= 0
        end,
        Numbers
    ).

%% Lambda function with lists:foldl
list_total(Numbers) ->
    lists:foldl(
        fun(Number, Total) ->
            Number + Total
        end,
        0,
        Numbers
    ).

%% Stretch challenge: case expression
case_example(Number) ->
    case Number of
        0 ->
            zero;
        Number when Number > 0 ->
            positive;
        _ ->
            negative
    end.

%% Stretch challenge: create a process and send a message
start_server() ->
    Server = spawn(fun server/0),
    Server ! {hello, self()},
    receive
        {reply, Message} ->
            io:format("Server replied: ~s~n", [Message])
    end.

server() ->
    receive
        {hello, Sender} ->
            Sender ! {reply, "Hello from the Erlang process!"}
    end.

%% Demonstrates the functions
main() ->
    describe_person({person, "Paige", 25}),

    io:format("Factorial of 5: ~p~n", [factorial(5)]),

    io:format("Sum of list: ~p~n", [sum_list([1, 2, 3, 4, 5])]),

    io:format("Absolute value: ~p~n", [absolute_value(-10)]),

    io:format(
        "Doubled numbers: ~p~n",
        [double_numbers([1, 2, 3, 4])]
    ),

    io:format(
        "Even numbers: ~p~n",
        [even_numbers([1, 2, 3, 4, 5, 6])]
    ),

    io:format(
        "List total: ~p~n",
        [list_total([10, 20, 30])]
    ),

    io:format(
        "Case result: ~p~n",
        [case_example(-5)]
    ),

    start_server().