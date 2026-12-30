const std = @import("std");
const lz = @import("libevdev_zig");
const linux = std.os.linux;
const posix = std.posix;
const Allocator = std.mem.Allocator;
const Io = std.Io;

const input_directory = "/dev/input/";

const Self = @This();

name: ?[]const u8,
path: []const u8,
ids:  lz.InputId,
phys: ?[]const u8,
file: ?Io.File = null,
kind: Kind = .unknown,

pub fn init(allocator: Allocator, io: Io, device_entry: std.Io.Dir.Entry) !Self {
    if (device_entry.kind != .character_device) return error.NotCharacterDevice;

    const path = try std.fmt.allocPrint(allocator, "{s}{s}", .{ input_directory, device_entry.name });
    errdefer allocator.free(path);

    const file = try std.Io.Dir.openFileAbsolute(io, path, .{ .mode = .read_only });
    defer file.close(io);

    var dev = try lz.Device.initFromFile(allocator, file);
    defer dev.deinit();

    const name = if (dev.getName() != null)
        try allocator.dupe(u8, dev.getName().?)
    else null;
    const phys = if (dev.getPhys() != null)
        try allocator.dupe(u8, dev.getPhys().?)
    else null;

    return .{
        .name = name,
        .path = path,
        .ids = dev.getIds(),
        .phys = phys,
        .kind = getKind(dev),
    };
}

fn getKind(dev: lz.Device) Kind {
    if (dev.hasEventType(.ev_key) and dev.hasKey(.key_a) and dev.hasKey(.key_z)) {
        return .keyboard;
    } else if (dev.hasEventType(.ev_abs) or dev.hasEventType(.ev_rel)) {
        return .pointer;
    }

    return .unknown;
}

pub fn deinit(this: *Self, allocator: Allocator, io: Io) void {
    this.close(io);
    if (this.name) |name| allocator.free(name);
    allocator.free(this.path);
    if (this.phys) |phys| allocator.free(phys);
}

pub fn open(this: *Self, io: Io) !void {
    if (this.file != null) return;
    this.file = try std.Io.Dir.openFileAbsolute(io, this.path, .{ .mode = .read_only });
}

pub fn close(this: *Self, io: Io) void {
    if (this.file) |f| {
        f.close(io);
        this.file = null;
    }
}

pub fn displayName(this: *const Self) []const u8 {
    return this.name orelse this.path;
}

pub const Kind = enum {
    unknown,
    keyboard,
    pointer,
};
