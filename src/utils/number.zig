const std = @import("std");

// Generate a random number between min and max (inclusive)
// Uses xorshift algorithm for better randomness than simple timestamp modulo
pub fn random(min: u32, max: u32) u32 {
    // Use timestamp as seed for randomness
    const seed = @as(u64, @intCast(std.time.timestamp()));

    // Xorshift algorithm - produces better random numbers than simple modulo
    // @see https://en.wikipedia.org/wiki/Xorshift
    // @example seed = 1762619717
    var x: u64 = seed;
    // @example x = 14437652615493
    x ^= x << 13;
    // @example x = 14550345293543
    x ^= x >> 7;
    // @example x = 1907139653130493671
    x ^= x << 17;

    // Convert to desired range: min to max inclusive
    // @example min = 1, max = 100
    // @example range = 100 - 1 + 1 = 100
    // @example x_mod_range = 1907139653130493671 % 100 = 71
    // @example result = 1 + 71 = 72
    return min + @as(u32, @intCast(x % (max - min + 1)));
}

// Clamp a number to be within a specified range
pub fn clamp(value: u32, min: u32, max: u32) u32 {
    if (value < min) return min;
    if (value > max) return max;
    return value;
}

test "random number" {
    const min = 1;
    const max = 100;
    const result = random(min, max);
    std.debug.print("Random number: {}\n", .{result});
    try std.testing.expect(result >= min and result <= max);
}

test "random number range" {
    const min = 1;
    const max = 1;
    const result = random(min, max);
    std.debug.print("Single value random: {}\n", .{result});
    try std.testing.expect(result == min); // Should always be min when min == max
}

test "clamp function" {
    try std.testing.expect(clamp(5, 1, 10) == 5); // Within range
    try std.testing.expect(clamp(0, 1, 10) == 1); // Below min
    try std.testing.expect(clamp(15, 1, 10) == 10); // Above max
    try std.testing.expect(clamp(1, 1, 10) == 1); // At min
    try std.testing.expect(clamp(10, 1, 10) == 10); // At max
}
