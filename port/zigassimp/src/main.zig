const std = @import("std");

pub const c = @cImport({
    @cInclude("assimp/cimport.h");
    @cInclude("assimp/cfileio.h");
    @cInclude("assimp/importerdesc.h");
    @cInclude("assimp/metadata.h");
    @cInclude("assimp/version.h");
    @cInclude("assimp/texture.h");
    @cInclude("assimp/material.h");
    @cInclude("assimp/mesh.h");
    @cInclude("assimp/light.h");
    @cInclude("assimp/camera.h");
    @cInclude("assimp/anim.h");
    @cInclude("assimp/postprocess.h");
    @cInclude("assimp/scene.h");
});

pub const AABB = c.aiAABB;
pub const Animation = c.aiAnimation;
pub const AnimMesh = c.aiAnimMesh;
pub const Bone = c.aiBone;
pub const Camera = c.aiCamera;
pub const Color3D = c.aiColor3D;
pub const Color4D = c.aiColor4D;
pub const File = c.aiFile;
pub const FileIO = c.aiFileIO;
pub const ImporterDesc = c.aiImporterDesc;
pub const Light = c.aiLight;
pub const LogStream = c.aiLogStream;
pub const Material = c.aiMaterial;
pub const MaterialProperty = c.aiMaterialProperty;
pub const Matrix3x3 = c.aiMatrix3x3;
pub const Matrix4x4 = c.aiMatrix4x4;
pub const MemoryInfo = c.aiMemoryInfo;
pub const MeshAnim = c.aiMeshAnim;
pub const MeshKey = c.aiMeshKey;
pub const MeshMorphAnim = c.aiMeshMorphAnim;
pub const MeshMorphKey = c.aiMeshMorphKey;
pub const Metadata = c.aiMetadata;
pub const MetadataEntry = c.aiMetadataEntry;
pub const NodeAnim = c.aiNodeAnim;
pub const Plane = c.aiPlane;
pub const PropertyStore = c.aiPropertyStore;
pub const Quaternion = c.aiQuaternion;
pub const QuatKey = c.aiQuatKey;
pub const Ray = c.aiRay;
pub const Skeleton = c.aiSkeleton;
pub const SkeletonBone = c.aiSkeletonBone;
pub const String = c.aiString;
pub const Texel = c.aiTexel;
pub const Texture = c.aiTexture;
pub const UVTransform = c.aiUVTransform;
pub const Vector2D = c.aiVector2D;
pub const Vector3D = c.aiVector3D;
pub const VectorKey = c.aiVectorKey;
pub const VertexWeight = c.aiVertexWeight;

pub const max_color_sets: u32 = 0x8;
pub const max_texture_coords: u32 = 0x8;

pub const Face = extern struct {
    mNumIndices: u32,
    mIndices: ?[*]u32,

    pub fn getIndices(self: *const Face) []const u32 {
        if (self.mNumIndices == 0 or self.mIndices == null) return &[_]u32{};
        return self.mIndices.?[0..self.mNumIndices];
    }
};

pub fn animationMeshChannels(anim: *const Animation) []const *const MeshAnim {
    if (anim.mNumMeshChannels == 0) return &[_]*const MeshAnim{};
    const ptr: [*]const *const MeshAnim = @ptrCast(anim.mMeshChannels);
    return ptr[0..anim.mNumMeshChannels];
}

pub fn stringSlice(s: *const String) []const u8 {
    return s.data[0..s.length];
}

pub const Node = extern struct {
    mName: String,
    mTransformation: Matrix4x4,
    mParent: ?*Node,
    mNumChildren: u32,
    mChildren: ?[*]const *Node,
    mNumMeshes: u32,
    mMeshes: ?[*]u32,
    mMetaData: ?*Metadata,

    pub fn getChildren(self: *const Node) []const *const Node {
        if (self.mNumChildren == 0 or self.mChildren == null) return &[_]*const Node{};
        return self.mChildren.?[0..self.mNumChildren];
    }

    pub fn getMeshes(self: *const Node) []const u32 {
        if (self.mNumMeshes == 0 or self.mMeshes == null) return &[_]u32{};
        return self.mMeshes.?[0..self.mNumMeshes];
    }

    pub fn getName(self: *const Node) []const u8 {
        return stringSlice(&self.mName);
    }
};




pub const Mesh = extern struct {
    mPrimitiveTypes: u32,
    mNumVertices: u32,
    mNumFaces: u32,
    mVertices: ?[*]Vector3D,
    mNormals: ?[*]Vector3D,
    mTangents: ?[*]Vector3D,
    mBitangents: ?[*]Vector3D,
    mColors: [max_color_sets]?[*]Color4D,
    mTextureCoords: [max_texture_coords]?[*]Vector3D,
    mNumUVComponents: [max_texture_coords]u32,
    mFaces: ?[*]Face,
    mNumBones: u32,
    mBones: ?[*]const *Bone,
    mMaterialIndex: u32,
    mName: String,
    mNumAnimMeshes: u32,
    mAnimMeshes: ?[*]const *AnimMesh,
    mMethod: u32,
    mAABB: AABB,
    mTextureCoordsNames: ?[*]const *String,

    pub fn getVertices(self: *const Mesh) []const Vector3D {
        if (self.mNumVertices == 0 or self.mVertices == null) return &[_]Vector3D{};
        return self.mVertices.?[0..self.mNumVertices];
    }

    pub fn getNormals(self: *const Mesh) ?[]const Vector3D {
        if (self.mNormals == null) return null;
        return self.mNormals.?[0..self.mNumVertices];
    }

    pub fn getTangents(self: *const Mesh) ?[]const Vector3D {
        if (self.mTangents == null) return null;
        return self.mTangents.?[0..self.mNumVertices];
    }

    pub fn getBitangents(self: *const Mesh) ?[]const Vector3D {
        if (self.mBitangents == null) return null;
        return self.mBitangents.?[0..self.mNumVertices];
    }

    pub fn getTextureCoords(self: *const Mesh, channel: u3) ?[]const Vector3D {
        if (self.mTextureCoords[channel] == null) return null;
        return self.mTextureCoords[channel].?[0..self.mNumVertices];
    }

    pub fn getColors(self: *const Mesh, channel: u3) ?[]const Color4D {
        if (self.mColors[channel] == null) return null;
        return self.mColors[channel].?[0..self.mNumVertices];
    }

    pub fn getFaces(self: *const Mesh) []const Face {
        if (self.mNumFaces == 0 or self.mFaces == null) return &[_]Face{};
        return self.mFaces.?[0..self.mNumFaces];
    }

    pub fn getBones(self: *const Mesh) []const *const Bone {
        if (self.mNumBones == 0 or self.mBones == null) return &[_]*const Bone{};
        return self.mBones.?[0..self.mNumBones];
    }

    pub fn getName(self: *const Mesh) []const u8 {
        return stringSlice(&self.mName);
    }

    pub fn hasPrimitiveType(self: *const Mesh, ptype: u32) bool {
        return (self.mPrimitiveTypes & ptype) != 0;
    }
};


pub const Scene = extern struct {
    mFlags: u32,
    mRootNode: ?*Node,
    mNumMeshes: u32,
    mMeshes: ?[*]const *Mesh,
    mNumMaterials: u32,
    mMaterials: ?[*]const *Material,
    mNumAnimations: u32,
    mAnimations: ?[*]const *Animation,
    mNumTextures: u32,
    mTextures: ?[*]const *Texture,
    mNumLights: u32,
    mLights: ?[*]const *Light,
    mNumCameras: u32,
    mCameras: ?[*]const *Camera,
    mMetaData: ?*Metadata,
    mName: String,
    mNumSkeletons: u32,
    mSkeletons: ?[*]const *Skeleton,
    mPrivate: ?*anyopaque,

    pub fn getMeshes(self: *const Scene) []const *const Mesh {
        if (self.mNumMeshes == 0 or self.mMeshes == null) return &[_]*const Mesh{};
        return self.mMeshes.?[0..self.mNumMeshes];
    }

    pub fn getMaterials(self: *const Scene) []const *const Material {
        if (self.mNumMaterials == 0 or self.mMaterials == null) return &[_]*const Material{};
        return self.mMaterials.?[0..self.mNumMaterials];
    }

    pub fn getAnimations(self: *const Scene) []const *const Animation {
        if (self.mNumAnimations == 0 or self.mAnimations == null) return &[_]*const Animation{};
        return self.mAnimations.?[0..self.mNumAnimations];
    }

    pub fn getTextures(self: *const Scene) []const *const Texture {
        if (self.mNumTextures == 0 or self.mTextures == null) return &[_]*const Texture{};
        return self.mTextures.?[0..self.mNumTextures];
    }

    pub fn getLights(self: *const Scene) []const *const Light {
        if (self.mNumLights == 0 or self.mLights == null) return &[_]*const Light{};
        return self.mLights.?[0..self.mNumLights];
    }

    pub fn getCameras(self: *const Scene) []const *const Camera {
        if (self.mNumCameras == 0 or self.mCameras == null) return &[_]*const Camera{};
        return self.mCameras.?[0..self.mNumCameras];
    }

    pub fn getName(self: *const Scene) []const u8 {
        return stringSlice(&self.mName);
    }

    pub fn hasFlag(self: *const Scene, flag: u32) bool {
        return (self.mFlags & flag) != 0;
    }
};

pub fn importFile(path: [*:0]const u8, flags: u32) ?*const Scene {
    return @ptrCast(c.aiImportFile(path, flags));
}

pub fn releaseImport(scene: *const Scene) void {
    c.aiReleaseImport(@ptrCast(@constCast(scene)));
}

test "basic type references" {
    _ = Texture;
    _ = Material;
    _ = Light;
    _ = Camera;
    _ = Bone;
    _ = VertexWeight;
    _ = Animation;
    _ = NodeAnim;
    _ = Face;
    _ = Node;
    _ = Mesh;
    _ = Scene;
    _ = importFile;
    _ = releaseImport;
}
