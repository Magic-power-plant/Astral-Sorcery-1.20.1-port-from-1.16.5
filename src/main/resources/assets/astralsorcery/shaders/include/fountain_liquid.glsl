vec4 polarMaterial(vec2 pos, float tick) {
    float phase = tick * TAU / 32.0;
    float radius = length(pos);
    vec2 axis = pos / max(radius, 0.001);
    float speed = 0.75 + 0.84 * clouds(axis * 4.0);
    float drift = radius * 128.0 / speed;
    float offset = TAU * clouds(axis * 5.0);
    vec2 curl = direction(phase - drift * TAU / 45.0 + offset);
    float spray = clouds(axis * (9.0 + radius * 4.0) + curl * 1.6);
    float streak = clouds(axis * (18.0 + radius * 13.0) + 2.2 * direction(phase - drift * TAU / 47.0));
    float turbulence = 0.6 * spray + 0.4 * streak;
    float well = 2.45 * bell(radius / 0.225);
    float swell = bell((radius - 0.407) / 0.117);
    float energy = well + (swell + 1.45 * bell((radius - 0.37) / 0.315)) * pow(turbulence * 1.71, 3.2);
    float white = 0.49 + 0.51 * smoothstep(0.21, 2.35, energy);
    return vec4(white, white, 1.0, min(energy, 1.0));
}
