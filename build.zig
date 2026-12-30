const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const lua = b.addTranslateC(.{
        .root_source_file = b.path("include/lua.h"),
        .target = target,
        .optimize = optimize,
    });
    lua.linkSystemLibrary("liblua", .{});

    const exe_module = b.addModule("exe", .{
        .root_source_file = b.path("src/main.zig"),
        .target = target,
        .optimize = optimize,
    });
    exe_module.addImport("lua", lua.addModule("lua"));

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

    const tests = b.addTest(.{.root_module = exe_module });
    const run_tests = b.addRunArtifact(tests);
    b.step("test", "Run unit tests").dependOn(&run_tests.step);

    const message = b.addSystemCommand(&.{"echo", "program compiled sucessfully ^_^"});

    message.step.dependOn(&install.step);

    b.getInstallStep().dependOn(&message.step);
}
