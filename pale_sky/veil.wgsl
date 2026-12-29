fn sky(input: SkyInput) -> vec4<f32> {
    let amount = ps_day();
    if amount <= 0.0 { return input.color; }
    let col = ps_veil(input.direction, frame.sun_direction, frame.camera_position.xz, frame.time);
    return vec4<f32>(mix(input.color.rgb,col,amount),input.color.a);
}
