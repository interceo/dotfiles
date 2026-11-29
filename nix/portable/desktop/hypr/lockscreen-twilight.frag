// Soft moving light over the background. uv.y grows downwards.
vec4 background(vec2 uv, highp float time, vec2 viewport) {
    float aspect = clamp(viewport.x / viewport.y, 0.6, 2.5);
    float drift = sin(time * 0.27) * 0.15;
    float curve = 0.27 + 0.060 * sin(uv.x * 5.0 - time * 0.43);
    float ribbon = 1.0 - smoothstep(0.015, 0.20, abs(uv.y - curve));
    float spread = 1.0 - smoothstep(0.025, 0.9, abs(uv.x - 0.51 - drift) * aspect);
    float horizon = 1.0 - smoothstep(0.0, 0.20, abs(uv.y - 0.52));
    float movement = 0.72 + 0.28 * sin(time * 0.51 + uv.x * 3.0);
    vec3 light = mix(vec3(0.21, 0.48, 0.56), vec3(0.83, 0.40, 0.19), smoothstep(0.28, 0.60, uv.y));
    float opacity = ribbon * spread * movement * 0.22 + horizon * spread * 0.10;
    return vec4(light, opacity);
}
