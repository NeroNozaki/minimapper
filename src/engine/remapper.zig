const std = @import("std");
const lz = @import("libevdev_zig");
const zlua = @import("zlua");
const backend = @import("backend");

const Allocator = std.mem.Allocator;
const Io = std.Io;

const InputDevice = backend.InputDevice;
const Event = lz.Event;

const Config = struct {
    const Self = @This();
    mappings: std.AutoHashMap(lz.Key, lz.Key),

    pub fn init(allocator: Allocator) Self {
        return .{
            .mappings = std.AutoHashMap(lz.Key, lz.Key).init(allocator),
        };
    }

    pub fn deinit(this: *Self) void {
        this.mappings.deinit();
        this.* = undefined;
    }
};

pub fn replace(event: Event, config: *Config) struct{Event, Event} {
    const new_key: lz.Key = config.mappings.get(event.payload.key.code) orelse event.payload.key.code;
    const replaced = Event.key(new_key, event.payload.key.state);

    return .{event,replaced};
}

pub fn load(allocator: Allocator,
            lua: *zlua.Lua,
            path: [:0]const u8) !Config {

    var config = Config.init(allocator);

    const base = lua.getTop();
    defer lua.setTop(base);

    lua.doFile(path) catch |err| {
        const message = lua.toString(-1) catch @errorName(err);
        std.debug.print("Lua error: {s}\n", .{message});
        return err;
    };

    lua.pushNil();

    while (lua.next(-2)) {
        defer lua.pop(1);
        const key = try toKey(try lua.toString(-2));
        const value = try toKey(try lua.toString(-1));

        try config.mappings.put(key, value);
    }

    return config;
}

fn toKey(key_string: [:0]const u8) error{UnknownKey}!lz.Key {
    const keys = std.StaticStringMap(lz.Key).initComptime(.{
        .{ "q", .key_q },
        .{ "w", .key_w },
        .{ "e", .key_e },
        .{ "r", .key_r },
        .{ "t", .key_t },
        .{ "y", .key_y },
        .{ "u", .key_u },
        .{ "i", .key_i },
        .{ "o", .key_o },
        .{ "p", .key_p },
        .{ "a", .key_a },
        .{ "s", .key_s },
        .{ "d", .key_d },
        .{ "f", .key_f },
        .{ "g", .key_g },
        .{ "h", .key_h },
        .{ "j", .key_j },
        .{ "k", .key_k },
        .{ "l", .key_l },
        .{ "z", .key_z },
        .{ "x", .key_x },
        .{ "c", .key_c },
        .{ "v", .key_v },
        .{ "b", .key_b },
        .{ "n", .key_n },
        .{ "m", .key_m },
        .{ "semicolon", .key_semicolon },
        .{ "slash", .key_slash },
        .{ "apostrophe", .key_apostrophe },
        .{ "enter", .key_enter },
        .{ "space", .key_space },
    });

    return keys.get(key_string) orelse error.UnknownKey;
}
