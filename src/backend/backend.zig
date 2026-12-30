const builtin = @import("builtin");

const backend = switch (builtin.os.tag) {
    .linux => @import("linux/linux.zig"),
    else => @compileError("unsupported os."),
};

pub const InputDevice = backend.InputDevice;
pub const Listener = backend.Listener;
pub const VirtualDevice = backend.VirtualDevice;
pub const listDevices = backend.listDevices;
