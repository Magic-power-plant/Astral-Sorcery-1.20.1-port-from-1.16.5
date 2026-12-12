// The initial flash has a slightly asymmetric aperture and a hot inner disk.
float flashChannel(vec4 curve, float distance) {
    return curve.x + curve.y / (1.0 + exp((distance - curve.z) * curve.w));
}

vec4 ignition(vec2 pixel) {
    float angle = atan(pixel.y, pixel.x);
    float edge = flashRadius + dot(contour.xy, direction(angle))
               + dot(contour.zw, direction(2.0 * angle)) + dot(trefoil, direction(3.0 * angle));
    float offset = length(pixel) - edge;
    float alpha = 1.0 / (1.0 + exp(offset * 2.34 + 2.197));
    float radius = offset + 7.0;
    vec3 rgb = vec3(flashChannel(flashRed, radius), flashChannel(flashGreen, radius),
                    flashChannel(flashBlue, radius));
    return vec4(rgb, alpha);
}

// Last visible embers are small tilted ellipses with no remaining trail.
vec4 embers(vec2 pixel) {
    for (int i = 0; i < emberCount; ++i) {
        vec2 delta = pixel - emberPosition[i];
        vec4 shape = emberShape[i];
        vec2 local = vec2(dot(shape.xy, delta), shape.z * delta.y);
        float alpha = shape.w * exp(-dot(local, local));
        if (alpha >= 0.1) return vec4(emberColor[i], alpha);
    }
    return vec4(0.0);
}

vec4 emission(float energy, int source) {
    return vec4(pigment(source) * pow(energy, overlap), energy);
}

// Each beam retains its direction, relative reach and power throughout launch.
vec4 launch(vec2 pixel, vec4 profile) {
    vec4 rays = vec4(0.0);
    for (int i = 0; i < beamCount; ++i) {
        vec3 jet = beams[i];
        vec2 axis = direction(jet.x);
        float along = dot(pixel, axis) / (profile.x * jet.y);
        float across = dot(pixel, vec2(axis.y, -axis.x)) / profile.y;
        if (along > 0.0 && abs(across) < 5.0) {
            float light = jet.z * exp(-across * across - 1.65 * along * along);
            rays += emission(light, i);
        }
    }
    rays.rgb *= pow(profile.z, overlap);
    rays.a *= profile.z;
    return rays + emission(1.45 * bell(length(pixel) / profile.w), beamCount);
}

// Linear interpolation between flight knots controls the slowing heads and shrinking tails.
vec4 flight(vec2 pixel, float tick) {
    float stage = (tick - 6.0) / 3.0;
    int i = int(stage);
    vec4 path = mix(envelope[i], envelope[i + 1], fract(stage));
    vec4 rays = vec4(0.0);
    for (int j = 0; j < shardCount; ++j) {
        vec4 shard = shards[j];
        float life = shard.z - tick;
        if (life < -0.42) continue;
        float radius = length(shard.xy);
        vec2 axis = shard.xy / radius;
        float across = dot(pixel, vec2(axis.y, -axis.x)) / path.y;
        if (abs(across) > 5.0) continue;
        float along = (dot(pixel, axis) - radius * path.x) / (2.15 + path.z * radius);
        float fade = smoothstep(-0.42, 4.58, life);
        float light = shard.w * fade * exp(-along * along - across * across);
        rays += emission(light, beamCount + 1 + j);
    }
    return vec4(rays.rgb * pow(path.w, overlap), rays.a * path.w);
}

vec4 polarMaterial(vec2 pos, float tick) {
    if (tick >= 33.0) return vec4(0.0);
    vec2 pixel = pos * 128.0;
    if (tick == 0.0) return ignition(pixel);
    if (tick == 32.0) return embers(pixel);

    float separation = smoothstep(5.0, 10.0, tick);
    vec4 beamsLight = vec4(0.0);
    vec4 shardsLight = vec4(0.0);
    if (tick < 10.0) beamsLight = launch(pixel, pulse[int(tick) - 1]);
    if (tick >= 6.0) shardsLight = flight(pixel, tick);
    float alpha = beamsLight.a * (1.0 - separation) + shardsLight.a * separation;
    if (alpha <= 0.0) return vec4(0.0);

    // Additive emission through the overlap of several translucent rays.
    vec3 energy = beamsLight.rgb * pow(1.0 - separation, overlap)
                + shardsLight.rgb * pow(separation, overlap);
    float heat = dot(cooling, vec4(exp((1.0 - tick) / 3.0), bell((tick - 8.0) / 3.0),
                                   bell((tick - 16.0) / 4.0), exp((tick - 31.0) / 3.0)));
    vec3 rgb = energy * pow(alpha, response - overlap) * exp(heat);
    return vec4(surfaceColor(rgb), min(alpha, 1.0));
}
