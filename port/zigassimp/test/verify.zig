const std = @import("std");
const assimp = @import("assimp");

const Scene = assimp.Scene;

const models_root = "../../test/models/";

fn importModel(path: [:0]const u8, flags: u32) !*const Scene {
    return assimp.importFile(path, flags) orelse {
        std.debug.print("Import failed for {s}: {s}\n", .{ path, assimp.getErrorString() });
        return error.ImportFailed;
    };
}

fn countNodesRecursive(node: *const assimp.Node) u32 {
    var count: u32 = 1;
    for (node.getChildren()) |child| {
        count += countNodesRecursive(child);
    }
    return count;
}

test "import OBJ" {
    const scene = try importModel(models_root ++ "OBJ/box.obj", assimp.Process.Triangulate);
    defer assimp.releaseImport(scene);

    try std.testing.expect(scene.mNumMeshes > 0);
    try std.testing.expect(scene.mRootNode != null);

    const meshes = scene.getMeshes();
    try std.testing.expect(meshes.len > 0);

    const mesh = meshes[0];
    try std.testing.expect(mesh.mNumVertices > 0);
    try std.testing.expect(mesh.mNumFaces > 0);
}

test "import STL ascii" {
    const scene = try importModel(models_root ++ "STL/Spider_ascii.stl", assimp.Process.Triangulate);
    defer assimp.releaseImport(scene);

    try std.testing.expect(scene.mNumMeshes > 0);
    const mesh = scene.getMeshes()[0];
    for (mesh.getFaces()) |face| {
        try std.testing.expectEqual(@as(u32, 3), face.mNumIndices);
    }
}

test "import STL binary" {
    const scene = try importModel(models_root ++ "STL/Spider_binary.stl", assimp.Process.Triangulate);
    defer assimp.releaseImport(scene);

    try std.testing.expect(scene.mNumMeshes > 0);
    try std.testing.expect(scene.getMeshes()[0].mNumVertices > 0);
}

test "import PLY ascii" {
    const scene = try importModel(models_root ++ "PLY/cube.ply", assimp.Process.Triangulate);
    defer assimp.releaseImport(scene);
    try std.testing.expect(scene.mNumMeshes > 0);
}

test "import PLY binary" {
    const scene = try importModel(models_root ++ "PLY/cube_binary.ply", assimp.Process.Triangulate);
    defer assimp.releaseImport(scene);
    try std.testing.expect(scene.mNumMeshes > 0);
}

test "import glTF2 with materials" {
    const scene = try importModel(
        models_root ++ "glTF2/BoxTextured-glTF-Binary/BoxTextured.glb",
        assimp.Process.Triangulate,
    );
    defer assimp.releaseImport(scene);
    try std.testing.expect(scene.mNumMeshes > 0);
    try std.testing.expect(scene.mNumMaterials > 0);
}

test "import 3DS" {
    const scene = try importModel(models_root ++ "3DS/RotatingCube.3DS", assimp.Process.Triangulate);
    defer assimp.releaseImport(scene);
    try std.testing.expect(scene.mNumMeshes > 0);
}

test "import FBX" {
    const scene = try importModel(models_root ++ "FBX/box.fbx", assimp.Process.Triangulate);
    defer assimp.releaseImport(scene);
    try std.testing.expect(scene.mNumMeshes > 0);
    try std.testing.expect(scene.mRootNode != null);
}

test "import glTF2 binary" {
    const scene = try importModel(
        models_root ++ "glTF2/BoxTextured-glTF-Binary/BoxTextured.glb",
        assimp.Process.Triangulate,
    );
    defer assimp.releaseImport(scene);
    try std.testing.expect(scene.mNumMeshes > 0);
    try std.testing.expect(scene.mNumMaterials > 0);
}

test "import glTF2 embedded" {
    const scene = try importModel(
        models_root ++ "glTF2/BoxTextured-glTF-Embedded/BoxTextured.gltf",
        assimp.Process.Triangulate,
    );
    defer assimp.releaseImport(scene);
    try std.testing.expect(scene.mNumMeshes > 0);
}

test "importFileFromMemory loads STL from buffer" {
    const file_data = std.fs.cwd().readFileAlloc(
        std.testing.allocator,
        models_root ++ "STL/triangle.stl",
        1024 * 1024,
    ) catch return error.ImportFailed;
    defer std.testing.allocator.free(file_data);

    const scene = assimp.importFileFromMemory(
        file_data,
        assimp.Process.Triangulate,
        ".stl",
    ) orelse {
        std.debug.print("importFileFromMemory failed: {s}\n", .{assimp.getErrorString()});
        return error.ImportFailed;
    };
    defer assimp.releaseImport(scene);

    try std.testing.expect(scene.mNumMeshes > 0);
    const mesh = scene.getMeshes()[0];
    try std.testing.expect(mesh.mNumVertices > 0);
    try std.testing.expect(mesh.mNumFaces > 0);
    for (mesh.getFaces()) |face| {
        try std.testing.expectEqual(@as(u32, 3), face.mNumIndices);
    }
}

test "importFileFromMemory with OBJ" {
    const file_data = std.fs.cwd().readFileAlloc(
        std.testing.allocator,
        models_root ++ "OBJ/box.obj",
        1024 * 1024,
    ) catch return error.ImportFailed;
    defer std.testing.allocator.free(file_data);

    const scene = assimp.importFileFromMemory(
        file_data,
        assimp.Process.Triangulate,
        ".obj",
    ) orelse {
        std.debug.print("importFileFromMemory OBJ failed: {s}\n", .{assimp.getErrorString()});
        return error.ImportFailed;
    };
    defer assimp.releaseImport(scene);

    try std.testing.expect(scene.mNumMeshes > 0);
}

test "importFileFromMemory with invalid data returns null" {
    const garbage = "this is not a valid model file at all";
    const result = assimp.importFileFromMemory(garbage, assimp.Process.Triangulate, ".stl");
    try std.testing.expect(result == null);
}

test "applyPostProcessing adds normals to existing scene" {
    const scene = try importModel(models_root ++ "OBJ/box.obj", assimp.Process.Triangulate);
    defer assimp.releaseImport(scene);

    const updated = assimp.applyPostProcessing(scene, assimp.Process.GenNormals | assimp.Process.GenBoundingBoxes);
    try std.testing.expect(updated != null);

    for (updated.?.getMeshes()) |mesh| {
        try std.testing.expect(mesh.mNormals != null);
        try std.testing.expect(mesh.mAABB.mMin.x <= mesh.mAABB.mMax.x);
    }
}

test "importFileExWithProperties uses property store" {
    const store = assimp.createPropertyStore() orelse return error.OutOfMemory;
    defer assimp.releasePropertyStore(store);

    assimp.setImportPropertyInteger(store, assimp.config.pp_slm_vertex_limit, 1000000);

    const scene = assimp.importFileExWithProperties(
        models_root ++ "OBJ/box.obj",
        assimp.Process.Triangulate | assimp.Process.SplitLargeMeshes,
        null,
        store,
    ) orelse {
        std.debug.print("importFileExWithProperties failed: {s}\n", .{assimp.getErrorString()});
        return error.ImportFailed;
    };
    defer assimp.releaseImport(scene);

    try std.testing.expect(scene.mNumMeshes > 0);
}

test "scene has root node with children" {
    const scene = try importModel(models_root ++ "OBJ/box.obj", assimp.Process.Triangulate);
    defer assimp.releaseImport(scene);

    const root = scene.mRootNode.?;
    try std.testing.expect(root.mName.length > 0);

    const total = countNodesRecursive(root);
    try std.testing.expect(total >= 1);
}

test "node mesh indices reference valid meshes" {
    const scene = try importModel(models_root ++ "OBJ/box.obj", assimp.Process.Triangulate);
    defer assimp.releaseImport(scene);

    const root = scene.mRootNode.?;
    var stack: [64]*const assimp.Node = undefined;
    var depth: usize = 0;
    stack[depth] = root;
    depth += 1;

    while (depth > 0) {
        depth -= 1;
        const node = stack[depth];
        for (node.getMeshes()) |idx| {
            try std.testing.expect(idx < scene.mNumMeshes);
        }
        for (node.getChildren()) |child| {
            stack[depth] = child;
            depth += 1;
        }
    }
}

test "Scene.getName returns valid string" {
    const scene = try importModel(models_root ++ "FBX/box.fbx", assimp.Process.Triangulate);
    defer assimp.releaseImport(scene);
    _ = scene.getName();
}

test "Scene.hasFlag correctly checks flags" {
    const scene = try importModel(
        models_root ++ "OBJ/box.obj",
        assimp.Process.Triangulate,
    );
    defer assimp.releaseImport(scene);

    try std.testing.expect(!scene.hasFlag(assimp.SceneFlags.incomplete));
    try std.testing.expect(!scene.hasFlag(assimp.SceneFlags.terrain));
}

test "mesh vertices are finite" {
    const scene = try importModel(models_root ++ "OBJ/box.obj", assimp.Process.Triangulate);
    defer assimp.releaseImport(scene);

    for (scene.getMeshes()) |mesh| {
        for (mesh.getVertices()) |v| {
            try std.testing.expect(std.math.isFinite(v.x));
            try std.testing.expect(std.math.isFinite(v.y));
            try std.testing.expect(std.math.isFinite(v.z));
        }
    }
}

test "face indices are within vertex range" {
    const scene = try importModel(models_root ++ "OBJ/box.obj", assimp.Process.Triangulate);
    defer assimp.releaseImport(scene);

    for (scene.getMeshes()) |mesh| {
        for (mesh.getFaces()) |face| {
            for (face.getIndices()) |idx| {
                try std.testing.expect(idx < mesh.mNumVertices);
            }
        }
    }
}

test "triangulated faces have 3 indices" {
    const scene = try importModel(models_root ++ "OBJ/box.obj", assimp.Process.Triangulate);
    defer assimp.releaseImport(scene);

    for (scene.getMeshes()) |mesh| {
        for (mesh.getFaces()) |face| {
            try std.testing.expectEqual(@as(u32, 3), face.mNumIndices);
        }
    }
}

test "mesh getNormals returns correct slice length" {
    const scene = try importModel(
        models_root ++ "OBJ/box.obj",
        assimp.Process.Triangulate | assimp.Process.GenNormals,
    );
    defer assimp.releaseImport(scene);

    for (scene.getMeshes()) |mesh| {
        const normals = mesh.getNormals() orelse {
            try std.testing.expect(false);
            continue;
        };
        try std.testing.expectEqual(mesh.mNumVertices, @as(u32, @intCast(normals.len)));
        for (normals) |n| {
            const len = @sqrt(n.x * n.x + n.y * n.y + n.z * n.z);
            try std.testing.expect(len > 0.9 and len < 1.1);
        }
    }
}

test "mesh getTangents and getBitangents via helpers" {
    const scene = try importModel(
        models_root ++ "glTF2/BoxTextured-glTF-Binary/BoxTextured.glb",
        assimp.Process.Triangulate | assimp.Process.GenNormals | assimp.Process.CalcTangentSpace,
    );
    defer assimp.releaseImport(scene);

    for (scene.getMeshes()) |mesh| {
        if (mesh.getTextureCoords(0) != null) {
            const tangents = mesh.getTangents() orelse {
                try std.testing.expect(false);
                continue;
            };
            const bitangents = mesh.getBitangents() orelse {
                try std.testing.expect(false);
                continue;
            };
            try std.testing.expectEqual(mesh.mNumVertices, @as(u32, @intCast(tangents.len)));
            try std.testing.expectEqual(mesh.mNumVertices, @as(u32, @intCast(bitangents.len)));
            for (tangents) |t| {
                const len = @sqrt(t.x * t.x + t.y * t.y + t.z * t.z);
                try std.testing.expect(len > 0.5 and len < 1.5);
            }
        }
    }
}

test "mesh getTextureCoords returns correct slice for channel 0" {
    const scene = try importModel(
        models_root ++ "glTF2/BoxTextured-glTF-Binary/BoxTextured.glb",
        assimp.Process.Triangulate,
    );
    defer assimp.releaseImport(scene);

    for (scene.getMeshes()) |mesh| {
        if (mesh.getTextureCoords(0)) |uvs| {
            try std.testing.expectEqual(mesh.mNumVertices, @as(u32, @intCast(uvs.len)));
            for (uvs) |uv| {
                try std.testing.expect(std.math.isFinite(uv.x));
                try std.testing.expect(std.math.isFinite(uv.y));
            }
        }
        try std.testing.expect(mesh.getTextureCoords(7) == null);
    }
}

test "mesh getColors returns null for models without vertex colors" {
    const scene = try importModel(models_root ++ "OBJ/box.obj", assimp.Process.Triangulate);
    defer assimp.releaseImport(scene);

    for (scene.getMeshes()) |mesh| {
        try std.testing.expect(mesh.getColors(0) == null);
    }
}

test "mesh hasPrimitiveType" {
    const scene = try importModel(
        models_root ++ "OBJ/box.obj",
        assimp.Process.Triangulate,
    );
    defer assimp.releaseImport(scene);

    for (scene.getMeshes()) |mesh| {
        try std.testing.expect(mesh.hasPrimitiveType(assimp.PrimitiveType.triangle));
        try std.testing.expect(!mesh.hasPrimitiveType(assimp.PrimitiveType.point));
    }
}

test "mesh getName returns valid string" {
    const scene = try importModel(models_root ++ "FBX/box.fbx", assimp.Process.Triangulate);
    defer assimp.releaseImport(scene);

    for (scene.getMeshes()) |mesh| {
        const name = mesh.getName();
        try std.testing.expect(name.len > 0);
    }
}

test "bone weights have valid vertex IDs and weights" {
    const scene = try importModel(
        models_root ++ "FBX/animation_with_skeleton.fbx",
        assimp.Process.Triangulate,
    );
    defer assimp.releaseImport(scene);

    for (scene.getMeshes()) |mesh| {
        for (mesh.getBones()) |bone| {
            const name = assimp.boneName(bone);
            try std.testing.expect(name.len > 0);

            const weights = assimp.boneWeights(bone);
            try std.testing.expect(weights.len > 0);
            for (weights) |w| {
                try std.testing.expect(w.mVertexId < mesh.mNumVertices);
                try std.testing.expect(w.mWeight >= 0.0 and w.mWeight <= 1.0 + 0.001);
            }
        }
    }
}

test "animation has valid duration and channels" {
    const scene = try importModel(
        models_root ++ "FBX/animation_with_skeleton.fbx",
        assimp.Process.Triangulate,
    );
    defer assimp.releaseImport(scene);

    try std.testing.expect(scene.mNumAnimations > 0);
    const anims = scene.getAnimations();
    try std.testing.expectEqual(scene.mNumAnimations, @as(u32, @intCast(anims.len)));

    const anim = anims[0];
    const anim_name = assimp.animationName(anim);
    try std.testing.expect(anim_name.len > 0);

    try std.testing.expect(anim.mDuration > 0);

    const channels = assimp.animationChannels(anim);
    try std.testing.expect(channels.len > 0);

    _ = assimp.animationMeshChannels(anim);
    _ = assimp.animationMorphChannels(anim);
}

test "animation keyframes have monotonically increasing times" {
    const scene = try importModel(
        models_root ++ "FBX/animation_with_skeleton.fbx",
        assimp.Process.Triangulate,
    );
    defer assimp.releaseImport(scene);

    const channels = assimp.animationChannels(scene.getAnimations()[0]);
    for (channels) |ch| {
        const pos_keys = assimp.nodeAnimPositionKeys(ch);
        if (pos_keys.len > 1) {
            for (1..pos_keys.len) |i| {
                try std.testing.expect(pos_keys[i].mTime >= pos_keys[i - 1].mTime);
            }
        }

        const rot_keys = assimp.nodeAnimRotationKeys(ch);
        if (rot_keys.len > 1) {
            for (1..rot_keys.len) |i| {
                try std.testing.expect(rot_keys[i].mTime >= rot_keys[i - 1].mTime);
            }
        }

        const scale_keys = assimp.nodeAnimScalingKeys(ch);
        if (scale_keys.len > 1) {
            for (1..scale_keys.len) |i| {
                try std.testing.expect(scale_keys[i].mTime >= scale_keys[i - 1].mTime);
            }
        }
    }
}

test "3DS model with camera exposes camera data" {
    const scene = try importModel(
        models_root ++ "3DS/CameraRollAnim.3ds",
        assimp.Process.Triangulate,
    );
    defer assimp.releaseImport(scene);

    try std.testing.expect(scene.mNumCameras > 0);
    const cameras = scene.getCameras();
    try std.testing.expectEqual(scene.mNumCameras, @as(u32, @intCast(cameras.len)));

    const cam = cameras[0];
    const cam_name = assimp.cameraName(cam);
    try std.testing.expect(cam_name.len > 0);

    try std.testing.expect(cam.mHorizontalFOV > 0);
    try std.testing.expect(cam.mClipPlaneNear < cam.mClipPlaneFar);
}

test "materials are accessible and mesh indices valid" {
    const scene = try importModel(models_root ++ "OBJ/box.obj", assimp.Process.Triangulate);
    defer assimp.releaseImport(scene);

    const materials = scene.getMaterials();
    try std.testing.expect(materials.len > 0);

    for (scene.getMeshes()) |mesh| {
        try std.testing.expect(mesh.mMaterialIndex < scene.mNumMaterials);
    }
}

test "getMaterialString returns valid material names" {
    const scene = try importModel(models_root ++ "FBX/box.fbx", assimp.Process.Triangulate);
    defer assimp.releaseImport(scene);

    try std.testing.expect(scene.mNumMaterials > 0);
    const materials = scene.getMaterials();
    try std.testing.expectEqual(scene.mNumMaterials, @as(u32, @intCast(materials.len)));

    for (materials) |mat| {
        if (assimp.getMaterialString(mat, assimp.matkey.name)) |name_str| {
            const name = assimp.stringSlice(&name_str);
            try std.testing.expect(name.len > 0);
        }
    }
}

test "getMaterialColor returns finite color components" {
    const scene = try importModel(models_root ++ "FBX/box.fbx", assimp.Process.Triangulate);
    defer assimp.releaseImport(scene);

    for (scene.getMaterials()) |mat| {
        if (assimp.getMaterialColor(mat, assimp.matkey.color_diffuse)) |color| {
            try std.testing.expect(std.math.isFinite(color.r));
            try std.testing.expect(std.math.isFinite(color.g));
            try std.testing.expect(std.math.isFinite(color.b));
            try std.testing.expect(std.math.isFinite(color.a));
            try std.testing.expect(color.r >= 0.0 and color.r <= 1.001);
            try std.testing.expect(color.g >= 0.0 and color.g <= 1.001);
            try std.testing.expect(color.b >= 0.0 and color.b <= 1.001);
        }
    }
}

test "getMaterialFloat returns valid opacity" {
    const scene = try importModel(models_root ++ "FBX/box.fbx", assimp.Process.Triangulate);
    defer assimp.releaseImport(scene);

    for (scene.getMaterials()) |mat| {
        if (assimp.getMaterialFloat(mat, assimp.matkey.opacity)) |opacity| {
            try std.testing.expect(std.math.isFinite(opacity));
            try std.testing.expect(opacity >= 0.0 and opacity <= 1.001);
        }
    }
}

test "getMaterialInteger returns valid shading model" {
    const scene = try importModel(models_root ++ "FBX/box.fbx", assimp.Process.Triangulate);
    defer assimp.releaseImport(scene);

    for (scene.getMaterials()) |mat| {
        if (assimp.getMaterialInteger(mat, assimp.matkey.shading_model)) |shading| {
            try std.testing.expect(shading >= 0 and shading <= 11);
        }
    }
}

test "getMaterialFloatArray returns shininess" {
    const scene = try importModel(models_root ++ "FBX/box.fbx", assimp.Process.Triangulate);
    defer assimp.releaseImport(scene);

    for (scene.getMaterials()) |mat| {
        var buf: [4]f32 = undefined;
        if (assimp.getMaterialFloatArray(mat, assimp.matkey.shininess, &buf)) |result| {
            try std.testing.expect(result.len >= 1);
            try std.testing.expect(std.math.isFinite(result[0]));
        }
    }
}

test "getMaterialProperty returns raw property data" {
    const scene = try importModel(models_root ++ "FBX/box.fbx", assimp.Process.Triangulate);
    defer assimp.releaseImport(scene);

    for (scene.getMaterials()) |mat| {
        if (assimp.getMaterialProperty(mat, assimp.matkey.name)) |prop| {
            try std.testing.expect(prop.mDataLength > 0);
        }
    }
}

test "getMaterialTextureCount and getMaterialTexture" {
    const scene = try importModel(
        models_root ++ "glTF2/BoxTextured-glTF-Binary/BoxTextured.glb",
        assimp.Process.Triangulate,
    );
    defer assimp.releaseImport(scene);

    var found_texture = false;
    for (scene.getMaterials()) |mat| {
        const count = assimp.getMaterialTextureCount(mat, .diffuse);
        if (count > 0) {
            const tex_info = assimp.getMaterialTexture(mat, .diffuse, 0) orelse continue;
            const path = assimp.stringSlice(&tex_info.path);
            try std.testing.expect(path.len > 0);
            found_texture = true;
        }

        const pbr_count = assimp.getMaterialTextureCount(mat, .base_color);
        if (pbr_count > 0) {
            if (assimp.getMaterialTexture(mat, .base_color, 0)) |tex_info| {
                try std.testing.expect(assimp.stringSlice(&tex_info.path).len > 0);
                found_texture = true;
            }
        }
    }
    try std.testing.expect(found_texture);
}

test "textureTypeToString returns non-empty strings" {
    const diffuse_str = std.mem.span(assimp.textureTypeToString(.diffuse));
    try std.testing.expect(diffuse_str.len > 0);

    const normals_str = std.mem.span(assimp.textureTypeToString(.normals));
    try std.testing.expect(normals_str.len > 0);

    const none_str = std.mem.span(assimp.textureTypeToString(.none));
    try std.testing.expect(none_str.len > 0);

    try std.testing.expect(!std.mem.eql(u8, diffuse_str, normals_str));
}

test "multiple post-process flags" {
    const flags = assimp.Process.Triangulate |
        assimp.Process.JoinIdenticalVertices |
        assimp.Process.GenNormals |
        assimp.Process.ValidateDataStructure |
        assimp.Process.ImproveCacheLocality |
        assimp.Process.OptimizeMeshes |
        assimp.Process.GenBoundingBoxes;

    const scene = try importModel(models_root ++ "FBX/box.fbx", flags);
    defer assimp.releaseImport(scene);

    try std.testing.expect(scene.mNumMeshes > 0);
    for (scene.getMeshes()) |mesh| {
        const aabb = mesh.mAABB;
        try std.testing.expect(aabb.mMin.x <= aabb.mMax.x);
        try std.testing.expect(aabb.mMin.y <= aabb.mMax.y);
        try std.testing.expect(aabb.mMin.z <= aabb.mMax.z);
    }
}

test "PreTransformVertices flattens hierarchy" {
    const scene = try importModel(
        models_root ++ "FBX/box.fbx",
        assimp.Process.Triangulate | assimp.Process.PreTransformVertices,
    );
    defer assimp.releaseImport(scene);

    const root = scene.mRootNode.?;
    const total = countNodesRecursive(root);
    try std.testing.expect(total <= scene.mNumMeshes + 2);
}

test "process presets produce valid output" {
    {
        const scene = try importModel(models_root ++ "OBJ/box.obj", assimp.Process.TargetRealtimeFast);
        defer assimp.releaseImport(scene);
        try std.testing.expect(scene.mNumMeshes > 0);
        for (scene.getMeshes()) |mesh| {
            for (mesh.getFaces()) |face| {
                try std.testing.expectEqual(@as(u32, 3), face.mNumIndices);
            }
        }
    }
    {
        const scene = try importModel(models_root ++ "OBJ/box.obj", assimp.Process.TargetRealtimeQuality);
        defer assimp.releaseImport(scene);
        try std.testing.expect(scene.mNumMeshes > 0);
        for (scene.getMeshes()) |mesh| {
            try std.testing.expect(mesh.getNormals() != null);
        }
    }
    {
        const scene = try importModel(models_root ++ "OBJ/box.obj", assimp.Process.TargetRealtimeMaxQuality);
        defer assimp.releaseImport(scene);
        try std.testing.expect(scene.mNumMeshes > 0);
        try std.testing.expect(!scene.hasFlag(assimp.SceneFlags.incomplete));
    }
}

test "import nonexistent file returns null" {
    const result = assimp.importFile("this_file_does_not_exist.obj", assimp.Process.Triangulate);
    try std.testing.expect(result == null);
    const err = assimp.getErrorString();
    try std.testing.expect(err[0] != 0);
}

test "import empty path returns null" {
    const result = assimp.importFile("", assimp.Process.Triangulate);
    try std.testing.expect(result == null);
}

test "STL ascii and binary produce same vertex count" {
    const ascii = try importModel(models_root ++ "STL/Spider_ascii.stl", assimp.Process.Triangulate);
    defer assimp.releaseImport(ascii);

    const binary = try importModel(models_root ++ "STL/Spider_binary.stl", assimp.Process.Triangulate);
    defer assimp.releaseImport(binary);

    try std.testing.expectEqual(ascii.mNumMeshes, binary.mNumMeshes);

    var ascii_total_verts: u32 = 0;
    for (ascii.getMeshes()) |m| ascii_total_verts += m.mNumVertices;

    var binary_total_verts: u32 = 0;
    for (binary.getMeshes()) |m| binary_total_verts += m.mNumVertices;

    try std.testing.expectEqual(ascii_total_verts, binary_total_verts);
}

test "glTF2 embedded textures accessible via getTextures" {
    const scene = try importModel(
        models_root ++ "glTF2/BoxTextured-glTF-Embedded/BoxTextured.gltf",
        assimp.Process.Triangulate,
    );
    defer assimp.releaseImport(scene);

    const textures = scene.getTextures();
    try std.testing.expect(textures.len > 0);

    const tex = textures[0];
    try std.testing.expect(tex.mWidth > 0);
}

test "getEmbeddedTexture finds texture by name" {
    const scene = try importModel(
        models_root ++ "glTF2/BoxTextured-glTF-Embedded/BoxTextured.gltf",
        assimp.Process.Triangulate,
    );
    defer assimp.releaseImport(scene);

    if (assimp.getEmbeddedTexture(scene, "*0")) |tex| {
        try std.testing.expect(tex.mWidth > 0);
    }

    try std.testing.expect(assimp.getEmbeddedTexture(scene, "*999") == null);
}

test "isExtensionSupported positive and negative" {
    try std.testing.expect(assimp.isExtensionSupported(".obj"));
    try std.testing.expect(assimp.isExtensionSupported(".fbx"));
    try std.testing.expect(assimp.isExtensionSupported(".stl"));
    try std.testing.expect(assimp.isExtensionSupported(".glb"));
    try std.testing.expect(assimp.isExtensionSupported(".gltf"));
    try std.testing.expect(assimp.isExtensionSupported(".ply"));

    try std.testing.expect(!assimp.isExtensionSupported(".zzzzz"));
    try std.testing.expect(!assimp.isExtensionSupported(".mp3"));
}

test "getExtensionList returns non-empty list" {
    var ext_list: assimp.String = std.mem.zeroes(assimp.String);
    assimp.getExtensionList(&ext_list);
    try std.testing.expect(ext_list.length > 0);
    const list = assimp.stringSlice(&ext_list);
    try std.testing.expect(std.mem.indexOf(u8, list, ".obj") != null);
    try std.testing.expect(std.mem.indexOf(u8, list, ".fbx") != null);
}

test "getImportFormatCount and getImportFormatDescription" {
    const count = assimp.getImportFormatCount();
    try std.testing.expect(count > 10); // 1, 2, many :P

    if (assimp.getImportFormatDescription(0)) |desc| {
        try std.testing.expect(desc.mName != null);
        try std.testing.expect(desc.mFileExtensions != null);
    }
    if (assimp.getImportFormatDescription(count - 1)) |desc| {
        try std.testing.expect(desc.mName != null);
    }

    try std.testing.expect(assimp.getImportFormatDescription(count) == null);
}

test "getImporterDesc returns description for known extensions" {
    if (assimp.getImporterDesc("obj")) |desc| {
        try std.testing.expect(desc.mName != null);
        const name = std.mem.span(desc.mName);
        try std.testing.expect(name.len > 0);
    }
}

test "property store create, configure, and use" {
    const store = assimp.createPropertyStore() orelse return error.OutOfMemory;
    defer assimp.releasePropertyStore(store);

    assimp.setImportPropertyInteger(store, assimp.config.pp_slm_vertex_limit, 65536);
    assimp.setImportPropertyFloat(store, assimp.config.pp_ct_max_smoothing_angle, 45.0);

    const scene = assimp.importFileExWithProperties(
        models_root ++ "FBX/box.fbx",
        assimp.Process.Triangulate,
        null,
        store,
    ) orelse return error.ImportFailed;
    defer assimp.releaseImport(scene);

    try std.testing.expect(scene.mNumMeshes > 0);
}

test "setImportPropertyString works" {
    const store = assimp.createPropertyStore() orelse return error.OutOfMemory;
    defer assimp.releasePropertyStore(store);

    var str: assimp.String = std.mem.zeroes(assimp.String);
    const exclude = "MaterialToExclude";
    @memcpy(str.data[0..exclude.len], exclude);
    str.length = exclude.len;

    assimp.setImportPropertyString(store, assimp.config.pp_rrm_exclude_list, &str);
}

test "version functions return consistent values" {
    const major = assimp.version.getMajor();
    const minor = assimp.version.getMinor();
    const patch = assimp.version.getPatch();
    const revision = assimp.version.getRevision();

    try std.testing.expect(major >= 5);
    try std.testing.expect(minor <= 99);
    try std.testing.expect(patch <= 99);
    _ = revision;

    const branch = std.mem.span(assimp.version.getBranchName());
    _ = branch;

    const flags = assimp.version.getCompileFlags();
    _ = flags;

    const legal = std.mem.span(assimp.version.getLegalString());
    try std.testing.expect(legal.len > 0);
    try std.testing.expect(std.mem.indexOf(u8, legal, "assimp") != null or
        std.mem.indexOf(u8, legal, "Open Asset Import") != null);
}

test "identity matrices" {
    var mat4: assimp.Matrix4x4 = undefined;
    assimp.math.identityMatrix4(&mat4);
    try std.testing.expectApproxEqAbs(@as(f32, 1.0), mat4.a1, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 0.0), mat4.a2, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 0.0), mat4.a3, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 0.0), mat4.a4, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 1.0), mat4.b2, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 1.0), mat4.c3, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 1.0), mat4.d4, 0.001);

    var mat3: assimp.Matrix3x3 = undefined;
    assimp.math.identityMatrix3(&mat3);
    try std.testing.expectApproxEqAbs(@as(f32, 1.0), mat3.a1, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 0.0), mat3.a2, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 0.0), mat3.b1, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 1.0), mat3.b2, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 1.0), mat3.c3, 0.001);
}

test "decomposeMatrix on identity yields unit scale, zero position" {
    var mat4: assimp.Matrix4x4 = undefined;
    assimp.math.identityMatrix4(&mat4);
    const result = assimp.math.decomposeMatrix(&mat4);
    try std.testing.expectApproxEqAbs(@as(f32, 1.0), result.scaling.x, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 1.0), result.scaling.y, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 1.0), result.scaling.z, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 0.0), result.position.x, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 0.0), result.position.y, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 0.0), result.position.z, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 1.0), result.rotation.w, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 0.0), result.rotation.x, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 0.0), result.rotation.y, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 0.0), result.rotation.z, 0.001);
}

test "transposeMatrix4 on non-identity matrix" {
    var mat4: assimp.Matrix4x4 = undefined;
    assimp.math.identityMatrix4(&mat4);
    mat4.a2 = 2.0;
    mat4.b1 = 3.0;

    assimp.math.transposeMatrix4(&mat4);
    try std.testing.expectApproxEqAbs(@as(f32, 3.0), mat4.a2, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 2.0), mat4.b1, 0.001);
}

test "transposeMatrix3 swaps elements" {
    var mat3: assimp.Matrix3x3 = undefined;
    assimp.math.identityMatrix3(&mat3);
    mat3.a2 = 5.0;
    mat3.b1 = 7.0;

    assimp.math.transposeMatrix3(&mat3);
    try std.testing.expectApproxEqAbs(@as(f32, 7.0), mat3.a2, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 5.0), mat3.b1, 0.001);
}

test "multiplyMatrix4 identity times identity equals identity" {
    var a: assimp.Matrix4x4 = undefined;
    var b: assimp.Matrix4x4 = undefined;
    assimp.math.identityMatrix4(&a);
    assimp.math.identityMatrix4(&b);

    assimp.math.multiplyMatrix4(&a, &b);
    try std.testing.expectApproxEqAbs(@as(f32, 1.0), a.a1, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 0.0), a.a2, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 1.0), a.b2, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 1.0), a.d4, 0.001);
}

test "multiplyMatrix3 identity times identity equals identity" {
    var a: assimp.Matrix3x3 = undefined;
    var b: assimp.Matrix3x3 = undefined;
    assimp.math.identityMatrix3(&a);
    assimp.math.identityMatrix3(&b);

    assimp.math.multiplyMatrix3(&a, &b);
    try std.testing.expectApproxEqAbs(@as(f32, 1.0), a.a1, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 0.0), a.a2, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 1.0), a.c3, 0.001);
}

test "transformVecByMatrix4 with identity preserves vector" {
    var mat4: assimp.Matrix4x4 = undefined;
    assimp.math.identityMatrix4(&mat4);

    var vec = assimp.Vector3D{ .x = 1.0, .y = 2.0, .z = 3.0 };
    assimp.math.transformVecByMatrix4(&vec, &mat4);

    try std.testing.expectApproxEqAbs(@as(f32, 1.0), vec.x, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 2.0), vec.y, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 3.0), vec.z, 0.001);
}

test "transformVecByMatrix3 with identity preserves vector" {
    var mat3: assimp.Matrix3x3 = undefined;
    assimp.math.identityMatrix3(&mat3);

    var vec = assimp.Vector3D{ .x = 4.0, .y = 5.0, .z = 6.0 };
    assimp.math.transformVecByMatrix3(&vec, &mat3);

    try std.testing.expectApproxEqAbs(@as(f32, 4.0), vec.x, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 5.0), vec.y, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 6.0), vec.z, 0.001);
}

test "quaternionFromMatrix on identity yields identity quaternion" {
    var mat3: assimp.Matrix3x3 = undefined;
    assimp.math.identityMatrix3(&mat3);

    const quat = assimp.math.quaternionFromMatrix(&mat3);
    try std.testing.expectApproxEqAbs(@as(f32, 1.0), quat.w, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 0.0), quat.x, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 0.0), quat.y, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 0.0), quat.z, 0.001);
}

test "getMemoryRequirements returns plausible values" {
    const scene = try importModel(models_root ++ "FBX/box.fbx", assimp.Process.Triangulate);
    defer assimp.releaseImport(scene);

    var info: assimp.MemoryInfo = undefined;
    assimp.getMemoryRequirements(scene, &info);
    try std.testing.expect(info.total > 0);
    try std.testing.expect(info.meshes > 0);
    try std.testing.expect(info.materials > 0);
    try std.testing.expect(info.nodes > 0);
    try std.testing.expect(info.total >= info.meshes);
}

test "getExportFormatCount and getExportFormatDescription" {
    const count = assimp.getExportFormatCount();
    try std.testing.expect(count > 0);

    if (assimp.getExportFormatDescription(0)) |desc| {
        defer assimp.releaseExportFormatDescription(desc);
        try std.testing.expect(desc.id != null);
        try std.testing.expect(desc.description != null);
        try std.testing.expect(desc.fileExtension != null);
    }

    try std.testing.expect(assimp.getExportFormatDescription(count) == null);
}

test "exportSceneToBlob produces valid data" {
    const scene = try importModel(models_root ++ "OBJ/box.obj", assimp.Process.Triangulate);
    defer assimp.releaseImport(scene);

    const blob = assimp.exportSceneToBlob(scene, "obj", 0) orelse {
        std.debug.print("exportSceneToBlob failed\n", .{});
        return error.ExportFailed;
    };
    defer assimp.releaseExportBlob(blob);

    try std.testing.expect(blob.size > 0);
    try std.testing.expect(blob.data != null);
}

test "exportSceneToBlob roundtrip preserves mesh data" {
    const scene = try importModel(models_root ++ "OBJ/box.obj", assimp.Process.Triangulate);
    defer assimp.releaseImport(scene);

    const original_faces = scene.getMeshes()[0].mNumFaces;

    const blob = assimp.exportSceneToBlob(scene, "obj", 0) orelse return error.ExportFailed;
    defer assimp.releaseExportBlob(blob);

    const data: [*]const u8 = @ptrCast(blob.data);
    const reimported = assimp.importFileFromMemory(
        data[0..blob.size],
        assimp.Process.Triangulate,
        ".obj",
    ) orelse return error.ImportFailed;
    defer assimp.releaseImport(reimported);

    try std.testing.expect(reimported.mNumMeshes > 0);
    try std.testing.expectEqual(original_faces, reimported.getMeshes()[0].mNumFaces);
    try std.testing.expect(reimported.getMeshes()[0].mNumVertices > 0);
}

test "copyScene and freeScene" {
    const scene = try importModel(models_root ++ "OBJ/box.obj", assimp.Process.Triangulate);
    defer assimp.releaseImport(scene);

    const copy = assimp.copyScene(scene) orelse return error.CopyFailed;
    defer assimp.freeScene(copy);

    try std.testing.expectEqual(scene.mNumMeshes, copy.mNumMeshes);
    try std.testing.expectEqual(scene.mNumMaterials, copy.mNumMaterials);
}

test "exportScene writes file to disk" {
    const scene = try importModel(models_root ++ "OBJ/box.obj", assimp.Process.Triangulate);
    defer assimp.releaseImport(scene);

    const tmp_path = "/tmp/assimp_zig_test_export.obj";
    const result = assimp.exportScene(scene, "obj", tmp_path, 0);
    try std.testing.expectEqual(assimp.Return.success, result);

    const reimported = assimp.importFile(tmp_path, assimp.Process.Triangulate) orelse
        return error.ImportFailed;
    defer assimp.releaseImport(reimported);

    try std.testing.expect(reimported.mNumMeshes > 0);
    try std.testing.expectEqual(scene.mNumMeshes, reimported.mNumMeshes);

    std.fs.deleteFileAbsolute(tmp_path) catch {};
}

test "GenBoundingBoxes produces valid AABB" {
    const scene = try importModel(
        models_root ++ "STL/Spider_ascii.stl",
        assimp.Process.Triangulate | assimp.Process.GenBoundingBoxes,
    );
    defer assimp.releaseImport(scene);

    for (scene.getMeshes()) |mesh| {
        const aabb = mesh.mAABB;
        for (mesh.getVertices()) |v| {
            try std.testing.expect(v.x >= aabb.mMin.x - 0.001);
            try std.testing.expect(v.y >= aabb.mMin.y - 0.001);
            try std.testing.expect(v.z >= aabb.mMin.z - 0.001);
            try std.testing.expect(v.x <= aabb.mMax.x + 0.001);
            try std.testing.expect(v.y <= aabb.mMax.y + 0.001);
            try std.testing.expect(v.z <= aabb.mMax.z + 0.001);
        }
    }
}
