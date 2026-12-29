override mist: f32 = 0.60;
override chroma: f32 = 0.44;
override shade: f32 = 0.4;

fn ps_shadow(p: vec3<f32>, dist: f32) -> f32 {
    if shade <= 0.0 || frame.has_shadow == 0u || dist >= frame.shadow_distance { return 1.0; }
    let s = shadow_position(p + 0.095*frame.sun_direction);
    if any(s.xy < vec2<f32>(0.005)) || any(s.xy > vec2<f32>(0.995)) || s.z <= 0.0 || s.z >= 1.0 { return 1.0; }
    let tap = 0.84/vec2<f32>(textureDimensions(shadow_map));
    var v = 0.0;
    for (var i = 0; i < 4; i++) {
        let d = vec2<f32>(f32((i & 1)*2-1), f32((i & 2)-1))*tap;
        v += textureSampleCompareLevel(shadow_map,shadow_sampler,s.xy+d,s.z-0.00016);
    }
    let fade = 1.0-smoothstep(0.68,1.0,dist/frame.shadow_distance);
    return 1.0 - (1.0-0.25*v)*shade*fade;
}

fn ps_grade(rgb: vec3<f32>, p: vec3<f32>, sun: vec3<f32>, shadow: f32) -> vec3<f32> {
    let d = max(length(p),0.01);
    let toward = clamp(dot(p/d,sun),0.0,1.0);
    let y = dot(rgb,vec3<f32>(0.2126,0.7152,0.0722));
    let desat = mix(vec3<f32>(y),rgb,chroma);
    let tint = vec3<f32>(1.028,0.898,0.782);
    let ground = desat*tint*shadow+vec3<f32>(0.004,0.003,0.006);
    let low = 1.0-0.57*smoothstep(-6.0,76.0,p.y);
    // Keep nearby ridges dark. Let distance, rather than camera height, build the veil.
    let path = max(0.0,d-22.0);
    let density = 0.00485 + 0.0015*smoothstep(175.0,260.0,d);
    let optical = path*mist*density*low*smoothstep(0.0,142.0,path);
    let haze = min(0.95,1.0-exp(-optical));
    return mix(ground,ps_air(toward),haze);
}

fn post(input: PostInput) -> vec4<f32> {
    let amount = ps_day()*smoothstep(0.04,0.54,frame.eye_light_smooth.y);
    if amount <= 0.0 { return input.color; }
    // Horizon adds a square sun after sky(). Limit only added light, preserving
    // foreground depth and darker silhouettes even on pixels with no depth.
    if input.depth <= 0.0 {
        let ray = normalize(view_position(input.uv,1.0));
        let toward = dot(ray,frame.sun_direction);
        if toward <= 0.90 { return input.color; }
        let limit = ps_veil(ray,frame.sun_direction,frame.camera_position.xz,frame.time);
        let fade = amount*smoothstep(0.90,0.948,toward);
        return vec4<f32>(mix(input.color.rgb,min(input.color.rgb,limit),fade),input.color.a);
    }
    let p = view_position(input.uv,input.depth);
    let d = length(p);
    let strength = amount*smoothstep(1.5,8.0,d);
    let color = ps_grade(input.color.rgb,p,frame.sun_direction,ps_shadow(p,d));
    // Hide the blue strip from engine fog at the outermost chunks.
    let radius = max(length(p.xz),abs(p.y));
    let end = max(frame.fog_render.y,1.0);
    let edge = smoothstep(0.85*end,end,radius)*min(1.0,2.0*mist);
    let sky_tint = ps_air(clamp(dot(p/max(d,0.01),frame.sun_direction),0.0,1.0));
    return vec4<f32>(mix(input.color.rgb,mix(color,sky_tint,edge),strength),input.color.a);
}
