const std = @import("std");
const zlua = @import("zlua");

pub fn run(lua: *zlua.Lua) !void {
    lua.doFile("./src/config.lua") catch |err| {
        const message = lua.toString(-1) catch @errorName(err);
        std.debug.print("Lua error: {s}\n", .{message});
        return err;
    };

    const base = lua.getTop();
    defer lua.setTop(base);

    if (!lua.isTable(-1)) {
        std.debug.print("this is not a table\n", .{});
        return;
    }

    _ = lua.getField(1, "q");

    const value = try lua.toString(-1);

    std.debug.print("{s}\n", .{value});
}
