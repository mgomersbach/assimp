const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const config_h = b.addConfigHeader(.{
        .style = .blank,
        .include_path = "assimp/config.h",
    }, .{});

    const assimp_module = b.addModule("assimp", .{
        .root_source_file = b.path("src/main.zig"),
        .target = target,
        .optimize = optimize,
    });
    assimp_module.addIncludePath(b.path("../../include"));
    assimp_module.addConfigHeader(config_h);

    const lib_unit_tests = b.addTest(.{
        .name = "assimp-tests",
        .root_module = assimp_module,
    });
    lib_unit_tests.linkLibC();
    lib_unit_tests.linkSystemLibrary("assimp");
    const run_lib_unit_tests = b.addRunArtifact(lib_unit_tests);
    const test_step = b.step("test", "Run unit tests");
    test_step.dependOn(&run_lib_unit_tests.step);
}
