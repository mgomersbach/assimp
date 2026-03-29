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
    @cInclude("assimp/cexport.h");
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
pub const ExportDataBlob = c.aiExportDataBlob;
pub const ExportFormatDesc = c.aiExportFormatDesc;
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

pub const default_material_name = "DefaultMaterial";
pub const max_face_indices: u32 = 0x7fff;
pub const max_bone_weights: u32 = 0x7fffffff;
pub const max_vertices: u32 = 0x7fffffff;
pub const max_faces: u32 = 0x7fffffff;
pub const max_color_sets: u32 = 0x8;
pub const max_texture_coords: u32 = 0x8;

pub const Return = enum(c_int) {
    success = 0x0,
    failure = -0x1,
    out_of_memory = -0x3,
};

pub const Origin = enum(c_uint) {
    set = 0x0,
    cur = 0x1,
    end = 0x2,
};

pub const DefaultLogStream = enum(c_uint) {
    file = 0x1,
    stdout = 0x2,
    stderr = 0x4,
    debugger = 0x8,
};

pub const MetadataType = enum(c_uint) {
    bool = 0,
    int32 = 1,
    uint64 = 2,
    float = 3,
    double = 4,
    string = 5,
    vector3d = 6,
    metadata = 7,
    int64 = 8,
    uint32 = 9,
};

pub const MorphingMethod = enum(c_uint) {
    unknown = 0x0,
    vertex_blend = 0x1,
    morph_normalized = 0x2,
    morph_relative = 0x3,
};

pub const AnimBehaviour = enum(c_uint) {
    default = 0x0,
    constant = 0x1,
    linear = 0x2,
    repeat = 0x3,
};

pub const AnimInterpolation = enum(c_uint) {
    step = 0,
    linear = 1,
    spherical_linear = 2,
    cubic_spline = 3,
};

pub const LightSourceType = enum(c_uint) {
    undefined = 0x0,
    directional = 0x1,
    point = 0x2,
    spot = 0x3,
    ambient = 0x4,
    area = 0x5,
};

pub const TextureOp = enum(c_uint) {
    multiply = 0x0,
    add = 0x1,
    subtract = 0x2,
    divide = 0x3,
    smooth_add = 0x4,
    signed_add = 0x5,
};

pub const TextureMapMode = enum(c_uint) {
    wrap = 0x0,
    clamp = 0x1,
    mirror = 0x2,
    decal = 0x3,
};

pub const TextureMapping = enum(c_uint) {
    uv = 0x0,
    sphere = 0x1,
    cylinder = 0x2,
    box = 0x3,
    plane = 0x4,
    other = 0x5,
};

pub const TextureType = enum(c_uint) {
    none = 0,
    diffuse = 1,
    specular = 2,
    ambient = 3,
    emissive = 4,
    height = 5,
    normals = 6,
    shininess = 7,
    opacity = 8,
    displacement = 9,
    lightmap = 10,
    reflection = 11,
    base_color = 12,
    normal_camera = 13,
    emission_color = 14,
    metalness = 15,
    diffuse_roughness = 16,
    ambient_occlusion = 17,
    unknown = 18,
    sheen = 19,
    clearcoat = 20,
    transmission = 21,
    maya_base = 22,
    maya_specular = 23,
    maya_specular_color = 24,
    maya_specular_roughness = 25,
    anisotropy = 26,
    gltf_metallic_roughness = 27,
};

pub const ShadingMode = enum(c_uint) {
    flat = 0x1,
    gouraud = 0x2,
    phong = 0x3,
    blinn = 0x4,
    toon = 0x5,
    oren_nayar = 0x6,
    minnaert = 0x7,
    cook_torrance = 0x8,
    no_shading = 0x9,
    fresnel = 0xa,
    pbr_brdf = 0xb,

    pub const unlit = ShadingMode.no_shading;
};

pub const BlendMode = enum(c_uint) {
    default = 0x0,
    additive = 0x1,
};

pub const PropertyTypeInfo = enum(c_uint) {
    float = 0x1,
    double = 0x2,
    string = 0x3,
    integer = 0x4,
    buffer = 0x5,
};

pub const version = struct {
    pub fn getMajor() c_uint {
        return c.aiGetVersionMajor();
    }

    pub fn getMinor() c_uint {
        return c.aiGetVersionMinor();
    }

    pub fn getPatch() c_uint {
        return c.aiGetVersionPatch();
    }

    pub fn getRevision() c_uint {
        return c.aiGetVersionRevision();
    }

    pub fn getBranchName() [*:0]const u8 {
        return c.aiGetBranchName();
    }

    pub fn getCompileFlags() c_uint {
        return c.aiGetCompileFlags();
    }

    pub fn getLegalString() [*:0]const u8 {
        return c.aiGetLegalString();
    }
};

pub const config = struct {
    pub const glob_measure_time = "GLOB_MEASURE_TIME";
    pub const glob_multithreading = "GLOB_MULTITHREADING";

    pub const pp_ct_max_smoothing_angle = "PP_CT_MAX_SMOOTHING_ANGLE";
    pub const pp_gsn_max_smoothing_angle = "PP_GSN_MAX_SMOOTHING_ANGLE";
    pub const pp_rrm_exclude_list = "PP_RRM_EXCLUDE_LIST";
    pub const pp_ptv_keep_hierarchy = "PP_PTV_KEEP_HIERARCHY";
    pub const pp_ptv_normalize = "PP_PTV_NORMALIZE";
    pub const pp_fd_remove = "PP_FD_REMOVE";
    pub const pp_fd_checkarea = "PP_FD_CHECKAREA";
    pub const pp_og_exclude_list = "PP_OG_EXCLUDE_LIST";
    pub const pp_slm_triangle_limit = "PP_SLM_TRIANGLE_LIMIT";
    pub const pp_slm_vertex_limit = "PP_SLM_VERTEX_LIMIT";
    pub const pp_lbw_max_weights = "PP_LBW_MAX_WEIGHTS";
    pub const pp_icl_ptcache_size = "PP_ICL_PTCACHE_SIZE";
    pub const pp_rvc_flags = "PP_RVC_FLAGS";
    pub const pp_sbp_remove = "PP_SBP_REMOVE";
    pub const pp_fid_anim_accuracy = "PP_FID_ANIM_ACCURACY";
    pub const pp_tuv_evaluate = "PP_TUV_EVALUATE";
    pub const pp_db_threshold = "PP_DB_THRESHOLD";
    pub const pp_db_all_or_none = "PP_DB_ALL_OR_NONE";
    pub const favour_speed = "FAVOUR_SPEED";
    pub const global_scale_factor_key = "GLOBAL_SCALE_FACTOR";

    pub const import_global_keyframe = "IMPORT_GLOBAL_KEYFRAME";
    pub const import_md3_keyframe = "IMPORT_MD3_KEYFRAME";
    pub const import_md2_keyframe = "IMPORT_MD2_KEYFRAME";
    pub const import_mdl_keyframe = "IMPORT_MDL_KEYFRAME";
    pub const import_mdc_keyframe = "IMPORT_MDC_KEYFRAME";
    pub const import_smd_keyframe = "IMPORT_SMD_KEYFRAME";
    pub const import_unreal_keyframe = "IMPORT_UNREAL_KEYFRAME";
    pub const import_ac_separate_bfcull = "IMPORT_AC_SEPARATE_BFCULL";
    pub const import_unreal_handle_flags = "UNREAL_HANDLE_FLAGS";
    pub const import_ter_make_uvs = "IMPORT_TER_MAKE_UVS";
    pub const import_ase_reconstruct_normals = "IMPORT_ASE_RECONSTRUCT_NORMALS";
    pub const import_mdl_colormap = "IMPORT_MDL_COLORMAP";
    pub const import_md3_handle_multipart = "IMPORT_MD3_HANDLE_MULTIPART";
    pub const import_md3_skin_name = "IMPORT_MD3_SKIN_NAME";
    pub const import_md3_shader_src = "IMPORT_MD3_SHADER_SRC";
    pub const import_lwo_one_layer_only = "IMPORT_LWO_ONE_LAYER_ONLY";
    pub const import_md5_no_anim_autoload = "IMPORT_MD5_NO_ANIM_AUTOLOAD";
    pub const import_lws_anim_start = "IMPORT_LWS_ANIM_START";
    pub const import_lws_anim_end = "IMPORT_LWS_ANIM_END";
    pub const import_irr_anim_fps = "IMPORT_IRR_ANIM_FPS";
    pub const import_ogre_material_file = "IMPORT_OGRE_MATERIAL_FILE";
    pub const import_fbx_read_all_geometry_layers = "IMPORT_FBX_READ_ALL_GEOMETRY_LAYERS";
    pub const import_fbx_read_all_materials = "IMPORT_FBX_READ_ALL_MATERIALS";
    pub const import_fbx_read_materials = "IMPORT_FBX_READ_MATERIALS";
    pub const import_fbx_read_textures = "IMPORT_FBX_READ_TEXTURES";
    pub const import_fbx_read_cameras = "IMPORT_FBX_READ_CAMERAS";
    pub const import_fbx_read_lights = "IMPORT_FBX_READ_LIGHTS";
    pub const import_fbx_read_animations = "IMPORT_FBX_READ_ANIMATIONS";
    pub const import_fbx_strict_mode = "IMPORT_FBX_STRICT_MODE";
    pub const import_fbx_preserve_pivots = "IMPORT_FBX_PRESERVE_PIVOTS";
    pub const import_fbx_optimize_empty_animation_curves = "IMPORT_FBX_OPTIMIZE_EMPTY_ANIMATION_CURVES";
};

pub const PrimitiveType = struct {
    pub const point: u32 = 0x1;
    pub const line: u32 = 0x2;
    pub const triangle: u32 = 0x4;
    pub const polygon: u32 = 0x8;
    pub const ngon_encoding_flag: u32 = 0x10;
};

pub const TextureFlags = struct {
    pub const invert: u32 = 0x1;
    pub const use_alpha: u32 = 0x2;
    pub const ignore_alpha: u32 = 0x4;
};

pub const Component = struct {
    pub const normals: u32 = 0x2;
    pub const tangents_and_bitangents: u32 = 0x4;
    pub const colors: u32 = 0x8;
    pub const texcoords: u32 = 0x10;
    pub const boneweights: u32 = 0x20;
    pub const animations: u32 = 0x40;
    pub const textures: u32 = 0x80;
    pub const lights: u32 = 0x100;
    pub const cameras: u32 = 0x200;
    pub const meshes: u32 = 0x400;
    pub const materials: u32 = 0x800;
};

pub const SceneFlags = struct {
    pub const incomplete: u32 = 0x1;
    pub const validated: u32 = 0x2;
    pub const validation_warning: u32 = 0x4;
    pub const non_verbose_format: u32 = 0x8;
    pub const terrain: u32 = 0x10;
    pub const allow_shared: u32 = 0x20;
};

pub const CompileFlags = struct {
    pub const shared: u32 = 0x1;
    pub const stlport: u32 = 0x2;
    pub const debug: u32 = 0x4;
    pub const noboost: u32 = 0x8;
    pub const singlethreaded: u32 = 0x10;
    pub const double_support: u32 = 0x20;
};

pub const Process = struct {
    pub const CalcTangentSpace: u32 = c.aiProcess_CalcTangentSpace;
    pub const JoinIdenticalVertices: u32 = c.aiProcess_JoinIdenticalVertices;
    pub const MakeLeftHanded: u32 = c.aiProcess_MakeLeftHanded;
    pub const Triangulate: u32 = c.aiProcess_Triangulate;
    pub const RemoveComponent: u32 = c.aiProcess_RemoveComponent;
    pub const GenNormals: u32 = c.aiProcess_GenNormals;
    pub const GenSmoothNormals: u32 = c.aiProcess_GenSmoothNormals;
    pub const SplitLargeMeshes: u32 = c.aiProcess_SplitLargeMeshes;
    pub const PreTransformVertices: u32 = c.aiProcess_PreTransformVertices;
    pub const LimitBoneWeights: u32 = c.aiProcess_LimitBoneWeights;
    pub const ValidateDataStructure: u32 = c.aiProcess_ValidateDataStructure;
    pub const ImproveCacheLocality: u32 = c.aiProcess_ImproveCacheLocality;
    pub const RemoveRedundantMaterials: u32 = c.aiProcess_RemoveRedundantMaterials;
    pub const FixInfacingNormals: u32 = c.aiProcess_FixInfacingNormals;
    pub const PopulateArmatureData: u32 = c.aiProcess_PopulateArmatureData;
    pub const SortByPType: u32 = c.aiProcess_SortByPType;
    pub const FindDegenerates: u32 = c.aiProcess_FindDegenerates;
    pub const FindInvalidData: u32 = c.aiProcess_FindInvalidData;
    pub const GenUVCoords: u32 = c.aiProcess_GenUVCoords;
    pub const TransformUVCoords: u32 = c.aiProcess_TransformUVCoords;
    pub const FindInstances: u32 = c.aiProcess_FindInstances;
    pub const OptimizeMeshes: u32 = c.aiProcess_OptimizeMeshes;
    pub const OptimizeGraph: u32 = c.aiProcess_OptimizeGraph;
    pub const FlipUVs: u32 = c.aiProcess_FlipUVs;
    pub const FlipWindingOrder: u32 = c.aiProcess_FlipWindingOrder;
    pub const SplitByBoneCount: u32 = c.aiProcess_SplitByBoneCount;
    pub const Debone: u32 = c.aiProcess_Debone;
    pub const GlobalScale: u32 = c.aiProcess_GlobalScale;
    pub const EmbedTextures: u32 = c.aiProcess_EmbedTextures;
    pub const ForceGenNormals: u32 = c.aiProcess_ForceGenNormals;
    pub const DropNormals: u32 = c.aiProcess_DropNormals;
    pub const GenBoundingBoxes: u32 = c.aiProcess_GenBoundingBoxes;

    pub const ConvertToLeftHanded: u32 = MakeLeftHanded | FlipUVs | FlipWindingOrder;

    pub const TargetRealtimeFast: u32 = CalcTangentSpace | GenNormals |
        JoinIdenticalVertices | Triangulate | GenUVCoords | SortByPType;

    pub const TargetRealtimeQuality: u32 = CalcTangentSpace | GenSmoothNormals |
        JoinIdenticalVertices | ImproveCacheLocality | LimitBoneWeights |
        RemoveRedundantMaterials | SplitLargeMeshes | Triangulate |
        GenUVCoords | SortByPType | FindDegenerates | FindInvalidData;

    pub const TargetRealtimeMaxQuality: u32 = TargetRealtimeQuality |
        FindInstances | ValidateDataStructure | OptimizeMeshes;
};

pub const MatKey = struct {
    key: [*:0]const u8,
    tex_type: c_uint,
    tex_index: c_uint,
};

pub const matkey = struct {
    pub const name = MatKey{ .key = "?mat.name", .tex_type = 0, .tex_index = 0 };
    pub const twosided = MatKey{ .key = "$mat.twosided", .tex_type = 0, .tex_index = 0 };
    pub const shading_model = MatKey{ .key = "$mat.shadingm", .tex_type = 0, .tex_index = 0 };
    pub const enable_wireframe = MatKey{ .key = "$mat.wireframe", .tex_type = 0, .tex_index = 0 };
    pub const blend_func = MatKey{ .key = "$mat.blend", .tex_type = 0, .tex_index = 0 };
    pub const opacity = MatKey{ .key = "$mat.opacity", .tex_type = 0, .tex_index = 0 };
    pub const transparency_factor = MatKey{ .key = "$mat.transparencyfactor", .tex_type = 0, .tex_index = 0 };
    pub const bump_scaling = MatKey{ .key = "$mat.bumpscaling", .tex_type = 0, .tex_index = 0 };
    pub const shininess = MatKey{ .key = "$mat.shininess", .tex_type = 0, .tex_index = 0 };
    pub const reflectivity = MatKey{ .key = "$mat.reflectivity", .tex_type = 0, .tex_index = 0 };
    pub const shininess_strength = MatKey{ .key = "$mat.shinpercent", .tex_type = 0, .tex_index = 0 };
    pub const refracti = MatKey{ .key = "$mat.refracti", .tex_type = 0, .tex_index = 0 };

    pub const color_diffuse = MatKey{ .key = "$clr.diffuse", .tex_type = 0, .tex_index = 0 };
    pub const color_ambient = MatKey{ .key = "$clr.ambient", .tex_type = 0, .tex_index = 0 };
    pub const color_specular = MatKey{ .key = "$clr.specular", .tex_type = 0, .tex_index = 0 };
    pub const color_emissive = MatKey{ .key = "$clr.emissive", .tex_type = 0, .tex_index = 0 };
    pub const color_transparent = MatKey{ .key = "$clr.transparent", .tex_type = 0, .tex_index = 0 };
    pub const color_reflective = MatKey{ .key = "$clr.reflective", .tex_type = 0, .tex_index = 0 };

    pub const base_color = MatKey{ .key = "$clr.base", .tex_type = 0, .tex_index = 0 };
    pub const use_metallic_map = MatKey{ .key = "$mat.useMetallicMap", .tex_type = 0, .tex_index = 0 };
    pub const metallic_factor = MatKey{ .key = "$mat.metallicFactor", .tex_type = 0, .tex_index = 0 };
    pub const use_roughness_map = MatKey{ .key = "$mat.useRoughnessMap", .tex_type = 0, .tex_index = 0 };
    pub const roughness_factor = MatKey{ .key = "$mat.roughnessFactor", .tex_type = 0, .tex_index = 0 };
    pub const anisotropy_factor = MatKey{ .key = "$mat.anisotropyFactor", .tex_type = 0, .tex_index = 0 };
    pub const specular_factor = MatKey{ .key = "$mat.specularFactor", .tex_type = 0, .tex_index = 0 };
    pub const glossiness_factor = MatKey{ .key = "$mat.glossinessFactor", .tex_type = 0, .tex_index = 0 };

    pub const sheen_color_factor = MatKey{ .key = "$clr.sheen.factor", .tex_type = 0, .tex_index = 0 };
    pub const sheen_roughness_factor = MatKey{ .key = "$mat.sheen.roughnessFactor", .tex_type = 0, .tex_index = 0 };

    pub const clearcoat_factor = MatKey{ .key = "$mat.clearcoat.factor", .tex_type = 0, .tex_index = 0 };
    pub const clearcoat_roughness_factor = MatKey{ .key = "$mat.clearcoat.roughnessFactor", .tex_type = 0, .tex_index = 0 };

    pub const transmission_factor = MatKey{ .key = "$mat.transmission.factor", .tex_type = 0, .tex_index = 0 };
    pub const volume_thickness_factor = MatKey{ .key = "$mat.volume.thicknessFactor", .tex_type = 0, .tex_index = 0 };
    pub const volume_attenuation_distance = MatKey{ .key = "$mat.volume.attenuationDistance", .tex_type = 0, .tex_index = 0 };
    pub const volume_attenuation_color = MatKey{ .key = "$mat.volume.attenuationColor", .tex_type = 0, .tex_index = 0 };

    pub const use_emissive_map = MatKey{ .key = "$mat.useEmissiveMap", .tex_type = 0, .tex_index = 0 };
    pub const emissive_intensity = MatKey{ .key = "$mat.emissiveIntensity", .tex_type = 0, .tex_index = 0 };
    pub const use_ao_map = MatKey{ .key = "$mat.useAOMap", .tex_type = 0, .tex_index = 0 };
    pub const use_color_map = MatKey{ .key = "$mat.useColorMap", .tex_type = 0, .tex_index = 0 };

    pub const global_background_image = MatKey{ .key = "?bg.global", .tex_type = 0, .tex_index = 0 };
    pub const global_shaderlang = MatKey{ .key = "?sh.lang", .tex_type = 0, .tex_index = 0 };
    pub const shader_vertex = MatKey{ .key = "?sh.vs", .tex_type = 0, .tex_index = 0 };
    pub const shader_fragment = MatKey{ .key = "?sh.fs", .tex_type = 0, .tex_index = 0 };
    pub const shader_geo = MatKey{ .key = "?sh.gs", .tex_type = 0, .tex_index = 0 };
    pub const shader_tesselation = MatKey{ .key = "?sh.ts", .tex_type = 0, .tex_index = 0 };
    pub const shader_primitive = MatKey{ .key = "?sh.ps", .tex_type = 0, .tex_index = 0 };
    pub const shader_compute = MatKey{ .key = "?sh.cs", .tex_type = 0, .tex_index = 0 };

    pub fn texture(tex_type: TextureType, index: c_uint) MatKey {
        return .{ .key = "$tex.file", .tex_type = @intFromEnum(tex_type), .tex_index = index };
    }
    pub fn uvwsrc(tex_type: TextureType, index: c_uint) MatKey {
        return .{ .key = "$tex.uvwsrc", .tex_type = @intFromEnum(tex_type), .tex_index = index };
    }
    pub fn texop(tex_type: TextureType, index: c_uint) MatKey {
        return .{ .key = "$tex.op", .tex_type = @intFromEnum(tex_type), .tex_index = index };
    }
    pub fn mapping(tex_type: TextureType, index: c_uint) MatKey {
        return .{ .key = "$tex.mapping", .tex_type = @intFromEnum(tex_type), .tex_index = index };
    }
    pub fn texblend(tex_type: TextureType, index: c_uint) MatKey {
        return .{ .key = "$tex.blend", .tex_type = @intFromEnum(tex_type), .tex_index = index };
    }
    pub fn mappingmode_u(tex_type: TextureType, index: c_uint) MatKey {
        return .{ .key = "$tex.mapmodeu", .tex_type = @intFromEnum(tex_type), .tex_index = index };
    }
    pub fn mappingmode_v(tex_type: TextureType, index: c_uint) MatKey {
        return .{ .key = "$tex.mapmodev", .tex_type = @intFromEnum(tex_type), .tex_index = index };
    }
    pub fn texmap_axis(tex_type: TextureType, index: c_uint) MatKey {
        return .{ .key = "$tex.mapaxis", .tex_type = @intFromEnum(tex_type), .tex_index = index };
    }
    pub fn uvtransform(tex_type: TextureType, index: c_uint) MatKey {
        return .{ .key = "$tex.uvtrafo", .tex_type = @intFromEnum(tex_type), .tex_index = index };
    }
    pub fn texflags(tex_type: TextureType, index: c_uint) MatKey {
        return .{ .key = "$tex.flags", .tex_type = @intFromEnum(tex_type), .tex_index = index };
    }
};

/// helper to deal with c strings
pub fn stringSlice(s: *const String) []const u8 {
    return s.data[0..s.length];
}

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

pub const Face = extern struct {
    mNumIndices: u32,
    mIndices: ?[*]u32,

    pub fn getIndices(self: *const Face) []const u32 {
        if (self.mNumIndices == 0 or self.mIndices == null) return &[_]u32{};
        return self.mIndices.?[0..self.mNumIndices];
    }
};

pub fn boneWeights(bone: *const Bone) []const VertexWeight {
    if (bone.mNumWeights == 0) return &[_]VertexWeight{};
    const ptr: [*]const VertexWeight = @ptrCast(bone.mWeights);
    return ptr[0..bone.mNumWeights];
}

pub fn boneName(bone: *const Bone) []const u8 {
    return stringSlice(&bone.mName);
}

pub fn animationChannels(anim: *const Animation) []const *const NodeAnim {
    if (anim.mNumChannels == 0) return &[_]*const NodeAnim{};
    const ptr: [*]const *const NodeAnim = @ptrCast(anim.mChannels);
    return ptr[0..anim.mNumChannels];
}

pub fn animationMeshChannels(anim: *const Animation) []const *const MeshAnim {
    if (anim.mNumMeshChannels == 0) return &[_]*const MeshAnim{};
    const ptr: [*]const *const MeshAnim = @ptrCast(anim.mMeshChannels);
    return ptr[0..anim.mNumMeshChannels];
}

pub fn animationMorphChannels(anim: *const Animation) []const *const MeshMorphAnim {
    if (anim.mNumMorphMeshChannels == 0) return &[_]*const MeshMorphAnim{};
    const ptr: [*]const *const MeshMorphAnim = @ptrCast(anim.mMorphMeshChannels);
    return ptr[0..anim.mNumMorphMeshChannels];
}

pub fn animationName(anim: *const Animation) []const u8 {
    return stringSlice(&anim.mName);
}

pub fn nodeAnimPositionKeys(na: *const NodeAnim) []const VectorKey {
    if (na.mNumPositionKeys == 0) return &[_]VectorKey{};
    const ptr: [*]const VectorKey = @ptrCast(na.mPositionKeys);
    return ptr[0..na.mNumPositionKeys];
}

pub fn nodeAnimRotationKeys(na: *const NodeAnim) []const QuatKey {
    if (na.mNumRotationKeys == 0) return &[_]QuatKey{};
    const ptr: [*]const QuatKey = @ptrCast(na.mRotationKeys);
    return ptr[0..na.mNumRotationKeys];
}

pub fn nodeAnimScalingKeys(na: *const NodeAnim) []const VectorKey {
    if (na.mNumScalingKeys == 0) return &[_]VectorKey{};
    const ptr: [*]const VectorKey = @ptrCast(na.mScalingKeys);
    return ptr[0..na.mNumScalingKeys];
}

pub fn cameraName(cam: *const Camera) []const u8 {
    return stringSlice(&cam.mName);
}

pub fn lightName(light: *const Light) []const u8 {
    return stringSlice(&light.mName);
}

pub fn importFile(path: [*:0]const u8, flags: u32) ?*const Scene {
    return @ptrCast(c.aiImportFile(path, flags));
}

pub fn importFileEx(path: [*:0]const u8, flags: u32, file_io: ?*FileIO) ?*const Scene {
    return @ptrCast(c.aiImportFileEx(path, flags, file_io));
}

pub fn importFileExWithProperties(path: [*:0]const u8, flags: u32, file_io: ?*FileIO, props: ?*const PropertyStore) ?*const Scene {
    return @ptrCast(c.aiImportFileExWithProperties(path, flags, file_io, props));
}

pub fn importFileFromMemory(buffer: []const u8, flags: u32, hint: ?[*:0]const u8) ?*const Scene {
    return @ptrCast(c.aiImportFileFromMemory(
        buffer.ptr,
        @intCast(buffer.len),
        flags,
        hint,
    ));
}

pub fn importFileFromMemoryWithProperties(buffer: []const u8, flags: u32, hint: ?[*:0]const u8, props: ?*const PropertyStore) ?*const Scene {
    return @ptrCast(c.aiImportFileFromMemoryWithProperties(
        buffer.ptr,
        @intCast(buffer.len),
        flags,
        hint,
        props,
    ));
}

pub fn applyPostProcessing(scene: *const Scene, flags: u32) ?*const Scene {
    return @ptrCast(c.aiApplyPostProcessing(@ptrCast(@constCast(scene)), flags));
}

pub fn releaseImport(scene: *const Scene) void {
    c.aiReleaseImport(@ptrCast(@constCast(scene)));
}

pub fn getErrorString() [*:0]const u8 {
    return c.aiGetErrorString();
}

pub fn exportScene(scene: *const Scene, format_id: [*:0]const u8, path: [*:0]const u8, preprocessing: u32) Return {
    return @enumFromInt(c.aiExportScene(@ptrCast(@constCast(scene)), format_id, path, preprocessing));
}

pub fn exportSceneEx(scene: *const Scene, format_id: [*:0]const u8, path: [*:0]const u8, file_io: ?*FileIO, preprocessing: u32) Return {
    return @enumFromInt(c.aiExportSceneEx(@ptrCast(@constCast(scene)), format_id, path, file_io, preprocessing));
}

pub fn exportSceneToBlob(scene: *const Scene, format_id: [*:0]const u8, preprocessing: u32) ?*const ExportDataBlob {
    return c.aiExportSceneToBlob(@ptrCast(@constCast(scene)), format_id, preprocessing);
}

pub fn releaseExportBlob(blob: *const ExportDataBlob) void {
    c.aiReleaseExportBlob(blob);
}

pub fn getExportFormatCount() usize {
    return c.aiGetExportFormatCount();
}

pub fn getExportFormatDescription(index: usize) ?*const ExportFormatDesc {
    return c.aiGetExportFormatDescription(index);
}

pub fn releaseExportFormatDescription(desc: *const ExportFormatDesc) void {
    c.aiReleaseExportFormatDescription(desc);
}

pub fn copyScene(scene: *const Scene) ?*Scene {
    var out: ?*Scene = null;
    c.aiCopyScene(@ptrCast(@constCast(scene)), @ptrCast(&out));
    return out;
}

pub fn freeScene(scene: *const Scene) void {
    c.aiFreeScene(@ptrCast(@constCast(scene)));
}

pub fn createPropertyStore() ?*PropertyStore {
    return c.aiCreatePropertyStore();
}

pub fn releasePropertyStore(store: *PropertyStore) void {
    c.aiReleasePropertyStore(store);
}

pub fn setImportPropertyInteger(store: *PropertyStore, name: [*:0]const u8, value: c_int) void {
    c.aiSetImportPropertyInteger(store, name, value);
}

pub fn setImportPropertyFloat(store: *PropertyStore, name: [*:0]const u8, value: f32) void {
    c.aiSetImportPropertyFloat(store, name, value);
}

pub fn setImportPropertyString(store: *PropertyStore, name: [*:0]const u8, value: *const String) void {
    c.aiSetImportPropertyString(store, name, value);
}

pub fn setImportPropertyMatrix(store: *PropertyStore, name: [*:0]const u8, value: *const Matrix4x4) void {
    c.aiSetImportPropertyMatrix(store, name, value);
}

pub fn isExtensionSupported(ext: [*:0]const u8) bool {
    return c.aiIsExtensionSupported(ext) != 0;
}

pub fn getExtensionList(out: *String) void {
    c.aiGetExtensionList(out);
}

pub fn getImportFormatCount() usize {
    return c.aiGetImportFormatCount();
}

pub fn getImportFormatDescription(index: usize) ?*const ImporterDesc {
    return c.aiGetImportFormatDescription(index);
}

pub fn getImporterDesc(ext: [*:0]const u8) ?*const ImporterDesc {
    return c.aiGetImporterDesc(ext);
}

pub fn getMemoryRequirements(scene: *const Scene, info: *MemoryInfo) void {
    c.aiGetMemoryRequirements(@ptrCast(@constCast(scene)), info);
}

pub fn getEmbeddedTexture(scene: *const Scene, filename: [*:0]const u8) ?*const Texture {
    return c.aiGetEmbeddedTexture(@ptrCast(@constCast(scene)), filename);
}

pub fn getPredefinedLogStream(stream_type: DefaultLogStream, file_path: ?[*:0]const u8) LogStream {
    return c.aiGetPredefinedLogStream(@intFromEnum(stream_type), file_path);
}

pub fn attachLogStream(stream: *const LogStream) void {
    c.aiAttachLogStream(stream);
}

pub fn detachLogStream(stream: *const LogStream) Return {
    return @enumFromInt(c.aiDetachLogStream(stream));
}

pub fn detachAllLogStreams() void {
    c.aiDetachAllLogStreams();
}

pub fn enableVerboseLogging(enable: bool) void {
    c.aiEnableVerboseLogging(if (enable) 1 else 0);
}

pub fn getMaterialProperty(mat: *const Material, key: MatKey) ?*const MaterialProperty {
    var prop: ?*const MaterialProperty = null;
    const ret = c.aiGetMaterialProperty(
        @ptrCast(mat),
        key.key,
        key.tex_type,
        key.tex_index,
        @ptrCast(&prop),
    );
    if (ret != c.aiReturn_SUCCESS) return null;
    return prop;
}

pub fn getMaterialFloatArray(mat: *const Material, key: MatKey, out: []f32) ?[]f32 {
    var count: c_uint = @intCast(out.len);
    const ret = c.aiGetMaterialFloatArray(
        @ptrCast(mat),
        key.key,
        key.tex_type,
        key.tex_index,
        out.ptr,
        &count,
    );
    if (ret != c.aiReturn_SUCCESS) return null;
    return out[0..count];
}

pub fn getMaterialFloat(mat: *const Material, key: MatKey) ?f32 {
    var val: f32 = 0;
    var count: c_uint = 1;
    const ret = c.aiGetMaterialFloatArray(
        @ptrCast(mat),
        key.key,
        key.tex_type,
        key.tex_index,
        &val,
        &count,
    );
    if (ret != c.aiReturn_SUCCESS) return null;
    return val;
}

pub fn getMaterialIntegerArray(mat: *const Material, key: MatKey, out: []c_int) ?[]c_int {
    var count: c_uint = @intCast(out.len);
    const ret = c.aiGetMaterialIntegerArray(
        @ptrCast(mat),
        key.key,
        key.tex_type,
        key.tex_index,
        out.ptr,
        &count,
    );
    if (ret != c.aiReturn_SUCCESS) return null;
    return out[0..count];
}

pub fn getMaterialInteger(mat: *const Material, key: MatKey) ?c_int {
    var val: c_int = 0;
    var count: c_uint = 1;
    const ret = c.aiGetMaterialIntegerArray(
        @ptrCast(mat),
        key.key,
        key.tex_type,
        key.tex_index,
        &val,
        &count,
    );
    if (ret != c.aiReturn_SUCCESS) return null;
    return val;
}

pub fn getMaterialColor(mat: *const Material, key: MatKey) ?Color4D {
    var color: Color4D = undefined;
    const ret = c.aiGetMaterialColor(
        @ptrCast(mat),
        key.key,
        key.tex_type,
        key.tex_index,
        @ptrCast(&color),
    );
    if (ret != c.aiReturn_SUCCESS) return null;
    return color;
}

pub fn getMaterialString(mat: *const Material, key: MatKey) ?String {
    var str: String = undefined;
    const ret = c.aiGetMaterialString(
        @ptrCast(mat),
        key.key,
        key.tex_type,
        key.tex_index,
        &str,
    );
    if (ret != c.aiReturn_SUCCESS) return null;
    return str;
}

pub fn getMaterialTextureCount(mat: *const Material, tex_type: TextureType) u32 {
    return c.aiGetMaterialTextureCount(@ptrCast(mat), @intFromEnum(tex_type));
}

pub const TextureInfo = struct {
    path: String = std.mem.zeroes(String),
    mapping: TextureMapping = .uv,
    uvindex: c_uint = 0,
    blend: f32 = 1.0,
    op: TextureOp = .multiply,
    map_mode: [2]TextureMapMode = .{ .wrap, .wrap },
    flags: c_uint = 0,
};

pub fn getMaterialTexture(mat: *const Material, tex_type: TextureType, index: c_uint) ?TextureInfo {
    var info = TextureInfo{};
    var mapping: c_uint = 0;
    var map_mode_raw: [2]c_uint = .{ 0, 0 };
    const ret = c.aiGetMaterialTexture(
        @ptrCast(mat),
        @intFromEnum(tex_type),
        index,
        &info.path,
        @ptrCast(&mapping),
        &info.uvindex,
        &info.blend,
        @ptrCast(&info.op),
        @ptrCast(&map_mode_raw[0]),
        &info.flags,
    );
    if (ret != c.aiReturn_SUCCESS) return null;
    info.mapping = @enumFromInt(mapping);
    info.map_mode[0] = @enumFromInt(map_mode_raw[0]);
    info.map_mode[1] = @enumFromInt(map_mode_raw[1]);
    return info;
}

pub fn textureTypeToString(tex_type: TextureType) [*:0]const u8 {
    return c.aiTextureTypeToString(@intFromEnum(tex_type));
}

pub const math = struct {
    pub fn decomposeMatrix(mat: *const Matrix4x4) struct { scaling: Vector3D, rotation: Quaternion, position: Vector3D } {
        var scaling: Vector3D = undefined;
        var rotation: Quaternion = undefined;
        var position: Vector3D = undefined;
        c.aiDecomposeMatrix(mat, &scaling, &rotation, &position);
        return .{ .scaling = scaling, .rotation = rotation, .position = position };
    }

    pub fn quaternionFromMatrix(mat: *const Matrix3x3) Quaternion {
        var quat: Quaternion = undefined;
        c.aiCreateQuaternionFromMatrix(&quat, mat);
        return quat;
    }

    pub fn transposeMatrix4(mat: *Matrix4x4) void {
        c.aiTransposeMatrix4(mat);
    }

    pub fn transposeMatrix3(mat: *Matrix3x3) void {
        c.aiTransposeMatrix3(mat);
    }

    pub fn transformVecByMatrix3(vec: *Vector3D, mat: *const Matrix3x3) void {
        c.aiTransformVecByMatrix3(vec, mat);
    }

    pub fn transformVecByMatrix4(vec: *Vector3D, mat: *const Matrix4x4) void {
        c.aiTransformVecByMatrix4(vec, mat);
    }

    pub fn multiplyMatrix4(dst: *Matrix4x4, src: *const Matrix4x4) void {
        c.aiMultiplyMatrix4(dst, src);
    }

    pub fn multiplyMatrix3(dst: *Matrix3x3, src: *const Matrix3x3) void {
        c.aiMultiplyMatrix3(dst, src);
    }

    pub fn identityMatrix3(mat: *Matrix3x3) void {
        c.aiIdentityMatrix3(mat);
    }

    pub fn identityMatrix4(mat: *Matrix4x4) void {
        c.aiIdentityMatrix4(mat);
    }
};
