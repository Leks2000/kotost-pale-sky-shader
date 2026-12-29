override glare: f32 = 0.8;

fn ps_day() -> f32 {
    if frame.dimension != 0 || frame.eye_in != 0u { return 0.0; }
    return smoothstep(-0.035,0.19,frame.sun_direction.y) * (1.0-frame.rain*0.68);
}

fn ps_air(along: f32) -> vec3<f32> {
    let sun = pow(max(0.0,along), 5.0) * glare;
    return vec3<f32>(0.645,0.584,0.591) + sun * vec3<f32>(0.256,0.271,0.237);
}
