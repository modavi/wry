// Cube shader with rotation
// Renders a simple 3D cube with per-face colors

struct VertexOutput {
    @builtin(position) position: vec4<f32>,
    @location(0) color: vec3<f32>,
};

@group(0) @binding(0)
var<uniform> rotation: f32;

// Cube vertices (36 vertices for 12 triangles)
// Each face has 2 triangles, 6 faces total
fn get_cube_vertex(index: u32) -> vec3<f32> {
    // Front face (z = 0.5)
    let front = array<vec3<f32>, 6>(
        vec3<f32>(-0.5, -0.5,  0.5),
        vec3<f32>( 0.5, -0.5,  0.5),
        vec3<f32>( 0.5,  0.5,  0.5),
        vec3<f32>(-0.5, -0.5,  0.5),
        vec3<f32>( 0.5,  0.5,  0.5),
        vec3<f32>(-0.5,  0.5,  0.5),
    );
    // Back face (z = -0.5)
    let back = array<vec3<f32>, 6>(
        vec3<f32>( 0.5, -0.5, -0.5),
        vec3<f32>(-0.5, -0.5, -0.5),
        vec3<f32>(-0.5,  0.5, -0.5),
        vec3<f32>( 0.5, -0.5, -0.5),
        vec3<f32>(-0.5,  0.5, -0.5),
        vec3<f32>( 0.5,  0.5, -0.5),
    );
    // Right face (x = 0.5)
    let right = array<vec3<f32>, 6>(
        vec3<f32>( 0.5, -0.5,  0.5),
        vec3<f32>( 0.5, -0.5, -0.5),
        vec3<f32>( 0.5,  0.5, -0.5),
        vec3<f32>( 0.5, -0.5,  0.5),
        vec3<f32>( 0.5,  0.5, -0.5),
        vec3<f32>( 0.5,  0.5,  0.5),
    );
    // Left face (x = -0.5)
    let left = array<vec3<f32>, 6>(
        vec3<f32>(-0.5, -0.5, -0.5),
        vec3<f32>(-0.5, -0.5,  0.5),
        vec3<f32>(-0.5,  0.5,  0.5),
        vec3<f32>(-0.5, -0.5, -0.5),
        vec3<f32>(-0.5,  0.5,  0.5),
        vec3<f32>(-0.5,  0.5, -0.5),
    );
    // Top face (y = 0.5)
    let top = array<vec3<f32>, 6>(
        vec3<f32>(-0.5,  0.5,  0.5),
        vec3<f32>( 0.5,  0.5,  0.5),
        vec3<f32>( 0.5,  0.5, -0.5),
        vec3<f32>(-0.5,  0.5,  0.5),
        vec3<f32>( 0.5,  0.5, -0.5),
        vec3<f32>(-0.5,  0.5, -0.5),
    );
    // Bottom face (y = -0.5)
    let bottom = array<vec3<f32>, 6>(
        vec3<f32>(-0.5, -0.5, -0.5),
        vec3<f32>( 0.5, -0.5, -0.5),
        vec3<f32>( 0.5, -0.5,  0.5),
        vec3<f32>(-0.5, -0.5, -0.5),
        vec3<f32>( 0.5, -0.5,  0.5),
        vec3<f32>(-0.5, -0.5,  0.5),
    );

    let face = index / 6u;
    let vertex = index % 6u;

    if (face == 0u) { return front[vertex]; }
    if (face == 1u) { return back[vertex]; }
    if (face == 2u) { return right[vertex]; }
    if (face == 3u) { return left[vertex]; }
    if (face == 4u) { return top[vertex]; }
    return bottom[vertex];
}

fn get_face_color(face: u32) -> vec3<f32> {
    // Distinct colors for each face
    if (face == 0u) { return vec3<f32>(1.0, 0.3, 0.3); } // Front - red
    if (face == 1u) { return vec3<f32>(0.3, 1.0, 0.3); } // Back - green
    if (face == 2u) { return vec3<f32>(0.3, 0.3, 1.0); } // Right - blue
    if (face == 3u) { return vec3<f32>(1.0, 1.0, 0.3); } // Left - yellow
    if (face == 4u) { return vec3<f32>(1.0, 0.3, 1.0); } // Top - magenta
    return vec3<f32>(0.3, 1.0, 1.0); // Bottom - cyan
}

@vertex
fn vs_main(@builtin(vertex_index) vertex_index: u32) -> VertexOutput {
    var out: VertexOutput;
    
    let pos = get_cube_vertex(vertex_index);
    let face = vertex_index / 6u;
    
    // Apply rotation around Y axis
    let cos_r = cos(rotation);
    let sin_r = sin(rotation);
    let rotated = vec3<f32>(
        pos.x * cos_r - pos.z * sin_r,
        pos.y,
        pos.x * sin_r + pos.z * cos_r
    );
    
    // Also rotate around X axis for more interesting view
    let cos_x = cos(rotation * 0.7);
    let sin_x = sin(rotation * 0.7);
    let rotated2 = vec3<f32>(
        rotated.x,
        rotated.y * cos_x - rotated.z * sin_x,
        rotated.y * sin_x + rotated.z * cos_x
    );
    
    // Simple perspective projection
    let z_offset = 2.0; // Move cube back
    let fov = 1.5;
    let z = rotated2.z + z_offset;
    let projected = vec2<f32>(
        rotated2.x * fov / z,
        rotated2.y * fov / z
    );
    
    out.position = vec4<f32>(projected, rotated2.z / 10.0 + 0.5, 1.0);
    out.color = get_face_color(face);
    
    return out;
}

@fragment
fn fs_main(in: VertexOutput) -> @location(0) vec4<f32> {
    return vec4<f32>(in.color, 1.0);
}
