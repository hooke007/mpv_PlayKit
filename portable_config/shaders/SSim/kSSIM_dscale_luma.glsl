// 文档 https://github.com/hooke007/mpv_PlayKit/wiki/4_GLSL


//!HOOK LUMA
//!BIND HOOKED
//!SAVE SSIM_LH_X
//!DESC [kSSIM_dscale_luma] horizontal L/H
//!WIDTH HOOKED.w OUTPUT.w * NATIVE_CROPPED.w /
//!WHEN OUTPUT.w HOOKED.w < OUTPUT.h HOOKED.h < *
//!COMPONENTS 2

int reflect_index(int index, int size) {
    int period = 2 * size;
    index %= period;
    if (index < 0)
        index += period;
    return index < size ? index : period - 1 - index;
}

float cubic_weight(float distance) {
    distance = abs(distance);
    float d2 = distance * distance;
    float d3 = d2 * distance;
    if (distance <= 1.0)
        return 1.5 * d3 - 2.5 * d2 + 1.0;
    if (distance < 2.0)
        return -0.5 * d3 + 2.5 * d2 - 4.0 * distance + 2.0;
    return 0.0;
}

vec4 hook() {
    ivec2 source_size = textureSize(HOOKED_raw, 0);
    vec2 source_pos = HOOKED_pos * vec2(source_size);
    vec2 output_size = round(HOOKED_size * target_size / input_size);
    float scale = float(source_size.x) / output_size.x;
    float filter_scale = max(scale, 1.0);
    float center = source_pos.x - 0.5;
    int first = int(floor(center - 2.0 * filter_scale));
    int last = int(ceil(center + 2.0 * filter_scale));
    int source_y = clamp(int(floor(source_pos.y)), 0, source_size.y - 1);

    vec2 value_sum = vec2(0.0);
    float weight_sum = 0.0;
    for (int source_x = first; source_x <= last; ++source_x) {
        float distance = (float(source_x) - center) / filter_scale;
        if (abs(distance) >= 2.0)
            continue;

        float weight = cubic_weight(distance) / filter_scale;
        int reflected_x = reflect_index(source_x, source_size.x);
        float value = HOOKED_mul *
            texelFetch(HOOKED_raw, ivec2(reflected_x, source_y), 0).x;
        value_sum += weight * vec2(value, value * value);
        weight_sum += weight;
    }

    value_sum /= weight_sum;
    return vec4(value_sum, 0.0, 1.0);
}

//!HOOK LUMA
//!BIND SSIM_LH_X
//!SAVE SSIM_LH
//!DESC [kSSIM_dscale_luma] vertical L/H
//!WIDTH SSIM_LH_X.w
//!HEIGHT HOOKED.h OUTPUT.h * NATIVE_CROPPED.h /
//!WHEN OUTPUT.w HOOKED.w < OUTPUT.h HOOKED.h < *
//!COMPONENTS 2

int reflect_index(int index, int size) {
    int period = 2 * size;
    index %= period;
    if (index < 0)
        index += period;
    return index < size ? index : period - 1 - index;
}

float cubic_weight(float distance) {
    distance = abs(distance);
    float d2 = distance * distance;
    float d3 = d2 * distance;
    if (distance <= 1.0)
        return 1.5 * d3 - 2.5 * d2 + 1.0;
    if (distance < 2.0)
        return -0.5 * d3 + 2.5 * d2 - 4.0 * distance + 2.0;
    return 0.0;
}

vec4 hook() {
    ivec2 source_size = textureSize(SSIM_LH_X_raw, 0);
    vec2 source_pos = SSIM_LH_X_pos * vec2(source_size);
    vec2 output_size = round(SSIM_LH_X_size * target_size / input_size);
    float scale = float(source_size.y) / output_size.y;
    float filter_scale = max(scale, 1.0);
    float center = source_pos.y - 0.5;
    int first = int(floor(center - 2.0 * filter_scale));
    int last = int(ceil(center + 2.0 * filter_scale));
    int source_x = clamp(int(floor(source_pos.x)), 0, source_size.x - 1);

    vec2 value_sum = vec2(0.0);
    float weight_sum = 0.0;
    for (int source_y = first; source_y <= last; ++source_y) {
        float distance = (float(source_y) - center) / filter_scale;
        if (abs(distance) >= 2.0)
            continue;

        float weight = cubic_weight(distance) / filter_scale;
        int reflected_y = reflect_index(source_y, source_size.y);
        vec2 value = SSIM_LH_X_mul *
            texelFetch(SSIM_LH_X_raw, ivec2(source_x, reflected_y), 0).rg;
        value_sum += weight * value;
        weight_sum += weight;
    }

    value_sum /= weight_sum;
    return vec4(value_sum, 0.0, 1.0);
}

//!HOOK LUMA
//!BIND SSIM_LH
//!SAVE SSIM_MG
//!DESC [kSSIM_dscale_luma] moments and gain
//!WIDTH SSIM_LH.w
//!HEIGHT SSIM_LH.h
//!WHEN OUTPUT.w HOOKED.w < OUTPUT.h HOOKED.h < *
//!COMPONENTS 2

vec2 sample_lh(ivec2 offset) {
    ivec2 size = textureSize(SSIM_LH_raw, 0);
    ivec2 pixel = ivec2(floor(SSIM_LH_pos * vec2(size))) + offset;
    pixel = clamp(pixel, ivec2(0), size - 1);
    return SSIM_LH_mul * texelFetch(SSIM_LH_raw, pixel, 0).rg;
}

vec4 hook() {
    vec3 moments = vec3(0.0);
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            vec2 lh = sample_lh(ivec2(x, y));
            moments += vec3(lh.x, lh.x * lh.x, lh.y);
        }
    }
    moments /= 9.0;

    float mean = moments.x;
    float mean_square = mean * mean;
    float low_variance = moments.y - mean_square;
    float high_variance = moments.z - mean_square;
    float gain = low_variance < 1.0e-6
        ? 0.0
        : sqrt(max(high_variance, 0.0) / low_variance);
    return vec4(mean, gain, 0.0, 1.0);
}

//!HOOK LUMA
//!BIND SSIM_LH
//!BIND SSIM_MG
//!DESC [kSSIM_dscale_luma] final correction
//!WIDTH SSIM_LH.w
//!HEIGHT SSIM_LH.h
//!WHEN OUTPUT.w HOOKED.w < OUTPUT.h HOOKED.h < *
//!COMPONENTS 1

ivec2 texture_pixel(vec2 position, ivec2 size) {
    ivec2 pixel = ivec2(floor(position * vec2(size)));
    return clamp(pixel, ivec2(0), size - 1);
}

float sample_low() {
    ivec2 size = textureSize(SSIM_LH_raw, 0);
    ivec2 pixel = texture_pixel(SSIM_LH_pos, size);
    return SSIM_LH_mul * texelFetch(SSIM_LH_raw, pixel, 0).r;
}

vec2 sample_mg(ivec2 offset) {
    ivec2 size = textureSize(SSIM_MG_raw, 0);
    ivec2 pixel = texture_pixel(SSIM_MG_pos, size) + offset;
    pixel = clamp(pixel, ivec2(0), size - 1);
    return SSIM_MG_mul * texelFetch(SSIM_MG_raw, pixel, 0).rg;
}

vec4 hook() {
    vec3 smoothed = vec3(0.0);
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            vec2 mg = sample_mg(ivec2(x, y));
            smoothed += vec3(mg.x, mg.y, mg.x * mg.y);
        }
    }
    smoothed /= 9.0;

    float result = smoothed.x + smoothed.y * sample_low() - smoothed.z;
    return vec4(result, 0.0, 0.0, 1.0);
}

