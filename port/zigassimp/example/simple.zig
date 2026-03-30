const std = @import("std");
const assimp = @import("assimp");

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const args = try std.process.argsAlloc(allocator);
    defer std.process.argsFree(allocator, args);

    if (args.len < 2) {
        std.debug.print("Usage: {s} <model_file>\n", .{args[0]});
        return;
    }

    const scene = assimp.importFile(args[1], assimp.Process.Triangulate) orelse {
        std.debug.print("Error importing {s}: {s}\n", .{ args[1], assimp.getErrorString() });
        return;
    };
    defer assimp.releaseImport(scene);

    std.debug.print("Successfully imported {s}\n", .{args[1]});
    std.debug.print("Meshes: {d}\n", .{scene.mNumMeshes});
    std.debug.print("Materials: {d}\n", .{scene.mNumMaterials});
    std.debug.print("Animations: {d}\n", .{scene.mNumAnimations});
    std.debug.print("Textures: {d}\n", .{scene.mNumTextures});
}
