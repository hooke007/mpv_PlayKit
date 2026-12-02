// 文档 https://github.com/hooke007/mpv_PlayKit/wiki/4_GLSL


//!HOOK POSTKERNEL
//!BIND HOOKED
//!BIND PREKERNEL
//!SAVE SSIM_MD_H
//!DESC [kSSIM_dscale_md] estimate downscaled
//!WHEN PREKERNEL.w POSTKERNEL.w > PREKERNEL.h POSTKERNEL.h > *
//!COMPONENTS 3

ivec2 low_pixel() {
    return ivec2(floor(HOOKED_pos * HOOKED_size));
}

vec4 hook() {
    ivec2 source_size = textureSize(PREKERNEL_raw, 0);
    ivec2 pixel = low_pixel();
    vec2 footprint = PREKERNEL_size / POSTKERNEL_size;
    vec2 first = vec2(pixel) * footprint;
    vec2 last = first + footprint;
    ivec2 first_pixel = ivec2(floor(first));
    ivec2 last_pixel = ivec2(ceil(last)) - 1;

    vec3 moment_sum = vec3(0.0);
    float weight_sum = 0.0;
    for (int source_y = first_pixel.y; source_y <= last_pixel.y; ++source_y) {
        float weight_y = max(
            0.0,
            min(float(source_y + 1), last.y) - max(float(source_y), first.y)
        );
        if (weight_y <= 0.0)
            continue;

        for (int source_x = first_pixel.x; source_x <= last_pixel.x; ++source_x) {
            float weight_x = max(
                0.0,
                min(float(source_x + 1), last.x) - max(float(source_x), first.x)
            );
            float weight = weight_x * weight_y;
            if (weight <= 0.0)
                continue;

            ivec2 source_pixel = ivec2(
                clamp(source_x, 0, source_size.x - 1),
                clamp(source_y, 0, source_size.y - 1)
            );
            vec3 value = PREKERNEL_mul *
                texelFetch(PREKERNEL_raw, source_pixel, 0).rgb;
            moment_sum += weight * value * value;
            weight_sum += weight;
        }
    }

    return vec4(moment_sum / max(weight_sum, 1.0e-8), 1.0);
}

//!HOOK POSTKERNEL
//!BIND HOOKED
//!SAVE SSIM_MD_M
//!DESC [kSSIM_dscale_md] local mean
//!WHEN PREKERNEL.w POSTKERNEL.w > PREKERNEL.h POSTKERNEL.h > *
//!COMPONENTS 3

vec3 sample_low(ivec2 offset) {
    ivec2 pixel = ivec2(floor(HOOKED_pos * HOOKED_size)) + offset;
    pixel = clamp(pixel, ivec2(0), ivec2(HOOKED_size) - 1);
    return HOOKED_mul * texelFetch(HOOKED_raw, pixel, 0).rgb;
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

//!HOOK POSTKERNEL
//!BIND HOOKED
//!BIND SSIM_MD_H
//!BIND SSIM_MD_M
//!SAVE SSIM_MD_R
//!DESC [kSSIM_dscale_md] local gain
//!WHEN PREKERNEL.w POSTKERNEL.w > PREKERNEL.h POSTKERNEL.h > *
//!COMPONENTS 3

ivec2 pixel_at(vec2 position, vec2 size, ivec2 offset) {
    ivec2 pixel = ivec2(floor(position * size)) + offset;
    return clamp(pixel, ivec2(0), ivec2(size) - 1);
}

vec4 hook() {
    vec3 low_square_sum = vec3(0.0);
    vec3 high_sum = vec3(0.0);

    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            ivec2 offset = ivec2(x, y);
            ivec2 low_pixel = pixel_at(HOOKED_pos, HOOKED_size, offset);
            ivec2 high_pixel = pixel_at(SSIM_MD_H_pos, SSIM_MD_H_size, offset);
            vec3 low = HOOKED_mul * texelFetch(HOOKED_raw, low_pixel, 0).rgb;
            vec3 high = SSIM_MD_H_mul *
                texelFetch(SSIM_MD_H_raw, high_pixel, 0).rgb;
            low_square_sum += low * low;
            high_sum += high;
        }
    }

    low_square_sum /= 9.0;
    high_sum /= 9.0;
    ivec2 mean_pixel = pixel_at(
        SSIM_MD_M_pos,
        SSIM_MD_M_size,
        ivec2(0)
    );
    vec3 mean = SSIM_MD_M_mul *
        texelFetch(SSIM_MD_M_raw, mean_pixel, 0).rgb;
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

//!HOOK POSTKERNEL
//!BIND HOOKED
//!BIND SSIM_MD_M
//!BIND SSIM_MD_R
//!DESC [kSSIM_dscale_md] final correction
//!WHEN PREKERNEL.w POSTKERNEL.w > PREKERNEL.h POSTKERNEL.h > *

ivec2 pixel_at(vec2 position, vec2 size, ivec2 offset) {
    ivec2 pixel = ivec2(floor(position * size)) + offset;
    return clamp(pixel, ivec2(0), ivec2(size) - 1);
}

vec4 hook() {
    vec3 mean_sum = vec3(0.0);
    vec3 gain_sum = vec3(0.0);
    vec3 product_sum = vec3(0.0);

    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            ivec2 offset = ivec2(x, y);
            ivec2 mean_pixel = pixel_at(
                SSIM_MD_M_pos,
                SSIM_MD_M_size,
                offset
            );
            ivec2 gain_pixel = pixel_at(
                SSIM_MD_R_pos,
                SSIM_MD_R_size,
                offset
            );
            vec3 mean = SSIM_MD_M_mul *
                texelFetch(SSIM_MD_M_raw, mean_pixel, 0).rgb;
            vec3 gain = SSIM_MD_R_mul *
                texelFetch(SSIM_MD_R_raw, gain_pixel, 0).rgb;
            mean_sum += mean;
            gain_sum += gain;
            product_sum += mean * gain;
        }
    }

    mean_sum /= 9.0;
    gain_sum /= 9.0;
    product_sum /= 9.0;
    ivec2 low_pixel = pixel_at(HOOKED_pos, HOOKED_size, ivec2(0));
    vec4 low = HOOKED_mul * texelFetch(HOOKED_raw, low_pixel, 0);
    return vec4(mean_sum + gain_sum * low.rgb - product_sum, low.a);
}

