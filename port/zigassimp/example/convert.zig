const std = @import("std");
const assimp = @import("assimp");

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const args = try std.process.argsAlloc(allocator);
    defer std.process.argsFree(allocator, args);

    if (args.len < 3) {
        std.debug.print("Usage: {s} <input> <output> [format]\n\n", .{args[0]});
        std.debug.print("If format is omitted, it is guessed from the output extension.\n", .{});
        std.debug.print("Common formats: obj, stl, ply, fbx, gltf2, glb2, collada, 3ds\n\n", .{});
        listFormats();
        return;
    }

    const input = args[1];
    const output = args[2];
    const output_slice = std.mem.sliceTo(output, 0);

    const format_id: [*:0]const u8 = if (args.len > 3)
        args[3]
    else
        guessFormat(output_slice) orelse {
            std.debug.print("Cannot guess format from extension. Specify format as 3rd argument.\n\n", .{});
            listFormats();
            return;
        };

    const scene = assimp.importFile(input, assimp.Process.Triangulate |
        assimp.Process.JoinIdenticalVertices |
        assimp.Process.GenNormals |
        assimp.Process.EmbedTextures) orelse
        {
            std.debug.print("Failed to import {s}: {s}\n", .{ input, assimp.getErrorString() });
            return;
        };
    defer assimp.releaseImport(scene);

    std.debug.print("{s}: {d} meshes, {d} materials, {d} animations, {d} textures\n", .{
        input,
        scene.mNumMeshes,
        scene.mNumMaterials,
        scene.mNumAnimations,
        scene.mNumTextures,
    });

    const result = assimp.exportScene(scene, format_id, output, 0);
    if (result != .success) {
        std.debug.print("Export failed: {s}\n", .{assimp.getErrorString()});
        return;
    }

    const format_str = std.mem.sliceTo(format_id, 0);
    if (scene.mNumTextures > 0 and !supportsEmbeddedTextures(format_str)) {
        writeTextures(allocator, scene, output_slice) catch |err| {
            std.debug.print("Warning: failed to write textures: {}\n", .{err});
        };
    }

    std.debug.print("Exported to {s} (format: {s})\n", .{ output, format_id });
}

fn writeTextures(allocator: std.mem.Allocator, scene: *const assimp.Scene, output: []const u8) !void {
    const out_dir = outputDir(output);
    const out_stem = outputStem(output);
    const textures = scene.getTextures();

    const Rename = struct { idx: usize, filename: []const u8 };
    var renames = std.ArrayListUnmanaged(Rename){};
    defer {
        for (renames.items) |r| allocator.free(r.filename);
        renames.deinit(allocator);
    }

    for (textures, 0..) |tex, idx| {
        const filename = textureFilename(allocator, tex, out_stem, idx) catch continue;

        writeEmbeddedTexture(allocator, tex, out_dir, filename) catch |err| {
            std.debug.print("  Warning: failed to write {s}: {}\n", .{ filename, err });
            allocator.free(filename);
            continue;
        };
        std.debug.print("  Wrote texture: {s}{s}\n", .{ out_dir, filename });
        renames.append(allocator, .{ .idx = idx, .filename = filename }) catch {
            allocator.free(filename);
            continue;
        };
    }

    if (renames.items.len == 0) return;

    const sidecar_exts = [_][]const u8{ ".mtl", ".material" };
    for (sidecar_exts) |ext| {
        const sidecar_path = std.fmt.allocPrint(allocator, "{s}{s}{s}", .{ out_dir, out_stem, ext }) catch continue;
        defer allocator.free(sidecar_path);

        const content = std.fs.cwd().readFileAlloc(allocator, sidecar_path, 4 * 1024 * 1024) catch continue;
        defer allocator.free(content);

        var patched = std.ArrayListUnmanaged(u8){};
        defer patched.deinit(allocator);

        var pos: usize = 0;
        while (pos < content.len) {
            if (content[pos] == '*' and pos + 1 < content.len and std.ascii.isDigit(content[pos + 1])) {
                const num_start = pos + 1;
                var num_end = num_start;
                while (num_end < content.len and std.ascii.isDigit(content[num_end])) num_end += 1;

                const idx = std.fmt.parseInt(usize, content[num_start..num_end], 10) catch {
                    patched.append(allocator, content[pos]) catch break;
                    pos += 1;
                    continue;
                };

                var replaced = false;
                for (renames.items) |r| {
                    if (r.idx == idx) {
                        patched.appendSlice(allocator, r.filename) catch break;
                        replaced = true;
                        break;
                    }
                }
                if (replaced) {
                    pos = num_end;
                } else {
                    patched.append(allocator, content[pos]) catch break;
                    pos += 1;
                }
            } else {
                patched.append(allocator, content[pos]) catch break;
                pos += 1;
            }
        }

        if (patched.items.len > 0) {
            const file = std.fs.cwd().createFile(sidecar_path, .{}) catch continue;
            defer file.close();
            file.writeAll(patched.items) catch continue;
            std.debug.print("  Patched texture paths in {s}{s}{s}\n", .{ out_dir, out_stem, ext });
        }
    }
}

fn textureFilename(allocator: std.mem.Allocator, tex: *const assimp.Texture, stem: []const u8, idx: usize) ![]const u8 {
    const orig = assimp.stringSlice(&tex.mFilename);
    if (orig.len > 0) {
        const basename = if (std.mem.lastIndexOfAny(u8, orig, "/\\")) |pos| orig[pos + 1 ..] else orig;
        if (basename.len > 0) return allocator.dupe(u8, basename);
    }

    const hint: [*]const u8 = &tex.achFormatHint;
    const hint_len = std.mem.indexOfScalar(u8, hint[0..9], 0) orelse 9;
    const ext = if (hint_len > 0) hint[0..hint_len] else "bin";

    return std.fmt.allocPrint(allocator, "{s}_tex{d}.{s}", .{ stem, idx, ext });
}

fn writeEmbeddedTexture(allocator: std.mem.Allocator, tex: *const assimp.Texture, dir: []const u8, filename: []const u8) !void {
    const full_path = try std.fmt.allocPrint(allocator, "{s}{s}", .{ dir, filename });
    defer allocator.free(full_path);

    const file = try std.fs.cwd().createFile(full_path, .{});
    defer file.close();

    if (tex.mHeight == 0) {
        const data: [*]const u8 = @ptrCast(tex.pcData);
        try file.writeAll(data[0..tex.mWidth]);
    } else {
        const size = @as(usize, tex.mWidth) * @as(usize, tex.mHeight) * 4;
        const data: [*]const u8 = @ptrCast(tex.pcData);
        try file.writeAll(data[0..size]);
    }
}

fn outputDir(path: []const u8) []const u8 {
    if (std.mem.lastIndexOfScalar(u8, path, '/')) |pos| return path[0 .. pos + 1];
    return "./";
}

fn outputStem(path: []const u8) []const u8 {
    const basename = if (std.mem.lastIndexOfScalar(u8, path, '/')) |pos| path[pos + 1 ..] else path;
    if (std.mem.lastIndexOfScalar(u8, basename, '.')) |pos| return basename[0..pos];
    return basename;
}

fn guessFormat(path: []const u8) ?[*:0]const u8 {
    const ext_pos = std.mem.lastIndexOfScalar(u8, path, '.') orelse return null;
    const ext = path[ext_pos..];

    const map = .{
        .{ ".obj", "obj" },
        .{ ".stl", "stl" },
        .{ ".ply", "ply" },
        .{ ".fbx", "fbx" },
        .{ ".dae", "collada" },
        .{ ".gltf", "gltf2" },
        .{ ".glb", "glb2" },
        .{ ".3ds", "3ds" },
        .{ ".x", "x" },
        .{ ".stp", "stp" },
        .{ ".3mf", "3mf" },
        .{ ".pbrt", "pbrt" },
        .{ ".assbin", "assbin" },
        .{ ".assxml", "assxml" },
        .{ ".json", "assjson" },
    };

    inline for (map) |entry| {
        if (std.ascii.eqlIgnoreCase(ext, entry[0])) return entry[1];
    }
    return null;
}

fn supportsEmbeddedTextures(format: []const u8) bool {
    const embedded_formats = [_][]const u8{ "glb2", "glb", "fbx", "assbin", "3mf" };
    for (embedded_formats) |f| {
        if (std.mem.eql(u8, format, f)) return true;
    }
    return false;
}

fn listFormats() void {
    const count = assimp.getExportFormatCount();
    std.debug.print("Available export formats ({d}):\n", .{count});
    for (0..count) |i| {
        if (assimp.getExportFormatDescription(i)) |desc| {
            defer assimp.releaseExportFormatDescription(desc);
            std.debug.print("  {s:12} .{s:6}  {s}\n", .{
                std.mem.span(desc.id),
                std.mem.span(desc.fileExtension),
                std.mem.span(desc.description),
            });
        }
    }
}
