const std = @import("std");
const zlua = @import("zlua");

pub fn run(lua: *zlua.Lua) !void {
    const config = lua.doFile("./src/config.lua") catch |err| {
        const message = lua.toString(-1) catch @errorName(err);
        std.debug.print("Lua error: {s}\n", .{message});
        return err;
    };

    std.debug.print("{}\n", .{config});
}
