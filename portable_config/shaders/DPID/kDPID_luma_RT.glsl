// 文档 https://github.com/hooke007/mpv_PlayKit/wiki/4_GLSL


//!PARAM LBD
//!TYPE float
//!MINIMUM 0.0
//!MAXIMUM 4.0
1.0


//!HOOK LUMA
//!BIND HOOKED
//!SAVE DPID_LUMA_H
//!DESC [kDPID_luma_RT] bilinear guide horizontal
//!WIDTH HOOKED.w OUTPUT.w * NATIVE_CROPPED.w /
//!WHEN OUTPUT.w NATIVE_CROPPED.w < OUTPUT.h NATIVE_CROPPED.h < *

#define DPID_SRC_LEFT 0.0
#define DPID_SRC_TOP 0.0

int reflect_index(int index, int start, int end) {
    int size = end - start;
    int period = 2 * size;
    index = (index - start) % period;
    if (index < 0)
        index += period;
    index = index < size ? index : period - 1 - index;
    return start + index;
}

vec4 hook() {
    ivec2 source_size = textureSize(HOOKED_raw, 0);
    vec2 source_pos = HOOKED_pos * vec2(source_size);
    float output_width = round(
        float(source_size.x) * target_size.x / input_size.x
    );
    float crop_start = tex_offset.x;
    float crop_output_start = output_width * crop_start / float(source_size.x);
    float crop_scale = input_size.x / target_size.x;
    float filter_scale = max(crop_scale, 1.0);
    float center = crop_start +
        (gl_FragCoord.x - crop_output_start) * crop_scale -
        0.5 + DPID_SRC_LEFT;
    int first = int(floor(center - filter_scale));
    int last = int(ceil(center + filter_scale));
    int source_y = clamp(int(floor(source_pos.y)), 0, source_size.y - 1);
    int crop_first = int(floor(crop_start));
    int crop_last = int(ceil(crop_start + input_size.x));

    vec4 value_sum = vec4(0.0);
    float weight_sum = 0.0;
    for (int source_x = first; source_x <= last; ++source_x) {
        float distance = (float(source_x) - center) / filter_scale;
        float weight = max(1.0 - abs(distance), 0.0) / filter_scale;
        if (weight <= 0.0)
            continue;

        int reflected_x = reflect_index(source_x, crop_first, crop_last);
        value_sum += weight * HOOKED_mul *
            texelFetch(HOOKED_raw, ivec2(reflected_x, source_y), 0);
        weight_sum += weight;
    }

    return value_sum / weight_sum;
}

//!HOOK LUMA
//!BIND DPID_LUMA_H
//!SAVE DPID_LUMA_GUIDE
//!DESC [kDPID_luma_RT] bilinear guide vertical
//!WIDTH DPID_LUMA_H.w
//!HEIGHT HOOKED.h OUTPUT.h * NATIVE_CROPPED.h /
//!WHEN OUTPUT.w NATIVE_CROPPED.w < OUTPUT.h NATIVE_CROPPED.h < *

#define DPID_SRC_LEFT 0.0
#define DPID_SRC_TOP 0.0

int reflect_index(int index, int start, int end) {
    int size = end - start;
    int period = 2 * size;
    index = (index - start) % period;
    if (index < 0)
        index += period;
    index = index < size ? index : period - 1 - index;
    return start + index;
}

vec4 hook() {
    ivec2 source_size = textureSize(DPID_LUMA_H_raw, 0);
    vec2 source_pos = DPID_LUMA_H_pos * vec2(source_size);
    float output_height = round(
        float(DPID_LUMA_H_size.y) * target_size.y / input_size.y
    );
    float crop_start = tex_offset.y;
    float crop_output_start =
        output_height * crop_start / float(source_size.y);
    float crop_scale = input_size.y / target_size.y;
    float filter_scale = max(crop_scale, 1.0);
    float center = crop_start +
        (gl_FragCoord.y - crop_output_start) * crop_scale -
        0.5 + DPID_SRC_TOP;
    int first = int(floor(center - filter_scale));
    int last = int(ceil(center + filter_scale));
    int source_x = clamp(int(floor(source_pos.x)), 0, source_size.x - 1);
    int crop_first = int(floor(crop_start));
    int crop_last = int(ceil(crop_start + input_size.y));

    vec4 value_sum = vec4(0.0);
    float weight_sum = 0.0;
    for (int source_y = first; source_y <= last; ++source_y) {
        float distance = (float(source_y) - center) / filter_scale;
        float weight = max(1.0 - abs(distance), 0.0) / filter_scale;
        if (weight <= 0.0)
            continue;

        int reflected_y = reflect_index(source_y, crop_first, crop_last);
        value_sum += weight * DPID_LUMA_H_mul *
            texelFetch(DPID_LUMA_H_raw, ivec2(source_x, reflected_y), 0);
        weight_sum += weight;
    }

    return value_sum / weight_sum;
}

//!HOOK LUMA
//!BIND HOOKED
//!BIND DPID_LUMA_GUIDE
//!DESC [kDPID_luma_RT] weighted source footprint
//!WIDTH DPID_LUMA_GUIDE.w
//!HEIGHT DPID_LUMA_GUIDE.h
//!WHEN OUTPUT.w NATIVE_CROPPED.w < OUTPUT.h NATIVE_CROPPED.h < *

#define DPID_SRC_LEFT 0.0
#define DPID_SRC_TOP 0.0

float sample_guide(ivec2 offset) {
    ivec2 size = textureSize(DPID_LUMA_GUIDE_raw, 0);
    ivec2 guide_crop = ivec2(round(DPID_LUMA_GUIDE_off));
    ivec2 guide_extent = ivec2(round(target_size));
    ivec2 local = clamp(
        ivec2(floor(
            DPID_LUMA_GUIDE_pos * vec2(size) - DPID_LUMA_GUIDE_off
        )) + offset,
        ivec2(0),
        guide_extent - 1
    );
    ivec2 pixel = guide_crop + local;
    return DPID_LUMA_GUIDE_mul *
        texelFetch(DPID_LUMA_GUIDE_raw, pixel, 0).r;
}

float distance_weight(float distance) {
    if (LBD < 1.0e-7)
        return 1.0;
    if (abs(LBD - 1.0) < 1.0e-7)
        return distance;
    return pow(distance, LBD);
}

vec4 hook() {
    ivec2 source_size = textureSize(HOOKED_raw, 0);
    ivec2 guide_size = textureSize(DPID_LUMA_GUIDE_raw, 0);
    ivec2 output_pixel = ivec2(floor(
        DPID_LUMA_GUIDE_pos * vec2(guide_size) - DPID_LUMA_GUIDE_off
    ));
    vec2 scale = input_size / target_size;

    float average = 0.0;
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            float kernel = float((2 - abs(x)) * (2 - abs(y)));
            average += kernel * sample_guide(ivec2(x, y));
        }
    }
    average /= 16.0;

    vec2 start = clamp(
        tex_offset + vec2(output_pixel) * scale +
            vec2(DPID_SRC_LEFT, DPID_SRC_TOP),
        tex_offset,
        tex_offset + input_size
    );
    vec2 end = clamp(
        tex_offset + (vec2(output_pixel) + 1.0) * scale +
            vec2(DPID_SRC_LEFT, DPID_SRC_TOP),
        tex_offset,
        tex_offset + input_size
    );
    ivec2 first_pixel = ivec2(floor(start));
    ivec2 last_pixel = ivec2(ceil(end)) - 1;

    float sum_pixel = 0.0;
    float sum_weight = 0.0;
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

            float pixel = HOOKED_mul * texelFetch(
                HOOKED_raw,
                ivec2(source_x, source_y),
                0
            ).r;
            float weight = coverage * distance_weight(abs(average - pixel));
            sum_pixel += weight * pixel;
            sum_weight += weight;
        }
    }

    float result = sum_weight == 0.0 ? average : sum_pixel / sum_weight;
    return vec4(result, 0.0, 0.0, 1.0);
}

