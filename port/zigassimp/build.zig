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

    const viewer = b.addExecutable(.{
        .name = "viewer",
        .root_module = b.createModule(.{
            .root_source_file = b.path("example/viewer.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });
    viewer.root_module.addImport("assimp", assimp_module);
    viewer.linkLibC();
    viewer.linkSystemLibrary("assimp");
    viewer.linkSystemLibrary("raylib");
    b.installArtifact(viewer);
    const viewer_cmd = b.addRunArtifact(viewer);
    viewer_cmd.step.dependOn(b.getInstallStep());
    if (b.args) |args| {
        viewer_cmd.addArgs(args);
    }
    const viewer_step = b.step("viewer", "Run the model viewer (requires raylib)");
    viewer_step.dependOn(&viewer_cmd.step);

    const convert = b.addExecutable(.{
        .name = "convert",
        .root_module = b.createModule(.{
            .root_source_file = b.path("example/convert.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });
    convert.root_module.addImport("assimp", assimp_module);
    convert.linkLibC();
    convert.linkSystemLibrary("assimp");
    b.installArtifact(convert);
    const convert_cmd = b.addRunArtifact(convert);
    convert_cmd.step.dependOn(b.getInstallStep());
    if (b.args) |args| {
        convert_cmd.addArgs(args);
    }
    const convert_step = b.step("convert", "Run the model converter");
    convert_step.dependOn(&convert_cmd.step);
}
