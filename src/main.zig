const std = @import("std");
var debug_allocator = std.heap.DebugAllocator(.{}){};
const dba = debug_allocator.allocator();

pub fn main(init: std.process.Init) !void {
    defer _ = debug_allocator.deinit();
    const io = init.io;

    var stdout_writer = std.Io.File.stdout().writer(io, &.{});
    const stdout = &stdout_writer.interface;

    try stdout.print("Hello, World!", .{});
}
