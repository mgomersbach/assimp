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

    const verify_tests = b.addTest(.{
        .name = "verify",
        .root_module = b.createModule(.{
            .root_source_file = b.path("test/verify.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });
    verify_tests.root_module.addImport("assimp", assimp_module);
    verify_tests.linkLibC();
    verify_tests.linkSystemLibrary("assimp");
    const run_verify_tests = b.addRunArtifact(verify_tests);
    const verify_step = b.step("verify", "Run integration tests against test models (requires assimp source tree)");
    verify_step.dependOn(&run_verify_tests.step);
}
