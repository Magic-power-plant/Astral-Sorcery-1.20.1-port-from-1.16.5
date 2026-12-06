#version 150

uniform vec4 Effect;
uniform vec4 ColorModulator;
in vec2 sheetUV;
in vec4 tint;
out vec4 fragColor;

const float GOLDEN_ANGLE = 2.39996323;
const vec2 flight[3] = vec2[3](vec2(22.5, 2.33), vec2(23.0, 2.45), vec2(20.5, 2.02));

// Angular harmonics describe the outline and thickness of the launch flash.
// Radius, acceleration and cooling evolve continuously throughout its lifetime.
const vec4 flashCenterAndDrift[3] = vec4[3](
    vec4(0.38585, -1.70119, 0.42225, 0.01159),
    vec4(-0.22086, -0.61465, 1.06395, -0.31067),
    vec4(1.00943, -1.72570, 3.57575, 0.60677));
const vec4 flashExpansion[3] = vec4[3](
    vec4(14.71239, 0.79481, -0.05068, 0.33330),
    vec4(14.49223, 1.37928, -0.13492, 0.10367),
    vec4(18.23668, 1.35379, -0.11534, 0.29921));
const vec4 coreLight[3] = vec4[3](
    vec4(0.22884, -0.26264, 3.31443, 0.84891),
    vec4(-0.12943, -0.06479, 4.50572, 0.53346),
    vec4(-0.02765, -0.24670, 0.41233, 0.07974));
const vec4 apertureModes[30] = vec4[30](
    vec4(0.11691, 0.20738, 0.01057, -0.00075),
    vec4(0.17836, -0.02488, -0.05276, -0.02658),
    vec4(-0.20478, 0.10896, -0.02126, 0.00699),
    vec4(-0.02399, -0.00556, 0.00722, 0.04486),
    vec4(-0.04429, 0.09354, -0.02061, -0.02024),
    vec4(0.02207, -0.06311, 0.01484, -0.00069),
    vec4(-0.07745, -0.00782, -0.02746, 0.02236),
    vec4(0.01502, -0.13203, 0.00125, -0.01735),
    vec4(0.03880, -0.00058, -0.00532, -0.01912),
    vec4(-0.07093, -0.00712, -0.01170, 0.00615),
    vec4(0.18280, -0.00204, -0.06594, 0.04078),
    vec4(0.01934, -0.10041, -0.04187, 0.02849),
    vec4(-0.01484, -0.03134, -0.01517, -0.00014),
    vec4(-0.05197, -0.12281, -0.01657, -0.02107),
    vec4(-0.12570, 0.13630, -0.02258, 0.02479),
    vec4(-0.04986, -0.01433, -0.03559, -0.01681),
    vec4(0.05402, 0.01874, -0.02066, 0.02620),
    vec4(-0.09174, -0.01307, -0.04483, -0.00348),
    vec4(0.00693, 0.01009, 0.01209, 0.01610),
    vec4(-0.08121, -0.02814, 0.00987, 0.01317),
    vec4(0.01242, 0.25657, 0.00505, -0.03807),
    vec4(0.03226, 0.01099, -0.01297, -0.01622),
    vec4(-0.12062, -0.08060, 0.03203, 0.02969),
    vec4(-0.09961, 0.04315, 0.00448, 0.03146),
    vec4(-0.05420, -0.02878, 0.00108, -0.04714),
    vec4(-0.03574, 0.14787, 0.01449, 0.03061),
    vec4(-0.08180, 0.02415, 0.02728, 0.02221),
    vec4(0.04416, -0.04123, 0.01434, -0.03627),
    vec4(-0.01662, 0.02574, 0.00385, 0.02743),
    vec4(0.01716, -0.07832, -0.00435, 0.00661));
const vec2 penumbraModes[30] = vec2[30](
    vec2(-0.20370, 0.43339),
    vec2(0.08699, 0.31211),
    vec2(-0.09828, 0.04312),
    vec2(-0.05423, -0.12037),
    vec2(-0.13591, 0.10811),
    vec2(-0.04095, 0.06428),
    vec2(-0.01771, -0.07806),
    vec2(-0.02636, -0.22116),
    vec2(0.06599, 0.03268),
    vec2(-0.01699, -0.00596),
    vec2(-0.23797, -0.25914),
    vec2(0.02484, -0.20705),
    vec2(-0.04981, 0.11191),
    vec2(-0.06916, -0.02189),
    vec2(-0.16932, 0.09587),
    vec2(0.05723, -0.05215),
    vec2(0.11477, 0.05328),
    vec2(-0.13735, 0.01044),
    vec2(-0.00970, -0.04459),
    vec2(-0.10103, 0.00180),
    vec2(-0.00034, 0.22902),
    vec2(0.18521, 0.30670),
    vec2(0.00491, -0.04759),
    vec2(-0.18747, -0.00160),
    vec2(-0.05554, 0.03718),
    vec2(-0.01647, 0.23976),
    vec2(-0.12272, -0.09931),
    vec2(0.02549, -0.09980),
    vec2(-0.06121, 0.09980),
    vec2(0.06411, -0.16455));
const vec4 opacityModes[9] = vec4[9](
    vec4(0.11544, 0.35457, -0.55059, 0.58338),
    vec4(0.57905, -0.35429, -0.82915, 0.42215),
    vec4(0.26963, -0.22496, -0.22265, 0.21176),
    vec4(0.14528, 0.51559, -0.92966, -0.48810),
    vec4(0.60342, -0.35916, -0.72548, 0.73319),
    vec4(-0.08078, -0.24538, -0.31427, -0.44352),
    vec4(-0.55033, -0.23435, -0.41774, -0.70304),
    vec4(-0.87850, -0.11936, -0.26769, 0.09283),
    vec4(-0.53864, -0.12157, 0.07575, 0.28245));
const vec4 diffusion[3] = vec4[3](
    vec4(0.00748, -0.04678, 0.00003, -0.07611),
    vec4(-0.00526, 0.00528, 0.00150, -0.04687),
    vec4(-0.01570, -0.04766, 0.00895, -0.03461));
const vec4 coreAnisotropy[3] = vec4[3](
    vec4(0.95815, -0.20667, 0.08953, -0.86858),
    vec4(0.91887, -0.14803, -1.03005, 0.37167),
    vec4(0.97014, 0.27918, -2.05425, -1.66639));
const vec3 coreEmission[3] = vec3[3](
    vec3(19.43733, 11.16789, 0.28991),
    vec3(7.91761, 10.40473, 0.29534),
    vec3(7.38264, 15.31639, 0.29855));
const vec4 innerRefraction[3] = vec4[3](
    vec4(0.04070, -0.39133, 0.01920, -0.24067),
    vec4(0.16412, 0.44996, 0.16214, -0.11962),
    vec4(-0.06854, 0.04423, -0.04587, -0.22630));
const vec2 opacityTilt[9] = vec2[9](
    vec2(0.63777, -0.46238),
    vec2(0.39198, -0.48369),
    vec2(-0.34264, 0.07636),
    vec2(0.43656, 0.24542),
    vec2(-0.03808, 0.24583),
    vec2(0.31977, -0.06226),
    vec2(0.13982, 0.17054),
    vec2(-0.03604, -0.39772),
    vec2(-0.07170, 0.09801));
const vec3 wakeGeometry[3] = vec3[3](
    vec3(0.42291, 0.66319, 0.80710),
    vec3(0.62321, 0.62310, 0.54748),
    vec3(-0.04240, 0.58230, 0.80451));
const vec2 wakeAttenuation[3] = vec2[3](
    vec2(1.21927, 0.42581),
    vec2(1.76857, 0.15252),
    vec2(1.89620, 1.53557));
const vec2 wakeModes[30] = vec2[30](
    vec2(-0.29105, -0.04203),
    vec2(0.97640, 0.40193),
    vec2(0.35820, 0.03650),
    vec2(-0.24311, -0.30186),
    vec2(0.22674, 0.05230),
    vec2(0.29300, 0.21171),
    vec2(0.42984, -0.24047),
    vec2(-0.14430, 0.21787),
    vec2(-0.03800, 0.28282),
    vec2(0.24662, 0.05087),
    vec2(0.98763, 0.49728),
    vec2(0.21211, 0.36357),
    vec2(0.14088, -0.31973),
    vec2(-0.02781, -0.46514),
    vec2(0.14451, -0.45639),
    vec2(-0.50909, -0.39534),
    vec2(-0.16020, 0.40968),
    vec2(0.18461, 0.15474),
    vec2(0.12562, -0.02937),
    vec2(0.08803, 0.22743),
    vec2(-0.03308, -0.74301),
    vec2(-0.28862, 0.21169),
    vec2(-0.19526, 0.12295),
    vec2(0.25638, 0.03809),
    vec2(0.15544, -0.02030),
    vec2(-0.08208, -0.39845),
    vec2(0.06807, -0.16376),
    vec2(-0.15311, 0.10551),
    vec2(-0.02288, -0.02651),
    vec2(0.09778, 0.06238));
const vec4 shellGeometry[3] = vec4[3](
    vec4(0.56596, 0.09976, 0.70247, 0.00686),
    vec4(0.75495, -0.00710, 0.21557, 0.00891),
    vec4(0.00428, 0.23036, 0.68369, 0.15855));
const vec3 shellDensity[3] = vec3[3](
    vec3(-1.79145, 1.39081, 1.05893),
    vec3(-1.65272, 0.04063, 0.12256),
    vec3(-4.28089, 3.65580, 1.13430));
const vec4 shellEllipticity[3] = vec4[3](
    vec4(-0.28132, 0.14416, 0.47623, 0.33485),
    vec4(-0.74952, -1.14087, -0.11753, -0.95831),
    vec4(0.60555, -0.76612, -0.27556, 0.84736));
const vec4 nearFarOptics[3] = vec4[3](
    vec4(0.09087, 0.55514, 0.04774, 0.04458),
    vec4(0.19816, 0.48991, -0.03182, -0.00203),
    vec4(0.67716, 0.04446, -0.19839, 0.02815));
const vec2 rimLighting[3] = vec2[3](
    vec2(-0.63459, -6.38934),
    vec2(6.85801, 3.33048),
    vec2(0.03862, 0.02066));
const vec4 unevenExpansion[3] = vec4[3](
    vec4(-0.10296, 0.00006, 0.02389, -0.00535),
    vec4(-0.00631, -0.14479, 0.00489, -0.01219),
    vec4(0.05098, -0.07578, 0.02609, 0.00395));
const vec4 coreShear[3] = vec4[3](
    vec4(-0.00308, -0.35586, 0.45462, 0.06550),
    vec4(-0.46528, 0.39707, 0.21704, 0.31201),
    vec4(0.31234, -0.25928, 0.02706, -0.10953));
const vec4 scattering[3] = vec4[3](
    vec4(0.41490, 0.00224, 0.93644, 0.36923),
    vec4(0.09956, -0.08134, 1.95457, 0.36017),
    vec4(0.45229, -0.24191, 0.77823, 0.73839));
const vec3 opticalDeflection[3] = vec3[3](
    vec3(0.02619, -0.03251, 0.04196),
    vec3(-0.11110, 0.08332, 0.37869),
    vec3(-0.12338, -0.04763, 0.11428));
const vec2 refractedSurface[9] = vec2[9](
    vec2(0.26633, 0.70510),
    vec2(0.06077, 0.41404),
    vec2(0.76949, 0.12283),
    vec2(0.47110, -0.46345),
    vec2(0.10080, -0.05338),
    vec2(-0.09044, -0.21710),
    vec2(1.33933, -0.24873),
    vec2(0.86232, 0.64699),
    vec2(-0.09015, 0.83232));
const vec4 refractedLight[3] = vec4[3](
    vec4(-0.65823, -1.09211, 0.15102, 0.23714),
    vec4(-0.49629, -0.48223, -1.56642, -0.13582),
    vec4(0.09431, -0.20671, -0.83168, 0.54531));
const vec4 depthResponse[3] = vec4[3](
    vec4(0.96755, 0.56588, 0.59302, 0.51750),
    vec4(0.91785, 0.72435, 0.63262, 0.07817),
    vec4(0.87059, 0.58399, 0.05473, -0.05065));
const vec4 depthTilt[3] = vec4[3](
    vec4(0.11934, 0.15883, 0.34081, -0.36492),
    vec4(0.31979, -0.33766, 0.20586, 0.38184),
    vec4(0.17420, -0.08206, 0.13944, 0.41958));
const vec4 excitation[3] = vec4[3](
    vec4(0.52954, 0.39210, -0.44946, 0.28864),
    vec4(1.02521, -0.04145, -0.40719, -0.00036),
    vec4(1.13068, -0.50467, 0.22980, -0.04071));
const vec4 ventFalloff[3] = vec4[3](
    vec4(-1.29875, -3.92950, 1.63552, -3.05399),
    vec4(-0.86184, -1.76900, 1.32484, -2.51617),
    vec4(0.48044, 0.82220, -0.59308, -2.46909));
const vec4 edgeScattering[3] = vec4[3](
    vec4(0.98863, 2.95046, -0.83740, 0.28478),
    vec4(0.47104, 3.52673, -1.29519, 2.56891),
    vec4(-0.03657, 1.96820, -1.02204, 0.79762));
const vec3 rimCoupling[3] = vec3[3](
    vec3(0.22402, 0.26361, 0.81672),
    vec3(0.24800, 0.43155, 0.71040),
    vec3(0.42909, 0.70904, 0.39199));
const vec2 inclinationModes[9] = vec2[9](
    vec2(-0.12079, 0.49255),
    vec2(-0.06331, 0.05835),
    vec2(-0.37058, 0.49567),
    vec2(-0.86590, -0.15354),
    vec2(-0.69633, 0.18830),
    vec2(-0.08016, -0.02644),
    vec2(-0.00993, 0.11943),
    vec2(-0.11643, -0.17603),
    vec2(0.33303, 0.11002));
const vec4 centralInclination[3] = vec4[3](
    vec4(0.16934, -0.23255, 0.12117, -0.67138),
    vec4(-0.37598, -0.40375, 0.42900, -0.00737),
    vec4(-1.04681, -0.26726, 0.03527, 0.26912));
const vec3 interfaceDepth[3] = vec3[3](
    vec3(0.49271, 0.80401, 0.52102),
    vec3(0.43418, -0.05922, 0.66701),
    vec3(0.51202, 0.78403, 0.51571));

const vec4 apertureResponse[3] = vec4[3](vec4(-0.115459, -0.617310, -0.088752, 0.496034), vec4(-0.486822, -0.883944, -1.207888, 0.591445), vec4(0.355267, -0.826709, -0.631740, 0.166968));

const vec4 outerStrain[3] = vec4[3](vec4(0.101927, 0.069009, 0.000352, 0.025885), vec4(0.035491, -0.125228, 0.024186, 0.054715), vec4(0.047256, -0.030302, -0.049628, -0.091718));

const vec2 angularSpread[3] = vec2[3](vec2(0.016644, 0.153328), vec2(-0.003150, 0.006210), vec2(0.149970, 0.313647));

vec4 launchFlash(vec2 point, float tick, int variant) {
    vec4 motion = flashCenterAndDrift[variant];
    vec4 expansion = flashExpansion[variant];
    vec2 offset = point * 128.0 - motion.xy - 2.0 * (1.0 - exp(-0.5 * tick)) * motion.zw;
    vec2 coreOffset = offset;
    float radiusSquared = dot(offset, offset);
    float growthFraction = tick / (2.0 + tick);
    vec4 strain = outerStrain[variant] * growthFraction * growthFraction * radiusSquared / (400.0 + radiusSquared);
    offset += vec2(dot(strain.xy, offset), dot(strain.zw, offset));
    float radius = length(offset);
    vec2 direction = offset / max(radius, 0.00001);
    mat2 rotate = mat2(direction, vec2(-direction.y, direction.x));
    vec4 diffusionLaw = diffusion[variant];
    float bend = tick * diffusionLaw.x + (diffusionLaw.y + tick * diffusionLaw.z) * radius / 48.0;
    direction = rotate * vec2(cos(bend), sin(bend));
    rotate = mat2(direction, vec2(-direction.y, direction.x));
    vec2 harmonic = rotate * direction;
    float refraction = 0.0, initialDepth = 0.0;
    float aperture = 1.0, penumbra = 0.0, wakeDepth = 1.0, shellAspect = 1.0;
    vec2 opacity = vec2(0.0);
    float slope = 0.0, curvature = 0.0;
    float rimSpeed = 0.0, inclination = 0.0;
    float opening = tick * (1.0 + tick * expansion.z);
    float inverseRadius = 1.0 / (1.0 + 0.2 * tick);
    float varianceChange = dot(angularSpread[variant], vec2(1.0, radius / (24.0 + radius))) * (1.0 - inverseRadius * inverseRadius);
    for (int i = 0; i < 10; ++i) {
        float order = float(i + 2) / 11.0;
        vec2 wave = harmonic * exp(clamp(varianceChange * order * order, -1.5, 1.5));
        int mode = 10 * variant + i;
        vec4 outline = apertureModes[mode];
        wakeDepth += dot(wakeModes[mode], wave);
        if (i == 0) shellAspect += dot(shellEllipticity[variant].xy, wave);
        if (i == 1) shellAspect += dot(shellEllipticity[variant].zw, wave);
        aperture += dot(outline.xy + opening * outline.zw, wave);
        vec2 amplitude = outline.xy + opening * outline.zw;
        float frequency = float(i + 2) * 0.25;
        slope += frequency * dot(amplitude, vec2(-wave.y, wave.x));
        curvature -= frequency * frequency * dot(amplitude, wave);
        rimSpeed += dot(outline.zw, wave);
        penumbra += dot(penumbraModes[mode], wave);
        if (i == 0) refraction += dot(innerRefraction[variant].xy, wave);
        if (i == 1) refraction += dot(innerRefraction[variant].zw, wave);
        if (i < 3) {
            inclination += dot(inclinationModes[3 * variant + i], wave);
            initialDepth += dot(opacityTilt[3 * variant + i], wave);
            vec4 optical = opacityModes[3 * variant + i];
            opacity += vec2(dot(optical.xy, wave), dot(optical.zw, wave));
        }
        harmonic = rotate * harmonic;
    }
    vec4 uneven = unevenExpansion[variant];
    aperture += dot(direction, uneven.xy + tick * uneven.zw);
    vec4 optics = nearFarOptics[variant];
    float distance = radius / max(4.0, (expansion.x + tick * expansion.y) * aperture);
    float phase = 1.0 - exp(-0.35 * tick);
    distance += refraction * (distance - 1.0) * phase;
    distance += max(-0.8, distance - 1.0) * clamp(penumbra, -0.7, 0.7);
    float power = clamp(3.24852 + dot(direction, optics.zw) + phase * opacity.y + initialDepth, 0.7, 4.0);
    float energy = exp(-0.34890 + (opacity.x + dot(direction, optics.xy)) * phase + tick * (expansion.w + tick * diffusionLaw.w) - 0.24600 * pow(max(0.00001, distance), power));
    vec4 core = coreLight[variant];
    float spot = (distance - core.x - tick * core.y) / clamp(core.w, 0.08, 1.0);
    energy += exp(-spot * spot) * phase * (max(0.0, core.z + opacity.x) + dot(direction, rimLighting[variant]));
    vec4 anisotropy = coreAnisotropy[variant];
    vec2 corePoint = coreOffset - tick * anisotropy.zw;
    vec4 shear = coreShear[variant];
    corePoint.x += phase * dot(shear.xy, corePoint);
    corePoint.y += phase * dot(shear.zw, corePoint);
    corePoint = vec2(corePoint.x + anisotropy.y * corePoint.y, anisotropy.x * corePoint.y);
    vec3 emission = coreEmission[variant];
    energy += emission.x * exp(-dot(corePoint, corePoint) / max(16.0, emission.y * emission.y) - max(0.3, emission.z) * tick);
    vec3 wake = wakeGeometry[variant];
    vec2 fade = wakeAttenuation[variant];
    float age = max(0.0, tick - fade.x);
    float wakeRadius = wake.x + wake.y * (1.0 - exp(-0.5 * age));
    float wakeDistance = (distance - wakeRadius) / clamp(wake.z, 0.09, 0.8);
    energy *= exp(clamp(-age * clamp(fade.y, 0.0, 2.0) * exp(-wakeDistance * wakeDistance) * wakeDepth, -3.0, 3.0));
    // Integrate the line of sight through the expanding shell. A soft limb
    // represents the radial spread of material at its inner and outer faces.
    vec4 shell = shellGeometry[variant];
    float outerRadius = (shell.x + tick * shell.y) * clamp(shellAspect, 0.45, 1.55);
    float innerRadius = outerRadius * (1.0 - clamp(shell.z, 0.05, 0.95));
    float blur = clamp(shell.w, 0.01, 0.4);
    vec2 chords = (vec2(outerRadius * outerRadius, innerRadius * innerRadius) - distance * distance) / blur;
    chords = sqrt(max(vec2(1e-9), blur * (max(chords, vec2(0.0)) + log(1.0 + exp(-abs(chords))))));
    vec3 density = shellDensity[variant];
    energy += (chords.x - chords.y) * max(tick - density.x, 0.0) * density.y * exp(-tick * max(density.z, 0.005));
    vec3 steering = opticalDeflection[variant];
    float relativeAngle = (steering.x + steering.y * tick) * (distance - 0.65) + steering.z * distance * distance;
    vec2 lightAxis = rotate * vec2(cos(relativeAngle), sin(relativeAngle));
    mat2 spin = mat2(lightAxis, vec2(-lightAxis.y, lightAxis.x));
    vec2 wave = spin * lightAxis;
    float deflection = 0.0, wing = 0.0;
    for (int i = 0; i < 3; ++i) {
        deflection += dot(wave, refractedSurface[3 * variant + i]);
        if (i == 0) wing += dot(wave, refractedLight[variant].xy);
        if (i == 1) wing += dot(wave, refractedLight[variant].zw);
        wave = spin * wave;
    }
    vec4 scatter = scattering[variant];
    float separation = (distance - deflection * phase - scatter.x - tick * scatter.y) / clamp(scatter.w, 0.12, 1.2);
    float illuminated = 1.0 - exp(-0.4 * tick);
    energy += exp(-separation * separation) * phase * clamp(scatter.z + wing, -2.0, 3.0) * illuminated * illuminated;
    vec2 secondMode = rotate * direction;
    vec4 depth = depthResponse[variant];
    vec4 tilt = depthTilt[variant];
    float exposure = depth.x + phase * (depth.y + dot(direction, tilt.xy) + dot(secondMode, tilt.zw));
    vec3 coupling = rimCoupling[variant];
    float flow = tanh(tick * rimSpeed + penumbra * coupling.x);
    float layer = (distance - coupling.y) / clamp(coupling.z, 0.12, 1.3);
    float sheath = exp(-layer * layer);
    float escape = dot(ventFalloff[variant], vec4(1.0, flow, flow * flow, flow * flow * flow));
    float scatterGain = dot(edgeScattering[variant], vec4(1.0, flow, penumbra, penumbra * penumbra));
    energy *= exp(clamp(mix(scatterGain, escape, sheath) * phase * phase, -2.0, 2.0));
    vec3 interfaceLaw = interfaceDepth[variant];
    float surfaceDistance = (distance - interfaceLaw.x - phase * interfaceLaw.y) / clamp(interfaceLaw.z, 0.15, 1.0);
    float surface = exp(-surfaceDistance * surfaceDistance);
    vec4 inside = centralInclination[variant];
    float incidence = dot(direction, inside.xy) + dot(secondMode, inside.zw);
    energy *= exp(clamp(phase * mix(incidence, inclination, surface), -2.0, 2.0));
    // The slope and curvature of the expanding surface affect the light column
    // differently on the inner and outer faces. Both use the same aperture modes.
    vec4 response = apertureResponse[variant];
    float face = tanh(distance - 1.0);
    float surfaceSlope = tanh(slope);
    float column = tanh(curvature) * (response.x + face * response.y) + surfaceSlope * surfaceSlope * (response.z + face * response.w);
    energy *= exp(clamp(phase * phase * column, -2.0, 2.0));
    float tau = pow(clamp(energy, 0.00000001, 12.0), clamp(exposure, 0.5, 1.8));
    float alpha = clamp(tau * (1.0 + phase * depth.z) / (1.0 + tau * clamp(depth.w, -0.05, 1.0)), 0.0, 1.0);
    vec4 gain = excitation[variant];
    float light = energy * (gain.x + phase * (gain.y + dot(direction, gain.zw)));
    float green = 0.495 + 0.505 * clamp((light - 1.0) / 0.92305, 0.0, 1.0);
    return vec4(0.0, green, 1.0, alpha);
}

const vec4 deflection[3] = vec4[3](
    vec4(0.058642, 0.050837, 0.066241, -0.090580),
    vec4(0.119845, -0.149974, -0.085408, -0.125947),
    vec4(0.134201, 0.041760, -0.166767, -0.119212));
const vec4 expansion[3] = vec4[3](
    vec4(0.029100, 0.142360, 0.085000, 0.044751),
    vec4(0.420000, 0.368216, 0.420000, -0.101722),
    vec4(0.205719, 0.206260, -0.356936, -0.207749));
const vec4 speedRange[3] = vec4[3](
    vec4(128.288520, 0.851336, 0.663805, 0.290872),
    vec4(119.552423, 0.945796, 0.264444, 0.786062),
    vec4(136.641562, 1.044106, 0.062378, 0.189226));
const float orientation[3] = float[3](-0.385522, -0.664461, 0.042626);

// A quadrupole and a threefold perturbation redistribute a uniform fan.
// The radial speed samples a single interval shared by the entire burst.
vec2 launchVelocity(int shard, int style) {
    float theta = (float(shard) + 0.5) * (6.28318531 / 20.0) + orientation[style];
    vec4 direction = deflection[style];
    float angle = theta + dot(direction, vec4(-sin(2.0 * theta), cos(2.0 * theta), -sin(3.0 * theta), cos(3.0 * theta)));
    float reach = 1.0 + dot(expansion[style], vec4(cos(2.0 * angle), sin(2.0 * angle), cos(3.0 * angle), sin(3.0 * angle)));
    vec4 speed = speedRange[style];
    reach *= speed.x * (1.0 - speed.y * fract(float(shard) * speed.z + speed.w));
    return (reach / 128.0) * vec2(cos(angle), sin(angle));
}

// Integrate a radial velocity that decays to zero at the end of the flight.
float distanceAt(float tick, vec2 law) {
    float remaining = 1.0 - clamp(tick / law.x, 0.0, 1.0);
    return 1.0 - pow(remaining, law.y);
}

vec4 sparkTrail(vec2 local, vec2 axis, float reach, float tick, float phase, vec2 law) {
    const float period = 0.711024;
    const float lifetime = 12.44;
    const float width = 0.827195 / 128.0;
    const float scatter = 1.668552 / 128.0;
    // The luminous center of a deposit rises about 0.22 source pixels per
    // frame. The coordinate origin already rises by 2.67 / 28 pixels.
    const float drift = (-0.22 + 2.67 / 28.0) / 128.0;
    const float support = scatter + 3.0 * width + lifetime * abs(drift);
    if (abs(local.y) > support || local.x < -support || local.x > reach + support) return vec4(0.0);

    // Invert the flight law at the two edges of the fragment's footprint.
    // Close to the stopping point several live deposits can illuminate one pixel.
    vec2 span = clamp((local.x + vec2(-support, support)) / reach, 0.0, 1.0);
    vec2 passage = law.x * (1.0 - pow(1.0 - span, vec2(1.0 / law.y)));
    float first = ceil((max(passage.x, tick - lifetime) - phase) / period);
    float last = floor((min(passage.y, tick) - phase) / period);
    vec4 light = vec4(0.0);
    for (float index = first; index <= last; index += 1.0) {
        float release = phase + index * period;
        float age = tick - release;
        vec2 position = vec2(reach * distanceAt(release, law), 0.0) + drift * age * axis.yx;
        // A tumbling emitter displaces successive deposits within its wake.
        float spin = GOLDEN_ANGLE * index + 6.28318531 * phase;
        position += scatter * vec2(0.5 * cos(spin), sin(spin));
        vec2 offset = (local - position) / width;
        float opacity = 1.720948 * pow(max(0.0, 1.0 - age / lifetime), 1.715) * exp(-dot(offset, offset));
        // The initial highlight cools to blue. During the final fade the red
        // and green components rise together relative to the blue component.
        vec2 rg = vec2(0.413, 0.981) * max(0.0, 1.0 - age / 4.08);
        rg += clamp(0.130 * (age - 4.08), 0.0, 1.0);
        light += opacity * vec4(rg, 1.0, 1.0);
    }
    return light;
}

const vec3 terminalCooling[3] = vec3[3](
    vec3(31.95002, 1.00511, 0.14108),
    vec3(33.54232, 1.71756, 0.02857),
    vec3(31.77622, 0.79204, 0.21169));

const vec3 terminalSpread[3] = vec3[3](
    vec3(0.30760, 0.51840, 0.36809),
    vec3(0.51791, 0.33285, 0.10000),
    vec3(0.69178, 0.40010, 0.10000));

const vec4 transportOrigin[3] = vec4[3](
    vec4(-1.113045, -0.934459, -1.305796, -0.691711),
    vec4(-0.723306, -0.181973, -0.904375, 0.141956),
    vec4(0.957627, -3.276064, 1.346421, -1.452949));
const vec4 transportExpansion[3] = vec4[3](
    vec4(0.929517, 0.195164, 0.019774, 0.246054),
    vec4(0.990147, -0.650658, 0.390624, 0.457196),
    vec4(1.081836, -0.180208, 0.188077, 0.442342));
const vec2 releaseDurationAndPower[3] = vec2[3](
    vec2(7.413246, 1.273721),
    vec2(6.762260, 0.628580),
    vec2(7.634588, 0.500000));
const vec3 transportDepth[3] = vec3[3](
    vec3(0.837489, 0.368653, 0.149503),
    vec3(0.846583, 0.055398, 0.552947),
    vec3(0.809052, 0.015794, 0.388602));

// Carry the launch lobes outwards with the radial flow. Optical depth decays
// fastest near the origin; reduced emission there opens up the central cavity.
vec4 expandingLobes(vec2 point, float tick, int style, vec2 law) {
    const float release = 5.0;
    float age = max(0.0, tick - release);
    float fraction = 1.0 - exp(-0.28 * age);
    vec4 motion = transportOrigin[style] / 128.0;
    vec4 expansion = transportExpansion[style];
    vec3 depth = transportDepth[style];
    float stretch = 1.0 + expansion.x * (distanceAt(tick, law) / distanceAt(release, law) - 1.0);
    vec2 origin = (point - motion.xy - fraction * motion.zw) / max(stretch, 0.5) + motion.xy;
    vec4 lobe = launchFlash(origin, release, style);
    float central = exp(-18.0 * dot(origin, origin));
    float residue = lobe.a * (1.0 + fraction * (depth.y * (1.0 - central) - depth.z));
    float exponent = clamp(1.0 + age * expansion.w, 0.5, 4.0);
    float opacity = depth.x * pow(max(0.00000001, residue), exponent) * exp(-age * (expansion.y + expansion.z * central));
    return vec4(lobe.rgb, clamp(opacity, 0.0, 1.0));
}

vec4 polarMaterial(vec2 point, float tick) {
    if (tick >= 32.0) return vec4(0.0);
    float variant = Effect.w;
    int style = int(variant) - 1;
    if (tick <= 5.0) return launchFlash(point, tick, style);
    const vec2 radialLaw = vec2(21.5, 2.0);
    float flightAge = tick + 0.56;
    float travel = distanceAt(flightAge, radialLaw);
    vec2 center = vec2(0.0, -4.0 + (1.0 - tick / 28.0) * 2.67) / 128.0;
    vec2 movingPoint = point - center + vec2(0.5, 0.0) * (tick / (28.0 * 128.0));

    float flash = exp(-dot(point, point) / 0.006 - 0.65 * tick);
    // The accumulated sparks continue to glow after the head comes to rest.
    // Their optical depth and projected width follow the same cooling law
    // across the burst, independent of the number and direction of the rays.
    vec3 terminal = terminalCooling[style];
    vec3 spread = terminalSpread[style];
    float remaining = max(0.0, terminal.x - tick);
    float sigma = (spread.z + spread.x * pow(remaining, spread.y)) / 128.0;
    float terminalDepth = terminal.z * pow(remaining, terminal.y);
    float settling = smoothstep(17.0, 23.0, tick);
    float emberDepth = 0.0;
    float shards = 0.0;
    vec4 sparkLight = vec4(0.0);
    float width = (0.1 + 8.667504 * exp(-0.142018 * tick)) / 128.0;
    float axialLength = 3.266872 * width;
    for (int i = 0; i < 20; ++i) {
        vec2 velocity = launchVelocity(i, style);
        float reach = max(0.001, length(velocity));
        vec2 axis = velocity / reach;
        float phase = fract(float(i) * 0.61803399 + variant * 0.382);
        float along = dot(movingPoint, axis);
        float across = dot(movingPoint, vec2(-axis.y, axis.x));
        float tip = along - reach * travel;
        vec2 toTerminal = vec2(tip, across) / sigma;
        emberDepth += terminalDepth * exp(-dot(toTerminal, toTerminal));
        float facet = abs(tip) / axialLength + abs(across) / width;
        float emission = exp(-facet * facet) * 2.096820;
        float lifetime = 29.0 + 3.0 * (2.0 * phase - 1.0);
        shards += emission * clamp((lifetime - tick) / 5.0, 0.0, 1.0);
        sparkLight += sparkTrail(vec2(along, across), axis, reach, flightAge, 2.0 * phase, radialLaw);
    }
    vec3 ice = vec3(0.0, 0.48, 1.0);
    vec3 ember = vec3(0.56, 0.55, 1.0);
    vec3 shardColor = mix(ice, ember, smoothstep(12.0, 31.0, tick));
    shardColor.g += (1.0 - shardColor.g) * smoothstep(0.8, 2.0, shards);
    float afterglow = smoothstep(22.0, 29.0, tick);
    sparkLight *= 1.0 - afterglow;
    shards *= 1.0 - settling;
    emberDepth *= afterglow;
    float energy = flash + shards + sparkLight.a + emberDepth;
    vec3 light = flash * vec3(0.28, 1.0, 1.0) + shards * shardColor + sparkLight.rgb;
    float glow = clamp(0.20 + 0.079 * (tick - 24.0), 0.1, 0.79);
    light += emberDepth * vec3(glow, glow + 0.01, 1.0);
    vec4 burst = vec4(light / max(energy, 0.00001), min(energy, 1.0));
    vec2 releaseLaw = releaseDurationAndPower[style];
    if (tick < 5.0 + releaseLaw.x) {
        vec4 launch = expandingLobes(point, tick, style, flight[style]);
        float detached = pow(smoothstep(5.0, 5.0 + releaseLaw.x, tick), releaseLaw.y);
        float glow = launch.a * (1.0 - detached);
        float head = burst.a * detached;
        float alpha = glow + head;
        return vec4((launch.rgb * glow + burst.rgb * head) / max(0.00001, alpha), alpha);
    }
    return burst;
}

#moj_import <astralsorcery:flight_main.glsl>
