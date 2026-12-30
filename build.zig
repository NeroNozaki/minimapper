const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});


    const libevdev = b.addTranslateC(.{
        .root_source_file = b.path("include/libevdev.h"),
        .target = target,
        .optimize = optimize,
    });
    libevdev.linkSystemLibrary("libevdev", .{});
    const libevdev_module = libevdev.addModule("libevdev");
    _ = libevdev_module;

    const libevdev_zig_dep = b.dependency("libevdev_zig", .{
        .target = target,
        .optimize = optimize,
    });
    const libevdev_zig_module = libevdev_zig_dep.module("libevdev_zig");

    const zlua = b.dependency("zlua", .{
        .lang = .lua55,
        .target = target,
        .optimize = optimize,
    });
    const zlua_module = zlua.module("zlua");

    const backend_module = b.addModule("backend", .{
        .root_source_file = b.path("src/backend/backend.zig"),
        .target = target,
        .optimize = optimize,
    });

    backend_module.addImport("libevdev_zig", libevdev_zig_module);

    const engine_module = b.addModule("engine", .{
        .root_source_file = b.path("src/engine/engine.zig"),
        .target = target,
        .optimize = optimize,
    });

    engine_module.addImport("libevdev_zig", libevdev_zig_module);
    engine_module.addImport("backend", backend_module);
    engine_module.addImport("zlua", zlua_module);

    const exe_module = b.addModule("exe", .{
        .root_source_file = b.path("src/main.zig"),
        .target = target,
        .optimize = optimize,
    });

    exe_module.addImport("zlua", zlua_module);
    exe_module.addImport("libdevdev_zig", libevdev_zig_module);
    exe_module.addImport("backend", backend_module);
    exe_module.addImport("engine", engine_module);

    const exe = b.addExecutable(.{
        .name = "minimapper",
        .root_module = exe_module,
    });

    const install = b.addInstallArtifact(exe, .{});
    b.getInstallStep().dependOn(&install.step);

    const run_step = b.step("run", "Run the program");

    const run_cmd = b.addRunArtifact(exe);
    run_step.dependOn(&run_cmd.step);
    run_cmd.step.dependOn(b.getInstallStep());
    run_cmd.addPassthruArgs();

    const tests = b.addTest(.{.root_module = exe.root_module });
    const run_tests = b.addRunArtifact(tests);
    b.step("test", "Run unit tests").dependOn(&run_tests.step);

    const message = b.addSystemCommand(&.{"echo", "program compiled sucessfully ^_^"});

    message.step.dependOn(&install.step);

    b.getInstallStep().dependOn(&message.step);
}
