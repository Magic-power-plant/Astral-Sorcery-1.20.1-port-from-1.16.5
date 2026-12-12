uniform vec4 Effect;
uniform vec4 ColorModulator;
in vec2 sheetUV;
in vec4 tint;
out vec4 fragColor;

const float TAU = 6.28318530718;

vec2 direction(float angle) {
    return vec2(cos(angle), sin(angle));
}
