//! By convention, root.zig is the root source file when making a library.
//! This file contains our Number Guessing Game implementation.

// Import the standard library - this gives us access to useful functions like printing,
// reading input, random number generation, and more.
const std = @import("std");

// A struct (structure) is like a blueprint for creating objects.
// This struct represents our entire number guessing game and holds all its data.
// In Zig, structs are very important - they're used for grouping related data together.
//
// 'pub' means "public" - other files can access this struct
pub const NumberGuessingGame = struct {
    // These are the "fields" or "properties" of our game struct.
    // Each field stores a piece of information about the game state.

    // The secret number the player needs to guess
    target_number: u32,

    // How many guesses the player has made so far
    attempts: u32,

    // Maximum number of guesses allowed (10 in our game)
    max_attempts: u32,

    // Whether the player has won the game
    game_won: bool,

    // Whether the game has ended (either won or lost)
    game_over: bool,

    // The minimum and maximum numbers in our guessing range (1-100)
    min_range: u32,
    max_range: u32,

    // This is a "method" - a function that belongs to our struct.
    // 'pub' means other files can call this function.
    // 'init' is a special name in Zig - it's like a constructor that creates new instances.
    pub fn init(min: u32, max: u32) NumberGuessingGame {
        // We need a random number for the player to guess.
        // std.time.timestamp() gives us the current time as a number we can use as a "seed"
        // for our random number generator. This ensures we get different numbers each time.
        const seed = @as(u64, @intCast(std.time.timestamp()));

        // This is a simple random number algorithm called "xorshift"
        // It's a way to generate pseudo-random numbers using only basic math operations.
        // We start with our seed (time-based number)
        var x: u64 = seed;

        // These three lines are the xorshift algorithm - it "scrambles" our number
        // to make it look random. The numbers 13, 7, and 17 are special values that work well.
        x ^= x << 13;  // XOR with left shift by 13
        x ^= x >> 7;   // XOR with right shift by 7
        x ^= x << 17;  // XOR with left shift by 17

        // Now we convert our "random-looking" number into a number between min and max.
        // x % (max - min + 1) gives us a number from 0 to (max-min)
        // Adding min shifts it to be from min to max.
        const random_number = min + @as(u32, @intCast(x % (max - min + 1)));

        // Return a new NumberGuessingGame struct with all fields initialized.
        // In Zig, we use field names to make it clear what we're setting.
        return NumberGuessingGame{
            .target_number = random_number,  // The secret number
            .attempts = 0,                   // Start with 0 guesses
            .max_attempts = 10,              // Allow up to 10 guesses
            .game_won = false,               // Game not won yet
            .game_over = false,              // Game not over yet
            .min_range = min,                // Store the minimum range
            .max_range = max,                // Store the maximum range
        };
    }

    // This method processes a player's guess and returns whether it's correct, too low, or too high.
    // 'self' is a reference to the current game instance (like 'this' in other languages)
    // The * means it's a pointer - we can modify the game state
    pub fn makeGuess(self: *NumberGuessingGame, guess: u32) GuessResult {
        // Increment the attempts counter each time the player guesses
        self.attempts += 1;

        // Check if the guess is exactly right
        if (guess == self.target_number) {
            // Player won! Update game state and return the result
            self.game_won = true;
            self.game_over = true;
            return .correct;  // This is an "enum literal" - we'll define GuessResult below
        }
        // Check if the guess is too low
        else if (guess < self.target_number) {
            // If this was their last attempt, end the game
            if (self.attempts >= self.max_attempts) {
                self.game_over = true;
            }
            return .too_low;
        }
        // The guess must be too high (since it's not equal and not less than)
        else {
            // If this was their last attempt, end the game
            if (self.attempts >= self.max_attempts) {
                self.game_over = true;
            }
            return .too_high;
        }
    }

    // Helper method to calculate remaining attempts
    pub fn getRemainingAttempts(self: *NumberGuessingGame) u32 {
        // If they've used all attempts, return 0
        if (self.attempts >= self.max_attempts) {
            return 0;
        }
        // Otherwise return how many are left
        return self.max_attempts - self.attempts;
    }

    // Reset the game for a new round (when player wants to play again)
    pub fn reset(self: *NumberGuessingGame) void {
        // Generate a new random number (same algorithm as init)
        const seed = @as(u64, @intCast(std.time.timestamp()));
        var x: u64 = seed;
        x ^= x << 13;
        x ^= x >> 7;
        x ^= x << 17;
        const random_number = self.min_range + @as(u32, @intCast(x % (self.max_range - self.min_range + 1)));

        // Reset all game state back to initial values
        self.target_number = random_number;
        self.attempts = 0;
        self.game_won = false;
        self.game_over = false;
    }
};

// An enum (enumeration) is a type that can only be one of a few specific values.
// This is perfect for representing the result of a guess.
// Enums make our code more readable and prevent bugs.
pub const GuessResult = enum {
    correct,  // Player guessed exactly right
    too_low,  // Player's guess was below the target
    too_high, // Player's guess was above the target
};

// This is the main game function that handles all user interaction.
// The !void return type means it can return an error or void (nothing).
// The ! is Zig's error union - functions that might fail must use this.
pub fn playNumberGuessingGame() !void {
    // Print welcome messages to introduce the game
    std.debug.print("🎯 Welcome to Number Guessing Game!\n", .{});
    std.debug.print("I'm thinking of a number between 1 and 100.\n", .{});
    std.debug.print("You have 10 attempts to guess it!\n\n", .{});

    // Create a new game instance with range 1-100
    var game = NumberGuessingGame.init(1, 100);

    // Create a buffer to store user input. Arrays in Zig have fixed size.
    // [100]u8 means an array of 100 unsigned 8-bit integers (bytes)
    var buffer: [100]u8 = undefined;

    // Get access to standard input (keyboard input from user)
    const stdin = std.fs.File.stdin();

    // Main game loop - continues until the game is over
    while (!game.game_over) {
        // Ask the player for their guess
        std.debug.print("Enter your guess (1-100): ", .{});

        // Read input from the user into our buffer
        // read() returns the number of bytes actually read
        const bytes_read = try stdin.read(&buffer);

        // If we read 0 bytes, it means end-of-file (user pressed Ctrl+D or similar)
        if (bytes_read == 0) break;

        // Convert the bytes to a string and remove whitespace/newlines
        // buffer[0..bytes_read] creates a "slice" - a view into part of the array
        const input = std.mem.trim(u8, buffer[0..bytes_read], "\r\n");

        // Skip empty input (just pressing Enter)
        if (input.len == 0) continue;

        // Try to convert the string to a number
        // parseInt returns an error if the string isn't a valid number
        // 'catch' handles the error case
        const guess = std.fmt.parseInt(u32, input, 10) catch {
            // If parsing failed, show error and continue the loop
            std.debug.print("❌ Please enter a valid number!\n\n", .{});
            continue;
        };

        // Validate that the guess is in range
        if (guess < 1 or guess > 100) {
            std.debug.print("❌ Number must be between 1 and 100!\n\n", .{});
            continue;
        }

        // Process the guess and get the result
        const result = game.makeGuess(guess);

        // Handle the result using a switch statement
        // Switch is like if-else but more readable for multiple options
        switch (result) {
            .correct => {
                // Player won! Show congratulations and the number
                std.debug.print("🎉 Congratulations! You guessed it in {d} attempts!\n", .{game.attempts});
                std.debug.print("The number was: {d}\n\n", .{game.target_number});

                // Ask if they want to play again
                std.debug.print("Would you like to play again? (y/n): ", .{});
                const bytes_read2 = try stdin.read(&buffer);
                if (bytes_read2 > 0) {
                    const response = std.mem.trim(u8, buffer[0..bytes_read2], "\r\n");
                    // Check for both lowercase and uppercase responses
                    if (std.mem.eql(u8, response, "y") or std.mem.eql(u8, response, "Y")) {
                        // Start a new game
                        game.reset();
                        std.debug.print("\n🎯 New game started! Guess the number between 1 and 100.\n\n", .{});
                    } else {
                        // Exit the game
                        break;
                    }
                } else {
                    break;
                }
            },
            .too_low => {
                // Tell player their guess was too low
                std.debug.print("📉 Too low! ", .{});
                if (game.getRemainingAttempts() > 0) {
                    // Show remaining attempts
                    std.debug.print("Try a higher number. ({d} attempts left)\n\n", .{game.getRemainingAttempts()});
                } else {
                    // Game over - player lost
                    std.debug.print("Game over! The number was: {d}\n\n", .{game.target_number});
                    // Ask to play again (same logic as winning case)
                    std.debug.print("Would you like to play again? (y/n): ", .{});
                    const bytes_read3 = try stdin.read(&buffer);
                    if (bytes_read3 > 0) {
                        const response = std.mem.trim(u8, buffer[0..bytes_read3], "\r\n");
                        if (std.mem.eql(u8, response, "y") or std.mem.eql(u8, response, "Y")) {
                            game.reset();
                            std.debug.print("\n🎯 New game started! Guess the number between 1 and 100.\n\n", .{});
                        } else {
                            break;
                        }
                    } else {
                        break;
                    }
                }
            },
            .too_high => {
                // Tell player their guess was too high (similar to too_low logic)
                std.debug.print("📈 Too high! ", .{});
                if (game.getRemainingAttempts() > 0) {
                    std.debug.print("Try a lower number. ({d} attempts left)\n\n", .{game.getRemainingAttempts()});
                } else {
                    std.debug.print("Game over! The number was: {d}\n\n", .{game.target_number});
                    std.debug.print("Would you like to play again? (y/n): ", .{});
                    const bytes_read4 = try stdin.read(&buffer);
                    if (bytes_read4 > 0) {
                        const response = std.mem.trim(u8, buffer[0..bytes_read4], "\r\n");
                        if (std.mem.eql(u8, response, "y") or std.mem.eql(u8, response, "Y")) {
                            game.reset();
                            std.debug.print("\n🎯 New game started! Guess the number between 1 and 100.\n\n", .{});
                        } else {
                            break;
                        }
                    } else {
                        break;
                    }
                }
            },
        }
    }

    // Game is over - show goodbye message
    std.debug.print("\nThanks for playing! 👋\n", .{});
}

// This is the main entry point for our library.
// When someone imports this file, they can call main() to start the game.
// However, in our build.zig, we set main.zig as the executable entry point.
pub fn main() !void {
    try playNumberGuessingGame();
}

// This is an example function showing how to use buffered output.
// It's not used in our game but demonstrates another way to print.
pub fn bufferedPrint() !void {
    // Normally we'd use std.debug.print(), but this shows how to write to stdout directly.
    // stdout is "standard output" - where normal program output goes.
    // stderr is "standard error" - where error messages and debug output goes.
    const stdout = std.io.getStdOut();

    // Write a string to stdout
    try stdout.writeAll("Save the planet. Write Zig.\n");

    // Flush ensures the output is actually written (important for buffered output)
    try stdout.flush();
}

// A simple function that adds two numbers together.
// This demonstrates basic function syntax and is used in tests.
pub fn add(a: i32, b: i32) i32 {
    return a + b;
}

// Tests in Zig are special functions that verify our code works correctly.
// They run when we use 'zig build test' and help catch bugs.
// This test checks that our add function works properly.
test "basic add functionality" {
    // std.testing.expect() checks that something is true
    // If it's false, the test fails and shows an error
    try std.testing.expect(add(3, 7) == 10);
}

// Test that our game initializes correctly
test "number guessing game initialization" {
    // Create a game and check that all initial values are correct
    const game = NumberGuessingGame.init(1, 100);

    // Verify each field has the expected initial value
    try std.testing.expect(game.min_range == 1);
    try std.testing.expect(game.max_range == 100);
    try std.testing.expect(game.attempts == 0);
    try std.testing.expect(game.game_over == false);
    try std.testing.expect(game.game_won == false);
}

// Test that our guessing logic works correctly
test "guess result logic" {
    // Create a game, but set a known target number so we can test predictably
    const game = NumberGuessingGame.init(1, 100);
    var mutable_game = game;  // Make a copy we can modify
    mutable_game.target_number = 50;  // Set target to 50 for testing

    // Test guessing too low
    var result = mutable_game.makeGuess(25);
    try std.testing.expect(result == .too_low);
    try std.testing.expect(mutable_game.attempts == 1);
    try std.testing.expect(mutable_game.game_over == false);

    // Test guessing too high
    result = mutable_game.makeGuess(75);
    try std.testing.expect(result == .too_high);
    try std.testing.expect(mutable_game.attempts == 2);
    try std.testing.expect(mutable_game.game_over == false);

    // Test guessing correctly
    result = mutable_game.makeGuess(50);
    try std.testing.expect(result == .correct);
    try std.testing.expect(mutable_game.attempts == 3);
    try std.testing.expect(mutable_game.game_over == true);
    try std.testing.expect(mutable_game.game_won == true);
}
