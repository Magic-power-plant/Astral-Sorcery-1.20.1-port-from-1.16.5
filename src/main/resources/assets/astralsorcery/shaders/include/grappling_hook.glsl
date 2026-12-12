vec4 polarMaterial(vec2 pos, float tick) {
    float phase = tick * TAU / 32.0;
    pos.y -= 0.05;
    float radius = length(pos);
    float angle = atan(pos.y, pos.x);
    vec2 axis = direction(angle);
    float flicker = clouds(axis * 8.1 + 0.55 * direction(phase));
    float smoke = clouds(axis * (3.0 + radius * 7.0) + 0.5 * direction(phase * 2.0));
    float crest = 0.39 + 0.036 * sin(phase * 2.0 + angle * 5.0);
    float energy = 0.385 * bell(radius / 0.36) + bell((radius - crest) / 0.154)
                 * (0.16 + flicker * flicker * smoke * 3.4);
    float white = clamp(0.26 * smoothstep(0.25, 0.49, energy) + 0.17 * energy, 0.0, 0.7);
    return vec4(white, white, 0.94 + 0.09 * white, min(energy, 1.0));
}
