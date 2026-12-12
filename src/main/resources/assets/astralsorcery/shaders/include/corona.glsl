// Entity flares and the two sizes of patron flares share one pulsating corona.
vec4 polarMaterial(vec2 pos, float tick) {
    int variant = int(Effect.w);
    bool entity = variant == 0;
    bool wide = variant == 2 || (variant >= 10 && variant <= 13) || variant >= 16;
    float phase = tick * TAU / 48.0;
    pos -= entity ? vec2(-0.006, -0.022) : vec2(0, 0.014);
    float radius = length(pos) * (entity ? 1.118265 : (wide ? 1.07 : 1.134));
    float angle = atan(pos.y, pos.x);
    vec2 axis = direction(angle);
    float depth = clouds(axis * (entity ? 7.486206 : 7.1));
    float offset = entity ? 7.0 * angle + 4.130968 * clouds(axis * 7.0) : TAU * clouds(axis * 4.0);
    float clock = 2.0 * phase + offset;
    float pulse = 0.14 * sin(clock);
    if (entity) {
        clock += 3.16652;
        pulse = 0.081931 * (sin(clock) + 0.637317 * sin(2.0 * clock)) * (1.0 - 0.29982 * sin(phase));
    }
    float reach = 0.92 + 0.22 * depth + pulse + (entity ? 0.035486 : 0.035) * sin(phase);
    float radial = radius / reach;
    float aperture = clouds(axis * (entity ? 13.777311 : 13.0) + 1.5);
    float filaments = clouds(axis * (entity ? 36.579107 : 36.0) + 8.2);
    vec2 drift = entity ? 1.324754 * direction(phase + offset + 2.302397 * radial)
                        : 0.65 * direction(phase + offset);
    float gas = clouds(axis * (6.0 + 8.0 * radial) + drift);
    float rays = 0.24 + 0.68 * aperture + 0.68 * filaments;
    float core = 1.42 * bell(radial / 0.216);
    float ring = bell((radial - 0.31 - 0.098 * aperture) / (0.1 + 0.074 * aperture));
    float flame = ring * rays * (0.36 + 1.42 * gas);
    float streak = 1.15 * pow(filaments, 14.0) * bell(radial / 0.65);
    float energy = core + flame + streak;
    float temperature = entity ? energy : energy * (1.0 - 0.04 * sin(phase));
    return vec4(colorRamp(temperature, variant), min(energy, 1.0));
}
