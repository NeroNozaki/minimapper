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
    _ = event;
    _ = config;
    @panic("unimplemented");
}

pub fn load(allocator: Allocator,
            lua: *zlua.Lua,
            path: [:0]const u8) !Config {

    _ = allocator;
    _ = lua;
    _ = path;
    @panic("unimplemented");
}
