const std = @import("std");

const Answer = struct { part1: u32, part2: u32 };

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const arena = init.arena.allocator();
    var stdout_buffer: [1024]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(init.io, &stdout_buffer);
    const stdout = &stdout_writer.interface;

    const input = try readFile(io, arena);

    const answer = try processInput(arena, input);

    try stdout.print("Part 1 Answer: {d}\n", .{answer.part1});
    try stdout.print("Part 2 Answer: {d}\n", .{answer.part2});
    try stdout.flush();
}

fn readFile(io: std.Io, allocator: std.mem.Allocator) ![]u8 {
    const cwd = std.Io.Dir.cwd();
    const file = try cwd.openFile(io, "input.txt", .{ .mode = .read_only });
    defer file.close(io);

    const filesize = try file.length(io);

    var buffer: [4096]u8 = undefined;
    var reader = file.reader(io, &buffer);

    const input_buffer = try allocator.alloc(u8, filesize);
    reader.interface.readSliceAll(input_buffer) catch |err| {
        std.log.err("read failed: {}", .{err});
    };

    return input_buffer;
}

fn processInput(allocator: std.mem.Allocator, input: []u8) !Answer {
    var lines = std.mem.tokenizeScalar(u8, input, '\n');

    var id_map: std.AutoHashMap(u32, u32) = .init(allocator);
    var ids: std.ArrayList(u32) = .empty;
    defer id_map.deinit();
    while (lines.next()) |line| {
        const id = try std.fmt.parseUnsigned(u32, line, 10);
        if (!id_map.contains(id)) {
            try id_map.put(id, 1);
            try ids.append(allocator, id);
        } else {
            try id_map.put(id, id_map.get(id).? + 1);
        }
    }

    std.mem.sort(u32, ids.items, id_map, idCountGreaterThan);

    const id_count = id_map.count();

    return .{
        .part1 = ids.items[0] * ids.items[1] * ids.items[2],
        .part2 = ids.items[id_count - 1] * ids.items[id_count - 2] * ids.items[id_count - 3],
    };
}

fn idCountGreaterThan(id_map: std.AutoHashMap(u32, u32), lhs: u32, rhs: u32) bool {
    return id_map.get(lhs).? > id_map.get(rhs).?;
}
