const std = @import("std");
const lz = @import("libevdev_zig");
const backend = @import("backend");
const engine = @import("engine");
const zlua = @import("zlua");

const Allocator = std.mem.Allocator;
const Io = std.Io;

const InputDevice = backend.InputDevice;
const Event = lz.Event;


pub fn run(
    args: []const []const u8,
    stdout: *std.Io.Writer,
    allocator: Allocator,
    io: Io,
    lua: *zlua.Lua,
    devices: []InputDevice,
) !void {

    var config_path: ?[:0]const u8 = null;
    if (args.len > 0) {
        const null_terminated = try std.mem.concatWithSentinel(
            allocator,
            u8,
            &.{ args[0] },
            0,
        );
        config_path = null_terminated;
    }

    const original = try std.posix.tcgetattr(std.Io.File.stdin().handle);
    var quiet = original;
    quiet.lflag.ECHO = false;
    quiet.lflag.ECHONL = false;

    try std.posix.tcsetattr(std.Io.File.stdin().handle, .NOW, quiet);

    defer {
        std.posix.tcsetattr(std.Io.File.stdin().handle, .NOW, quiet) catch {};
    }

    var listener = backend.Listener.init(allocator, io, devices) catch |err| {
        if (err == error.NoDevices) {
            try stdout.writeAll("no input devices available\n");
            return;
        }
        return err;
    };

    defer listener.deinit(allocator, io);
    var config: ?engine.Config = null;
    errdefer config.?.deinit();

    if (config_path != null)
        config = try engine.load(allocator, lua, config_path.?);

    while (true) {
        const received = listener.next(io) catch |err| {
            if (err == error.NoDevices) {
                try stdout.writeAll("no input devices available\n");
                return;
            }
            return err;
        };


        const dev = &devices[received.device_index];

        switch(received.event.payload) {
            .key => |key| {
                if (config != null) {
                    const old, const new = engine.replace(received.event, &config.?);
                    if (key.state == .press) {
                        try stdout.print(
                            "{s}: old = {}, new = {}\n",
                            .{ dev.displayName(), old.payload.key.code, new.payload.key.code}
                        );
                    }
                } else {
                    if (key.state == .press) {
                        try stdout.print(
                            "{s}: key = {}\n",
                            .{ dev.displayName(), key.code }
                        );
                    }
                }
            },
            else => {},
        }
    }
}
