float bell(float x) {
    return exp(-x*x);
}

float noiseSeed(vec2 cell) {
    uvec2 bits = uvec2(ivec2(cell));
    uint key = bits.x * 1597334677u + bits.y * 3812015801u;
    key = (key ^ (key >> 16u)) * 2246822519u;
    return float(key >> 8u) / 16777216.0;
}

float clouds(vec2 point) {
    vec2 cell = floor(point);
    vec2 uv = smoothstep(vec2(0), vec2(1), fract(point));
    return mix(mix(noiseSeed(cell), noiseSeed(cell+vec2(1,0)), uv.x),
               mix(noiseSeed(cell+vec2(0,1)), noiseSeed(cell+vec2(1,1)), uv.x), uv.y);
}
