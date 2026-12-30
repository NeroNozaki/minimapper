const std = @import("std");
const lz = @import("libdevdev_zig");
const backend = @import("backend");
const engine = @import("engine");

const Allocator = std.mem.Allocator;
const Io = std.Io;

const InputDevice = backend.InputDevice;
const Event = lz.Event;


pub fn run(
    args: []const []const u8,
    stdout: *std.Io.Writer,
    allocator: Allocator,
    io: Io,
    devices: []InputDevice,
) !void {
    _ = args;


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
                if (key.state == .press) {
                    try stdout.print(
                        "{s}: key = {}\n",
                        .{ dev.displayName(), key.code}
                    );
                }
        },
            else => {},
        }
    }
}
