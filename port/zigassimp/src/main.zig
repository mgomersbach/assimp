const std = @import("std");

pub const c = @cImport({
    @cInclude("assimp/anim.h");
    @cInclude("assimp/camera.h");
    @cInclude("assimp/cfileio.h");
    @cInclude("assimp/cimport.h");
    @cInclude("assimp/importerdesc.h");
    @cInclude("assimp/light.h");
    @cInclude("assimp/material.h");
    @cInclude("assimp/mesh.h");
    @cInclude("assimp/metadata.h");
    @cInclude("assimp/postprocess.h");
    @cInclude("assimp/scene.h");
    @cInclude("assimp/texture.h");
    @cInclude("assimp/version.h");
});

