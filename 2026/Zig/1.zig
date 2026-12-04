//! Find the three most and three least common ID's, then find the product of each set.
const std = @import("std");
const Io = std.Io;

pub fn main(init: std.process.Init) !void {
    const io: Io = init.io;
    const arena: std.mem.Allocator = init.arena.allocator();
    const args: []const [:0]const u8 = try init.minimal.args.toSlice(arena);

    if (args.len < 2) return error.MissingFilePath;
    const path: [:0]const u8 = args[1];

    var stdout_buffer: [1024]u8 = undefined;
    var stdout_file_writer: Io.File.Writer = .init(.stdout(), io, &stdout_buffer);
    const stdout_writer: *Io.Writer = &stdout_file_writer.interface;

    const file: []u8 = try Io.Dir.readFileAlloc(
        .cwd(),
        io,
        path,
        arena,
        .unlimited,
    );

    var nums = std.mem.tokenizeAny(u8, file, "\r\n");
    var hash_map: std.StringArrayHashMapUnmanaged(u16) = .empty;

    // Create a frequency map of values.
    var index: usize = 0;
    while (nums.next()) |num| : (index += 1) {
        const result = try hash_map.getOrPut(arena, num);
        if (result.found_existing) {
            result.value_ptr.* += 1;
        } else {
            result.value_ptr.* = 1;
        }
    }

    const keys: [][]const u8 = hash_map.keys();
    const values: []u16 = hash_map.values();

    const SortContext = struct {
        values: []const u16,

        pub fn lessThan(ctx: @This(), a_index: usize, b_index: usize) bool {
            return ctx.values[a_index] > ctx.values[b_index];
        }
    };
    hash_map.sort(SortContext{ .values = values});

    var top_product: u32 = 1;
    var bot_product: u32 = 1;

    var idx: usize = 0;
    while (idx < 3) : (idx += 1) {
        top_product *= try std.fmt.parseInt(u32, keys[idx], 10);
    }

    idx = hash_map.count() - 1;
    while (idx > hash_map.count() - 4) : (idx -= 1) {
        bot_product *= try std.fmt.parseInt(u32, keys[idx], 10);
    }

    try stdout_writer.print(
        "Three most common product: {d}\nThree least common product: {d}\n",
        .{ top_product, bot_product },
    );

    try stdout_writer.flush();
    std.process.cleanExit(io);
}
