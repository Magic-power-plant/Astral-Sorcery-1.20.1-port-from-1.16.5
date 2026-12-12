// The aperture opens behind a decelerating front. Age controls the breakup of the rim.
vec4 polarMaterial(vec2 pos, float tick) {
    if (tick >= 42.0) return vec4(0.0);
    float radius = length(pos) * 64.0;
    float angle = atan(pos.y, pos.x);
    float across = mod(degrees(angle) - 297.75 + 180.0, 360.0) - 180.0;
    float jet = 1.74 * bell(across / 2.1);
    float lobes = 0.26 * cos(2.0 * angle + 2.04) + 0.19 * cos(9.0 * angle - 2.24)
                + 0.13 * cos(26.0 * angle + 0.91);
    float age = tick / 40.0;
    float front = 10.74 + 0.78 * min(tick, 1.0) + 1.206 * max(0.0, tick - 1.0)
                - 0.0146 * pow(max(0.0, tick - 3.0), 2.0)
                + 0.0146 * pow(max(0.0, tick - 19.0), 2.0);
    float hole = 21.1 + 0.889 * (tick - 20.0) - 0.046 * pow(max(0.0, 20.0 - tick), 2.0);
    float crest = -0.08632 + 0.01125 * tick + 0.28109 * (1.0 - exp(-0.12821 * tick));
    float delta = radius - crest * 64.0;
    vec2 axis = direction(angle);
    float ray = clouds(axis * 14.3) - 0.5;
    float ripple = clouds(axis * 31.0 + 2.3) - 0.5;
    float distortion = (0.51 + 1.91 * age) * ray + (0.37 + 1.6 * age) * ripple;
    float width = 0.86 + 0.18 * age;
    float edge = 1.0 / (1.0 + exp((radius - front - distortion) / width));
    float aperture = 1.0 / (1.0 + exp((hole - radius + 0.7 * distortion) / width));
    float gain = pow(max(0.0, 41.60 - tick), 1.12);
    float breadth = 64.0 * (0.06224 + 0.10316 * exp(-0.16759 * tick));
    float ash = 0.0626 * gain * (1.0 + lobes + jet) * exp(-pow(abs(delta) / breadth, 2.2983));
    float late = 0.06855 * gain
               * (1.0 + 0.92 * lobes + jet + 0.18 * ray + 0.275196 * ripple - 0.137481 * sin(angle))
               * exp(-pow(abs(delta - 0.345778 * distortion) / 4.25, 2.25));
    float light = mix(edge * aperture * 1.04 * (1.0 + age * (ray + ripple) * 0.48),
                      late, smoothstep(25.0, 34.0, tick));
    light = mix(light, ash, smoothstep(40.0, 41.0, tick));

    float heat = tick < 6.0 ? 1.85 * (front - radius) / front
                            : 1.0 - abs((radius - 0.5 * (hole + front)) / (0.5 * (front - hole)));
    float blueEdge = tick < 6.0 ? 0.294 - 0.012 * tick
                   : 0.22 + 0.0045 * (tick - 6.0) + 0.024 * max(tick - 19.0, 0.0);
    float indigo = 0.652 + 0.0084 * max(0.0, tick - 2.5);
    float blue = mix(indigo, 1.0, smoothstep(blueEdge - 0.055, blueEdge + 0.028, heat));
    float cool = 0.041 + 0.022 * tick;
    float ignition = 0.526 + 0.13 * max(5.0 - tick, 0.0) + 0.19 * bell(tick / 0.65);
    float limit = ignition + 0.034 * max(0.0, tick - 23.0) - 0.075 * bell((tick - 23.0) / 6.0);
    float white = smoothstep(limit - 0.365, limit + 0.244, heat) * (1.0 - smoothstep(30.0, 34.0, tick));
    float shade = mix(min(cool, 0.916), 1.0, white);
    return vec4(shade, shade, blue, min(1.0, light));
}
