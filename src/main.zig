const std = @import("std");
const zlua = @import("zlua");
var debug_allocator = std.heap.DebugAllocator(.{}){};
const dba = debug_allocator.allocator();

pub fn main(init: std.process.Init) !void {
    defer _ = debug_allocator.deinit();
    const io = init.io;
    var lua = try zlua.Lua.init(dba);
    defer lua.deinit();

    var stdout_writer = std.Io.File.stdout().writer(io, &.{});
    const stdout = &stdout_writer.interface;
    _ = stdout;

    lua.openLibs();

    lua.doString("print('hello from lua :)')") catch |err| {
        const message = lua.toString(-1) catch @errorName(err);
        std.debug.print("Lua error: {s}\n", .{message});
        return err;
    };
}
