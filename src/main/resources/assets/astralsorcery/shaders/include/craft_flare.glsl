vec4 polarMaterial(vec2 pos, float tick) {
    float phase = tick * TAU / 64.0;
    float radius = length(pos);
    vec2 axis = direction(atan(pos.y, pos.x) + 1.15 * radius);
    float speed = 0.62 + 0.75 * clouds(axis * 4.0);
    float flow = phase - radius * TAU * 2.0 / (1.515 * speed);
    float smoke = clouds(axis * 4.6 + 1.15 * direction(flow));
    float strands = clouds(axis * 9.2 + 1.7 * direction(flow));
    float grain = clouds(axis * 18.0 + 1.6 * direction(flow * 2.0));
    float turbulence = 0.5 * smoke + 0.35 * strands + 0.15 * grain;
    float core = 1.45 * bell(radius / 0.132);
    float scale = 0.434 + 0.030 * cos(phase - 0.15);
    float energy = core + 1.06 * pow(1.78 * turbulence, 3.6) * bell(radius / scale);
    float expansion = cos(phase - 0.5);
    energy *= 1.0 - smoothstep(0.54 + 0.08 * expansion, 0.70 + 0.13 * expansion, radius);
    vec2 fundamental = direction(phase);
    vec2 second = direction(phase * 2.0);
    vec2 third = direction(phase * 3.0);
    float base = 0.10125 + dot(fundamental, vec2(-0.01157, -0.05642))
               + dot(second, vec2(-0.02681, -0.02426)) + dot(third, vec2(0.0171, -0.00789));
    float gain = 1.11057 + dot(fundamental, vec2(-0.23261, 0.17044))
               + dot(second, vec2(0.00692, 0.06296)) + dot(third, vec2(-0.03979, -0.00295));
    float shoulder = -0.59218 + dot(fundamental, vec2(0.39147, 0.22119));
    float highlight = 0.41255 + dot(fundamental, vec2(-0.09901, -0.25633));
    float heat = min(1.0, energy / 1.95);
    float gray = base + heat * (gain + heat * (shoulder + heat * highlight));
    return vec4(vec3(clamp(gray, 0.0, 1.0)), min(1.0, energy));
}
