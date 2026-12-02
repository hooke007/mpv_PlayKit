// 文档 https://github.com/hooke007/mpv_PlayKit/wiki/4_GLSL


//!HOOK MAIN
//!BIND HOOKED
//!SAVE SSIM_L_X
//!DESC [kSSIM_dscale_rgb] horizontal L
//!WIDTH OUTPUT.w
//!WHEN OUTPUT.w HOOKED.w < OUTPUT.h HOOKED.h < *
//!COMPONENTS 4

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
    float scale = float(source_size.x) / target_size.x;
    float filter_scale = max(scale, 1.0);
    float center = source_pos.x - 0.5;
    int first = int(floor(center - 2.0 * filter_scale));
    int last = int(ceil(center + 2.0 * filter_scale));
    int source_y = clamp(int(floor(source_pos.y)), 0, source_size.y - 1);

    vec4 value_sum = vec4(0.0);
    float weight_sum = 0.0;
    for (int source_x = first; source_x <= last; ++source_x) {
        float distance = (float(source_x) - center) / filter_scale;
        if (abs(distance) >= 2.0)
            continue;

        float weight = cubic_weight(distance) / filter_scale;
        int reflected_x = reflect_index(source_x, source_size.x);
        vec4 value = HOOKED_mul *
            texelFetch(HOOKED_raw, ivec2(reflected_x, source_y), 0);
        value_sum += weight * value;
        weight_sum += weight;
    }

    return value_sum / weight_sum;
}

//!HOOK MAIN
//!BIND HOOKED
//!SAVE SSIM_H_X
//!DESC [kSSIM_dscale_rgb] horizontal H
//!WIDTH OUTPUT.w
//!WHEN OUTPUT.w HOOKED.w < OUTPUT.h HOOKED.h < *
//!COMPONENTS 3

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
    float scale = float(source_size.x) / target_size.x;
    float filter_scale = max(scale, 1.0);
    float center = source_pos.x - 0.5;
    int first = int(floor(center - 2.0 * filter_scale));
    int last = int(ceil(center + 2.0 * filter_scale));
    int source_y = clamp(int(floor(source_pos.y)), 0, source_size.y - 1);

    vec3 value_sum = vec3(0.0);
    float weight_sum = 0.0;
    for (int source_x = first; source_x <= last; ++source_x) {
        float distance = (float(source_x) - center) / filter_scale;
        if (abs(distance) >= 2.0)
            continue;

        float weight = cubic_weight(distance) / filter_scale;
        int reflected_x = reflect_index(source_x, source_size.x);
        vec3 value = HOOKED_mul *
            texelFetch(HOOKED_raw, ivec2(reflected_x, source_y), 0).rgb;
        value_sum += weight * value * value;
        weight_sum += weight;
    }

    return vec4(value_sum / weight_sum, 0.0);
}

//!HOOK MAIN
//!BIND SSIM_L_X
//!SAVE SSIM_L
//!DESC [kSSIM_dscale_rgb] vertical L
//!WIDTH SSIM_L_X.w
//!HEIGHT OUTPUT.h
//!WHEN OUTPUT.w HOOKED.w < OUTPUT.h HOOKED.h < *
//!COMPONENTS 4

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
    ivec2 source_size = textureSize(SSIM_L_X_raw, 0);
    vec2 source_pos = SSIM_L_X_pos * vec2(source_size);
    float scale = float(source_size.y) / target_size.y;
    float filter_scale = max(scale, 1.0);
    float center = source_pos.y - 0.5;
    int first = int(floor(center - 2.0 * filter_scale));
    int last = int(ceil(center + 2.0 * filter_scale));
    int source_x = clamp(int(floor(source_pos.x)), 0, source_size.x - 1);

    vec4 value_sum = vec4(0.0);
    float weight_sum = 0.0;
    for (int source_y = first; source_y <= last; ++source_y) {
        float distance = (float(source_y) - center) / filter_scale;
        if (abs(distance) >= 2.0)
            continue;

        float weight = cubic_weight(distance) / filter_scale;
        int reflected_y = reflect_index(source_y, source_size.y);
        vec4 value = SSIM_L_X_mul *
            texelFetch(SSIM_L_X_raw, ivec2(source_x, reflected_y), 0);
        value_sum += weight * value;
        weight_sum += weight;
    }

    return value_sum / weight_sum;
}

//!HOOK MAIN
//!BIND SSIM_H_X
//!SAVE SSIM_H
//!DESC [kSSIM_dscale_rgb] vertical H
//!WIDTH SSIM_H_X.w
//!HEIGHT OUTPUT.h
//!WHEN OUTPUT.w HOOKED.w < OUTPUT.h HOOKED.h < *
//!COMPONENTS 3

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
    ivec2 source_size = textureSize(SSIM_H_X_raw, 0);
    vec2 source_pos = SSIM_H_X_pos * vec2(source_size);
    float scale = float(source_size.y) / target_size.y;
    float filter_scale = max(scale, 1.0);
    float center = source_pos.y - 0.5;
    int first = int(floor(center - 2.0 * filter_scale));
    int last = int(ceil(center + 2.0 * filter_scale));
    int source_x = clamp(int(floor(source_pos.x)), 0, source_size.x - 1);

    vec3 value_sum = vec3(0.0);
    float weight_sum = 0.0;
    for (int source_y = first; source_y <= last; ++source_y) {
        float distance = (float(source_y) - center) / filter_scale;
        if (abs(distance) >= 2.0)
            continue;

        float weight = cubic_weight(distance) / filter_scale;
        int reflected_y = reflect_index(source_y, source_size.y);
        vec3 value = SSIM_H_X_mul *
            texelFetch(SSIM_H_X_raw, ivec2(source_x, reflected_y), 0).rgb;
        value_sum += weight * value;
        weight_sum += weight;
    }

    return vec4(value_sum / weight_sum, 0.0);
}

//!HOOK MAIN
//!BIND SSIM_L
//!SAVE SSIM_M
//!DESC [kSSIM_dscale_rgb] local mean
//!WIDTH SSIM_L.w
//!HEIGHT SSIM_L.h
//!WHEN OUTPUT.w HOOKED.w < OUTPUT.h HOOKED.h < *
//!COMPONENTS 3

vec3 sample_low(ivec2 offset) {
    ivec2 size = textureSize(SSIM_L_raw, 0);
    ivec2 pixel = ivec2(floor(SSIM_L_pos * vec2(size))) + offset;
    pixel = clamp(pixel, ivec2(0), size - 1);
    return SSIM_L_mul * texelFetch(SSIM_L_raw, pixel, 0).rgb;
}

vec4 hook() {
    vec3 mean = vec3(0.0);
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x)
            mean += sample_low(ivec2(x, y));
    }
    mean /= 9.0;
    return vec4(mean, 1.0);
}

//!HOOK MAIN
//!BIND SSIM_L
//!BIND SSIM_H
//!BIND SSIM_M
//!SAVE SSIM_R
//!DESC [kSSIM_dscale_rgb] local gain
//!WIDTH SSIM_L.w
//!HEIGHT SSIM_L.h
//!WHEN OUTPUT.w HOOKED.w < OUTPUT.h HOOKED.h < *
//!COMPONENTS 3

ivec2 pixel_at(vec2 position, ivec2 size, ivec2 offset) {
    ivec2 pixel = ivec2(floor(position * vec2(size))) + offset;
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 hook() {
    ivec2 low_size = textureSize(SSIM_L_raw, 0);
    ivec2 high_size = textureSize(SSIM_H_raw, 0);
    vec3 low_square_sum = vec3(0.0);
    vec3 high_sum = vec3(0.0);

    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            ivec2 low_pixel = pixel_at(SSIM_L_pos, low_size, ivec2(x, y));
            ivec2 high_pixel = pixel_at(SSIM_H_pos, high_size, ivec2(x, y));
            vec3 low = SSIM_L_mul * texelFetch(SSIM_L_raw, low_pixel, 0).rgb;
            low_square_sum += low * low;
            high_sum += SSIM_H_mul * texelFetch(SSIM_H_raw, high_pixel, 0).rgb;
        }
    }

    low_square_sum /= 9.0;
    high_sum /= 9.0;
    ivec2 mean_size = textureSize(SSIM_M_raw, 0);
    ivec2 mean_pixel = pixel_at(SSIM_M_pos, mean_size, ivec2(0));
    vec3 mean = SSIM_M_mul * texelFetch(SSIM_M_raw, mean_pixel, 0).rgb;
    vec3 mean_square = mean * mean;
    vec3 low_variance = low_square_sum - mean_square;
    vec3 high_variance = high_sum - mean_square;
    vec3 gain = vec3(0.0);

    if (low_variance.x >= 1.0e-6)
        gain.x = sqrt(max(high_variance.x, 0.0) / low_variance.x);
    if (low_variance.y >= 1.0e-6)
        gain.y = sqrt(max(high_variance.y, 0.0) / low_variance.y);
    if (low_variance.z >= 1.0e-6)
        gain.z = sqrt(max(high_variance.z, 0.0) / low_variance.z);
    return vec4(gain, 1.0);
}

//!HOOK MAIN
//!BIND SSIM_L
//!BIND SSIM_M
//!BIND SSIM_R
//!DESC [kSSIM_dscale_rgb] final correction
//!WIDTH SSIM_L.w
//!HEIGHT SSIM_L.h
//!WHEN OUTPUT.w HOOKED.w < OUTPUT.h HOOKED.h < *

ivec2 pixel_at(vec2 position, ivec2 size, ivec2 offset) {
    ivec2 pixel = ivec2(floor(position * vec2(size))) + offset;
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 hook() {
    ivec2 mean_size = textureSize(SSIM_M_raw, 0);
    ivec2 gain_size = textureSize(SSIM_R_raw, 0);
    vec3 mean_sum = vec3(0.0);
    vec3 gain_sum = vec3(0.0);
    vec3 product_sum = vec3(0.0);

    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            ivec2 mean_pixel = pixel_at(SSIM_M_pos, mean_size, ivec2(x, y));
            ivec2 gain_pixel = pixel_at(SSIM_R_pos, gain_size, ivec2(x, y));
            vec3 mean = SSIM_M_mul * texelFetch(SSIM_M_raw, mean_pixel, 0).rgb;
            vec3 gain = SSIM_R_mul * texelFetch(SSIM_R_raw, gain_pixel, 0).rgb;
            mean_sum += mean;
            gain_sum += gain;
            product_sum += mean * gain;
        }
    }

    mean_sum /= 9.0;
    gain_sum /= 9.0;
    product_sum /= 9.0;
    ivec2 low_size = textureSize(SSIM_L_raw, 0);
    ivec2 low_pixel = pixel_at(SSIM_L_pos, low_size, ivec2(0));
    vec4 low = SSIM_L_mul * texelFetch(SSIM_L_raw, low_pixel, 0);
    return vec4(mean_sum + gain_sum * low.rgb - product_sum, low.a);
}

