const std = @import("std");
const assimp = @import("assimp");

const rl = @cImport({
    @cInclude("raylib.h");
    @cInclude("rlgl.h");
});

const Allocator = std.mem.Allocator;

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

    const model_path = args[1];
    const model_dir = blk: {
        const s = std.mem.sliceTo(model_path, 0);
        if (std.mem.lastIndexOfScalar(u8, s, '/')) |pos| break :blk s[0 .. pos + 1];
        break :blk "";
    };

    const probe = assimp.importFile(model_path, 0) orelse {
        std.debug.print("Failed to load {s}: {s}\n", .{ model_path, assimp.getErrorString() });
        return;
    };
    const has_animations = probe.mNumAnimations > 0;
    assimp.releaseImport(probe);

    var flags: u32 = assimp.Process.Triangulate |
        assimp.Process.GenNormals |
        assimp.Process.JoinIdenticalVertices |
        assimp.Process.GenBoundingBoxes |
        assimp.Process.FlipUVs |
        assimp.Process.LimitBoneWeights |
        assimp.Process.SplitLargeMeshes;

    if (!has_animations) flags |= assimp.Process.PreTransformVertices;

    const props = assimp.createPropertyStore() orelse {
        std.debug.print("Failed to create property store\n", .{});
        return;
    };
    defer assimp.releasePropertyStore(props);
    assimp.setImportPropertyInteger(props, assimp.config.pp_slm_vertex_limit, 65535);

    const scene = assimp.importFileExWithProperties(model_path, flags, null, props) orelse {
        std.debug.print("Failed to load {s}: {s}\n", .{ model_path, assimp.getErrorString() });
        return;
    };
    defer assimp.releaseImport(scene);

    const num_anims = scene.mNumAnimations;
    std.debug.print("Loaded: {d} meshes, {d} materials, {d} textures, {d} animations\n", .{
        scene.mNumMeshes,
        scene.mNumMaterials,
        scene.mNumTextures,
        num_anims,
    });

    var total_verts: u32 = 0;
    var aabb_min = assimp.Vector3D{ .x = std.math.inf(f32), .y = std.math.inf(f32), .z = std.math.inf(f32) };
    var aabb_max = assimp.Vector3D{ .x = -std.math.inf(f32), .y = -std.math.inf(f32), .z = -std.math.inf(f32) };

    for (scene.getMeshes()) |ai_mesh| {
        total_verts += ai_mesh.mNumVertices;
        aabb_min.x = @min(aabb_min.x, ai_mesh.mAABB.mMin.x);
        aabb_min.y = @min(aabb_min.y, ai_mesh.mAABB.mMin.y);
        aabb_min.z = @min(aabb_min.z, ai_mesh.mAABB.mMin.z);
        aabb_max.x = @max(aabb_max.x, ai_mesh.mAABB.mMax.x);
        aabb_max.y = @max(aabb_max.y, ai_mesh.mAABB.mMax.y);
        aabb_max.z = @max(aabb_max.z, ai_mesh.mAABB.mMax.z);
    }

    const extent = @max(
        aabb_max.x - aabb_min.x,
        @max(aabb_max.y - aabb_min.y, aabb_max.z - aabb_min.z),
    );
    const center = rl.Vector3{
        .x = (aabb_min.x + aabb_max.x) * 0.5,
        .y = (aabb_min.y + aabb_max.y) * 0.5,
        .z = (aabb_min.z + aabb_max.z) * 0.5,
    };

    rl.InitWindow(1024, 768, "assimp-zig viewer");
    defer rl.CloseWindow();
    rl.SetTargetFPS(60);
    rl.rlSetClipPlanes(extent * 0.001, extent * 100.0);

    var bone_map = BoneMap{};
    defer bone_map.deinit(allocator);
    var bone_infos: []rl.BoneInfo = &.{};
    defer if (bone_infos.len > 0) rl.MemFree(bone_infos.ptr);
    var bind_pose: []rl.Transform = &.{};
    defer if (bind_pose.len > 0) rl.MemFree(bind_pose.ptr);

    if (has_animations and scene.mRootNode != null) {
        try buildBoneMap(allocator, scene, &bone_map);
        bone_infos = try buildBoneInfos(allocator, scene.mRootNode.?, &bone_map);
        bind_pose = try buildBindPose(allocator, scene.mRootNode.?, &bone_map);
    }

    var models = try allocator.alloc(rl.Model, scene.mNumMeshes);
    defer {
        for (models) |m| rl.UnloadModel(m);
        allocator.free(models);
    }

    const materials = scene.getMaterials();

    for (scene.getMeshes(), 0..) |ai_mesh, i| {
        var mesh = assimpToRaylib(ai_mesh, &bone_map);
        rl.UploadMesh(&mesh, false);
        models[i] = rl.LoadModelFromMesh(mesh);

        if (bone_infos.len > 0) {
            const bc = bone_infos.len;
            models[i].boneCount = @intCast(bc);

            const bones_copy: [*]rl.BoneInfo = @ptrCast(@alignCast(rl.MemAlloc(@intCast(bc * @sizeOf(rl.BoneInfo)))));
            @memcpy(bones_copy[0..bc], bone_infos);
            models[i].bones = bones_copy;

            const pose_copy: [*]rl.Transform = @ptrCast(@alignCast(rl.MemAlloc(@intCast(bc * @sizeOf(rl.Transform)))));
            @memcpy(pose_copy[0..bc], bind_pose);
            models[i].bindPose = pose_copy;
        }

        if (ai_mesh.mMaterialIndex < materials.len) {
            const mat = materials[ai_mesh.mMaterialIndex];
            if (assimp.getMaterialColor(mat, assimp.matkey.color_diffuse)) |color| {
                models[i].materials[0].maps[rl.MATERIAL_MAP_DIFFUSE].color = rl.Color{
                    .r = floatToByte(color.r),
                    .g = floatToByte(color.g),
                    .b = floatToByte(color.b),
                    .a = floatToByte(color.a),
                };
            }

            const tex = loadMaterialTexture(mat, .diffuse, scene, model_dir) orelse
                loadMaterialTexture(mat, .base_color, scene, model_dir);

            if (tex) |texture| {
                models[i].materials[0].maps[rl.MATERIAL_MAP_DIFFUSE].texture = texture;
            }
        }
    }

    var rl_anims: []rl.ModelAnimation = &.{};
    defer {
        for (rl_anims) |*a| rl.UnloadModelAnimation(a.*);
        if (rl_anims.len > 0) allocator.free(rl_anims);
    }

    if (has_animations and bone_infos.len > 0) {
        rl_anims = buildAnimations(allocator, scene, &bone_map, bone_infos) catch |err| blk: {
            std.debug.print("Warning: failed to build animations: {}\n", .{err});
            break :blk &.{};
        };

        for (rl_anims, 0..) |anim, i| {
            const name = std.mem.sliceTo(&anim.name, 0);
            std.debug.print("  Animation {d}: \"{s}\" ({d} frames)\n", .{ i, name, anim.frameCount });
        }
    }

    var camera = rl.Camera3D{
        .position = .{ .x = center.x + extent, .y = center.y + extent * 0.6, .z = center.z + extent },
        .target = center,
        .up = .{ .x = 0, .y = 1, .z = 0 },
        .fovy = 45,
        .projection = rl.CAMERA_PERSPECTIVE,
    };

    const bg_dark = rl.Color{ .r = 40, .g = 40, .b = 45, .a = 255 };
    const bg_light = rl.Color{ .r = 200, .g = 200, .b = 205, .a = 255 };

    var wireframe = false;
    var show_grid = true;
    var dark_bg = true;
    var current_anim: usize = 0;
    var anim_frame: c_int = 0;
    var anim_playing = rl_anims.len > 0;

    while (!rl.WindowShouldClose()) {
        rl.UpdateCamera(&camera, rl.CAMERA_ORBITAL);
        if (rl.IsKeyPressed(rl.KEY_W)) wireframe = !wireframe;
        if (rl.IsKeyPressed(rl.KEY_G)) show_grid = !show_grid;
        if (rl.IsKeyPressed(rl.KEY_B)) dark_bg = !dark_bg;
        if (rl.IsKeyPressed(rl.KEY_SPACE) and rl_anims.len > 0) anim_playing = !anim_playing;

        if (rl.IsKeyPressed(rl.KEY_A) and rl_anims.len > 0) {
            current_anim = (current_anim + 1) % rl_anims.len;
            anim_frame = 0;
        }

        if (anim_playing and rl_anims.len > 0) {
            const anim = rl_anims[current_anim];
            anim_frame = @mod(anim_frame + 1, anim.frameCount);
            for (models) |model| {
                rl.UpdateModelAnimation(model, anim, anim_frame);
            }
        }

        rl.BeginDrawing();
        rl.ClearBackground(if (dark_bg) bg_dark else bg_light);

        rl.BeginMode3D(camera);
        if (show_grid) rl.DrawGrid(@intFromFloat(@ceil(extent * 2)), extent / 10.0);

        const origin = rl.Vector3{ .x = 0, .y = 0, .z = 0 };
        for (models) |model| {
            if (wireframe) {
                rl.DrawModelWires(model, origin, 1.0, rl.LIGHTGRAY);
            } else {
                rl.DrawModel(model, origin, 1.0, rl.WHITE);
            }
        }

        rl.EndMode3D();

        const hud_color = if (dark_bg) rl.RAYWHITE else rl.DARKGRAY;
        rl.DrawText(
            rl.TextFormat("%d meshes, %d verts", scene.mNumMeshes, total_verts),
            10,
            10,
            18,
            hud_color,
        );

        if (rl_anims.len > 0) {
            const anim = rl_anims[current_anim];
            const name = std.mem.sliceTo(&anim.name, 0);
            const status: [*:0]const u8 = if (anim_playing) "playing" else "paused";
            rl.DrawText(
                rl.TextFormat("Anim %d/%d: %s [%s] frame %d/%d", @as(c_int, @intCast(current_anim + 1)), @as(c_int, @intCast(rl_anims.len)), @as([*:0]const u8, @ptrCast(name.ptr)), status, anim_frame, anim.frameCount),
                10,
                32,
                16,
                hud_color,
            );
            rl.DrawText("W=wireframe  G=grid  B=bg  A=next anim  SPACE=pause  ESC=quit", 10, 52, 14, hud_color);
        } else {
            rl.DrawText("W=wireframe  G=grid  B=background  ESC=quit", 10, 32, 16, hud_color);
        }

        rl.DrawFPS(rl.GetScreenWidth() - 90, 10);
        rl.EndDrawing();
    }
}

const BoneMap = std.StringHashMapUnmanaged(u8);

fn buildBoneMap(allocator: Allocator, scene: *const assimp.Scene, map: *BoneMap) !void {
    var idx: u8 = 0;

    for (scene.getMeshes()) |ai_mesh| {
        for (ai_mesh.getBones()) |bone| {
            const name = assimp.boneName(bone);
            if (name.len > 0 and !map.contains(name)) {
                try map.put(allocator, name, idx);
                idx +|= 1;
            }
        }
    }

    for (scene.getAnimations()) |anim| {
        for (assimp.animationChannels(anim)) |ch| {
            const name = assimp.stringSlice(&ch.mNodeName);
            if (name.len > 0 and !map.contains(name)) {
                try map.put(allocator, name, idx);
                idx +|= 1;
            }
        }
    }

    if (scene.mRootNode) |root| {
        try addNodesRecursive(allocator, root, map, &idx);
    }
}

fn addNodesRecursive(allocator: Allocator, node: *const assimp.Node, map: *BoneMap, idx: *u8) !void {
    const name = node.getName();
    if (name.len > 0 and !map.contains(name)) {
        try map.put(allocator, name, idx.*);
        idx.* +|= 1;
    }
    for (node.getChildren()) |child| {
        try addNodesRecursive(allocator, child, map, idx);
    }
}

fn buildBoneInfos(_: Allocator, root: *const assimp.Node, map: *const BoneMap) ![]rl.BoneInfo {
    const count = map.count();
    if (count == 0) return &.{};

    const ptr: [*]rl.BoneInfo = @ptrCast(@alignCast(rl.MemAlloc(@intCast(count * @sizeOf(rl.BoneInfo)))));
    const infos = ptr[0..count];
    for (infos) |*info| {
        info.name = std.mem.zeroes([32]u8);
        info.parent = -1;
    }

    setNodeBoneInfo(root, map, infos, -1);
    return infos;
}

fn setNodeBoneInfo(node: *const assimp.Node, map: *const BoneMap, infos: []rl.BoneInfo, parent_idx: c_int) void {
    const name = node.getName();
    const my_idx: c_int = if (name.len > 0)
        if (map.get(name)) |idx| @intCast(idx) else -1
    else
        -1;

    if (my_idx >= 0) {
        const i: usize = @intCast(my_idx);
        infos[i].parent = parent_idx;
        const copy_len = @min(name.len, 31);
        @memcpy(infos[i].name[0..copy_len], name[0..copy_len]);
    }

    for (node.getChildren()) |child| {
        setNodeBoneInfo(child, map, infos, if (my_idx >= 0) my_idx else parent_idx);
    }
}

fn buildBindPose(_: Allocator, root: *const assimp.Node, map: *const BoneMap) ![]rl.Transform {
    const count = map.count();
    if (count == 0) return &.{};

    const ptr: [*]rl.Transform = @ptrCast(@alignCast(rl.MemAlloc(@intCast(count * @sizeOf(rl.Transform)))));
    const pose = ptr[0..count];
    for (pose) |*p| {
        p.translation = .{ .x = 0, .y = 0, .z = 0 };
        p.rotation = .{ .x = 0, .y = 0, .z = 0, .w = 1 };
        p.scale = .{ .x = 1, .y = 1, .z = 1 };
    }

    setNodeBindPose(root, map, pose);
    return pose;
}

fn setNodeBindPose(node: *const assimp.Node, map: *const BoneMap, pose: []rl.Transform) void {
    const name = node.getName();
    if (name.len > 0) {
        if (map.get(name)) |idx| {
            const decomp = assimp.math.decomposeMatrix(&node.mTransformation);
            pose[idx] = .{
                .translation = .{ .x = decomp.position.x, .y = decomp.position.y, .z = decomp.position.z },
                .rotation = .{ .x = decomp.rotation.x, .y = decomp.rotation.y, .z = decomp.rotation.z, .w = decomp.rotation.w },
                .scale = .{ .x = decomp.scaling.x, .y = decomp.scaling.y, .z = decomp.scaling.z },
            };
        }
    }
    for (node.getChildren()) |child| {
        setNodeBindPose(child, map, pose);
    }
}

fn buildAnimations(
    allocator: Allocator,
    scene: *const assimp.Scene,
    bone_map: *const BoneMap,
    bone_infos: []const rl.BoneInfo,
) ![]rl.ModelAnimation {
    const ai_anims = scene.getAnimations();
    if (ai_anims.len == 0) return &.{};

    var anims = try allocator.alloc(rl.ModelAnimation, ai_anims.len);
    for (ai_anims, 0..) |ai_anim, i| {
        anims[i] = try convertAnimation(allocator, ai_anim, bone_map, bone_infos, scene);
    }
    return anims;
}

fn convertAnimation(
    _: Allocator,
    ai_anim: *const assimp.Animation,
    bone_map: *const BoneMap,
    bone_infos: []const rl.BoneInfo,
    scene: *const assimp.Scene,
) !rl.ModelAnimation {
    const bone_count: usize = bone_map.count();
    const tps = if (ai_anim.mTicksPerSecond > 0) ai_anim.mTicksPerSecond else 25.0;
    const frame_count: usize = @max(1, @as(usize, @intFromFloat(@ceil(ai_anim.mDuration * 30.0 / tps))));

    var anim = std.mem.zeroes(rl.ModelAnimation);
    anim.boneCount = @intCast(bone_count);
    anim.frameCount = @intCast(frame_count);

    const anim_name = assimp.animationName(ai_anim);
    const name_len = @min(anim_name.len, 31);
    @memcpy(anim.name[0..name_len], anim_name[0..name_len]);

    anim.bones = @ptrCast(@alignCast(rl.MemAlloc(@intCast(bone_count * @sizeOf(rl.BoneInfo)))));
    @memcpy(@as([*]rl.BoneInfo, @ptrCast(anim.bones))[0..bone_count], bone_infos);

    anim.framePoses = @ptrCast(@alignCast(rl.MemAlloc(@intCast(frame_count * @sizeOf(*rl.Transform)))));
    const frame_poses: [*][*]rl.Transform = @ptrCast(anim.framePoses);
    for (0..frame_count) |f| {
        frame_poses[f] = @ptrCast(@alignCast(rl.MemAlloc(@intCast(bone_count * @sizeOf(rl.Transform)))));
        if (scene.mRootNode) |root| {
            setNodeBindPose(root, bone_map, frame_poses[f][0..bone_count]);
        }
    }

    for (assimp.animationChannels(ai_anim)) |ch| {
        const name = assimp.stringSlice(&ch.mNodeName);
        const bone_idx = bone_map.get(name) orelse continue;

        const pos_keys = assimp.nodeAnimPositionKeys(ch);
        const rot_keys = assimp.nodeAnimRotationKeys(ch);
        const scale_keys = assimp.nodeAnimScalingKeys(ch);

        for (0..frame_count) |f| {
            const tick = @as(f64, @floatFromInt(f)) * tps / 30.0;

            if (pos_keys.len > 0) {
                const v = sampleVectorKey(pos_keys, tick);
                frame_poses[f][bone_idx].translation = .{ .x = v.x, .y = v.y, .z = v.z };
            }
            if (rot_keys.len > 0) {
                const q = sampleQuatKey(rot_keys, tick);
                frame_poses[f][bone_idx].rotation = .{ .x = q.x, .y = q.y, .z = q.z, .w = q.w };
            }
            if (scale_keys.len > 0) {
                const v = sampleVectorKey(scale_keys, tick);
                frame_poses[f][bone_idx].scale = .{ .x = v.x, .y = v.y, .z = v.z };
            }
        }
    }

    return anim;
}

fn sampleVectorKey(keys: []const assimp.VectorKey, tick: f64) assimp.Vector3D {
    if (keys.len == 1) return keys[0].mValue;

    var i: usize = 0;
    while (i < keys.len - 1 and keys[i + 1].mTime <= tick) i += 1;

    if (i >= keys.len - 1) return keys[keys.len - 1].mValue;

    const a = keys[i];
    const b = keys[i + 1];
    const dt = b.mTime - a.mTime;
    if (dt <= 0) return a.mValue;

    const t: f32 = @floatCast(@min(1.0, @max(0.0, (tick - a.mTime) / dt)));
    return .{
        .x = a.mValue.x + (b.mValue.x - a.mValue.x) * t,
        .y = a.mValue.y + (b.mValue.y - a.mValue.y) * t,
        .z = a.mValue.z + (b.mValue.z - a.mValue.z) * t,
    };
}

fn sampleQuatKey(keys: []const assimp.QuatKey, tick: f64) assimp.Quaternion {
    if (keys.len == 1) return keys[0].mValue;

    var i: usize = 0;
    while (i < keys.len - 1 and keys[i + 1].mTime <= tick) i += 1;

    if (i >= keys.len - 1) return keys[keys.len - 1].mValue;

    const a = keys[i];
    const b = keys[i + 1];
    const dt = b.mTime - a.mTime;
    if (dt <= 0) return a.mValue;

    const t: f32 = @floatCast(@min(1.0, @max(0.0, (tick - a.mTime) / dt)));
    return slerp(a.mValue, b.mValue, t);
}

fn slerp(a: assimp.Quaternion, b_in: assimp.Quaternion, t: f32) assimp.Quaternion {
    var dot = a.x * b_in.x + a.y * b_in.y + a.z * b_in.z + a.w * b_in.w;
    var b = b_in;

    if (dot < 0) {
        b = .{ .w = -b.w, .x = -b.x, .y = -b.y, .z = -b.z };
        dot = -dot;
    }

    if (dot > 0.9995) {
        return normalize(.{
            .w = a.w + (b.w - a.w) * t,
            .x = a.x + (b.x - a.x) * t,
            .y = a.y + (b.y - a.y) * t,
            .z = a.z + (b.z - a.z) * t,
        });
    }

    const theta = std.math.acos(@min(dot, 1.0));
    const sin_theta = @sin(theta);
    const wa = @sin((1 - t) * theta) / sin_theta;
    const wb = @sin(t * theta) / sin_theta;

    return .{
        .w = a.w * wa + b.w * wb,
        .x = a.x * wa + b.x * wb,
        .y = a.y * wa + b.y * wb,
        .z = a.z * wa + b.z * wb,
    };
}

fn normalize(q: assimp.Quaternion) assimp.Quaternion {
    const len = @sqrt(q.x * q.x + q.y * q.y + q.z * q.z + q.w * q.w);
    if (len < 1e-10) return .{ .w = 1, .x = 0, .y = 0, .z = 0 };
    return .{ .w = q.w / len, .x = q.x / len, .y = q.y / len, .z = q.z / len };
}

fn assimpToRaylib(ai_mesh: *const assimp.Mesh, bone_map: *const BoneMap) rl.Mesh {
    const vc: usize = ai_mesh.mNumVertices;
    const fc: usize = ai_mesh.mNumFaces;

    var mesh = std.mem.zeroes(rl.Mesh);
    mesh.vertexCount = @intCast(vc);
    mesh.triangleCount = @intCast(fc);

    mesh.vertices = @ptrCast(@alignCast(rl.MemAlloc(@intCast(vc * 3 * @sizeOf(f32)))));
    const verts: [*]f32 = @ptrCast(mesh.vertices);
    for (ai_mesh.getVertices(), 0..) |v, i| {
        verts[i * 3 + 0] = v.x;
        verts[i * 3 + 1] = v.y;
        verts[i * 3 + 2] = v.z;
    }

    if (ai_mesh.getNormals()) |normals| {
        mesh.normals = @ptrCast(@alignCast(rl.MemAlloc(@intCast(vc * 3 * @sizeOf(f32)))));
        const norms: [*]f32 = @ptrCast(mesh.normals);
        for (normals, 0..) |n, i| {
            norms[i * 3 + 0] = n.x;
            norms[i * 3 + 1] = n.y;
            norms[i * 3 + 2] = n.z;
        }
    }

    if (ai_mesh.getTextureCoords(0)) |uvs| {
        mesh.texcoords = @ptrCast(@alignCast(rl.MemAlloc(@intCast(vc * 2 * @sizeOf(f32)))));
        const tc: [*]f32 = @ptrCast(mesh.texcoords);
        for (uvs, 0..) |uv, i| {
            tc[i * 2 + 0] = uv.x;
            tc[i * 2 + 1] = uv.y;
        }
    }

    if (ai_mesh.getColors(0)) |colors| {
        mesh.colors = @ptrCast(@alignCast(rl.MemAlloc(@intCast(vc * 4))));
        const cols: [*]u8 = @ptrCast(mesh.colors);
        for (colors, 0..) |col, i| {
            cols[i * 4 + 0] = floatToByte(col.r);
            cols[i * 4 + 1] = floatToByte(col.g);
            cols[i * 4 + 2] = floatToByte(col.b);
            cols[i * 4 + 3] = floatToByte(col.a);
        }
    }

    mesh.indices = @ptrCast(@alignCast(rl.MemAlloc(@intCast(fc * 3 * @sizeOf(u16)))));
    const indices: [*]u16 = @ptrCast(mesh.indices);
    for (ai_mesh.getFaces(), 0..) |face, i| {
        const idx = face.getIndices();
        indices[i * 3 + 0] = @intCast(idx[0]);
        indices[i * 3 + 1] = @intCast(idx[1]);
        indices[i * 3 + 2] = @intCast(idx[2]);
    }

    const bones = ai_mesh.getBones();
    const bc = bone_map.count();
    if (bones.len > 0 and bc > 0) {
        mesh.boneIds = @ptrCast(@alignCast(rl.MemAlloc(@intCast(vc * 4))));
        mesh.boneWeights = @ptrCast(@alignCast(rl.MemAlloc(@intCast(vc * 4 * @sizeOf(f32)))));

        const ids: [*]u8 = @ptrCast(mesh.boneIds);
        const weights: [*]f32 = @ptrCast(mesh.boneWeights);
        @memset(ids[0 .. vc * 4], 0);
        @memset(weights[0 .. vc * 4], 0);

        for (bones) |bone| {
            const bone_name = assimp.boneName(bone);
            const bone_idx = bone_map.get(bone_name) orelse continue;

            for (assimp.boneWeights(bone)) |w| {
                const vid = w.mVertexId;
                for (0..4) |slot| {
                    if (weights[vid * 4 + slot] == 0) {
                        ids[vid * 4 + slot] = bone_idx;
                        weights[vid * 4 + slot] = w.mWeight;
                        break;
                    }
                }
            }
        }

        mesh.boneCount = @intCast(bc);
        mesh.boneMatrices = @ptrCast(@alignCast(rl.MemAlloc(@intCast(bc * @sizeOf(rl.Matrix)))));
        mesh.animVertices = @ptrCast(@alignCast(rl.MemAlloc(@intCast(vc * 3 * @sizeOf(f32)))));
        if (mesh.normals != null) {
            mesh.animNormals = @ptrCast(@alignCast(rl.MemAlloc(@intCast(vc * 3 * @sizeOf(f32)))));
        }
    }

    return mesh;
}

fn loadMaterialTexture(
    mat: *const assimp.Material,
    tex_type: assimp.TextureType,
    scene: *const assimp.Scene,
    model_dir: []const u8,
) ?rl.Texture2D {
    const tex_info = assimp.getMaterialTexture(mat, tex_type, 0) orelse return null;
    const path = assimp.stringSlice(&tex_info.path);
    if (path.len == 0) return null;

    if (path[0] == '*') {
        if (assimp.getEmbeddedTexture(scene, @ptrCast(&tex_info.path.data))) |embedded| {
            if (embedded.mHeight == 0) {
                var ext_buf: [16]u8 = undefined;
                ext_buf[0] = '.';
                const hint: [*]const u8 = &embedded.achFormatHint;
                const hint_len = std.mem.indexOfScalar(u8, hint[0..9], 0) orelse 9;
                @memcpy(ext_buf[1 .. 1 + hint_len], hint[0..hint_len]);
                ext_buf[1 + hint_len] = 0;
                const data: [*]const u8 = @ptrCast(embedded.pcData);
                const image = rl.LoadImageFromMemory(
                    @ptrCast(&ext_buf),
                    data,
                    @intCast(embedded.mWidth),
                );
                if (image.data != null) {
                    const texture = rl.LoadTextureFromImage(image);
                    rl.UnloadImage(image);
                    if (texture.id > 0) return texture;
                }
            } else {
                var image = std.mem.zeroes(rl.Image);
                image.data = @ptrCast(embedded.pcData);
                image.width = @intCast(embedded.mWidth);
                image.height = @intCast(embedded.mHeight);
                image.mipmaps = 1;
                image.format = rl.PIXELFORMAT_UNCOMPRESSED_R8G8B8A8;
                const texture = rl.LoadTextureFromImage(image);
                if (texture.id > 0) return texture;
            }
        }
        return null;
    }

    var full_path_buf: [1024]u8 = undefined;
    var clean_path = path;
    if (clean_path.len >= 2 and clean_path[0] == '.' and (clean_path[1] == '\\' or clean_path[1] == '/'))
        clean_path = clean_path[2..];
    const full_path = std.fmt.bufPrint(&full_path_buf, "{s}{s}\x00", .{ model_dir, clean_path }) catch return null;
    for (full_path_buf[0..full_path.len]) |*ch| {
        if (ch.* == '\\') ch.* = '/';
    }
    const texture = rl.LoadTexture(full_path_buf[0 .. full_path.len - 1 :0]);
    if (texture.id > 0) return texture;

    return null;
}

fn floatToByte(f: f32) u8 {
    if (f <= 0) return 0;
    if (f >= 1) return 255;
    return @intFromFloat(f * 255.0);
}
