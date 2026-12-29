override cloud_cover: f32 = 0.88;

fn ps_hash(p: vec2<f32>) -> f32 {
    let q = fract(vec3<f32>(p.xyx) * vec3<f32>(0.1372,0.1098,0.1433));
    let r = q + dot(q, q.yzx + vec3<f32>(28.93));
    return fract((r.x+r.z)*r.y);
}

fn ps_noise(st: vec2<f32>) -> f32 {
    let grid = floor(st);
    let u = fract(st);
    let w = u*u*(3.0-2.0*u);
    let lo = mix(ps_hash(grid), ps_hash(grid+vec2<f32>(1,0)), w.x);
    let hi = mix(ps_hash(grid+vec2<f32>(0,1)), ps_hash(grid+vec2<f32>(1,1)), w.x);
    return mix(lo,hi,w.y);
}

fn ps_veil(ray: vec3<f32>, sun: vec3<f32>, origin: vec2<f32>, clock: f32) -> vec3<f32> {
    let h = max(0.0,ray.y);
    let along = clamp(dot(ray,sun),0.0,1.0);
    let horizon = ps_air(along);
    let clear = mix(horizon,vec3<f32>(0.105,0.132,0.206),smoothstep(0.015,0.465,h));
    var overcast = clear;
    if cloud_cover > 0.0 && h > 0.0 {
        let phase = clock * 0.00174532925;
        let drift = vec2<f32>(sin(phase), 1.0-cos(phase))*6.8;
        let p = 1.26*ray.xz/(h+0.082)+origin/145.0+drift;
        let rot = mat2x2<f32>(vec2<f32>(1.74,1.13),vec2<f32>(-1.13,1.74));
        let q = p+0.33*vec2<f32>(ps_noise(p*1.6),ps_noise(p*1.24+7.0));
        let a = rot*q;
        let b = rot*a;
        let c = rot*b;
        let sheet = 0.49*ps_noise(q)+0.26*ps_noise(a)+0.14*ps_noise(b)+0.075*ps_noise(c)+0.035*ps_noise(rot*c);
        let edge = 0.752 - 0.36*cloud_cover;
        let cover = smoothstep(edge-0.06,edge+0.145,sheet)*smoothstep(0.012,0.085,h)*min(1.0,cloud_cover*2.0);
        let top = mix(vec3<f32>(0.732,0.674,0.672),vec3<f32>(0.299,0.294,0.343),smoothstep(0.045,0.52,h));
        // Compare the density towards the light at two scales for a soft sunlit rim.
        let facing = sheet - (0.63*ps_noise(q+0.24*sun.xz)+0.37*ps_noise(a+rot*(0.12*sun.xz)));
        let clouds = top * (1.48 - 0.98*sheet + 0.42*facing);
        overcast = mix(clear, clouds, cover);
    }
    let glow = (0.258*pow(along,7.0)+0.44*pow(along,36.0)+0.26*pow(along,320.0))*glare;
    let lit = overcast + vec3<f32>(1.0,0.935,0.888)*glow;
    let rolloff = max(lit - vec3<f32>(0.785),vec3<f32>(0.0));
    let compressed = min(lit,vec3<f32>(0.785)) + 0.202*(vec3<f32>(1.0)-exp(-rolloff*5.45));
    return compressed + vec3<f32>(1.25)*smoothstep(0.99854,0.99893,along);
}
