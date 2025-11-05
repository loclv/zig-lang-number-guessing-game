# Number Guessing Game

A fun number guessing game built with Zig! The computer picks a random number between 1 and 100, and you have to guess it with hints along the way.

## How to Play

1. The game will pick a random number between 1 and 100
2. You have 10 attempts to guess the correct number
3. After each guess, you'll get a hint:
   - "Too low!" - try a higher number
   - "Too high!" - try a lower number
4. If you guess correctly, you win! 🎉
5. If you run out of attempts, the game reveals the number
6. You can choose to play again

## Prerequisites

- Zig 0.15.2 or later

## Building and Running

```bash
# Build the game
zig build

# Run the game
zig build run
```

## Features

- ✅ Random number generation
- ✅ Interactive gameplay with input validation
- ✅ Attempt tracking and scoring
- ✅ Play again functionality
- ✅ Comprehensive tests
- ✅ Cross-platform compatibility

## Game Controls

- Enter numbers between 1-100 when prompted
- Type 'y' or 'n' when asked to play again
- Press Ctrl+C to exit at any time

## Project Structure

```text
zig-game/
├── src/
│   ├── main.zig          # Application entry point
│   ├── root.zig          # Main game logic and NumberGuessingGame struct
│   └── utils/
│       └── number.zig    # Number utility functions (random, range checking)
├── build.zig             # Build configuration
├── build.zig.zon         # Package dependencies
├── README.md             # This file
└── .gitignore           # Git ignore rules
```

## Technical Details

### Random Number Generation

The game uses a custom xorshift pseudo-random number generator implemented in `src/utils/number.zig`. This provides better randomness than simple timestamp modulo and is reusable across the application.

### Input Handling

- Reads from stdin with proper error handling
- Validates numeric input and range checking
- Handles EOF and interrupted input gracefully

### Game Architecture

- `NumberGuessingGame` struct encapsulates all game state
- Clean separation between game logic and I/O operations
- Comprehensive error handling throughout

## Development

### Running Tests

```bash
zig build test
```

The game includes comprehensive tests for:

- Game initialization
- Guess result logic
- Win/lose conditions
- Input validation

### Code Quality

- **Memory Safe**: No manual memory management required
- **Error Safe**: All operations properly handle potential errors
- **Cross-platform**: Works on all platforms supported by Zig
- **Well-tested**: High test coverage for critical functionality

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass (`zig build test`)
6. Commit your changes (`git commit -am 'Add amazing feature'`)
7. Push to the branch (`git push origin feature/amazing-feature`)
8. Open a Pull Request

## License

This project is open source and available under the [MIT License](LICENSE).

## Acknowledgments

- Built with [Zig](https://ziglang.org/) programming language
- Inspired by classic number guessing games
- Thanks to the Zig community for excellent documentation and tooling