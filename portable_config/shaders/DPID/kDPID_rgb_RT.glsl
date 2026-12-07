// 文档 https://github.com/hooke007/mpv_PlayKit/wiki/4_GLSL


//!PARAM LBD
//!TYPE float
//!MINIMUM 0.0
//!MAXIMUM 4.0
1.0


//!HOOK MAIN
//!BIND HOOKED
//!SAVE DPID_MAIN_H
//!DESC [kDPID_rgb_RT] bilinear guide horizontal
//!WIDTH OUTPUT.w
//!WHEN OUTPUT.w HOOKED.w < OUTPUT.h HOOKED.h < *

#define DPID_SRC_LEFT 0.0
#define DPID_SRC_TOP 0.0

int reflect_index(int index, int size) {
    int period = 2 * size;
    index = (index % period + period) % period;
    return index < size ? index : period - 1 - index;
}

vec4 hook() {
    ivec2 source_size = textureSize(HOOKED_raw, 0);
    vec2 source_pos = HOOKED_pos * vec2(source_size);
    float scale = float(source_size.x) / target_size.x;
    float filter_scale = max(scale, 1.0);
    float center = source_pos.x - 0.5 + DPID_SRC_LEFT;
    int first = int(floor(center - filter_scale));
    int last = int(ceil(center + filter_scale));
    int source_y = clamp(int(floor(source_pos.y)), 0, source_size.y - 1);

    vec4 value_sum = vec4(0.0);
    float weight_sum = 0.0;
    for (int source_x = first; source_x <= last; ++source_x) {
        float distance = (float(source_x) - center) / filter_scale;
        float weight = max(1.0 - abs(distance), 0.0) / filter_scale;
        if (weight <= 0.0)
            continue;

        int reflected_x = reflect_index(source_x, source_size.x);
        value_sum += weight * HOOKED_mul *
            texelFetch(HOOKED_raw, ivec2(reflected_x, source_y), 0);
        weight_sum += weight;
    }

    return value_sum / weight_sum;
}

//!HOOK MAIN
//!BIND DPID_MAIN_H
//!SAVE DPID_MAIN_GUIDE
//!DESC [kDPID_rgb_RT] bilinear guide vertical
//!WIDTH DPID_MAIN_H.w
//!HEIGHT OUTPUT.h
//!WHEN OUTPUT.w HOOKED.w < OUTPUT.h HOOKED.h < *

#define DPID_SRC_LEFT 0.0
#define DPID_SRC_TOP 0.0

int reflect_index(int index, int size) {
    int period = 2 * size;
    index = (index % period + period) % period;
    return index < size ? index : period - 1 - index;
}

vec4 hook() {
    ivec2 source_size = textureSize(DPID_MAIN_H_raw, 0);
    vec2 source_pos = DPID_MAIN_H_pos * vec2(source_size);
    float scale = float(source_size.y) / target_size.y;
    float filter_scale = max(scale, 1.0);
    float center = source_pos.y - 0.5 + DPID_SRC_TOP;
    int first = int(floor(center - filter_scale));
    int last = int(ceil(center + filter_scale));
    int source_x = clamp(int(floor(source_pos.x)), 0, source_size.x - 1);

    vec4 value_sum = vec4(0.0);
    float weight_sum = 0.0;
    for (int source_y = first; source_y <= last; ++source_y) {
        float distance = (float(source_y) - center) / filter_scale;
        float weight = max(1.0 - abs(distance), 0.0) / filter_scale;
        if (weight <= 0.0)
            continue;

        int reflected_y = reflect_index(source_y, source_size.y);
        value_sum += weight * DPID_MAIN_H_mul *
            texelFetch(DPID_MAIN_H_raw, ivec2(source_x, reflected_y), 0);
        weight_sum += weight;
    }

    return value_sum / weight_sum;
}

//!HOOK MAIN
//!BIND HOOKED
//!BIND DPID_MAIN_GUIDE
//!DESC [kDPID_rgb_RT] weighted source footprint
//!WIDTH DPID_MAIN_GUIDE.w
//!HEIGHT DPID_MAIN_GUIDE.h
//!WHEN OUTPUT.w HOOKED.w < OUTPUT.h HOOKED.h < *

#define DPID_SRC_LEFT 0.0
#define DPID_SRC_TOP 0.0

vec4 sample_guide(ivec2 offset) {
    ivec2 size = textureSize(DPID_MAIN_GUIDE_raw, 0);
    ivec2 pixel = ivec2(floor(DPID_MAIN_GUIDE_pos * vec2(size))) + offset;
    pixel = clamp(pixel, ivec2(0), size - 1);
    return DPID_MAIN_GUIDE_mul *
        texelFetch(DPID_MAIN_GUIDE_raw, pixel, 0);
}

vec4 distance_weight(vec4 distance) {
    if (LBD < 1.0e-7)
        return vec4(1.0);
    if (abs(LBD - 1.0) < 1.0e-7)
        return distance;
    return pow(distance, vec4(LBD));
}

vec4 hook() {
    ivec2 source_size = textureSize(HOOKED_raw, 0);
    ivec2 guide_size = textureSize(DPID_MAIN_GUIDE_raw, 0);
    ivec2 output_pixel = ivec2(floor(DPID_MAIN_GUIDE_pos * vec2(guide_size)));
    vec2 scale = vec2(source_size) / vec2(guide_size);

    vec4 average = vec4(0.0);
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            float kernel = float((2 - abs(x)) * (2 - abs(y)));
            average += kernel * sample_guide(ivec2(x, y));
        }
    }
    average /= 16.0;

    vec2 start = clamp(
        vec2(output_pixel) * scale + vec2(DPID_SRC_LEFT, DPID_SRC_TOP),
        vec2(0.0),
        vec2(source_size)
    );
    vec2 end = clamp(
        (vec2(output_pixel) + 1.0) * scale + vec2(DPID_SRC_LEFT, DPID_SRC_TOP),
        vec2(0.0),
        vec2(source_size)
    );
    ivec2 first_pixel = ivec2(floor(start));
    ivec2 last_pixel = ivec2(ceil(end)) - 1;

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

            vec4 pixel = HOOKED_mul * texelFetch(
                HOOKED_raw,
                ivec2(source_x, source_y),
                0
            );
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

