const std = @import("std");
const zlua = @import("zlua");

pub fn run(lua: *zlua.Lua) !void {
    const base = lua.getTop();
    defer lua.setTop(base);

    lua.doFile("./src/config.lua") catch |err| {
        const message = lua.toString(-1) catch @errorName(err);
        std.debug.print("Lua error: {s}\n", .{message});
        return err;
    };

    lua.pushNil();

    while (lua.next(-2)) {
        defer lua.pop(1);
        const key = try lua.toString(-2);
        const value = try lua.toString(-1);

        std.debug.print("key = {s}, value = {s}\n", .{key,value});
    }
}
