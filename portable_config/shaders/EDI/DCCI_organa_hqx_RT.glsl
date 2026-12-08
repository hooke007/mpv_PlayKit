// 文档 https://github.com/hooke007/mpv_PlayKit/wiki/4_GLSL

/*

LICENSE:
  --- PAPER ver.
  https://nlpr.ia.ac.cn/2012papers/gjkw/gk46.pdf
  --- RAW ver.
  https://github.com/vepr-ua/organa_hqx/blob/master/LICENSE

*/


//!PARAM T
//!TYPE float
//!MINIMUM 1.0
//!MAXIMUM 2.0
1.15

//!PARAM K
//!TYPE float
//!MINIMUM 1.0
//!MAXIMUM 8.0
5.0


//!HOOK LUMA
//!BIND HOOKED
//!SAVE ORGANA_HQX_LUMA_DIAG
//!DESC [DCCI_organa_hqx_RT] diagonal
//!WIDTH HOOKED.w 2 *
//!HEIGHT HOOKED.h 2 *
//!WHEN OUTPUT.w HOOKED.w 1.2 * > OUTPUT.h HOOKED.h 1.2 * > *
//!COMPONENTS 1

float dcci_round_u8(float value) {
    return floor(clamp(value, 0.0, 1.0) * 255.0 + 0.5) / 255.0;
}

float dcci_read_low(ivec2 pixel) {
    ivec2 size = ivec2(HOOKED_size);
    if (pixel.x < 0 || pixel.y < 0 ||
        pixel.x >= size.x || pixel.y >= size.y)
    {
        return 0.0;
    }
    float value = HOOKED_mul * texelFetch(HOOKED_raw, pixel, 0).x;
    return dcci_round_u8(value);
}

float dcci_cubic(float a, float b, float c, float d) {
    return (-a + 9.0 * b + 9.0 * c - d) / 16.0;
}

float dcci_diagonal_delta(ivec2 pixel, int direction) {
    float a;
    float b;
    if (direction == 1) {
        a = dcci_read_low(pixel + ivec2(1, 0));
        b = dcci_read_low(pixel + ivec2(0, 1));
    } else {
        a = dcci_read_low(pixel + ivec2(1, 1));
        b = dcci_read_low(pixel);
    }
    return abs(a - b) * 255.0;
}

float dcci_mix_diagonal(
    float value1,
    float value2,
    float gradient1,
    float gradient2
) {
    if (1.0 + gradient1 > T * (1.0 + gradient2))
        return clamp(value2, 0.0, 1.0);
    if (1.0 + gradient2 > T * (1.0 + gradient1))
        return clamp(value1, 0.0, 1.0);

    float weight1 = 1.0 / (1.0 + pow(gradient1, K));
    float weight2 = 1.0 / (1.0 + pow(gradient2, K));
    return clamp(
        (weight2 * value1 + weight1 * value2) / (weight1 + weight2),
        0.0,
        1.0
    );
}

vec4 hook() {
    ivec2 source_size = ivec2(HOOKED_size);
    ivec2 output_size = source_size * 2;
    ivec2 output_pixel = ivec2(floor(HOOKED_pos * vec2(output_size)));
    output_pixel = clamp(output_pixel, ivec2(0), output_size - 1);

    int odd_x = output_pixel.x - 2 * (output_pixel.x / 2);
    int odd_y = output_pixel.y - 2 * (output_pixel.y / 2);
    if (odd_x == 0 && odd_y == 0) {
        return vec4(dcci_read_low(output_pixel / 2), 0.0, 0.0, 1.0);
    }
    if (odd_x == 0 || odd_y == 0)
        return vec4(0.0);

    ivec2 base = output_pixel / 2;
    float gradient1 = 0.0;
    float gradient2 = 0.0;
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            ivec2 cell = base + ivec2(x, y);
            if (cell.x < 0 || cell.y < 0 ||
                cell.x >= source_size.x - 1 ||
                cell.y >= source_size.y - 1)
            {
                continue;
            }
            gradient1 += dcci_diagonal_delta(cell, 1);
            gradient2 += dcci_diagonal_delta(cell, 2);
        }
    }

    float value1 = dcci_cubic(
        dcci_read_low(base + ivec2(2, -1)),
        dcci_read_low(base + ivec2(0, 1)),
        dcci_read_low(base + ivec2(1, 0)),
        dcci_read_low(base + ivec2(-1, 2))
    );
    float value2 = dcci_cubic(
        dcci_read_low(base + ivec2(-1, -1)),
        dcci_read_low(base),
        dcci_read_low(base + ivec2(1, 1)),
        dcci_read_low(base + ivec2(2, 2))
    );
    return vec4(
        dcci_mix_diagonal(value1, value2, gradient1, gradient2),
        0.0,
        0.0,
        1.0
    );
}

//!HOOK LUMA
//!BIND ORGANA_HQX_LUMA_DIAG
//!DESC [DCCI_organa_hqx_RT] orthogonal
//!WIDTH HOOKED.w 2 *
//!HEIGHT HOOKED.h 2 *
//!WHEN OUTPUT.w HOOKED.w 1.2 * > OUTPUT.h HOOKED.h 1.2 * > *
//!OFFSET 0.5 0.5
//!COMPONENTS 1

float dcci_round_final(float value) {
    return floor(clamp(value, 0.0, 1.0) * 255.0 + 0.5) / 255.0;
}

float dcci_read_diag(ivec2 pixel) {
    ivec2 size = ivec2(ORGANA_HQX_LUMA_DIAG_size);
    if (pixel.x < 0 || pixel.y < 0 ||
        pixel.x >= size.x || pixel.y >= size.y)
    {
        return 0.0;
    }
    return ORGANA_HQX_LUMA_DIAG_mul * texelFetch(
        ORGANA_HQX_LUMA_DIAG_raw,
        pixel,
        0
    ).x;
}

float dcci_orthogonal_delta(ivec2 pixel, int direction) {
    float a;
    float b;
    if (direction == 1) {
        a = dcci_read_diag(pixel + ivec2(-1, 0));
        b = dcci_read_diag(pixel + ivec2(1, 0));
    } else {
        a = dcci_read_diag(pixel + ivec2(0, -1));
        b = dcci_read_diag(pixel + ivec2(0, 1));
    }
    return abs(a - b) * 255.0;
}

float dcci_orth_cubic(float a, float b, float c, float d) {
    return (-a + 9.0 * b + 9.0 * c - d) / 16.0;
}

float dcci_mix_orthogonal(
    float value_x,
    float value_y,
    float gradient_x,
    float gradient_y
) {
    if (1.0 + gradient_x > T * (1.0 + gradient_y))
        return clamp(value_y, 0.0, 1.0);
    if (1.0 + gradient_y > T * (1.0 + gradient_x))
        return clamp(value_x, 0.0, 1.0);

    float weight_x = 1.0 / (1.0 + pow(gradient_x, K));
    float weight_y = 1.0 / (1.0 + pow(gradient_y, K));
    return clamp(
        (weight_x * value_x + weight_y * value_y) /
            (weight_x + weight_y),
        0.0,
        1.0
    );
}

vec4 hook() {
    ivec2 size = ivec2(ORGANA_HQX_LUMA_DIAG_size);
    ivec2 pixel = ivec2(floor(
        ORGANA_HQX_LUMA_DIAG_pos * ORGANA_HQX_LUMA_DIAG_size
    ));
    pixel = clamp(pixel, ivec2(0), size - 1);

    int odd_x = pixel.x - 2 * (pixel.x / 2);
    int odd_y = pixel.y - 2 * (pixel.y / 2);
    if (odd_x == odd_y) {
        float value = dcci_read_diag(pixel);
        return vec4(dcci_round_final(value), 0.0, 0.0, 1.0);
    }

    float gradient_x = 0.0;
    float gradient_y = 0.0;
    const ivec2 offsets[5] = ivec2[5](
        ivec2(0, 0),
        ivec2(-2, 0),
        ivec2(2, 0),
        ivec2(0, -2),
        ivec2(0, 2)
    );
    for (int i = 0; i < 5; ++i) {
        ivec2 sample_pixel = pixel + offsets[i];
        if (sample_pixel.x < 0 || sample_pixel.y < 0 ||
            sample_pixel.x >= size.x || sample_pixel.y >= size.y)
        {
            continue;
        }
        gradient_x += dcci_orthogonal_delta(sample_pixel, 1);
        gradient_y += dcci_orthogonal_delta(sample_pixel, 2);
    }

    float value_x = dcci_orth_cubic(
        dcci_read_diag(pixel + ivec2(-3, 0)),
        dcci_read_diag(pixel + ivec2(-1, 0)),
        dcci_read_diag(pixel + ivec2(1, 0)),
        dcci_read_diag(pixel + ivec2(3, 0))
    );
    float value_y = dcci_orth_cubic(
        dcci_read_diag(pixel + ivec2(0, -3)),
        dcci_read_diag(pixel + ivec2(0, -1)),
        dcci_read_diag(pixel + ivec2(0, 1)),
        dcci_read_diag(pixel + ivec2(0, 3))
    );
    float value = dcci_mix_orthogonal(
        value_x,
        value_y,
        gradient_x,
        gradient_y
    );
    return vec4(dcci_round_final(value), 0.0, 0.0, 1.0);
}

