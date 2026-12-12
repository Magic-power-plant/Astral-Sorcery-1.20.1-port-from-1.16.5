// Translation, compression and rotation of the infalling star field over a cycle.
const vec4 orbit[12] = vec4[12](
    vec4(-0.00974089, 0.00733736, 0.02275547, 0.02817865),
    vec4(0.00542582, -0.00286107, 0.01976561, 0.06383204),
    vec4(0.01494353, 0.00387978, 0.01710251, 0.01107746),
    vec4(0.01267725, 0.00123629, 0.01490126, -0.01492360),
    vec4(-0.00828813, 0.00127744, 0.01535301, 0.01021752),
    vec4(-0.01397466, 0.01710758, 0.01597513, 0.07422447),
    vec4(-0.00285490, 0.01389613, 0.00092048, -0.03615831),
    vec4(0.00994358, 0.00194522, -0.00534457, -0.00138913),
    vec4(0.00349756, -0.01406171, -0.01679729, 0.02593404),
    vec4(0.01195023, -0.01300007, -0.00332531, 0.03296050),
    vec4(-0.00638352, -0.00573877, 0.01732034, 0.01109730),
    vec4(-0.00486057, -0.00662079, 0.01023421, 0.03273402)
);

vec3 starlight(float phase, float radius, float energy, float gas) {
    vec2 fundamental = direction(phase);
    vec2 second = direction(phase * 2.0);
    vec2 third = direction(phase * 3.0);
    vec2 base = vec2(0.347806, 0.628720)
        + mat2(vec2(0.007303, -0.045696), vec2(-0.018496, 0.053790)) * fundamental
        + mat2(vec2(-0.005249, 0.015669), vec2(-0.002755, 0.002549)) * second
        + mat2(vec2(0.002342, 0.007308), vec2(-0.000884, -0.007163)) * third;
    vec2 gradient = vec2(-0.070348, 0.231094)
        + mat2(vec2(0.032036, -0.020568), vec2(-0.012507, 0.013562)) * fundamental
        + mat2(vec2(-0.009302, 0.008730), vec2(-0.000622, 0.000802)) * second
        + mat2(vec2(-0.011885, 0.004507), vec2(0.006945, -0.017418)) * third;
    vec2 core = vec2(0.228672, 0.585721)
        + mat2(vec2(0.044185, -0.070325), vec2(-0.042114, -0.058646)) * fundamental
        + mat2(vec2(-0.092684, -0.120488), vec2(0.247677, 0.341517)) * second;
    vec2 haze = vec2(0.132975, 0.078043)
        + mat2(vec2(0.006051, 0.037633), vec2(-0.008587, -0.042541)) * fundamental;
    vec2 flare = vec2(0.204902, 0.282531)
        + mat2(vec2(-0.007403, -0.041020), vec2(-0.029425, -0.056238)) * fundamental;
    vec2 rim = vec2(0.069567, -0.186268)
        + mat2(vec2(-0.013923, 0.026742), vec2(0.000854, 0.043887)) * fundamental;
    float transition = tanh(12.0 * (radius - 0.35));
    vec2 color = base + gradient * transition + core * bell(radius / 0.131)
               + haze * min(energy, 2.5) + flare * max(energy - 1.3, 0.0)
               + rim * bell((radius - 0.44) / 0.1)
               + (vec2(0.0602, -0.1196) + transition * vec2(0.0838, 0.1216)) * (gas - 0.5);
    return vec3(clamp(color, 0.0, 1.0), 1.0);
}

vec4 polarMaterial(vec2 pos, float tick) {
    float age = tick / 4.0;
    int start = int(age);
    vec4 drift = mix(orbit[start], orbit[(start + 1) % 12], fract(age));
    float phase = TAU * tick / 48.0;
    pos += drift.xy;
    pos += vec2(0.002439 * cos(phase * 3.0 - 0.2), -0.012882 * cos(phase));
    float radius = length(pos);
    float angle = atan(pos.y, pos.x);
    float size = 0.843021 + 0.041 * cos(phase - 0.23) - 0.016925 * sin(phase * 2.0 - 0.111756);
    float radial = radius * (1.0 + drift.z) / size;
    float spin = drift.w + 0.23786 * cos(phase - 0.155745) - 0.0522 * cos(2.0 * phase + 0.086916);
    float variation = 0.233199 * pow(0.5 - 0.5 * cos(phase - 0.65), 4.0);
    vec2 stream = direction(angle - 0.045604 * radius + spin);
    float streamPhase = phase + 0.032224 * sin(phase - 2.436869);
    float flow = 3.0 * streamPhase + (radial + 0.08533 * sin(radial * 15.0)) * TAU * 3.506925;
    float turbulence = clouds(stream * 5.3 + direction(flow) * 1.25);
    float grain = clouds(stream * 13.8 + direction(flow) * 2.0);
    float halo = bell((radial - 0.437) / 0.156);
    float core = 1.805108 * bell(radial / 0.2);
    float light = core + (0.528358 * halo + 0.41 * bell((radial - 0.28) / 0.24))
                * pow(1.74 * (0.64 * turbulence + 0.36 * grain), 2.15);
    for (int ring = 0; ring < 3; ++ring) {
        float stride = 12.0 + float(ring) * 4.0;
        float lane = (angle + spin) * stride / TAU + float(ring) * 0.34;
        float seed = noiseSeed(vec2(mod(floor(lane), stride), ring + 4));
        float t = fract(streamPhase / TAU * (ring == 0 ? 1.0 : 2.0) + seed);
        float inward = 0.940775 - 1.01148 * pow(t, 1.280045);
        float shift = fract(lane) - 0.5 + (variation - 0.165311) * sin(TAU * t + seed * 6.28);
        float across = shift * TAU / stride * radius;
        float width = 0.028502 + 0.024 * seed;
        light += 2.647964 * bell(across / width) * bell((radial - inward) / width) * bell((t - 0.57) / 0.34);
    }
    return vec4(starlight(phase, radial, light, turbulence), min(light, 1.0));
}
