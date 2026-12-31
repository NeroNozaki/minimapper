const std = @import("std");
const zlua = @import("zlua");
const lua_run = @import("lua.zig").run;
var debug_allocator = std.heap.DebugAllocator(.{}){};
const dba = debug_allocator.allocator();

const backend = @import("backend");
const monitor = @import("monitor.zig");
const engine = @import("engine");

pub fn main(init: std.process.Init) !void {
    defer _ = debug_allocator.deinit();
    const arena = init.arena.allocator();
    const io = init.io;
    var lua = try zlua.Lua.init(dba);
    defer lua.deinit();

    var stdout_writer = std.Io.File.stdout().writer(io, &.{});
    const stdout = &stdout_writer.interface;

    var args = try init.minimal.args.toSlice(arena);
    args = args[1..];


    // lua.doFile("./hello.lua") catch |err| {
    //     const message = lua.toString(-1) catch @errorName(err);
    //     std.debug.print("Lua error: {s}\n", .{message});
    //     return err;
    // };

    const devices = try backend.listDevices(dba, io);
    defer {
        for (devices) |*dev| dev.deinit(dba, io);
        dba.free(devices);
    }

    if (std.mem.eql(u8, args[0], "lua")) {
        try lua_run(lua);
        return;
    }

    try monitor.run(args, stdout, dba, io, lua, devices);
}
