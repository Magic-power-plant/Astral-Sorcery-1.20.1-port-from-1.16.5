vec4 polarMaterial(vec2 pos, float tick) {
    float phase = TAU * tick / 40.0;
    float radius = length(pos);
    float angle = atan(pos.y, pos.x);
    // The three arms sweep two sectors per loop. Bright droplets peel off at the rim.
    float twist = -0.454 + radius * radius * (1.57 - 0.314 * radius * radius) + 0.63 * pow(radius, 12.0);
    float arm = mod(angle - phase * (2.0 / 3.0) - twist + TAU / 6.0, TAU / 3.0) - TAU / 6.0;
    float width = 0.172035 + 0.009 / max(radius, 0.01);
    float spiral = 1.4 * bell(arm / width) + 0.24 * bell((arm - width) / width);
    float bead = bell((fract(arm * 10.0) - 0.5) / 0.161151)
               * bell((radius - (0.864892 - 0.129022 * arm)) / 0.046372);
    float grain = clouds(pos * 29.0 + direction(phase + radius * 4.0) * 0.801289);
    float mist = clouds(pos * 15.0 + direction(phase + radius * 5.0) * 0.706296);
    float noise = 0.65 * grain + 0.35 * mist;
    float ring = smoothstep(0.375, 0.465, radius + 0.063 * (mist - 0.5))
               * (1.0 - smoothstep(0.74, 0.842, radius + 0.119 * (mist - 0.5)));
    float trails = bell((radius - 0.7) / 0.2) * pow(clouds(direction(3.0 * (angle + radius * 0.7) - phase) * 5.0), 4.0);
    float light = 0.563043 * trails + ring * max(0.0, 1.043124 + 1.79417 * (noise - 0.5)
                - 0.29 * bell((radius - 0.55) / 0.025));
    light += spiral * (1.0 - smoothstep(0.81, 0.96, radius)) + bead * 1.457049 * (0.71 + 0.53 * arm);
    float white = 0.47 + 0.53 * smoothstep(0.76, 1.68, light);
    return vec4(white, white, 1.0, min(light, 1.0));
}
