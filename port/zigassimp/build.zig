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
}
