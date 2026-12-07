// 文档 https://github.com/hooke007/mpv_PlayKit/wiki/4_GLSL


//!PARAM LBD
//!TYPE float
//!MINIMUM 0.0
//!MAXIMUM 4.0
1.0


//!HOOK POSTKERNEL
//!BIND HOOKED
//!BIND PREKERNEL
//!DESC [kDPID_md_RT] weighted source footprint
//!WHEN PREKERNEL.w POSTKERNEL.w > PREKERNEL.h POSTKERNEL.h > *

#define DPID_SRC_LEFT 0.0
#define DPID_SRC_TOP 0.0

vec4 sample_guide(ivec2 offset) {
    ivec2 size = textureSize(HOOKED_raw, 0);
    ivec2 pixel = ivec2(floor(HOOKED_pos * vec2(size))) + offset;
    pixel = clamp(pixel, ivec2(0), size - 1);
    return HOOKED_mul * texelFetch(HOOKED_raw, pixel, 0);
}

vec4 distance_weight(vec4 distance) {
    if (LBD < 1.0e-7)
        return vec4(1.0);
    if (abs(LBD - 1.0) < 1.0e-7)
        return distance;
    return pow(distance, vec4(LBD));
}

vec4 hook() {
    ivec2 guide_size = textureSize(HOOKED_raw, 0);
    ivec2 output_pixel = ivec2(floor(HOOKED_pos * vec2(guide_size)));

    vec4 average = vec4(0.0);
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            float kernel = float((2 - abs(x)) * (2 - abs(y)));
            average += kernel * sample_guide(ivec2(x, y));
        }
    }
    average /= 16.0;

    vec2 crop_origin = PREKERNEL_off;
    vec2 crop_size = vec2(input_size);
    vec2 crop_end = crop_origin + crop_size;
    vec2 scale = crop_size / vec2(target_size);
    vec2 start = clamp(
        crop_origin + vec2(output_pixel) * scale +
            vec2(DPID_SRC_LEFT, DPID_SRC_TOP),
        crop_origin,
        crop_end
    );
    vec2 end = clamp(
        crop_origin + (vec2(output_pixel) + 1.0) * scale +
            vec2(DPID_SRC_LEFT, DPID_SRC_TOP),
        crop_origin,
        crop_end
    );
    ivec2 first_pixel = ivec2(floor(start));
    ivec2 last_pixel = ivec2(ceil(end)) - 1;
    ivec2 source_size = textureSize(PREKERNEL_raw, 0);

    vec4 sum_pixel = vec4(0.0);
    vec4 sum_weight = vec4(0.0);
    for (int source_y = first_pixel.y; source_y <= last_pixel.y; ++source_y) {
        float weight_y = max(
            0.0,
            min(float(source_y + 1), end.y) - max(float(source_y), start.y)
        );
        if (weight_y <= 0.0)
            continue;

        for (int source_x = first_pixel.x; source_x <= last_pixel.x; ++source_x) {
            float weight_x = max(
                0.0,
                min(float(source_x + 1), end.x) - max(float(source_x), start.x)
            );
            float coverage = weight_x * weight_y;
            if (coverage <= 0.0)
                continue;

            ivec2 source_pixel = clamp(
                ivec2(source_x, source_y),
                ivec2(0),
                source_size - 1
            );
            vec4 pixel = PREKERNEL_mul *
                texelFetch(PREKERNEL_raw, source_pixel, 0);
            vec4 weight = coverage * distance_weight(abs(average - pixel));
            sum_pixel += weight * pixel;
            sum_weight += weight;
        }
    }

    vec4 result = average;
    if (sum_weight.r > 0.0)
        result.r = sum_pixel.r / sum_weight.r;
    if (sum_weight.g > 0.0)
        result.g = sum_pixel.g / sum_weight.g;
    if (sum_weight.b > 0.0)
        result.b = sum_pixel.b / sum_weight.b;
    result.a = sample_guide(ivec2(0)).a;
    return result;
}
