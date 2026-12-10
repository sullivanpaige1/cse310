# Erlang Sudoku

A playable terminal Sudoku game written in Erlang. The game starts with a puzzle, accepts moves from the player, checks each move against Sudoku rules, and keeps running until the board is solved or the player quits.

## Instructions for Build and Use

Steps to build and/or run the software:

1. Install Erlang and make sure `erl` is on your PATH.
2. Open a terminal in the `sprint5` directory.
3. Compile and start the game:

   ```text
   erl
   1> c(sudoku).
   2> sudoku:start().
   ```

Instructions for using the software:

1. Enter moves in the form `set ROW COLUMN VALUE`, for example `set 1 3 4`.
2. Use `hint`, `check`, or `help` at any time.
3. Enter `quit` to exit.

## Development Environment

To recreate the development environment, you need the following software and/or libraries with the specified versions:

* Erlang/OTP with the `erl` shell
* A text editor such as Visual Studio Code with Erlang support

## Useful Websites to Learn More

I found these websites useful in developing this software:

* [Erlang Website](https://en.wikipedia.org/wiki/Erlang_(programming_language))
* [Learn You Some Erlang](https://learnyousomeerlang.com/introduction)

## Future Work

The following items I plan to fix, improve, and/or add to this project in the future:

* [x] Pattern matching in function parameters
* [x] Recursion for board traversal and immutable cell updates
* [x] Guards for validating move ranges
* [x] Lists for the board, rows, columns, and boxes
* [x] Stretch challenge: throwing and handling an exception for malformed commands
