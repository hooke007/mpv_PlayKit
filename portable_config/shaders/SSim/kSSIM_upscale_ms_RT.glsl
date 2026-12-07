// 文档 https://github.com/hooke007/mpv_PlayKit/wiki/4_GLSL


//!PARAM ITER
//!TYPE CONSTANT int
//!MINIMUM 0
//!MAXIMUM 10
2

//!PARAM MODE
//!TYPE CONSTANT int
//!MINIMUM 1
//!MAXIMUM 3
3

//!PARAM OVSHARP
//!TYPE float
//!MINIMUM -1.0
//!MAXIMUM 1.0
0.0

//!PARAM LOCAL
//!TYPE float
//!MINIMUM 1.0
//!MAXIMUM 10.0
4.0


//!HOOK POSTKERNEL
//!BIND HOOKED
//!SAVE SSSR_HI
//!DESC [kSSIM_upscale_ms_RT] preserve upscaled
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < *
//!COMPONENTS 4

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 hook() {
    ivec2 size = ivec2(HOOKED_size);
    ivec2 pixel = ivec2(floor(HOOKED_pos * HOOKED_size));
    return HOOKED_mul * texelFetch(
        HOOKED_raw,
        sssr_clamp_pixel(pixel, size),
        0
    );
}

//!HOOK POSTKERNEL
//!BIND SSSR_HI
//!BIND PREKERNEL
//!SAVE SSSR_DS_X
//!DESC [kSSIM_upscale_ms_RT] pass 1 - downscale horizontal
//!WIDTH PREKERNEL.w
//!HEIGHT SSSR_HI.h
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 0 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_current(ivec2 pixel) {
    ivec2 source_size = ivec2(SSSR_HI_size);
    pixel = sssr_clamp_pixel(pixel, source_size);
    vec4 color = SSSR_HI_mul *
        texelFetch(SSSR_HI_raw, pixel, 0);
    return vec4(color.rgb, pow(sssr_luma(color.rgb), 2.0));
}

vec4 hook() {
    ivec2 source_size = ivec2(SSSR_HI_size);
    vec2 output_size = vec2(PREKERNEL_size.x, SSSR_HI_size.y);
    float factor = output_size.x / float(source_size.x);
    float taps = 1.0 + factor;
    int low = int(ceil(
        (SSSR_HI_pos.x - 0.5 * taps / output_size.x)
        * float(source_size.x) - 0.5
    ));
    int high = int(floor(
        (SSSR_HI_pos.x + 0.5 * taps / output_size.x)
        * float(source_size.x) - 0.5
    ));
    int source_y = clamp(
        int(floor(SSSR_HI_pos.y * float(source_size.y))),
        0,
        source_size.y - 1
    );

    vec4 average = vec4(0.0);
    float weight_sum = 0.0;
    for (int source_x = low; source_x <= high; ++source_x) {
        float sample_pos = (float(source_x) + 0.5)
            / float(source_size.x);
        float relative = (sample_pos - SSSR_HI_pos.x)
            * output_size.x;
        float weight = clamp(
            0.5 + (0.5 - abs(relative)) / factor,
            0.0,
            1.0
        );
        average += weight * sssr_read_current(
            ivec2(source_x, source_y)
        );
        weight_sum += weight;
    }
    average /= weight_sum;
    average.w -= pow(sssr_luma(average.rgb), 2.0);
    return average;
}

//!HOOK POSTKERNEL
//!BIND SSSR_DS_X
//!BIND PREKERNEL
//!SAVE SSSR_LO
//!DESC [kSSIM_upscale_ms_RT] pass 1 - downscale vertical
//!WIDTH PREKERNEL.w
//!HEIGHT PREKERNEL.h
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 0 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_horizontal(ivec2 pixel) {
    ivec2 source_size = ivec2(SSSR_DS_X_size);
    pixel = sssr_clamp_pixel(pixel, source_size);
    vec4 color = SSSR_DS_X_mul *
        texelFetch(SSSR_DS_X_raw, pixel, 0);
    color.w += pow(sssr_luma(color.rgb), 2.0);
    return color;
}

vec4 hook() {
    ivec2 source_size = ivec2(SSSR_DS_X_size);
    vec2 output_size = vec2(SSSR_DS_X_size.x, PREKERNEL_size.y);
    float factor = output_size.y / float(source_size.y);
    float taps = 1.0 + factor;
    int low = int(ceil(
        (SSSR_DS_X_pos.y - 0.5 * taps / output_size.y)
        * float(source_size.y) - 0.5
    ));
    int high = int(floor(
        (SSSR_DS_X_pos.y + 0.5 * taps / output_size.y)
        * float(source_size.y) - 0.5
    ));
    int source_x = clamp(
        int(floor(SSSR_DS_X_pos.x * float(source_size.x))),
        0,
        source_size.x - 1
    );

    vec4 average = vec4(0.0);
    float weight_sum = 0.0;
    for (int source_y = low; source_y <= high; ++source_y) {
        float sample_pos = (float(source_y) + 0.5)
            / float(source_size.y);
        float relative = (sample_pos - SSSR_DS_X_pos.y)
            * output_size.y;
        float weight = clamp(
            0.5 + (0.5 - abs(relative)) / factor,
            0.0,
            1.0
        );
        average += weight * sssr_read_horizontal(
            ivec2(source_x, source_y)
        );
        weight_sum += weight;
    }
    average /= weight_sum;
    average.w -= pow(sssr_luma(average.rgb), 2.0);
    return average;
}

//!HOOK POSTKERNEL
//!BIND SSSR_LO
//!BIND PREKERNEL
//!SAVE SSSR_DIFF
//!DESC [kSSIM_upscale_ms_RT] pass 1 - variance ratio
//!WIDTH SSSR_LO.w
//!HEIGHT SSSR_LO.h
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 0 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);
const float SSSR_NOISE = 0.01;

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_low(ivec2 offset) {
    ivec2 size = ivec2(SSSR_LO_size);
    ivec2 pixel = ivec2(floor(SSSR_LO_pos * SSSR_LO_size)) + offset;
    return SSSR_LO_mul * texelFetch(
        SSSR_LO_raw,
        sssr_clamp_pixel(pixel, size),
        0
    );
}

vec4 sssr_read_original(ivec2 offset) {
    ivec2 size = ivec2(PREKERNEL_size);
    ivec2 pixel = ivec2(
        floor(PREKERNEL_pos * PREKERNEL_size)
    ) + offset;
    return PREKERNEL_mul * texelFetch(
        PREKERNEL_raw,
        sssr_clamp_pixel(pixel, size),
        0
    );
}

vec4 hook() {
    float spread = 1.0 / LOCAL;
    float spread_h = spread;
    float spread_l = spread;
    if (MODE == 1) {
        spread_l = 1.0e-3;
    } else if (MODE == 3) {
        spread_l = 1.0e-3;
    }

    vec4 mean_h = vec4(0.0);
    vec4 mean_l = vec4(0.0);
    float weight_sum_h = 0.0;
    float weight_sum_l = 0.0;
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            float weight_h = pow(
                spread_h,
                float(x * x + y * y)
            );
            float weight_l = pow(
                spread_l,
                float(x * x + y * y)
            );
            mean_h += weight_h * sssr_read_low(ivec2(x, y));
            mean_l += weight_l * sssr_read_original(ivec2(x, y));
            weight_sum_h += weight_h;
            weight_sum_l += weight_l;
        }
    }
    mean_h /= weight_sum_h;
    mean_l /= weight_sum_l;

    float variance_h = 0.0;
    float variance_l = 0.0;
    float squared_weight_sum_h = 0.0;
    float squared_weight_sum_l = 0.0;
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            float weight_h = pow(
                spread_h,
                float(x * x + y * y)
            );
            float weight_l = pow(
                spread_l,
                float(x * x + y * y)
            );
            float delta_h = sssr_luma(
                sssr_read_low(ivec2(x, y)).rgb - mean_h.rgb
            );
            float delta_l = sssr_luma(
                sssr_read_original(ivec2(x, y)).rgb - mean_l.rgb
            );
            variance_h += weight_h * delta_h * delta_h;
            variance_l += weight_l * delta_l * delta_l;
            squared_weight_sum_h += weight_h * weight_h;
            squared_weight_sum_l += weight_l * weight_l;
        }
    }
    variance_h /= weight_sum_h
        - squared_weight_sum_h / weight_sum_h;
    variance_l /= weight_sum_l
        - squared_weight_sum_l / weight_sum_l;
    variance_h += mean_h.w + SSSR_NOISE * SSSR_NOISE;
    variance_l += SSSR_NOISE * SSSR_NOISE;

    float ratio = (1.0 + OVSHARP)
        * sqrt(variance_l / variance_h);
    return vec4(mean_l.rgb - ratio * mean_h.rgb, ratio);
}

//!HOOK POSTKERNEL
//!BIND SSSR_HI
//!BIND SSSR_LO
//!BIND SSSR_DIFF
//!BIND PREKERNEL
//!SAVE SSSR_HI
//!DESC [kSSIM_upscale_ms_RT] pass 1 - update
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 0 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);
const float SSSR_PI = 3.14159265358979323846;
const float SSSR_NOISE = 0.5 / 255.0;

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_current() {
    ivec2 pixel = ivec2(floor(SSSR_HI_pos * SSSR_HI_size));
    return SSSR_HI_mul * texelFetch(
        SSSR_HI_raw,
        sssr_clamp_pixel(pixel, ivec2(SSSR_HI_size)),
        0
    );
}

vec4 sssr_read_low(ivec2 pixel) {
    return SSSR_LO_mul * texelFetch(
        SSSR_LO_raw,
        sssr_clamp_pixel(pixel, ivec2(SSSR_LO_size)),
        0
    );
}

vec4 sssr_read_diff(ivec2 pixel) {
    return SSSR_DIFF_mul * texelFetch(
        SSSR_DIFF_raw,
        sssr_clamp_pixel(pixel, ivec2(SSSR_DIFF_size)),
        0
    );
}

vec4 hook() {
    vec4 current = sssr_read_current();
    vec2 low_position = SSSR_HI_pos * PREKERNEL_size - 0.5;
    vec2 low_base_f = floor(low_position + 0.5);
    vec2 subpixel = low_position - low_base_f;
    ivec2 low_base = ivec2(low_base_f);

    vec3 correction = vec3(0.0);
    float weight_sum = 0.0;
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            ivec2 offset = ivec2(x, y);
            ivec2 low_pixel = low_base + offset;
            vec4 low = sssr_read_low(low_pixel);
            vec4 residual = sssr_read_diff(low_pixel);
            float ratio = residual.w;
            vec2 kernel = cos(
                SSSR_PI * (vec2(offset) - subpixel) / 3.0
            );
            float delta_luma = sssr_luma(current.rgb - low.rgb);
            float weight = kernel.x * kernel.y / (
                delta_luma * delta_luma
                + low.w
                + SSSR_NOISE * SSSR_NOISE
            );
            correction += weight * (
                residual.rgb - (1.0 - ratio) * current.rgb
            );
            weight_sum += weight;
        }
    }
    correction /= weight_sum;
    current.rgb += correction;
    return current;
}

//!HOOK POSTKERNEL
//!BIND SSSR_HI
//!BIND PREKERNEL
//!SAVE SSSR_DS_X
//!DESC [kSSIM_upscale_ms_RT] pass 2 - downscale horizontal
//!WIDTH PREKERNEL.w
//!HEIGHT SSSR_HI.h
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 1 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_current(ivec2 pixel) {
    ivec2 source_size = ivec2(SSSR_HI_size);
    pixel = sssr_clamp_pixel(pixel, source_size);
    vec4 color = SSSR_HI_mul *
        texelFetch(SSSR_HI_raw, pixel, 0);
    return vec4(color.rgb, pow(sssr_luma(color.rgb), 2.0));
}

vec4 hook() {
    ivec2 source_size = ivec2(SSSR_HI_size);
    vec2 output_size = vec2(PREKERNEL_size.x, SSSR_HI_size.y);
    float factor = output_size.x / float(source_size.x);
    float taps = 1.0 + factor;
    int low = int(ceil(
        (SSSR_HI_pos.x - 0.5 * taps / output_size.x)
        * float(source_size.x) - 0.5
    ));
    int high = int(floor(
        (SSSR_HI_pos.x + 0.5 * taps / output_size.x)
        * float(source_size.x) - 0.5
    ));
    int source_y = clamp(
        int(floor(SSSR_HI_pos.y * float(source_size.y))),
        0,
        source_size.y - 1
    );

    vec4 average = vec4(0.0);
    float weight_sum = 0.0;
    for (int source_x = low; source_x <= high; ++source_x) {
        float sample_pos = (float(source_x) + 0.5)
            / float(source_size.x);
        float relative = (sample_pos - SSSR_HI_pos.x)
            * output_size.x;
        float weight = clamp(
            0.5 + (0.5 - abs(relative)) / factor,
            0.0,
            1.0
        );
        average += weight * sssr_read_current(
            ivec2(source_x, source_y)
        );
        weight_sum += weight;
    }
    average /= weight_sum;
    average.w -= pow(sssr_luma(average.rgb), 2.0);
    return average;
}

//!HOOK POSTKERNEL
//!BIND SSSR_DS_X
//!BIND PREKERNEL
//!SAVE SSSR_LO
//!DESC [kSSIM_upscale_ms_RT] pass 2 - downscale vertical
//!WIDTH PREKERNEL.w
//!HEIGHT PREKERNEL.h
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 1 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_horizontal(ivec2 pixel) {
    ivec2 source_size = ivec2(SSSR_DS_X_size);
    pixel = sssr_clamp_pixel(pixel, source_size);
    vec4 color = SSSR_DS_X_mul *
        texelFetch(SSSR_DS_X_raw, pixel, 0);
    color.w += pow(sssr_luma(color.rgb), 2.0);
    return color;
}

vec4 hook() {
    ivec2 source_size = ivec2(SSSR_DS_X_size);
    vec2 output_size = vec2(SSSR_DS_X_size.x, PREKERNEL_size.y);
    float factor = output_size.y / float(source_size.y);
    float taps = 1.0 + factor;
    int low = int(ceil(
        (SSSR_DS_X_pos.y - 0.5 * taps / output_size.y)
        * float(source_size.y) - 0.5
    ));
    int high = int(floor(
        (SSSR_DS_X_pos.y + 0.5 * taps / output_size.y)
        * float(source_size.y) - 0.5
    ));
    int source_x = clamp(
        int(floor(SSSR_DS_X_pos.x * float(source_size.x))),
        0,
        source_size.x - 1
    );

    vec4 average = vec4(0.0);
    float weight_sum = 0.0;
    for (int source_y = low; source_y <= high; ++source_y) {
        float sample_pos = (float(source_y) + 0.5)
            / float(source_size.y);
        float relative = (sample_pos - SSSR_DS_X_pos.y)
            * output_size.y;
        float weight = clamp(
            0.5 + (0.5 - abs(relative)) / factor,
            0.0,
            1.0
        );
        average += weight * sssr_read_horizontal(
            ivec2(source_x, source_y)
        );
        weight_sum += weight;
    }
    average /= weight_sum;
    average.w -= pow(sssr_luma(average.rgb), 2.0);
    return average;
}

//!HOOK POSTKERNEL
//!BIND SSSR_LO
//!BIND PREKERNEL
//!SAVE SSSR_DIFF
//!DESC [kSSIM_upscale_ms_RT] pass 2 - variance ratio
//!WIDTH SSSR_LO.w
//!HEIGHT SSSR_LO.h
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 1 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);
const float SSSR_NOISE = 0.01;

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_low(ivec2 offset) {
    ivec2 size = ivec2(SSSR_LO_size);
    ivec2 pixel = ivec2(floor(SSSR_LO_pos * SSSR_LO_size)) + offset;
    return SSSR_LO_mul * texelFetch(
        SSSR_LO_raw,
        sssr_clamp_pixel(pixel, size),
        0
    );
}

vec4 sssr_read_original(ivec2 offset) {
    ivec2 size = ivec2(PREKERNEL_size);
    ivec2 pixel = ivec2(
        floor(PREKERNEL_pos * PREKERNEL_size)
    ) + offset;
    return PREKERNEL_mul * texelFetch(
        PREKERNEL_raw,
        sssr_clamp_pixel(pixel, size),
        0
    );
}

vec4 hook() {
    float spread = 1.0 / LOCAL;
    float spread_h = spread;
    float spread_l = spread;
    if (MODE == 1) {
        spread_l = 1.0e-3;
    } else if (MODE == 3) {
        spread_l = spread;
    }

    vec4 mean_h = vec4(0.0);
    vec4 mean_l = vec4(0.0);
    float weight_sum_h = 0.0;
    float weight_sum_l = 0.0;
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            float weight_h = pow(
                spread_h,
                float(x * x + y * y)
            );
            float weight_l = pow(
                spread_l,
                float(x * x + y * y)
            );
            mean_h += weight_h * sssr_read_low(ivec2(x, y));
            mean_l += weight_l * sssr_read_original(ivec2(x, y));
            weight_sum_h += weight_h;
            weight_sum_l += weight_l;
        }
    }
    mean_h /= weight_sum_h;
    mean_l /= weight_sum_l;

    float variance_h = 0.0;
    float variance_l = 0.0;
    float squared_weight_sum_h = 0.0;
    float squared_weight_sum_l = 0.0;
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            float weight_h = pow(
                spread_h,
                float(x * x + y * y)
            );
            float weight_l = pow(
                spread_l,
                float(x * x + y * y)
            );
            float delta_h = sssr_luma(
                sssr_read_low(ivec2(x, y)).rgb - mean_h.rgb
            );
            float delta_l = sssr_luma(
                sssr_read_original(ivec2(x, y)).rgb - mean_l.rgb
            );
            variance_h += weight_h * delta_h * delta_h;
            variance_l += weight_l * delta_l * delta_l;
            squared_weight_sum_h += weight_h * weight_h;
            squared_weight_sum_l += weight_l * weight_l;
        }
    }
    variance_h /= weight_sum_h
        - squared_weight_sum_h / weight_sum_h;
    variance_l /= weight_sum_l
        - squared_weight_sum_l / weight_sum_l;
    variance_h += mean_h.w + SSSR_NOISE * SSSR_NOISE;
    variance_l += SSSR_NOISE * SSSR_NOISE;

    float ratio = (1.0 + OVSHARP)
        * sqrt(variance_l / variance_h);
    return vec4(mean_l.rgb - ratio * mean_h.rgb, ratio);
}

//!HOOK POSTKERNEL
//!BIND SSSR_HI
//!BIND SSSR_LO
//!BIND SSSR_DIFF
//!BIND PREKERNEL
//!SAVE SSSR_HI
//!DESC [kSSIM_upscale_ms_RT] pass 2 - update
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 1 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);
const float SSSR_PI = 3.14159265358979323846;
const float SSSR_NOISE = 0.5 / 255.0;

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_current() {
    ivec2 pixel = ivec2(floor(SSSR_HI_pos * SSSR_HI_size));
    return SSSR_HI_mul * texelFetch(
        SSSR_HI_raw,
        sssr_clamp_pixel(pixel, ivec2(SSSR_HI_size)),
        0
    );
}

vec4 sssr_read_low(ivec2 pixel) {
    return SSSR_LO_mul * texelFetch(
        SSSR_LO_raw,
        sssr_clamp_pixel(pixel, ivec2(SSSR_LO_size)),
        0
    );
}

vec4 sssr_read_diff(ivec2 pixel) {
    return SSSR_DIFF_mul * texelFetch(
        SSSR_DIFF_raw,
        sssr_clamp_pixel(pixel, ivec2(SSSR_DIFF_size)),
        0
    );
}

vec4 hook() {
    vec4 current = sssr_read_current();
    vec2 low_position = SSSR_HI_pos * PREKERNEL_size - 0.5;
    vec2 low_base_f = floor(low_position + 0.5);
    vec2 subpixel = low_position - low_base_f;
    ivec2 low_base = ivec2(low_base_f);

    vec3 correction = vec3(0.0);
    float weight_sum = 0.0;
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            ivec2 offset = ivec2(x, y);
            ivec2 low_pixel = low_base + offset;
            vec4 low = sssr_read_low(low_pixel);
            vec4 residual = sssr_read_diff(low_pixel);
            float ratio = residual.w;
            vec2 kernel = cos(
                SSSR_PI * (vec2(offset) - subpixel) / 3.0
            );
            float delta_luma = sssr_luma(current.rgb - low.rgb);
            float weight = kernel.x * kernel.y / (
                delta_luma * delta_luma
                + low.w
                + SSSR_NOISE * SSSR_NOISE
            );
            correction += weight * (
                residual.rgb - (1.0 - ratio) * current.rgb
            );
            weight_sum += weight;
        }
    }
    correction /= weight_sum;
    current.rgb += correction;
    return current;
}

//!HOOK POSTKERNEL
//!BIND SSSR_HI
//!BIND PREKERNEL
//!SAVE SSSR_DS_X
//!DESC [kSSIM_upscale_ms_RT] pass 3 - downscale horizontal
//!WIDTH PREKERNEL.w
//!HEIGHT SSSR_HI.h
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 2 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_current(ivec2 pixel) {
    ivec2 source_size = ivec2(SSSR_HI_size);
    pixel = sssr_clamp_pixel(pixel, source_size);
    vec4 color = SSSR_HI_mul *
        texelFetch(SSSR_HI_raw, pixel, 0);
    return vec4(color.rgb, pow(sssr_luma(color.rgb), 2.0));
}

vec4 hook() {
    ivec2 source_size = ivec2(SSSR_HI_size);
    vec2 output_size = vec2(PREKERNEL_size.x, SSSR_HI_size.y);
    float factor = output_size.x / float(source_size.x);
    float taps = 1.0 + factor;
    int low = int(ceil(
        (SSSR_HI_pos.x - 0.5 * taps / output_size.x)
        * float(source_size.x) - 0.5
    ));
    int high = int(floor(
        (SSSR_HI_pos.x + 0.5 * taps / output_size.x)
        * float(source_size.x) - 0.5
    ));
    int source_y = clamp(
        int(floor(SSSR_HI_pos.y * float(source_size.y))),
        0,
        source_size.y - 1
    );

    vec4 average = vec4(0.0);
    float weight_sum = 0.0;
    for (int source_x = low; source_x <= high; ++source_x) {
        float sample_pos = (float(source_x) + 0.5)
            / float(source_size.x);
        float relative = (sample_pos - SSSR_HI_pos.x)
            * output_size.x;
        float weight = clamp(
            0.5 + (0.5 - abs(relative)) / factor,
            0.0,
            1.0
        );
        average += weight * sssr_read_current(
            ivec2(source_x, source_y)
        );
        weight_sum += weight;
    }
    average /= weight_sum;
    average.w -= pow(sssr_luma(average.rgb), 2.0);
    return average;
}

//!HOOK POSTKERNEL
//!BIND SSSR_DS_X
//!BIND PREKERNEL
//!SAVE SSSR_LO
//!DESC [kSSIM_upscale_ms_RT] pass 3 - downscale vertical
//!WIDTH PREKERNEL.w
//!HEIGHT PREKERNEL.h
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 2 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_horizontal(ivec2 pixel) {
    ivec2 source_size = ivec2(SSSR_DS_X_size);
    pixel = sssr_clamp_pixel(pixel, source_size);
    vec4 color = SSSR_DS_X_mul *
        texelFetch(SSSR_DS_X_raw, pixel, 0);
    color.w += pow(sssr_luma(color.rgb), 2.0);
    return color;
}

vec4 hook() {
    ivec2 source_size = ivec2(SSSR_DS_X_size);
    vec2 output_size = vec2(SSSR_DS_X_size.x, PREKERNEL_size.y);
    float factor = output_size.y / float(source_size.y);
    float taps = 1.0 + factor;
    int low = int(ceil(
        (SSSR_DS_X_pos.y - 0.5 * taps / output_size.y)
        * float(source_size.y) - 0.5
    ));
    int high = int(floor(
        (SSSR_DS_X_pos.y + 0.5 * taps / output_size.y)
        * float(source_size.y) - 0.5
    ));
    int source_x = clamp(
        int(floor(SSSR_DS_X_pos.x * float(source_size.x))),
        0,
        source_size.x - 1
    );

    vec4 average = vec4(0.0);
    float weight_sum = 0.0;
    for (int source_y = low; source_y <= high; ++source_y) {
        float sample_pos = (float(source_y) + 0.5)
            / float(source_size.y);
        float relative = (sample_pos - SSSR_DS_X_pos.y)
            * output_size.y;
        float weight = clamp(
            0.5 + (0.5 - abs(relative)) / factor,
            0.0,
            1.0
        );
        average += weight * sssr_read_horizontal(
            ivec2(source_x, source_y)
        );
        weight_sum += weight;
    }
    average /= weight_sum;
    average.w -= pow(sssr_luma(average.rgb), 2.0);
    return average;
}

//!HOOK POSTKERNEL
//!BIND SSSR_LO
//!BIND PREKERNEL
//!SAVE SSSR_DIFF
//!DESC [kSSIM_upscale_ms_RT] pass 3 - variance ratio
//!WIDTH SSSR_LO.w
//!HEIGHT SSSR_LO.h
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 2 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);
const float SSSR_NOISE = 0.01;

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_low(ivec2 offset) {
    ivec2 size = ivec2(SSSR_LO_size);
    ivec2 pixel = ivec2(floor(SSSR_LO_pos * SSSR_LO_size)) + offset;
    return SSSR_LO_mul * texelFetch(
        SSSR_LO_raw,
        sssr_clamp_pixel(pixel, size),
        0
    );
}

vec4 sssr_read_original(ivec2 offset) {
    ivec2 size = ivec2(PREKERNEL_size);
    ivec2 pixel = ivec2(
        floor(PREKERNEL_pos * PREKERNEL_size)
    ) + offset;
    return PREKERNEL_mul * texelFetch(
        PREKERNEL_raw,
        sssr_clamp_pixel(pixel, size),
        0
    );
}

vec4 hook() {
    float spread = 1.0 / LOCAL;
    float spread_h = spread;
    float spread_l = spread;
    if (MODE == 1) {
        spread_l = 1.0e-3;
    } else if (MODE == 3) {
        spread_l = spread;
    }

    vec4 mean_h = vec4(0.0);
    vec4 mean_l = vec4(0.0);
    float weight_sum_h = 0.0;
    float weight_sum_l = 0.0;
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            float weight_h = pow(
                spread_h,
                float(x * x + y * y)
            );
            float weight_l = pow(
                spread_l,
                float(x * x + y * y)
            );
            mean_h += weight_h * sssr_read_low(ivec2(x, y));
            mean_l += weight_l * sssr_read_original(ivec2(x, y));
            weight_sum_h += weight_h;
            weight_sum_l += weight_l;
        }
    }
    mean_h /= weight_sum_h;
    mean_l /= weight_sum_l;

    float variance_h = 0.0;
    float variance_l = 0.0;
    float squared_weight_sum_h = 0.0;
    float squared_weight_sum_l = 0.0;
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            float weight_h = pow(
                spread_h,
                float(x * x + y * y)
            );
            float weight_l = pow(
                spread_l,
                float(x * x + y * y)
            );
            float delta_h = sssr_luma(
                sssr_read_low(ivec2(x, y)).rgb - mean_h.rgb
            );
            float delta_l = sssr_luma(
                sssr_read_original(ivec2(x, y)).rgb - mean_l.rgb
            );
            variance_h += weight_h * delta_h * delta_h;
            variance_l += weight_l * delta_l * delta_l;
            squared_weight_sum_h += weight_h * weight_h;
            squared_weight_sum_l += weight_l * weight_l;
        }
    }
    variance_h /= weight_sum_h
        - squared_weight_sum_h / weight_sum_h;
    variance_l /= weight_sum_l
        - squared_weight_sum_l / weight_sum_l;
    variance_h += mean_h.w + SSSR_NOISE * SSSR_NOISE;
    variance_l += SSSR_NOISE * SSSR_NOISE;

    float ratio = (1.0 + OVSHARP)
        * sqrt(variance_l / variance_h);
    return vec4(mean_l.rgb - ratio * mean_h.rgb, ratio);
}

//!HOOK POSTKERNEL
//!BIND SSSR_HI
//!BIND SSSR_LO
//!BIND SSSR_DIFF
//!BIND PREKERNEL
//!SAVE SSSR_HI
//!DESC [kSSIM_upscale_ms_RT] pass 3 - update
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 2 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);
const float SSSR_PI = 3.14159265358979323846;
const float SSSR_NOISE = 0.5 / 255.0;

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_current() {
    ivec2 pixel = ivec2(floor(SSSR_HI_pos * SSSR_HI_size));
    return SSSR_HI_mul * texelFetch(
        SSSR_HI_raw,
        sssr_clamp_pixel(pixel, ivec2(SSSR_HI_size)),
        0
    );
}

vec4 sssr_read_low(ivec2 pixel) {
    return SSSR_LO_mul * texelFetch(
        SSSR_LO_raw,
        sssr_clamp_pixel(pixel, ivec2(SSSR_LO_size)),
        0
    );
}

vec4 sssr_read_diff(ivec2 pixel) {
    return SSSR_DIFF_mul * texelFetch(
        SSSR_DIFF_raw,
        sssr_clamp_pixel(pixel, ivec2(SSSR_DIFF_size)),
        0
    );
}

vec4 hook() {
    vec4 current = sssr_read_current();
    vec2 low_position = SSSR_HI_pos * PREKERNEL_size - 0.5;
    vec2 low_base_f = floor(low_position + 0.5);
    vec2 subpixel = low_position - low_base_f;
    ivec2 low_base = ivec2(low_base_f);

    vec3 correction = vec3(0.0);
    float weight_sum = 0.0;
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            ivec2 offset = ivec2(x, y);
            ivec2 low_pixel = low_base + offset;
            vec4 low = sssr_read_low(low_pixel);
            vec4 residual = sssr_read_diff(low_pixel);
            float ratio = residual.w;
            vec2 kernel = cos(
                SSSR_PI * (vec2(offset) - subpixel) / 3.0
            );
            float delta_luma = sssr_luma(current.rgb - low.rgb);
            float weight = kernel.x * kernel.y / (
                delta_luma * delta_luma
                + low.w
                + SSSR_NOISE * SSSR_NOISE
            );
            correction += weight * (
                residual.rgb - (1.0 - ratio) * current.rgb
            );
            weight_sum += weight;
        }
    }
    correction /= weight_sum;
    current.rgb += correction;
    return current;
}

//!HOOK POSTKERNEL
//!BIND SSSR_HI
//!BIND PREKERNEL
//!SAVE SSSR_DS_X
//!DESC [kSSIM_upscale_ms_RT] pass 4 - downscale horizontal
//!WIDTH PREKERNEL.w
//!HEIGHT SSSR_HI.h
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 3 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_current(ivec2 pixel) {
    ivec2 source_size = ivec2(SSSR_HI_size);
    pixel = sssr_clamp_pixel(pixel, source_size);
    vec4 color = SSSR_HI_mul *
        texelFetch(SSSR_HI_raw, pixel, 0);
    return vec4(color.rgb, pow(sssr_luma(color.rgb), 2.0));
}

vec4 hook() {
    ivec2 source_size = ivec2(SSSR_HI_size);
    vec2 output_size = vec2(PREKERNEL_size.x, SSSR_HI_size.y);
    float factor = output_size.x / float(source_size.x);
    float taps = 1.0 + factor;
    int low = int(ceil(
        (SSSR_HI_pos.x - 0.5 * taps / output_size.x)
        * float(source_size.x) - 0.5
    ));
    int high = int(floor(
        (SSSR_HI_pos.x + 0.5 * taps / output_size.x)
        * float(source_size.x) - 0.5
    ));
    int source_y = clamp(
        int(floor(SSSR_HI_pos.y * float(source_size.y))),
        0,
        source_size.y - 1
    );

    vec4 average = vec4(0.0);
    float weight_sum = 0.0;
    for (int source_x = low; source_x <= high; ++source_x) {
        float sample_pos = (float(source_x) + 0.5)
            / float(source_size.x);
        float relative = (sample_pos - SSSR_HI_pos.x)
            * output_size.x;
        float weight = clamp(
            0.5 + (0.5 - abs(relative)) / factor,
            0.0,
            1.0
        );
        average += weight * sssr_read_current(
            ivec2(source_x, source_y)
        );
        weight_sum += weight;
    }
    average /= weight_sum;
    average.w -= pow(sssr_luma(average.rgb), 2.0);
    return average;
}

//!HOOK POSTKERNEL
//!BIND SSSR_DS_X
//!BIND PREKERNEL
//!SAVE SSSR_LO
//!DESC [kSSIM_upscale_ms_RT] pass 4 - downscale vertical
//!WIDTH PREKERNEL.w
//!HEIGHT PREKERNEL.h
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 3 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_horizontal(ivec2 pixel) {
    ivec2 source_size = ivec2(SSSR_DS_X_size);
    pixel = sssr_clamp_pixel(pixel, source_size);
    vec4 color = SSSR_DS_X_mul *
        texelFetch(SSSR_DS_X_raw, pixel, 0);
    color.w += pow(sssr_luma(color.rgb), 2.0);
    return color;
}

vec4 hook() {
    ivec2 source_size = ivec2(SSSR_DS_X_size);
    vec2 output_size = vec2(SSSR_DS_X_size.x, PREKERNEL_size.y);
    float factor = output_size.y / float(source_size.y);
    float taps = 1.0 + factor;
    int low = int(ceil(
        (SSSR_DS_X_pos.y - 0.5 * taps / output_size.y)
        * float(source_size.y) - 0.5
    ));
    int high = int(floor(
        (SSSR_DS_X_pos.y + 0.5 * taps / output_size.y)
        * float(source_size.y) - 0.5
    ));
    int source_x = clamp(
        int(floor(SSSR_DS_X_pos.x * float(source_size.x))),
        0,
        source_size.x - 1
    );

    vec4 average = vec4(0.0);
    float weight_sum = 0.0;
    for (int source_y = low; source_y <= high; ++source_y) {
        float sample_pos = (float(source_y) + 0.5)
            / float(source_size.y);
        float relative = (sample_pos - SSSR_DS_X_pos.y)
            * output_size.y;
        float weight = clamp(
            0.5 + (0.5 - abs(relative)) / factor,
            0.0,
            1.0
        );
        average += weight * sssr_read_horizontal(
            ivec2(source_x, source_y)
        );
        weight_sum += weight;
    }
    average /= weight_sum;
    average.w -= pow(sssr_luma(average.rgb), 2.0);
    return average;
}

//!HOOK POSTKERNEL
//!BIND SSSR_LO
//!BIND PREKERNEL
//!SAVE SSSR_DIFF
//!DESC [kSSIM_upscale_ms_RT] pass 4 - variance ratio
//!WIDTH SSSR_LO.w
//!HEIGHT SSSR_LO.h
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 3 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);
const float SSSR_NOISE = 0.01;

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_low(ivec2 offset) {
    ivec2 size = ivec2(SSSR_LO_size);
    ivec2 pixel = ivec2(floor(SSSR_LO_pos * SSSR_LO_size)) + offset;
    return SSSR_LO_mul * texelFetch(
        SSSR_LO_raw,
        sssr_clamp_pixel(pixel, size),
        0
    );
}

vec4 sssr_read_original(ivec2 offset) {
    ivec2 size = ivec2(PREKERNEL_size);
    ivec2 pixel = ivec2(
        floor(PREKERNEL_pos * PREKERNEL_size)
    ) + offset;
    return PREKERNEL_mul * texelFetch(
        PREKERNEL_raw,
        sssr_clamp_pixel(pixel, size),
        0
    );
}

vec4 hook() {
    float spread = 1.0 / LOCAL;
    float spread_h = spread;
    float spread_l = spread;
    if (MODE == 1) {
        spread_l = 1.0e-3;
    } else if (MODE == 3) {
        spread_l = spread;
    }

    vec4 mean_h = vec4(0.0);
    vec4 mean_l = vec4(0.0);
    float weight_sum_h = 0.0;
    float weight_sum_l = 0.0;
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            float weight_h = pow(
                spread_h,
                float(x * x + y * y)
            );
            float weight_l = pow(
                spread_l,
                float(x * x + y * y)
            );
            mean_h += weight_h * sssr_read_low(ivec2(x, y));
            mean_l += weight_l * sssr_read_original(ivec2(x, y));
            weight_sum_h += weight_h;
            weight_sum_l += weight_l;
        }
    }
    mean_h /= weight_sum_h;
    mean_l /= weight_sum_l;

    float variance_h = 0.0;
    float variance_l = 0.0;
    float squared_weight_sum_h = 0.0;
    float squared_weight_sum_l = 0.0;
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            float weight_h = pow(
                spread_h,
                float(x * x + y * y)
            );
            float weight_l = pow(
                spread_l,
                float(x * x + y * y)
            );
            float delta_h = sssr_luma(
                sssr_read_low(ivec2(x, y)).rgb - mean_h.rgb
            );
            float delta_l = sssr_luma(
                sssr_read_original(ivec2(x, y)).rgb - mean_l.rgb
            );
            variance_h += weight_h * delta_h * delta_h;
            variance_l += weight_l * delta_l * delta_l;
            squared_weight_sum_h += weight_h * weight_h;
            squared_weight_sum_l += weight_l * weight_l;
        }
    }
    variance_h /= weight_sum_h
        - squared_weight_sum_h / weight_sum_h;
    variance_l /= weight_sum_l
        - squared_weight_sum_l / weight_sum_l;
    variance_h += mean_h.w + SSSR_NOISE * SSSR_NOISE;
    variance_l += SSSR_NOISE * SSSR_NOISE;

    float ratio = (1.0 + OVSHARP)
        * sqrt(variance_l / variance_h);
    return vec4(mean_l.rgb - ratio * mean_h.rgb, ratio);
}

//!HOOK POSTKERNEL
//!BIND SSSR_HI
//!BIND SSSR_LO
//!BIND SSSR_DIFF
//!BIND PREKERNEL
//!SAVE SSSR_HI
//!DESC [kSSIM_upscale_ms_RT] pass 4 - update
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 3 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);
const float SSSR_PI = 3.14159265358979323846;
const float SSSR_NOISE = 0.5 / 255.0;

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_current() {
    ivec2 pixel = ivec2(floor(SSSR_HI_pos * SSSR_HI_size));
    return SSSR_HI_mul * texelFetch(
        SSSR_HI_raw,
        sssr_clamp_pixel(pixel, ivec2(SSSR_HI_size)),
        0
    );
}

vec4 sssr_read_low(ivec2 pixel) {
    return SSSR_LO_mul * texelFetch(
        SSSR_LO_raw,
        sssr_clamp_pixel(pixel, ivec2(SSSR_LO_size)),
        0
    );
}

vec4 sssr_read_diff(ivec2 pixel) {
    return SSSR_DIFF_mul * texelFetch(
        SSSR_DIFF_raw,
        sssr_clamp_pixel(pixel, ivec2(SSSR_DIFF_size)),
        0
    );
}

vec4 hook() {
    vec4 current = sssr_read_current();
    vec2 low_position = SSSR_HI_pos * PREKERNEL_size - 0.5;
    vec2 low_base_f = floor(low_position + 0.5);
    vec2 subpixel = low_position - low_base_f;
    ivec2 low_base = ivec2(low_base_f);

    vec3 correction = vec3(0.0);
    float weight_sum = 0.0;
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            ivec2 offset = ivec2(x, y);
            ivec2 low_pixel = low_base + offset;
            vec4 low = sssr_read_low(low_pixel);
            vec4 residual = sssr_read_diff(low_pixel);
            float ratio = residual.w;
            vec2 kernel = cos(
                SSSR_PI * (vec2(offset) - subpixel) / 3.0
            );
            float delta_luma = sssr_luma(current.rgb - low.rgb);
            float weight = kernel.x * kernel.y / (
                delta_luma * delta_luma
                + low.w
                + SSSR_NOISE * SSSR_NOISE
            );
            correction += weight * (
                residual.rgb - (1.0 - ratio) * current.rgb
            );
            weight_sum += weight;
        }
    }
    correction /= weight_sum;
    current.rgb += correction;
    return current;
}

//!HOOK POSTKERNEL
//!BIND SSSR_HI
//!BIND PREKERNEL
//!SAVE SSSR_DS_X
//!DESC [kSSIM_upscale_ms_RT] pass 5 - downscale horizontal
//!WIDTH PREKERNEL.w
//!HEIGHT SSSR_HI.h
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 4 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_current(ivec2 pixel) {
    ivec2 source_size = ivec2(SSSR_HI_size);
    pixel = sssr_clamp_pixel(pixel, source_size);
    vec4 color = SSSR_HI_mul *
        texelFetch(SSSR_HI_raw, pixel, 0);
    return vec4(color.rgb, pow(sssr_luma(color.rgb), 2.0));
}

vec4 hook() {
    ivec2 source_size = ivec2(SSSR_HI_size);
    vec2 output_size = vec2(PREKERNEL_size.x, SSSR_HI_size.y);
    float factor = output_size.x / float(source_size.x);
    float taps = 1.0 + factor;
    int low = int(ceil(
        (SSSR_HI_pos.x - 0.5 * taps / output_size.x)
        * float(source_size.x) - 0.5
    ));
    int high = int(floor(
        (SSSR_HI_pos.x + 0.5 * taps / output_size.x)
        * float(source_size.x) - 0.5
    ));
    int source_y = clamp(
        int(floor(SSSR_HI_pos.y * float(source_size.y))),
        0,
        source_size.y - 1
    );

    vec4 average = vec4(0.0);
    float weight_sum = 0.0;
    for (int source_x = low; source_x <= high; ++source_x) {
        float sample_pos = (float(source_x) + 0.5)
            / float(source_size.x);
        float relative = (sample_pos - SSSR_HI_pos.x)
            * output_size.x;
        float weight = clamp(
            0.5 + (0.5 - abs(relative)) / factor,
            0.0,
            1.0
        );
        average += weight * sssr_read_current(
            ivec2(source_x, source_y)
        );
        weight_sum += weight;
    }
    average /= weight_sum;
    average.w -= pow(sssr_luma(average.rgb), 2.0);
    return average;
}

//!HOOK POSTKERNEL
//!BIND SSSR_DS_X
//!BIND PREKERNEL
//!SAVE SSSR_LO
//!DESC [kSSIM_upscale_ms_RT] pass 5 - downscale vertical
//!WIDTH PREKERNEL.w
//!HEIGHT PREKERNEL.h
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 4 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_horizontal(ivec2 pixel) {
    ivec2 source_size = ivec2(SSSR_DS_X_size);
    pixel = sssr_clamp_pixel(pixel, source_size);
    vec4 color = SSSR_DS_X_mul *
        texelFetch(SSSR_DS_X_raw, pixel, 0);
    color.w += pow(sssr_luma(color.rgb), 2.0);
    return color;
}

vec4 hook() {
    ivec2 source_size = ivec2(SSSR_DS_X_size);
    vec2 output_size = vec2(SSSR_DS_X_size.x, PREKERNEL_size.y);
    float factor = output_size.y / float(source_size.y);
    float taps = 1.0 + factor;
    int low = int(ceil(
        (SSSR_DS_X_pos.y - 0.5 * taps / output_size.y)
        * float(source_size.y) - 0.5
    ));
    int high = int(floor(
        (SSSR_DS_X_pos.y + 0.5 * taps / output_size.y)
        * float(source_size.y) - 0.5
    ));
    int source_x = clamp(
        int(floor(SSSR_DS_X_pos.x * float(source_size.x))),
        0,
        source_size.x - 1
    );

    vec4 average = vec4(0.0);
    float weight_sum = 0.0;
    for (int source_y = low; source_y <= high; ++source_y) {
        float sample_pos = (float(source_y) + 0.5)
            / float(source_size.y);
        float relative = (sample_pos - SSSR_DS_X_pos.y)
            * output_size.y;
        float weight = clamp(
            0.5 + (0.5 - abs(relative)) / factor,
            0.0,
            1.0
        );
        average += weight * sssr_read_horizontal(
            ivec2(source_x, source_y)
        );
        weight_sum += weight;
    }
    average /= weight_sum;
    average.w -= pow(sssr_luma(average.rgb), 2.0);
    return average;
}

//!HOOK POSTKERNEL
//!BIND SSSR_LO
//!BIND PREKERNEL
//!SAVE SSSR_DIFF
//!DESC [kSSIM_upscale_ms_RT] pass 5 - variance ratio
//!WIDTH SSSR_LO.w
//!HEIGHT SSSR_LO.h
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 4 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);
const float SSSR_NOISE = 0.01;

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_low(ivec2 offset) {
    ivec2 size = ivec2(SSSR_LO_size);
    ivec2 pixel = ivec2(floor(SSSR_LO_pos * SSSR_LO_size)) + offset;
    return SSSR_LO_mul * texelFetch(
        SSSR_LO_raw,
        sssr_clamp_pixel(pixel, size),
        0
    );
}

vec4 sssr_read_original(ivec2 offset) {
    ivec2 size = ivec2(PREKERNEL_size);
    ivec2 pixel = ivec2(
        floor(PREKERNEL_pos * PREKERNEL_size)
    ) + offset;
    return PREKERNEL_mul * texelFetch(
        PREKERNEL_raw,
        sssr_clamp_pixel(pixel, size),
        0
    );
}

vec4 hook() {
    float spread = 1.0 / LOCAL;
    float spread_h = spread;
    float spread_l = spread;
    if (MODE == 1) {
        spread_l = 1.0e-3;
    } else if (MODE == 3) {
        spread_l = spread;
    }

    vec4 mean_h = vec4(0.0);
    vec4 mean_l = vec4(0.0);
    float weight_sum_h = 0.0;
    float weight_sum_l = 0.0;
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            float weight_h = pow(
                spread_h,
                float(x * x + y * y)
            );
            float weight_l = pow(
                spread_l,
                float(x * x + y * y)
            );
            mean_h += weight_h * sssr_read_low(ivec2(x, y));
            mean_l += weight_l * sssr_read_original(ivec2(x, y));
            weight_sum_h += weight_h;
            weight_sum_l += weight_l;
        }
    }
    mean_h /= weight_sum_h;
    mean_l /= weight_sum_l;

    float variance_h = 0.0;
    float variance_l = 0.0;
    float squared_weight_sum_h = 0.0;
    float squared_weight_sum_l = 0.0;
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            float weight_h = pow(
                spread_h,
                float(x * x + y * y)
            );
            float weight_l = pow(
                spread_l,
                float(x * x + y * y)
            );
            float delta_h = sssr_luma(
                sssr_read_low(ivec2(x, y)).rgb - mean_h.rgb
            );
            float delta_l = sssr_luma(
                sssr_read_original(ivec2(x, y)).rgb - mean_l.rgb
            );
            variance_h += weight_h * delta_h * delta_h;
            variance_l += weight_l * delta_l * delta_l;
            squared_weight_sum_h += weight_h * weight_h;
            squared_weight_sum_l += weight_l * weight_l;
        }
    }
    variance_h /= weight_sum_h
        - squared_weight_sum_h / weight_sum_h;
    variance_l /= weight_sum_l
        - squared_weight_sum_l / weight_sum_l;
    variance_h += mean_h.w + SSSR_NOISE * SSSR_NOISE;
    variance_l += SSSR_NOISE * SSSR_NOISE;

    float ratio = (1.0 + OVSHARP)
        * sqrt(variance_l / variance_h);
    return vec4(mean_l.rgb - ratio * mean_h.rgb, ratio);
}

//!HOOK POSTKERNEL
//!BIND SSSR_HI
//!BIND SSSR_LO
//!BIND SSSR_DIFF
//!BIND PREKERNEL
//!SAVE SSSR_HI
//!DESC [kSSIM_upscale_ms_RT] pass 5 - update
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 4 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);
const float SSSR_PI = 3.14159265358979323846;
const float SSSR_NOISE = 0.5 / 255.0;

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_current() {
    ivec2 pixel = ivec2(floor(SSSR_HI_pos * SSSR_HI_size));
    return SSSR_HI_mul * texelFetch(
        SSSR_HI_raw,
        sssr_clamp_pixel(pixel, ivec2(SSSR_HI_size)),
        0
    );
}

vec4 sssr_read_low(ivec2 pixel) {
    return SSSR_LO_mul * texelFetch(
        SSSR_LO_raw,
        sssr_clamp_pixel(pixel, ivec2(SSSR_LO_size)),
        0
    );
}

vec4 sssr_read_diff(ivec2 pixel) {
    return SSSR_DIFF_mul * texelFetch(
        SSSR_DIFF_raw,
        sssr_clamp_pixel(pixel, ivec2(SSSR_DIFF_size)),
        0
    );
}

vec4 hook() {
    vec4 current = sssr_read_current();
    vec2 low_position = SSSR_HI_pos * PREKERNEL_size - 0.5;
    vec2 low_base_f = floor(low_position + 0.5);
    vec2 subpixel = low_position - low_base_f;
    ivec2 low_base = ivec2(low_base_f);

    vec3 correction = vec3(0.0);
    float weight_sum = 0.0;
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            ivec2 offset = ivec2(x, y);
            ivec2 low_pixel = low_base + offset;
            vec4 low = sssr_read_low(low_pixel);
            vec4 residual = sssr_read_diff(low_pixel);
            float ratio = residual.w;
            vec2 kernel = cos(
                SSSR_PI * (vec2(offset) - subpixel) / 3.0
            );
            float delta_luma = sssr_luma(current.rgb - low.rgb);
            float weight = kernel.x * kernel.y / (
                delta_luma * delta_luma
                + low.w
                + SSSR_NOISE * SSSR_NOISE
            );
            correction += weight * (
                residual.rgb - (1.0 - ratio) * current.rgb
            );
            weight_sum += weight;
        }
    }
    correction /= weight_sum;
    current.rgb += correction;
    return current;
}

//!HOOK POSTKERNEL
//!BIND SSSR_HI
//!BIND PREKERNEL
//!SAVE SSSR_DS_X
//!DESC [kSSIM_upscale_ms_RT] pass 6 - downscale horizontal
//!WIDTH PREKERNEL.w
//!HEIGHT SSSR_HI.h
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 5 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_current(ivec2 pixel) {
    ivec2 source_size = ivec2(SSSR_HI_size);
    pixel = sssr_clamp_pixel(pixel, source_size);
    vec4 color = SSSR_HI_mul *
        texelFetch(SSSR_HI_raw, pixel, 0);
    return vec4(color.rgb, pow(sssr_luma(color.rgb), 2.0));
}

vec4 hook() {
    ivec2 source_size = ivec2(SSSR_HI_size);
    vec2 output_size = vec2(PREKERNEL_size.x, SSSR_HI_size.y);
    float factor = output_size.x / float(source_size.x);
    float taps = 1.0 + factor;
    int low = int(ceil(
        (SSSR_HI_pos.x - 0.5 * taps / output_size.x)
        * float(source_size.x) - 0.5
    ));
    int high = int(floor(
        (SSSR_HI_pos.x + 0.5 * taps / output_size.x)
        * float(source_size.x) - 0.5
    ));
    int source_y = clamp(
        int(floor(SSSR_HI_pos.y * float(source_size.y))),
        0,
        source_size.y - 1
    );

    vec4 average = vec4(0.0);
    float weight_sum = 0.0;
    for (int source_x = low; source_x <= high; ++source_x) {
        float sample_pos = (float(source_x) + 0.5)
            / float(source_size.x);
        float relative = (sample_pos - SSSR_HI_pos.x)
            * output_size.x;
        float weight = clamp(
            0.5 + (0.5 - abs(relative)) / factor,
            0.0,
            1.0
        );
        average += weight * sssr_read_current(
            ivec2(source_x, source_y)
        );
        weight_sum += weight;
    }
    average /= weight_sum;
    average.w -= pow(sssr_luma(average.rgb), 2.0);
    return average;
}

//!HOOK POSTKERNEL
//!BIND SSSR_DS_X
//!BIND PREKERNEL
//!SAVE SSSR_LO
//!DESC [kSSIM_upscale_ms_RT] pass 6 - downscale vertical
//!WIDTH PREKERNEL.w
//!HEIGHT PREKERNEL.h
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 5 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_horizontal(ivec2 pixel) {
    ivec2 source_size = ivec2(SSSR_DS_X_size);
    pixel = sssr_clamp_pixel(pixel, source_size);
    vec4 color = SSSR_DS_X_mul *
        texelFetch(SSSR_DS_X_raw, pixel, 0);
    color.w += pow(sssr_luma(color.rgb), 2.0);
    return color;
}

vec4 hook() {
    ivec2 source_size = ivec2(SSSR_DS_X_size);
    vec2 output_size = vec2(SSSR_DS_X_size.x, PREKERNEL_size.y);
    float factor = output_size.y / float(source_size.y);
    float taps = 1.0 + factor;
    int low = int(ceil(
        (SSSR_DS_X_pos.y - 0.5 * taps / output_size.y)
        * float(source_size.y) - 0.5
    ));
    int high = int(floor(
        (SSSR_DS_X_pos.y + 0.5 * taps / output_size.y)
        * float(source_size.y) - 0.5
    ));
    int source_x = clamp(
        int(floor(SSSR_DS_X_pos.x * float(source_size.x))),
        0,
        source_size.x - 1
    );

    vec4 average = vec4(0.0);
    float weight_sum = 0.0;
    for (int source_y = low; source_y <= high; ++source_y) {
        float sample_pos = (float(source_y) + 0.5)
            / float(source_size.y);
        float relative = (sample_pos - SSSR_DS_X_pos.y)
            * output_size.y;
        float weight = clamp(
            0.5 + (0.5 - abs(relative)) / factor,
            0.0,
            1.0
        );
        average += weight * sssr_read_horizontal(
            ivec2(source_x, source_y)
        );
        weight_sum += weight;
    }
    average /= weight_sum;
    average.w -= pow(sssr_luma(average.rgb), 2.0);
    return average;
}

//!HOOK POSTKERNEL
//!BIND SSSR_LO
//!BIND PREKERNEL
//!SAVE SSSR_DIFF
//!DESC [kSSIM_upscale_ms_RT] pass 6 - variance ratio
//!WIDTH SSSR_LO.w
//!HEIGHT SSSR_LO.h
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 5 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);
const float SSSR_NOISE = 0.01;

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_low(ivec2 offset) {
    ivec2 size = ivec2(SSSR_LO_size);
    ivec2 pixel = ivec2(floor(SSSR_LO_pos * SSSR_LO_size)) + offset;
    return SSSR_LO_mul * texelFetch(
        SSSR_LO_raw,
        sssr_clamp_pixel(pixel, size),
        0
    );
}

vec4 sssr_read_original(ivec2 offset) {
    ivec2 size = ivec2(PREKERNEL_size);
    ivec2 pixel = ivec2(
        floor(PREKERNEL_pos * PREKERNEL_size)
    ) + offset;
    return PREKERNEL_mul * texelFetch(
        PREKERNEL_raw,
        sssr_clamp_pixel(pixel, size),
        0
    );
}

vec4 hook() {
    float spread = 1.0 / LOCAL;
    float spread_h = spread;
    float spread_l = spread;
    if (MODE == 1) {
        spread_l = 1.0e-3;
    } else if (MODE == 3) {
        spread_l = spread;
    }

    vec4 mean_h = vec4(0.0);
    vec4 mean_l = vec4(0.0);
    float weight_sum_h = 0.0;
    float weight_sum_l = 0.0;
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            float weight_h = pow(
                spread_h,
                float(x * x + y * y)
            );
            float weight_l = pow(
                spread_l,
                float(x * x + y * y)
            );
            mean_h += weight_h * sssr_read_low(ivec2(x, y));
            mean_l += weight_l * sssr_read_original(ivec2(x, y));
            weight_sum_h += weight_h;
            weight_sum_l += weight_l;
        }
    }
    mean_h /= weight_sum_h;
    mean_l /= weight_sum_l;

    float variance_h = 0.0;
    float variance_l = 0.0;
    float squared_weight_sum_h = 0.0;
    float squared_weight_sum_l = 0.0;
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            float weight_h = pow(
                spread_h,
                float(x * x + y * y)
            );
            float weight_l = pow(
                spread_l,
                float(x * x + y * y)
            );
            float delta_h = sssr_luma(
                sssr_read_low(ivec2(x, y)).rgb - mean_h.rgb
            );
            float delta_l = sssr_luma(
                sssr_read_original(ivec2(x, y)).rgb - mean_l.rgb
            );
            variance_h += weight_h * delta_h * delta_h;
            variance_l += weight_l * delta_l * delta_l;
            squared_weight_sum_h += weight_h * weight_h;
            squared_weight_sum_l += weight_l * weight_l;
        }
    }
    variance_h /= weight_sum_h
        - squared_weight_sum_h / weight_sum_h;
    variance_l /= weight_sum_l
        - squared_weight_sum_l / weight_sum_l;
    variance_h += mean_h.w + SSSR_NOISE * SSSR_NOISE;
    variance_l += SSSR_NOISE * SSSR_NOISE;

    float ratio = (1.0 + OVSHARP)
        * sqrt(variance_l / variance_h);
    return vec4(mean_l.rgb - ratio * mean_h.rgb, ratio);
}

//!HOOK POSTKERNEL
//!BIND SSSR_HI
//!BIND SSSR_LO
//!BIND SSSR_DIFF
//!BIND PREKERNEL
//!SAVE SSSR_HI
//!DESC [kSSIM_upscale_ms_RT] pass 6 - update
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 5 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);
const float SSSR_PI = 3.14159265358979323846;
const float SSSR_NOISE = 0.5 / 255.0;

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_current() {
    ivec2 pixel = ivec2(floor(SSSR_HI_pos * SSSR_HI_size));
    return SSSR_HI_mul * texelFetch(
        SSSR_HI_raw,
        sssr_clamp_pixel(pixel, ivec2(SSSR_HI_size)),
        0
    );
}

vec4 sssr_read_low(ivec2 pixel) {
    return SSSR_LO_mul * texelFetch(
        SSSR_LO_raw,
        sssr_clamp_pixel(pixel, ivec2(SSSR_LO_size)),
        0
    );
}

vec4 sssr_read_diff(ivec2 pixel) {
    return SSSR_DIFF_mul * texelFetch(
        SSSR_DIFF_raw,
        sssr_clamp_pixel(pixel, ivec2(SSSR_DIFF_size)),
        0
    );
}

vec4 hook() {
    vec4 current = sssr_read_current();
    vec2 low_position = SSSR_HI_pos * PREKERNEL_size - 0.5;
    vec2 low_base_f = floor(low_position + 0.5);
    vec2 subpixel = low_position - low_base_f;
    ivec2 low_base = ivec2(low_base_f);

    vec3 correction = vec3(0.0);
    float weight_sum = 0.0;
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            ivec2 offset = ivec2(x, y);
            ivec2 low_pixel = low_base + offset;
            vec4 low = sssr_read_low(low_pixel);
            vec4 residual = sssr_read_diff(low_pixel);
            float ratio = residual.w;
            vec2 kernel = cos(
                SSSR_PI * (vec2(offset) - subpixel) / 3.0
            );
            float delta_luma = sssr_luma(current.rgb - low.rgb);
            float weight = kernel.x * kernel.y / (
                delta_luma * delta_luma
                + low.w
                + SSSR_NOISE * SSSR_NOISE
            );
            correction += weight * (
                residual.rgb - (1.0 - ratio) * current.rgb
            );
            weight_sum += weight;
        }
    }
    correction /= weight_sum;
    current.rgb += correction;
    return current;
}

//!HOOK POSTKERNEL
//!BIND SSSR_HI
//!BIND PREKERNEL
//!SAVE SSSR_DS_X
//!DESC [kSSIM_upscale_ms_RT] pass 7 - downscale horizontal
//!WIDTH PREKERNEL.w
//!HEIGHT SSSR_HI.h
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 6 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_current(ivec2 pixel) {
    ivec2 source_size = ivec2(SSSR_HI_size);
    pixel = sssr_clamp_pixel(pixel, source_size);
    vec4 color = SSSR_HI_mul *
        texelFetch(SSSR_HI_raw, pixel, 0);
    return vec4(color.rgb, pow(sssr_luma(color.rgb), 2.0));
}

vec4 hook() {
    ivec2 source_size = ivec2(SSSR_HI_size);
    vec2 output_size = vec2(PREKERNEL_size.x, SSSR_HI_size.y);
    float factor = output_size.x / float(source_size.x);
    float taps = 1.0 + factor;
    int low = int(ceil(
        (SSSR_HI_pos.x - 0.5 * taps / output_size.x)
        * float(source_size.x) - 0.5
    ));
    int high = int(floor(
        (SSSR_HI_pos.x + 0.5 * taps / output_size.x)
        * float(source_size.x) - 0.5
    ));
    int source_y = clamp(
        int(floor(SSSR_HI_pos.y * float(source_size.y))),
        0,
        source_size.y - 1
    );

    vec4 average = vec4(0.0);
    float weight_sum = 0.0;
    for (int source_x = low; source_x <= high; ++source_x) {
        float sample_pos = (float(source_x) + 0.5)
            / float(source_size.x);
        float relative = (sample_pos - SSSR_HI_pos.x)
            * output_size.x;
        float weight = clamp(
            0.5 + (0.5 - abs(relative)) / factor,
            0.0,
            1.0
        );
        average += weight * sssr_read_current(
            ivec2(source_x, source_y)
        );
        weight_sum += weight;
    }
    average /= weight_sum;
    average.w -= pow(sssr_luma(average.rgb), 2.0);
    return average;
}

//!HOOK POSTKERNEL
//!BIND SSSR_DS_X
//!BIND PREKERNEL
//!SAVE SSSR_LO
//!DESC [kSSIM_upscale_ms_RT] pass 7 - downscale vertical
//!WIDTH PREKERNEL.w
//!HEIGHT PREKERNEL.h
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 6 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_horizontal(ivec2 pixel) {
    ivec2 source_size = ivec2(SSSR_DS_X_size);
    pixel = sssr_clamp_pixel(pixel, source_size);
    vec4 color = SSSR_DS_X_mul *
        texelFetch(SSSR_DS_X_raw, pixel, 0);
    color.w += pow(sssr_luma(color.rgb), 2.0);
    return color;
}

vec4 hook() {
    ivec2 source_size = ivec2(SSSR_DS_X_size);
    vec2 output_size = vec2(SSSR_DS_X_size.x, PREKERNEL_size.y);
    float factor = output_size.y / float(source_size.y);
    float taps = 1.0 + factor;
    int low = int(ceil(
        (SSSR_DS_X_pos.y - 0.5 * taps / output_size.y)
        * float(source_size.y) - 0.5
    ));
    int high = int(floor(
        (SSSR_DS_X_pos.y + 0.5 * taps / output_size.y)
        * float(source_size.y) - 0.5
    ));
    int source_x = clamp(
        int(floor(SSSR_DS_X_pos.x * float(source_size.x))),
        0,
        source_size.x - 1
    );

    vec4 average = vec4(0.0);
    float weight_sum = 0.0;
    for (int source_y = low; source_y <= high; ++source_y) {
        float sample_pos = (float(source_y) + 0.5)
            / float(source_size.y);
        float relative = (sample_pos - SSSR_DS_X_pos.y)
            * output_size.y;
        float weight = clamp(
            0.5 + (0.5 - abs(relative)) / factor,
            0.0,
            1.0
        );
        average += weight * sssr_read_horizontal(
            ivec2(source_x, source_y)
        );
        weight_sum += weight;
    }
    average /= weight_sum;
    average.w -= pow(sssr_luma(average.rgb), 2.0);
    return average;
}

//!HOOK POSTKERNEL
//!BIND SSSR_LO
//!BIND PREKERNEL
//!SAVE SSSR_DIFF
//!DESC [kSSIM_upscale_ms_RT] pass 7 - variance ratio
//!WIDTH SSSR_LO.w
//!HEIGHT SSSR_LO.h
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 6 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);
const float SSSR_NOISE = 0.01;

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_low(ivec2 offset) {
    ivec2 size = ivec2(SSSR_LO_size);
    ivec2 pixel = ivec2(floor(SSSR_LO_pos * SSSR_LO_size)) + offset;
    return SSSR_LO_mul * texelFetch(
        SSSR_LO_raw,
        sssr_clamp_pixel(pixel, size),
        0
    );
}

vec4 sssr_read_original(ivec2 offset) {
    ivec2 size = ivec2(PREKERNEL_size);
    ivec2 pixel = ivec2(
        floor(PREKERNEL_pos * PREKERNEL_size)
    ) + offset;
    return PREKERNEL_mul * texelFetch(
        PREKERNEL_raw,
        sssr_clamp_pixel(pixel, size),
        0
    );
}

vec4 hook() {
    float spread = 1.0 / LOCAL;
    float spread_h = spread;
    float spread_l = spread;
    if (MODE == 1) {
        spread_l = 1.0e-3;
    } else if (MODE == 3) {
        spread_l = spread;
    }

    vec4 mean_h = vec4(0.0);
    vec4 mean_l = vec4(0.0);
    float weight_sum_h = 0.0;
    float weight_sum_l = 0.0;
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            float weight_h = pow(
                spread_h,
                float(x * x + y * y)
            );
            float weight_l = pow(
                spread_l,
                float(x * x + y * y)
            );
            mean_h += weight_h * sssr_read_low(ivec2(x, y));
            mean_l += weight_l * sssr_read_original(ivec2(x, y));
            weight_sum_h += weight_h;
            weight_sum_l += weight_l;
        }
    }
    mean_h /= weight_sum_h;
    mean_l /= weight_sum_l;

    float variance_h = 0.0;
    float variance_l = 0.0;
    float squared_weight_sum_h = 0.0;
    float squared_weight_sum_l = 0.0;
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            float weight_h = pow(
                spread_h,
                float(x * x + y * y)
            );
            float weight_l = pow(
                spread_l,
                float(x * x + y * y)
            );
            float delta_h = sssr_luma(
                sssr_read_low(ivec2(x, y)).rgb - mean_h.rgb
            );
            float delta_l = sssr_luma(
                sssr_read_original(ivec2(x, y)).rgb - mean_l.rgb
            );
            variance_h += weight_h * delta_h * delta_h;
            variance_l += weight_l * delta_l * delta_l;
            squared_weight_sum_h += weight_h * weight_h;
            squared_weight_sum_l += weight_l * weight_l;
        }
    }
    variance_h /= weight_sum_h
        - squared_weight_sum_h / weight_sum_h;
    variance_l /= weight_sum_l
        - squared_weight_sum_l / weight_sum_l;
    variance_h += mean_h.w + SSSR_NOISE * SSSR_NOISE;
    variance_l += SSSR_NOISE * SSSR_NOISE;

    float ratio = (1.0 + OVSHARP)
        * sqrt(variance_l / variance_h);
    return vec4(mean_l.rgb - ratio * mean_h.rgb, ratio);
}

//!HOOK POSTKERNEL
//!BIND SSSR_HI
//!BIND SSSR_LO
//!BIND SSSR_DIFF
//!BIND PREKERNEL
//!SAVE SSSR_HI
//!DESC [kSSIM_upscale_ms_RT] pass 7 - update
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 6 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);
const float SSSR_PI = 3.14159265358979323846;
const float SSSR_NOISE = 0.5 / 255.0;

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_current() {
    ivec2 pixel = ivec2(floor(SSSR_HI_pos * SSSR_HI_size));
    return SSSR_HI_mul * texelFetch(
        SSSR_HI_raw,
        sssr_clamp_pixel(pixel, ivec2(SSSR_HI_size)),
        0
    );
}

vec4 sssr_read_low(ivec2 pixel) {
    return SSSR_LO_mul * texelFetch(
        SSSR_LO_raw,
        sssr_clamp_pixel(pixel, ivec2(SSSR_LO_size)),
        0
    );
}

vec4 sssr_read_diff(ivec2 pixel) {
    return SSSR_DIFF_mul * texelFetch(
        SSSR_DIFF_raw,
        sssr_clamp_pixel(pixel, ivec2(SSSR_DIFF_size)),
        0
    );
}

vec4 hook() {
    vec4 current = sssr_read_current();
    vec2 low_position = SSSR_HI_pos * PREKERNEL_size - 0.5;
    vec2 low_base_f = floor(low_position + 0.5);
    vec2 subpixel = low_position - low_base_f;
    ivec2 low_base = ivec2(low_base_f);

    vec3 correction = vec3(0.0);
    float weight_sum = 0.0;
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            ivec2 offset = ivec2(x, y);
            ivec2 low_pixel = low_base + offset;
            vec4 low = sssr_read_low(low_pixel);
            vec4 residual = sssr_read_diff(low_pixel);
            float ratio = residual.w;
            vec2 kernel = cos(
                SSSR_PI * (vec2(offset) - subpixel) / 3.0
            );
            float delta_luma = sssr_luma(current.rgb - low.rgb);
            float weight = kernel.x * kernel.y / (
                delta_luma * delta_luma
                + low.w
                + SSSR_NOISE * SSSR_NOISE
            );
            correction += weight * (
                residual.rgb - (1.0 - ratio) * current.rgb
            );
            weight_sum += weight;
        }
    }
    correction /= weight_sum;
    current.rgb += correction;
    return current;
}

//!HOOK POSTKERNEL
//!BIND SSSR_HI
//!BIND PREKERNEL
//!SAVE SSSR_DS_X
//!DESC [kSSIM_upscale_ms_RT] pass 8 - downscale horizontal
//!WIDTH PREKERNEL.w
//!HEIGHT SSSR_HI.h
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 7 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_current(ivec2 pixel) {
    ivec2 source_size = ivec2(SSSR_HI_size);
    pixel = sssr_clamp_pixel(pixel, source_size);
    vec4 color = SSSR_HI_mul *
        texelFetch(SSSR_HI_raw, pixel, 0);
    return vec4(color.rgb, pow(sssr_luma(color.rgb), 2.0));
}

vec4 hook() {
    ivec2 source_size = ivec2(SSSR_HI_size);
    vec2 output_size = vec2(PREKERNEL_size.x, SSSR_HI_size.y);
    float factor = output_size.x / float(source_size.x);
    float taps = 1.0 + factor;
    int low = int(ceil(
        (SSSR_HI_pos.x - 0.5 * taps / output_size.x)
        * float(source_size.x) - 0.5
    ));
    int high = int(floor(
        (SSSR_HI_pos.x + 0.5 * taps / output_size.x)
        * float(source_size.x) - 0.5
    ));
    int source_y = clamp(
        int(floor(SSSR_HI_pos.y * float(source_size.y))),
        0,
        source_size.y - 1
    );

    vec4 average = vec4(0.0);
    float weight_sum = 0.0;
    for (int source_x = low; source_x <= high; ++source_x) {
        float sample_pos = (float(source_x) + 0.5)
            / float(source_size.x);
        float relative = (sample_pos - SSSR_HI_pos.x)
            * output_size.x;
        float weight = clamp(
            0.5 + (0.5 - abs(relative)) / factor,
            0.0,
            1.0
        );
        average += weight * sssr_read_current(
            ivec2(source_x, source_y)
        );
        weight_sum += weight;
    }
    average /= weight_sum;
    average.w -= pow(sssr_luma(average.rgb), 2.0);
    return average;
}

//!HOOK POSTKERNEL
//!BIND SSSR_DS_X
//!BIND PREKERNEL
//!SAVE SSSR_LO
//!DESC [kSSIM_upscale_ms_RT] pass 8 - downscale vertical
//!WIDTH PREKERNEL.w
//!HEIGHT PREKERNEL.h
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 7 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_horizontal(ivec2 pixel) {
    ivec2 source_size = ivec2(SSSR_DS_X_size);
    pixel = sssr_clamp_pixel(pixel, source_size);
    vec4 color = SSSR_DS_X_mul *
        texelFetch(SSSR_DS_X_raw, pixel, 0);
    color.w += pow(sssr_luma(color.rgb), 2.0);
    return color;
}

vec4 hook() {
    ivec2 source_size = ivec2(SSSR_DS_X_size);
    vec2 output_size = vec2(SSSR_DS_X_size.x, PREKERNEL_size.y);
    float factor = output_size.y / float(source_size.y);
    float taps = 1.0 + factor;
    int low = int(ceil(
        (SSSR_DS_X_pos.y - 0.5 * taps / output_size.y)
        * float(source_size.y) - 0.5
    ));
    int high = int(floor(
        (SSSR_DS_X_pos.y + 0.5 * taps / output_size.y)
        * float(source_size.y) - 0.5
    ));
    int source_x = clamp(
        int(floor(SSSR_DS_X_pos.x * float(source_size.x))),
        0,
        source_size.x - 1
    );

    vec4 average = vec4(0.0);
    float weight_sum = 0.0;
    for (int source_y = low; source_y <= high; ++source_y) {
        float sample_pos = (float(source_y) + 0.5)
            / float(source_size.y);
        float relative = (sample_pos - SSSR_DS_X_pos.y)
            * output_size.y;
        float weight = clamp(
            0.5 + (0.5 - abs(relative)) / factor,
            0.0,
            1.0
        );
        average += weight * sssr_read_horizontal(
            ivec2(source_x, source_y)
        );
        weight_sum += weight;
    }
    average /= weight_sum;
    average.w -= pow(sssr_luma(average.rgb), 2.0);
    return average;
}

//!HOOK POSTKERNEL
//!BIND SSSR_LO
//!BIND PREKERNEL
//!SAVE SSSR_DIFF
//!DESC [kSSIM_upscale_ms_RT] pass 8 - variance ratio
//!WIDTH SSSR_LO.w
//!HEIGHT SSSR_LO.h
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 7 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);
const float SSSR_NOISE = 0.01;

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_low(ivec2 offset) {
    ivec2 size = ivec2(SSSR_LO_size);
    ivec2 pixel = ivec2(floor(SSSR_LO_pos * SSSR_LO_size)) + offset;
    return SSSR_LO_mul * texelFetch(
        SSSR_LO_raw,
        sssr_clamp_pixel(pixel, size),
        0
    );
}

vec4 sssr_read_original(ivec2 offset) {
    ivec2 size = ivec2(PREKERNEL_size);
    ivec2 pixel = ivec2(
        floor(PREKERNEL_pos * PREKERNEL_size)
    ) + offset;
    return PREKERNEL_mul * texelFetch(
        PREKERNEL_raw,
        sssr_clamp_pixel(pixel, size),
        0
    );
}

vec4 hook() {
    float spread = 1.0 / LOCAL;
    float spread_h = spread;
    float spread_l = spread;
    if (MODE == 1) {
        spread_l = 1.0e-3;
    } else if (MODE == 3) {
        spread_l = spread;
    }

    vec4 mean_h = vec4(0.0);
    vec4 mean_l = vec4(0.0);
    float weight_sum_h = 0.0;
    float weight_sum_l = 0.0;
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            float weight_h = pow(
                spread_h,
                float(x * x + y * y)
            );
            float weight_l = pow(
                spread_l,
                float(x * x + y * y)
            );
            mean_h += weight_h * sssr_read_low(ivec2(x, y));
            mean_l += weight_l * sssr_read_original(ivec2(x, y));
            weight_sum_h += weight_h;
            weight_sum_l += weight_l;
        }
    }
    mean_h /= weight_sum_h;
    mean_l /= weight_sum_l;

    float variance_h = 0.0;
    float variance_l = 0.0;
    float squared_weight_sum_h = 0.0;
    float squared_weight_sum_l = 0.0;
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            float weight_h = pow(
                spread_h,
                float(x * x + y * y)
            );
            float weight_l = pow(
                spread_l,
                float(x * x + y * y)
            );
            float delta_h = sssr_luma(
                sssr_read_low(ivec2(x, y)).rgb - mean_h.rgb
            );
            float delta_l = sssr_luma(
                sssr_read_original(ivec2(x, y)).rgb - mean_l.rgb
            );
            variance_h += weight_h * delta_h * delta_h;
            variance_l += weight_l * delta_l * delta_l;
            squared_weight_sum_h += weight_h * weight_h;
            squared_weight_sum_l += weight_l * weight_l;
        }
    }
    variance_h /= weight_sum_h
        - squared_weight_sum_h / weight_sum_h;
    variance_l /= weight_sum_l
        - squared_weight_sum_l / weight_sum_l;
    variance_h += mean_h.w + SSSR_NOISE * SSSR_NOISE;
    variance_l += SSSR_NOISE * SSSR_NOISE;

    float ratio = (1.0 + OVSHARP)
        * sqrt(variance_l / variance_h);
    return vec4(mean_l.rgb - ratio * mean_h.rgb, ratio);
}

//!HOOK POSTKERNEL
//!BIND SSSR_HI
//!BIND SSSR_LO
//!BIND SSSR_DIFF
//!BIND PREKERNEL
//!SAVE SSSR_HI
//!DESC [kSSIM_upscale_ms_RT] pass 8 - update
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 7 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);
const float SSSR_PI = 3.14159265358979323846;
const float SSSR_NOISE = 0.5 / 255.0;

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_current() {
    ivec2 pixel = ivec2(floor(SSSR_HI_pos * SSSR_HI_size));
    return SSSR_HI_mul * texelFetch(
        SSSR_HI_raw,
        sssr_clamp_pixel(pixel, ivec2(SSSR_HI_size)),
        0
    );
}

vec4 sssr_read_low(ivec2 pixel) {
    return SSSR_LO_mul * texelFetch(
        SSSR_LO_raw,
        sssr_clamp_pixel(pixel, ivec2(SSSR_LO_size)),
        0
    );
}

vec4 sssr_read_diff(ivec2 pixel) {
    return SSSR_DIFF_mul * texelFetch(
        SSSR_DIFF_raw,
        sssr_clamp_pixel(pixel, ivec2(SSSR_DIFF_size)),
        0
    );
}

vec4 hook() {
    vec4 current = sssr_read_current();
    vec2 low_position = SSSR_HI_pos * PREKERNEL_size - 0.5;
    vec2 low_base_f = floor(low_position + 0.5);
    vec2 subpixel = low_position - low_base_f;
    ivec2 low_base = ivec2(low_base_f);

    vec3 correction = vec3(0.0);
    float weight_sum = 0.0;
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            ivec2 offset = ivec2(x, y);
            ivec2 low_pixel = low_base + offset;
            vec4 low = sssr_read_low(low_pixel);
            vec4 residual = sssr_read_diff(low_pixel);
            float ratio = residual.w;
            vec2 kernel = cos(
                SSSR_PI * (vec2(offset) - subpixel) / 3.0
            );
            float delta_luma = sssr_luma(current.rgb - low.rgb);
            float weight = kernel.x * kernel.y / (
                delta_luma * delta_luma
                + low.w
                + SSSR_NOISE * SSSR_NOISE
            );
            correction += weight * (
                residual.rgb - (1.0 - ratio) * current.rgb
            );
            weight_sum += weight;
        }
    }
    correction /= weight_sum;
    current.rgb += correction;
    return current;
}

//!HOOK POSTKERNEL
//!BIND SSSR_HI
//!BIND PREKERNEL
//!SAVE SSSR_DS_X
//!DESC [kSSIM_upscale_ms_RT] pass 9 - downscale horizontal
//!WIDTH PREKERNEL.w
//!HEIGHT SSSR_HI.h
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 8 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_current(ivec2 pixel) {
    ivec2 source_size = ivec2(SSSR_HI_size);
    pixel = sssr_clamp_pixel(pixel, source_size);
    vec4 color = SSSR_HI_mul *
        texelFetch(SSSR_HI_raw, pixel, 0);
    return vec4(color.rgb, pow(sssr_luma(color.rgb), 2.0));
}

vec4 hook() {
    ivec2 source_size = ivec2(SSSR_HI_size);
    vec2 output_size = vec2(PREKERNEL_size.x, SSSR_HI_size.y);
    float factor = output_size.x / float(source_size.x);
    float taps = 1.0 + factor;
    int low = int(ceil(
        (SSSR_HI_pos.x - 0.5 * taps / output_size.x)
        * float(source_size.x) - 0.5
    ));
    int high = int(floor(
        (SSSR_HI_pos.x + 0.5 * taps / output_size.x)
        * float(source_size.x) - 0.5
    ));
    int source_y = clamp(
        int(floor(SSSR_HI_pos.y * float(source_size.y))),
        0,
        source_size.y - 1
    );

    vec4 average = vec4(0.0);
    float weight_sum = 0.0;
    for (int source_x = low; source_x <= high; ++source_x) {
        float sample_pos = (float(source_x) + 0.5)
            / float(source_size.x);
        float relative = (sample_pos - SSSR_HI_pos.x)
            * output_size.x;
        float weight = clamp(
            0.5 + (0.5 - abs(relative)) / factor,
            0.0,
            1.0
        );
        average += weight * sssr_read_current(
            ivec2(source_x, source_y)
        );
        weight_sum += weight;
    }
    average /= weight_sum;
    average.w -= pow(sssr_luma(average.rgb), 2.0);
    return average;
}

//!HOOK POSTKERNEL
//!BIND SSSR_DS_X
//!BIND PREKERNEL
//!SAVE SSSR_LO
//!DESC [kSSIM_upscale_ms_RT] pass 9 - downscale vertical
//!WIDTH PREKERNEL.w
//!HEIGHT PREKERNEL.h
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 8 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_horizontal(ivec2 pixel) {
    ivec2 source_size = ivec2(SSSR_DS_X_size);
    pixel = sssr_clamp_pixel(pixel, source_size);
    vec4 color = SSSR_DS_X_mul *
        texelFetch(SSSR_DS_X_raw, pixel, 0);
    color.w += pow(sssr_luma(color.rgb), 2.0);
    return color;
}

vec4 hook() {
    ivec2 source_size = ivec2(SSSR_DS_X_size);
    vec2 output_size = vec2(SSSR_DS_X_size.x, PREKERNEL_size.y);
    float factor = output_size.y / float(source_size.y);
    float taps = 1.0 + factor;
    int low = int(ceil(
        (SSSR_DS_X_pos.y - 0.5 * taps / output_size.y)
        * float(source_size.y) - 0.5
    ));
    int high = int(floor(
        (SSSR_DS_X_pos.y + 0.5 * taps / output_size.y)
        * float(source_size.y) - 0.5
    ));
    int source_x = clamp(
        int(floor(SSSR_DS_X_pos.x * float(source_size.x))),
        0,
        source_size.x - 1
    );

    vec4 average = vec4(0.0);
    float weight_sum = 0.0;
    for (int source_y = low; source_y <= high; ++source_y) {
        float sample_pos = (float(source_y) + 0.5)
            / float(source_size.y);
        float relative = (sample_pos - SSSR_DS_X_pos.y)
            * output_size.y;
        float weight = clamp(
            0.5 + (0.5 - abs(relative)) / factor,
            0.0,
            1.0
        );
        average += weight * sssr_read_horizontal(
            ivec2(source_x, source_y)
        );
        weight_sum += weight;
    }
    average /= weight_sum;
    average.w -= pow(sssr_luma(average.rgb), 2.0);
    return average;
}

//!HOOK POSTKERNEL
//!BIND SSSR_LO
//!BIND PREKERNEL
//!SAVE SSSR_DIFF
//!DESC [kSSIM_upscale_ms_RT] pass 9 - variance ratio
//!WIDTH SSSR_LO.w
//!HEIGHT SSSR_LO.h
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 8 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);
const float SSSR_NOISE = 0.01;

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_low(ivec2 offset) {
    ivec2 size = ivec2(SSSR_LO_size);
    ivec2 pixel = ivec2(floor(SSSR_LO_pos * SSSR_LO_size)) + offset;
    return SSSR_LO_mul * texelFetch(
        SSSR_LO_raw,
        sssr_clamp_pixel(pixel, size),
        0
    );
}

vec4 sssr_read_original(ivec2 offset) {
    ivec2 size = ivec2(PREKERNEL_size);
    ivec2 pixel = ivec2(
        floor(PREKERNEL_pos * PREKERNEL_size)
    ) + offset;
    return PREKERNEL_mul * texelFetch(
        PREKERNEL_raw,
        sssr_clamp_pixel(pixel, size),
        0
    );
}

vec4 hook() {
    float spread = 1.0 / LOCAL;
    float spread_h = spread;
    float spread_l = spread;
    if (MODE == 1) {
        spread_l = 1.0e-3;
    } else if (MODE == 3) {
        spread_l = spread;
    }

    vec4 mean_h = vec4(0.0);
    vec4 mean_l = vec4(0.0);
    float weight_sum_h = 0.0;
    float weight_sum_l = 0.0;
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            float weight_h = pow(
                spread_h,
                float(x * x + y * y)
            );
            float weight_l = pow(
                spread_l,
                float(x * x + y * y)
            );
            mean_h += weight_h * sssr_read_low(ivec2(x, y));
            mean_l += weight_l * sssr_read_original(ivec2(x, y));
            weight_sum_h += weight_h;
            weight_sum_l += weight_l;
        }
    }
    mean_h /= weight_sum_h;
    mean_l /= weight_sum_l;

    float variance_h = 0.0;
    float variance_l = 0.0;
    float squared_weight_sum_h = 0.0;
    float squared_weight_sum_l = 0.0;
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            float weight_h = pow(
                spread_h,
                float(x * x + y * y)
            );
            float weight_l = pow(
                spread_l,
                float(x * x + y * y)
            );
            float delta_h = sssr_luma(
                sssr_read_low(ivec2(x, y)).rgb - mean_h.rgb
            );
            float delta_l = sssr_luma(
                sssr_read_original(ivec2(x, y)).rgb - mean_l.rgb
            );
            variance_h += weight_h * delta_h * delta_h;
            variance_l += weight_l * delta_l * delta_l;
            squared_weight_sum_h += weight_h * weight_h;
            squared_weight_sum_l += weight_l * weight_l;
        }
    }
    variance_h /= weight_sum_h
        - squared_weight_sum_h / weight_sum_h;
    variance_l /= weight_sum_l
        - squared_weight_sum_l / weight_sum_l;
    variance_h += mean_h.w + SSSR_NOISE * SSSR_NOISE;
    variance_l += SSSR_NOISE * SSSR_NOISE;

    float ratio = (1.0 + OVSHARP)
        * sqrt(variance_l / variance_h);
    return vec4(mean_l.rgb - ratio * mean_h.rgb, ratio);
}

//!HOOK POSTKERNEL
//!BIND SSSR_HI
//!BIND SSSR_LO
//!BIND SSSR_DIFF
//!BIND PREKERNEL
//!SAVE SSSR_HI
//!DESC [kSSIM_upscale_ms_RT] pass 9 - update
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 8 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);
const float SSSR_PI = 3.14159265358979323846;
const float SSSR_NOISE = 0.5 / 255.0;

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_current() {
    ivec2 pixel = ivec2(floor(SSSR_HI_pos * SSSR_HI_size));
    return SSSR_HI_mul * texelFetch(
        SSSR_HI_raw,
        sssr_clamp_pixel(pixel, ivec2(SSSR_HI_size)),
        0
    );
}

vec4 sssr_read_low(ivec2 pixel) {
    return SSSR_LO_mul * texelFetch(
        SSSR_LO_raw,
        sssr_clamp_pixel(pixel, ivec2(SSSR_LO_size)),
        0
    );
}

vec4 sssr_read_diff(ivec2 pixel) {
    return SSSR_DIFF_mul * texelFetch(
        SSSR_DIFF_raw,
        sssr_clamp_pixel(pixel, ivec2(SSSR_DIFF_size)),
        0
    );
}

vec4 hook() {
    vec4 current = sssr_read_current();
    vec2 low_position = SSSR_HI_pos * PREKERNEL_size - 0.5;
    vec2 low_base_f = floor(low_position + 0.5);
    vec2 subpixel = low_position - low_base_f;
    ivec2 low_base = ivec2(low_base_f);

    vec3 correction = vec3(0.0);
    float weight_sum = 0.0;
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            ivec2 offset = ivec2(x, y);
            ivec2 low_pixel = low_base + offset;
            vec4 low = sssr_read_low(low_pixel);
            vec4 residual = sssr_read_diff(low_pixel);
            float ratio = residual.w;
            vec2 kernel = cos(
                SSSR_PI * (vec2(offset) - subpixel) / 3.0
            );
            float delta_luma = sssr_luma(current.rgb - low.rgb);
            float weight = kernel.x * kernel.y / (
                delta_luma * delta_luma
                + low.w
                + SSSR_NOISE * SSSR_NOISE
            );
            correction += weight * (
                residual.rgb - (1.0 - ratio) * current.rgb
            );
            weight_sum += weight;
        }
    }
    correction /= weight_sum;
    current.rgb += correction;
    return current;
}

//!HOOK POSTKERNEL
//!BIND SSSR_HI
//!BIND PREKERNEL
//!SAVE SSSR_DS_X
//!DESC [kSSIM_upscale_ms_RT] pass 10 - downscale horizontal
//!WIDTH PREKERNEL.w
//!HEIGHT SSSR_HI.h
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 9 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_current(ivec2 pixel) {
    ivec2 source_size = ivec2(SSSR_HI_size);
    pixel = sssr_clamp_pixel(pixel, source_size);
    vec4 color = SSSR_HI_mul *
        texelFetch(SSSR_HI_raw, pixel, 0);
    return vec4(color.rgb, pow(sssr_luma(color.rgb), 2.0));
}

vec4 hook() {
    ivec2 source_size = ivec2(SSSR_HI_size);
    vec2 output_size = vec2(PREKERNEL_size.x, SSSR_HI_size.y);
    float factor = output_size.x / float(source_size.x);
    float taps = 1.0 + factor;
    int low = int(ceil(
        (SSSR_HI_pos.x - 0.5 * taps / output_size.x)
        * float(source_size.x) - 0.5
    ));
    int high = int(floor(
        (SSSR_HI_pos.x + 0.5 * taps / output_size.x)
        * float(source_size.x) - 0.5
    ));
    int source_y = clamp(
        int(floor(SSSR_HI_pos.y * float(source_size.y))),
        0,
        source_size.y - 1
    );

    vec4 average = vec4(0.0);
    float weight_sum = 0.0;
    for (int source_x = low; source_x <= high; ++source_x) {
        float sample_pos = (float(source_x) + 0.5)
            / float(source_size.x);
        float relative = (sample_pos - SSSR_HI_pos.x)
            * output_size.x;
        float weight = clamp(
            0.5 + (0.5 - abs(relative)) / factor,
            0.0,
            1.0
        );
        average += weight * sssr_read_current(
            ivec2(source_x, source_y)
        );
        weight_sum += weight;
    }
    average /= weight_sum;
    average.w -= pow(sssr_luma(average.rgb), 2.0);
    return average;
}

//!HOOK POSTKERNEL
//!BIND SSSR_DS_X
//!BIND PREKERNEL
//!SAVE SSSR_LO
//!DESC [kSSIM_upscale_ms_RT] pass 10 - downscale vertical
//!WIDTH PREKERNEL.w
//!HEIGHT PREKERNEL.h
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 9 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_horizontal(ivec2 pixel) {
    ivec2 source_size = ivec2(SSSR_DS_X_size);
    pixel = sssr_clamp_pixel(pixel, source_size);
    vec4 color = SSSR_DS_X_mul *
        texelFetch(SSSR_DS_X_raw, pixel, 0);
    color.w += pow(sssr_luma(color.rgb), 2.0);
    return color;
}

vec4 hook() {
    ivec2 source_size = ivec2(SSSR_DS_X_size);
    vec2 output_size = vec2(SSSR_DS_X_size.x, PREKERNEL_size.y);
    float factor = output_size.y / float(source_size.y);
    float taps = 1.0 + factor;
    int low = int(ceil(
        (SSSR_DS_X_pos.y - 0.5 * taps / output_size.y)
        * float(source_size.y) - 0.5
    ));
    int high = int(floor(
        (SSSR_DS_X_pos.y + 0.5 * taps / output_size.y)
        * float(source_size.y) - 0.5
    ));
    int source_x = clamp(
        int(floor(SSSR_DS_X_pos.x * float(source_size.x))),
        0,
        source_size.x - 1
    );

    vec4 average = vec4(0.0);
    float weight_sum = 0.0;
    for (int source_y = low; source_y <= high; ++source_y) {
        float sample_pos = (float(source_y) + 0.5)
            / float(source_size.y);
        float relative = (sample_pos - SSSR_DS_X_pos.y)
            * output_size.y;
        float weight = clamp(
            0.5 + (0.5 - abs(relative)) / factor,
            0.0,
            1.0
        );
        average += weight * sssr_read_horizontal(
            ivec2(source_x, source_y)
        );
        weight_sum += weight;
    }
    average /= weight_sum;
    average.w -= pow(sssr_luma(average.rgb), 2.0);
    return average;
}

//!HOOK POSTKERNEL
//!BIND SSSR_LO
//!BIND PREKERNEL
//!SAVE SSSR_DIFF
//!DESC [kSSIM_upscale_ms_RT] pass 10 - variance ratio
//!WIDTH SSSR_LO.w
//!HEIGHT SSSR_LO.h
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 9 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);
const float SSSR_NOISE = 0.01;

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_low(ivec2 offset) {
    ivec2 size = ivec2(SSSR_LO_size);
    ivec2 pixel = ivec2(floor(SSSR_LO_pos * SSSR_LO_size)) + offset;
    return SSSR_LO_mul * texelFetch(
        SSSR_LO_raw,
        sssr_clamp_pixel(pixel, size),
        0
    );
}

vec4 sssr_read_original(ivec2 offset) {
    ivec2 size = ivec2(PREKERNEL_size);
    ivec2 pixel = ivec2(
        floor(PREKERNEL_pos * PREKERNEL_size)
    ) + offset;
    return PREKERNEL_mul * texelFetch(
        PREKERNEL_raw,
        sssr_clamp_pixel(pixel, size),
        0
    );
}

vec4 hook() {
    float spread = 1.0 / LOCAL;
    float spread_h = spread;
    float spread_l = spread;
    if (MODE == 1) {
        spread_l = 1.0e-3;
    } else if (MODE == 3) {
        spread_l = spread;
    }

    vec4 mean_h = vec4(0.0);
    vec4 mean_l = vec4(0.0);
    float weight_sum_h = 0.0;
    float weight_sum_l = 0.0;
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            float weight_h = pow(
                spread_h,
                float(x * x + y * y)
            );
            float weight_l = pow(
                spread_l,
                float(x * x + y * y)
            );
            mean_h += weight_h * sssr_read_low(ivec2(x, y));
            mean_l += weight_l * sssr_read_original(ivec2(x, y));
            weight_sum_h += weight_h;
            weight_sum_l += weight_l;
        }
    }
    mean_h /= weight_sum_h;
    mean_l /= weight_sum_l;

    float variance_h = 0.0;
    float variance_l = 0.0;
    float squared_weight_sum_h = 0.0;
    float squared_weight_sum_l = 0.0;
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            float weight_h = pow(
                spread_h,
                float(x * x + y * y)
            );
            float weight_l = pow(
                spread_l,
                float(x * x + y * y)
            );
            float delta_h = sssr_luma(
                sssr_read_low(ivec2(x, y)).rgb - mean_h.rgb
            );
            float delta_l = sssr_luma(
                sssr_read_original(ivec2(x, y)).rgb - mean_l.rgb
            );
            variance_h += weight_h * delta_h * delta_h;
            variance_l += weight_l * delta_l * delta_l;
            squared_weight_sum_h += weight_h * weight_h;
            squared_weight_sum_l += weight_l * weight_l;
        }
    }
    variance_h /= weight_sum_h
        - squared_weight_sum_h / weight_sum_h;
    variance_l /= weight_sum_l
        - squared_weight_sum_l / weight_sum_l;
    variance_h += mean_h.w + SSSR_NOISE * SSSR_NOISE;
    variance_l += SSSR_NOISE * SSSR_NOISE;

    float ratio = (1.0 + OVSHARP)
        * sqrt(variance_l / variance_h);
    return vec4(mean_l.rgb - ratio * mean_h.rgb, ratio);
}

//!HOOK POSTKERNEL
//!BIND SSSR_HI
//!BIND SSSR_LO
//!BIND SSSR_DIFF
//!BIND PREKERNEL
//!SAVE SSSR_HI
//!DESC [kSSIM_upscale_ms_RT] pass 10 - update
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < * ITER 9 > *
//!COMPONENTS 4

const vec3 SSSR_LUMA = vec3(0.2126, 0.7152, 0.0722);
const float SSSR_PI = 3.14159265358979323846;
const float SSSR_NOISE = 0.5 / 255.0;

float sssr_luma(vec3 color) {
    return dot(SSSR_LUMA, color);
}

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 sssr_read_current() {
    ivec2 pixel = ivec2(floor(SSSR_HI_pos * SSSR_HI_size));
    return SSSR_HI_mul * texelFetch(
        SSSR_HI_raw,
        sssr_clamp_pixel(pixel, ivec2(SSSR_HI_size)),
        0
    );
}

vec4 sssr_read_low(ivec2 pixel) {
    return SSSR_LO_mul * texelFetch(
        SSSR_LO_raw,
        sssr_clamp_pixel(pixel, ivec2(SSSR_LO_size)),
        0
    );
}

vec4 sssr_read_diff(ivec2 pixel) {
    return SSSR_DIFF_mul * texelFetch(
        SSSR_DIFF_raw,
        sssr_clamp_pixel(pixel, ivec2(SSSR_DIFF_size)),
        0
    );
}

vec4 hook() {
    vec4 current = sssr_read_current();
    vec2 low_position = SSSR_HI_pos * PREKERNEL_size - 0.5;
    vec2 low_base_f = floor(low_position + 0.5);
    vec2 subpixel = low_position - low_base_f;
    ivec2 low_base = ivec2(low_base_f);

    vec3 correction = vec3(0.0);
    float weight_sum = 0.0;
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            ivec2 offset = ivec2(x, y);
            ivec2 low_pixel = low_base + offset;
            vec4 low = sssr_read_low(low_pixel);
            vec4 residual = sssr_read_diff(low_pixel);
            float ratio = residual.w;
            vec2 kernel = cos(
                SSSR_PI * (vec2(offset) - subpixel) / 3.0
            );
            float delta_luma = sssr_luma(current.rgb - low.rgb);
            float weight = kernel.x * kernel.y / (
                delta_luma * delta_luma
                + low.w
                + SSSR_NOISE * SSSR_NOISE
            );
            correction += weight * (
                residual.rgb - (1.0 - ratio) * current.rgb
            );
            weight_sum += weight;
        }
    }
    correction /= weight_sum;
    current.rgb += correction;
    return current;
}

//!HOOK POSTKERNEL
//!BIND SSSR_HI
//!DESC [kSSIM_upscale_ms_RT] final
//!WHEN PREKERNEL.w POSTKERNEL.w < PREKERNEL.h POSTKERNEL.h < *
//!COMPONENTS 4

ivec2 sssr_clamp_pixel(ivec2 pixel, ivec2 size) {
    return clamp(pixel, ivec2(0), size - 1);
}

vec4 hook() {
    ivec2 size = ivec2(SSSR_HI_size);
    ivec2 pixel = ivec2(floor(SSSR_HI_pos * SSSR_HI_size));
    vec4 result = SSSR_HI_mul * texelFetch(
        SSSR_HI_raw,
        sssr_clamp_pixel(pixel, size),
        0
    );
    return result;
}

