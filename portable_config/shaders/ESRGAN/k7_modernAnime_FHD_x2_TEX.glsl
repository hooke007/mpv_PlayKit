// 文档 https://github.com/hooke007/mpv_PlayKit/wiki/4_GLSL

/*
MIT License
Copyright (c) 2026, hooke007
*/


//!HOOK MAIN
//!BIND HOOKED
//!BIND SRVGG_WEIGHTS
//!SAVE conv0
//!DESC [k7_modernAnime_FHD_x2_TEX] conv0+PReLU
//!WIDTH HOOKED.w 2.0 *
//!HEIGHT HOOKED.h 2.0 *
//!WHEN OUTPUT.w HOOKED.w 1.2 * > OUTPUT.h HOOKED.h 1.2 * > *
//!COMPONENTS 4
//!COMPUTE 16 16 8 8

#ifdef GL_EXT_shader_explicit_arithmetic_types_float16
#extension GL_EXT_shader_explicit_arithmetic_types_float16 : enable
#define V4 f16vec4
#define M4 f16mat4
#define F float16_t
#else
#define V4 vec4
#define M4 mat4
#define F float
#endif

#define SRVGG_WEIGHT(index) V4(texelFetch(SRVGG_WEIGHTS, ivec2((index) % 256, (index) / 256), 0))

const ivec2 ksize = ivec2(3, 3);
const ivec2 offset = ksize / 2;
const ivec2 wg_size = ivec2(gl_WorkGroupSize);
const ivec2 isize = wg_size + ksize - 1;
shared V4 inp[isize.y][isize.x];
void hook() {
    const uvec2 local_xy = gl_LocalInvocationID.xy;
    ivec2 base = ivec2(gl_WorkGroupID) * wg_size;
    for (uint y = local_xy.y; y < isize.y; y += wg_size.y) {
        for (uint x = local_xy.x; x < isize.x; x += wg_size.x) {
            ivec2 input_pos = base + ivec2(x, y) - offset;
            inp[y][x] = V4(HOOKED_mul * texelFetch(HOOKED_raw, input_pos, 0));
        }
    }
    barrier();

    V4 res0 = SRVGG_WEIGHT(0);
    V4 res1 = SRVGG_WEIGHT(1);
    V4 res2 = SRVGG_WEIGHT(2);
    V4 res3 = SRVGG_WEIGHT(3);

    V4 i_0_0 = inp[local_xy.y + 0][local_xy.x + 0];
    V4 i_1_0 = inp[local_xy.y + 0][local_xy.x + 1];
    V4 i_2_0 = inp[local_xy.y + 0][local_xy.x + 2];
    V4 i_0_1 = inp[local_xy.y + 1][local_xy.x + 0];
    V4 i_1_1 = inp[local_xy.y + 1][local_xy.x + 1];
    V4 i_2_1 = inp[local_xy.y + 1][local_xy.x + 2];
    V4 i_0_2 = inp[local_xy.y + 2][local_xy.x + 0];
    V4 i_1_2 = inp[local_xy.y + 2][local_xy.x + 1];
    V4 i_2_2 = inp[local_xy.y + 2][local_xy.x + 2];

    res0 += M4(SRVGG_WEIGHT(4), SRVGG_WEIGHT(5), SRVGG_WEIGHT(6), SRVGG_WEIGHT(7)) * i_0_0;
    res0 += M4(SRVGG_WEIGHT(8), SRVGG_WEIGHT(9), SRVGG_WEIGHT(10), SRVGG_WEIGHT(7)) * i_1_0;
    res0 += M4(SRVGG_WEIGHT(11), SRVGG_WEIGHT(12), SRVGG_WEIGHT(13), SRVGG_WEIGHT(7)) * i_2_0;
    res0 += M4(SRVGG_WEIGHT(14), SRVGG_WEIGHT(15), SRVGG_WEIGHT(16), SRVGG_WEIGHT(7)) * i_0_1;
    res0 += M4(SRVGG_WEIGHT(17), SRVGG_WEIGHT(18), SRVGG_WEIGHT(19), SRVGG_WEIGHT(7)) * i_1_1;
    res0 += M4(SRVGG_WEIGHT(20), SRVGG_WEIGHT(21), SRVGG_WEIGHT(22), SRVGG_WEIGHT(7)) * i_2_1;
    res0 += M4(SRVGG_WEIGHT(23), SRVGG_WEIGHT(24), SRVGG_WEIGHT(25), SRVGG_WEIGHT(7)) * i_0_2;
    res0 += M4(SRVGG_WEIGHT(26), SRVGG_WEIGHT(27), SRVGG_WEIGHT(28), SRVGG_WEIGHT(7)) * i_1_2;
    res0 += M4(SRVGG_WEIGHT(29), SRVGG_WEIGHT(30), SRVGG_WEIGHT(31), SRVGG_WEIGHT(7)) * i_2_2;
    res1 += M4(SRVGG_WEIGHT(32), SRVGG_WEIGHT(33), SRVGG_WEIGHT(34), SRVGG_WEIGHT(7)) * i_0_0;
    res1 += M4(SRVGG_WEIGHT(35), SRVGG_WEIGHT(36), SRVGG_WEIGHT(37), SRVGG_WEIGHT(7)) * i_1_0;
    res1 += M4(SRVGG_WEIGHT(38), SRVGG_WEIGHT(39), SRVGG_WEIGHT(40), SRVGG_WEIGHT(7)) * i_2_0;
    res1 += M4(SRVGG_WEIGHT(41), SRVGG_WEIGHT(42), SRVGG_WEIGHT(43), SRVGG_WEIGHT(7)) * i_0_1;
    res1 += M4(SRVGG_WEIGHT(44), SRVGG_WEIGHT(45), SRVGG_WEIGHT(46), SRVGG_WEIGHT(7)) * i_1_1;
    res1 += M4(SRVGG_WEIGHT(47), SRVGG_WEIGHT(48), SRVGG_WEIGHT(49), SRVGG_WEIGHT(7)) * i_2_1;
    res1 += M4(SRVGG_WEIGHT(50), SRVGG_WEIGHT(51), SRVGG_WEIGHT(52), SRVGG_WEIGHT(7)) * i_0_2;
    res1 += M4(SRVGG_WEIGHT(53), SRVGG_WEIGHT(54), SRVGG_WEIGHT(55), SRVGG_WEIGHT(7)) * i_1_2;
    res1 += M4(SRVGG_WEIGHT(56), SRVGG_WEIGHT(57), SRVGG_WEIGHT(58), SRVGG_WEIGHT(7)) * i_2_2;
    res2 += M4(SRVGG_WEIGHT(59), SRVGG_WEIGHT(60), SRVGG_WEIGHT(61), SRVGG_WEIGHT(7)) * i_0_0;
    res2 += M4(SRVGG_WEIGHT(62), SRVGG_WEIGHT(63), SRVGG_WEIGHT(64), SRVGG_WEIGHT(7)) * i_1_0;
    res2 += M4(SRVGG_WEIGHT(65), SRVGG_WEIGHT(66), SRVGG_WEIGHT(67), SRVGG_WEIGHT(7)) * i_2_0;
    res2 += M4(SRVGG_WEIGHT(68), SRVGG_WEIGHT(69), SRVGG_WEIGHT(70), SRVGG_WEIGHT(7)) * i_0_1;
    res2 += M4(SRVGG_WEIGHT(71), SRVGG_WEIGHT(72), SRVGG_WEIGHT(73), SRVGG_WEIGHT(7)) * i_1_1;
    res2 += M4(SRVGG_WEIGHT(74), SRVGG_WEIGHT(75), SRVGG_WEIGHT(76), SRVGG_WEIGHT(7)) * i_2_1;
    res2 += M4(SRVGG_WEIGHT(77), SRVGG_WEIGHT(78), SRVGG_WEIGHT(79), SRVGG_WEIGHT(7)) * i_0_2;
    res2 += M4(SRVGG_WEIGHT(80), SRVGG_WEIGHT(81), SRVGG_WEIGHT(82), SRVGG_WEIGHT(7)) * i_1_2;
    res2 += M4(SRVGG_WEIGHT(83), SRVGG_WEIGHT(84), SRVGG_WEIGHT(85), SRVGG_WEIGHT(7)) * i_2_2;
    res3 += M4(SRVGG_WEIGHT(86), SRVGG_WEIGHT(87), SRVGG_WEIGHT(88), SRVGG_WEIGHT(7)) * i_0_0;
    res3 += M4(SRVGG_WEIGHT(89), SRVGG_WEIGHT(90), SRVGG_WEIGHT(91), SRVGG_WEIGHT(7)) * i_1_0;
    res3 += M4(SRVGG_WEIGHT(92), SRVGG_WEIGHT(93), SRVGG_WEIGHT(94), SRVGG_WEIGHT(7)) * i_2_0;
    res3 += M4(SRVGG_WEIGHT(95), SRVGG_WEIGHT(96), SRVGG_WEIGHT(97), SRVGG_WEIGHT(7)) * i_0_1;
    res3 += M4(SRVGG_WEIGHT(98), SRVGG_WEIGHT(99), SRVGG_WEIGHT(100), SRVGG_WEIGHT(7)) * i_1_1;
    res3 += M4(SRVGG_WEIGHT(101), SRVGG_WEIGHT(102), SRVGG_WEIGHT(103), SRVGG_WEIGHT(7)) * i_2_1;
    res3 += M4(SRVGG_WEIGHT(104), SRVGG_WEIGHT(105), SRVGG_WEIGHT(106), SRVGG_WEIGHT(7)) * i_0_2;
    res3 += M4(SRVGG_WEIGHT(107), SRVGG_WEIGHT(108), SRVGG_WEIGHT(109), SRVGG_WEIGHT(7)) * i_1_2;
    res3 += M4(SRVGG_WEIGHT(110), SRVGG_WEIGHT(111), SRVGG_WEIGHT(112), SRVGG_WEIGHT(7)) * i_2_2;

    ivec2 obase = ivec2(gl_GlobalInvocationID) * ivec2(2, 2);
    V4 s0 = SRVGG_WEIGHT(113);
    res0 = max(res0, V4(0.0)) + s0 * min(res0, V4(0.0));
    imageStore(out_image, obase + ivec2(0, 0), res0);
    V4 s1 = SRVGG_WEIGHT(114);
    res1 = max(res1, V4(0.0)) + s1 * min(res1, V4(0.0));
    imageStore(out_image, obase + ivec2(1, 0), res1);
    V4 s2 = SRVGG_WEIGHT(115);
    res2 = max(res2, V4(0.0)) + s2 * min(res2, V4(0.0));
    imageStore(out_image, obase + ivec2(0, 1), res2);
    V4 s3 = SRVGG_WEIGHT(116);
    res3 = max(res3, V4(0.0)) + s3 * min(res3, V4(0.0));
    imageStore(out_image, obase + ivec2(1, 1), res3);
}

//!HOOK MAIN
//!BIND conv0
//!BIND SRVGG_WEIGHTS
//!SAVE conv1
//!DESC [k7_modernAnime_FHD_x2_TEX] conv1+PReLU
//!WIDTH HOOKED.w 2.0 *
//!HEIGHT HOOKED.h 2.0 *
//!WHEN OUTPUT.w HOOKED.w 1.2 * > OUTPUT.h HOOKED.h 1.2 * > *
//!COMPONENTS 4
//!COMPUTE 16 16 8 8

#ifdef GL_EXT_shader_explicit_arithmetic_types_float16
#extension GL_EXT_shader_explicit_arithmetic_types_float16 : enable
#define V4 f16vec4
#define M4 f16mat4
#define F float16_t
#else
#define V4 vec4
#define M4 mat4
#define F float
#endif

#define SRVGG_WEIGHT(index) V4(texelFetch(SRVGG_WEIGHTS, ivec2((index) % 256, (index) / 256), 0))

const ivec2 ksize = ivec2(3, 3);
const ivec2 offset = ksize / 2;
const ivec2 wg_size = ivec2(gl_WorkGroupSize);
const ivec2 isize = wg_size + ksize - 1;
shared V4 inp[4][isize.y][isize.x];
void hook() {
    const uvec2 local_xy = gl_LocalInvocationID.xy;
    ivec2 base = ivec2(gl_WorkGroupID) * wg_size;
    for (uint y = local_xy.y; y < isize.y; y += wg_size.y) {
        for (uint x = local_xy.x; x < isize.x; x += wg_size.x) {
            ivec2 input_pixel = base + ivec2(x, y) - offset;
            inp[0][y][x] = V4(conv0_mul * texelFetch(conv0_raw, input_pixel * ivec2(2, 2) + ivec2(0, 0), 0));
            inp[1][y][x] = V4(conv0_mul * texelFetch(conv0_raw, input_pixel * ivec2(2, 2) + ivec2(1, 0), 0));
            inp[2][y][x] = V4(conv0_mul * texelFetch(conv0_raw, input_pixel * ivec2(2, 2) + ivec2(0, 1), 0));
            inp[3][y][x] = V4(conv0_mul * texelFetch(conv0_raw, input_pixel * ivec2(2, 2) + ivec2(1, 1), 0));
        }
    }
    barrier();

    V4 res0 = SRVGG_WEIGHT(117);
    V4 res1 = SRVGG_WEIGHT(118);
    V4 res2 = SRVGG_WEIGHT(119);
    V4 res3 = SRVGG_WEIGHT(120);

    V4 i0_0_0 = inp[0][local_xy.y + 0][local_xy.x + 0];
    V4 i0_1_0 = inp[0][local_xy.y + 0][local_xy.x + 1];
    V4 i0_2_0 = inp[0][local_xy.y + 0][local_xy.x + 2];
    V4 i0_0_1 = inp[0][local_xy.y + 1][local_xy.x + 0];
    V4 i0_1_1 = inp[0][local_xy.y + 1][local_xy.x + 1];
    V4 i0_2_1 = inp[0][local_xy.y + 1][local_xy.x + 2];
    V4 i0_0_2 = inp[0][local_xy.y + 2][local_xy.x + 0];
    V4 i0_1_2 = inp[0][local_xy.y + 2][local_xy.x + 1];
    V4 i0_2_2 = inp[0][local_xy.y + 2][local_xy.x + 2];
    res0 += M4(SRVGG_WEIGHT(121), SRVGG_WEIGHT(122), SRVGG_WEIGHT(123), SRVGG_WEIGHT(124)) * i0_0_0;
    res0 += M4(SRVGG_WEIGHT(125), SRVGG_WEIGHT(126), SRVGG_WEIGHT(127), SRVGG_WEIGHT(128)) * i0_1_0;
    res0 += M4(SRVGG_WEIGHT(129), SRVGG_WEIGHT(130), SRVGG_WEIGHT(131), SRVGG_WEIGHT(132)) * i0_2_0;
    res0 += M4(SRVGG_WEIGHT(133), SRVGG_WEIGHT(134), SRVGG_WEIGHT(135), SRVGG_WEIGHT(136)) * i0_0_1;
    res0 += M4(SRVGG_WEIGHT(137), SRVGG_WEIGHT(138), SRVGG_WEIGHT(139), SRVGG_WEIGHT(140)) * i0_1_1;
    res0 += M4(SRVGG_WEIGHT(141), SRVGG_WEIGHT(142), SRVGG_WEIGHT(143), SRVGG_WEIGHT(144)) * i0_2_1;
    res0 += M4(SRVGG_WEIGHT(145), SRVGG_WEIGHT(146), SRVGG_WEIGHT(147), SRVGG_WEIGHT(148)) * i0_0_2;
    res0 += M4(SRVGG_WEIGHT(149), SRVGG_WEIGHT(150), SRVGG_WEIGHT(151), SRVGG_WEIGHT(152)) * i0_1_2;
    res0 += M4(SRVGG_WEIGHT(153), SRVGG_WEIGHT(154), SRVGG_WEIGHT(155), SRVGG_WEIGHT(156)) * i0_2_2;
    res1 += M4(SRVGG_WEIGHT(157), SRVGG_WEIGHT(158), SRVGG_WEIGHT(159), SRVGG_WEIGHT(160)) * i0_0_0;
    res1 += M4(SRVGG_WEIGHT(161), SRVGG_WEIGHT(162), SRVGG_WEIGHT(163), SRVGG_WEIGHT(164)) * i0_1_0;
    res1 += M4(SRVGG_WEIGHT(165), SRVGG_WEIGHT(166), SRVGG_WEIGHT(167), SRVGG_WEIGHT(168)) * i0_2_0;
    res1 += M4(SRVGG_WEIGHT(169), SRVGG_WEIGHT(170), SRVGG_WEIGHT(171), SRVGG_WEIGHT(172)) * i0_0_1;
    res1 += M4(SRVGG_WEIGHT(173), SRVGG_WEIGHT(174), SRVGG_WEIGHT(175), SRVGG_WEIGHT(176)) * i0_1_1;
    res1 += M4(SRVGG_WEIGHT(177), SRVGG_WEIGHT(178), SRVGG_WEIGHT(179), SRVGG_WEIGHT(180)) * i0_2_1;
    res1 += M4(SRVGG_WEIGHT(181), SRVGG_WEIGHT(182), SRVGG_WEIGHT(183), SRVGG_WEIGHT(184)) * i0_0_2;
    res1 += M4(SRVGG_WEIGHT(185), SRVGG_WEIGHT(186), SRVGG_WEIGHT(187), SRVGG_WEIGHT(188)) * i0_1_2;
    res1 += M4(SRVGG_WEIGHT(189), SRVGG_WEIGHT(190), SRVGG_WEIGHT(191), SRVGG_WEIGHT(192)) * i0_2_2;
    res2 += M4(SRVGG_WEIGHT(193), SRVGG_WEIGHT(194), SRVGG_WEIGHT(195), SRVGG_WEIGHT(196)) * i0_0_0;
    res2 += M4(SRVGG_WEIGHT(197), SRVGG_WEIGHT(198), SRVGG_WEIGHT(199), SRVGG_WEIGHT(200)) * i0_1_0;
    res2 += M4(SRVGG_WEIGHT(201), SRVGG_WEIGHT(202), SRVGG_WEIGHT(203), SRVGG_WEIGHT(204)) * i0_2_0;
    res2 += M4(SRVGG_WEIGHT(205), SRVGG_WEIGHT(206), SRVGG_WEIGHT(207), SRVGG_WEIGHT(208)) * i0_0_1;
    res2 += M4(SRVGG_WEIGHT(209), SRVGG_WEIGHT(210), SRVGG_WEIGHT(211), SRVGG_WEIGHT(212)) * i0_1_1;
    res2 += M4(SRVGG_WEIGHT(213), SRVGG_WEIGHT(214), SRVGG_WEIGHT(215), SRVGG_WEIGHT(216)) * i0_2_1;
    res2 += M4(SRVGG_WEIGHT(217), SRVGG_WEIGHT(218), SRVGG_WEIGHT(219), SRVGG_WEIGHT(220)) * i0_0_2;
    res2 += M4(SRVGG_WEIGHT(221), SRVGG_WEIGHT(222), SRVGG_WEIGHT(223), SRVGG_WEIGHT(224)) * i0_1_2;
    res2 += M4(SRVGG_WEIGHT(225), SRVGG_WEIGHT(226), SRVGG_WEIGHT(227), SRVGG_WEIGHT(228)) * i0_2_2;
    res3 += M4(SRVGG_WEIGHT(229), SRVGG_WEIGHT(230), SRVGG_WEIGHT(231), SRVGG_WEIGHT(232)) * i0_0_0;
    res3 += M4(SRVGG_WEIGHT(233), SRVGG_WEIGHT(234), SRVGG_WEIGHT(235), SRVGG_WEIGHT(236)) * i0_1_0;
    res3 += M4(SRVGG_WEIGHT(237), SRVGG_WEIGHT(238), SRVGG_WEIGHT(239), SRVGG_WEIGHT(240)) * i0_2_0;
    res3 += M4(SRVGG_WEIGHT(241), SRVGG_WEIGHT(242), SRVGG_WEIGHT(243), SRVGG_WEIGHT(244)) * i0_0_1;
    res3 += M4(SRVGG_WEIGHT(245), SRVGG_WEIGHT(246), SRVGG_WEIGHT(247), SRVGG_WEIGHT(248)) * i0_1_1;
    res3 += M4(SRVGG_WEIGHT(249), SRVGG_WEIGHT(250), SRVGG_WEIGHT(251), SRVGG_WEIGHT(252)) * i0_2_1;
    res3 += M4(SRVGG_WEIGHT(253), SRVGG_WEIGHT(254), SRVGG_WEIGHT(255), SRVGG_WEIGHT(256)) * i0_0_2;
    res3 += M4(SRVGG_WEIGHT(257), SRVGG_WEIGHT(258), SRVGG_WEIGHT(259), SRVGG_WEIGHT(260)) * i0_1_2;
    res3 += M4(SRVGG_WEIGHT(261), SRVGG_WEIGHT(262), SRVGG_WEIGHT(263), SRVGG_WEIGHT(264)) * i0_2_2;

    V4 i1_0_0 = inp[1][local_xy.y + 0][local_xy.x + 0];
    V4 i1_1_0 = inp[1][local_xy.y + 0][local_xy.x + 1];
    V4 i1_2_0 = inp[1][local_xy.y + 0][local_xy.x + 2];
    V4 i1_0_1 = inp[1][local_xy.y + 1][local_xy.x + 0];
    V4 i1_1_1 = inp[1][local_xy.y + 1][local_xy.x + 1];
    V4 i1_2_1 = inp[1][local_xy.y + 1][local_xy.x + 2];
    V4 i1_0_2 = inp[1][local_xy.y + 2][local_xy.x + 0];
    V4 i1_1_2 = inp[1][local_xy.y + 2][local_xy.x + 1];
    V4 i1_2_2 = inp[1][local_xy.y + 2][local_xy.x + 2];
    res0 += M4(SRVGG_WEIGHT(265), SRVGG_WEIGHT(266), SRVGG_WEIGHT(267), SRVGG_WEIGHT(268)) * i1_0_0;
    res0 += M4(SRVGG_WEIGHT(269), SRVGG_WEIGHT(270), SRVGG_WEIGHT(271), SRVGG_WEIGHT(272)) * i1_1_0;
    res0 += M4(SRVGG_WEIGHT(273), SRVGG_WEIGHT(274), SRVGG_WEIGHT(275), SRVGG_WEIGHT(276)) * i1_2_0;
    res0 += M4(SRVGG_WEIGHT(277), SRVGG_WEIGHT(278), SRVGG_WEIGHT(279), SRVGG_WEIGHT(280)) * i1_0_1;
    res0 += M4(SRVGG_WEIGHT(281), SRVGG_WEIGHT(282), SRVGG_WEIGHT(283), SRVGG_WEIGHT(284)) * i1_1_1;
    res0 += M4(SRVGG_WEIGHT(285), SRVGG_WEIGHT(286), SRVGG_WEIGHT(287), SRVGG_WEIGHT(288)) * i1_2_1;
    res0 += M4(SRVGG_WEIGHT(289), SRVGG_WEIGHT(290), SRVGG_WEIGHT(291), SRVGG_WEIGHT(292)) * i1_0_2;
    res0 += M4(SRVGG_WEIGHT(293), SRVGG_WEIGHT(294), SRVGG_WEIGHT(295), SRVGG_WEIGHT(296)) * i1_1_2;
    res0 += M4(SRVGG_WEIGHT(297), SRVGG_WEIGHT(298), SRVGG_WEIGHT(299), SRVGG_WEIGHT(300)) * i1_2_2;
    res1 += M4(SRVGG_WEIGHT(301), SRVGG_WEIGHT(302), SRVGG_WEIGHT(303), SRVGG_WEIGHT(304)) * i1_0_0;
    res1 += M4(SRVGG_WEIGHT(305), SRVGG_WEIGHT(306), SRVGG_WEIGHT(307), SRVGG_WEIGHT(308)) * i1_1_0;
    res1 += M4(SRVGG_WEIGHT(309), SRVGG_WEIGHT(310), SRVGG_WEIGHT(311), SRVGG_WEIGHT(312)) * i1_2_0;
    res1 += M4(SRVGG_WEIGHT(313), SRVGG_WEIGHT(314), SRVGG_WEIGHT(315), SRVGG_WEIGHT(316)) * i1_0_1;
    res1 += M4(SRVGG_WEIGHT(317), SRVGG_WEIGHT(318), SRVGG_WEIGHT(319), SRVGG_WEIGHT(320)) * i1_1_1;
    res1 += M4(SRVGG_WEIGHT(321), SRVGG_WEIGHT(322), SRVGG_WEIGHT(323), SRVGG_WEIGHT(324)) * i1_2_1;
    res1 += M4(SRVGG_WEIGHT(325), SRVGG_WEIGHT(326), SRVGG_WEIGHT(327), SRVGG_WEIGHT(328)) * i1_0_2;
    res1 += M4(SRVGG_WEIGHT(329), SRVGG_WEIGHT(330), SRVGG_WEIGHT(331), SRVGG_WEIGHT(332)) * i1_1_2;
    res1 += M4(SRVGG_WEIGHT(333), SRVGG_WEIGHT(334), SRVGG_WEIGHT(335), SRVGG_WEIGHT(336)) * i1_2_2;
    res2 += M4(SRVGG_WEIGHT(337), SRVGG_WEIGHT(338), SRVGG_WEIGHT(339), SRVGG_WEIGHT(340)) * i1_0_0;
    res2 += M4(SRVGG_WEIGHT(341), SRVGG_WEIGHT(342), SRVGG_WEIGHT(343), SRVGG_WEIGHT(344)) * i1_1_0;
    res2 += M4(SRVGG_WEIGHT(345), SRVGG_WEIGHT(346), SRVGG_WEIGHT(347), SRVGG_WEIGHT(348)) * i1_2_0;
    res2 += M4(SRVGG_WEIGHT(349), SRVGG_WEIGHT(350), SRVGG_WEIGHT(351), SRVGG_WEIGHT(352)) * i1_0_1;
    res2 += M4(SRVGG_WEIGHT(353), SRVGG_WEIGHT(354), SRVGG_WEIGHT(355), SRVGG_WEIGHT(356)) * i1_1_1;
    res2 += M4(SRVGG_WEIGHT(357), SRVGG_WEIGHT(358), SRVGG_WEIGHT(359), SRVGG_WEIGHT(360)) * i1_2_1;
    res2 += M4(SRVGG_WEIGHT(361), SRVGG_WEIGHT(362), SRVGG_WEIGHT(363), SRVGG_WEIGHT(364)) * i1_0_2;
    res2 += M4(SRVGG_WEIGHT(365), SRVGG_WEIGHT(366), SRVGG_WEIGHT(367), SRVGG_WEIGHT(368)) * i1_1_2;
    res2 += M4(SRVGG_WEIGHT(369), SRVGG_WEIGHT(370), SRVGG_WEIGHT(371), SRVGG_WEIGHT(372)) * i1_2_2;
    res3 += M4(SRVGG_WEIGHT(373), SRVGG_WEIGHT(374), SRVGG_WEIGHT(375), SRVGG_WEIGHT(376)) * i1_0_0;
    res3 += M4(SRVGG_WEIGHT(377), SRVGG_WEIGHT(378), SRVGG_WEIGHT(379), SRVGG_WEIGHT(380)) * i1_1_0;
    res3 += M4(SRVGG_WEIGHT(381), SRVGG_WEIGHT(382), SRVGG_WEIGHT(383), SRVGG_WEIGHT(384)) * i1_2_0;
    res3 += M4(SRVGG_WEIGHT(385), SRVGG_WEIGHT(386), SRVGG_WEIGHT(387), SRVGG_WEIGHT(388)) * i1_0_1;
    res3 += M4(SRVGG_WEIGHT(389), SRVGG_WEIGHT(390), SRVGG_WEIGHT(391), SRVGG_WEIGHT(392)) * i1_1_1;
    res3 += M4(SRVGG_WEIGHT(393), SRVGG_WEIGHT(394), SRVGG_WEIGHT(395), SRVGG_WEIGHT(396)) * i1_2_1;
    res3 += M4(SRVGG_WEIGHT(397), SRVGG_WEIGHT(398), SRVGG_WEIGHT(399), SRVGG_WEIGHT(400)) * i1_0_2;
    res3 += M4(SRVGG_WEIGHT(401), SRVGG_WEIGHT(402), SRVGG_WEIGHT(403), SRVGG_WEIGHT(404)) * i1_1_2;
    res3 += M4(SRVGG_WEIGHT(405), SRVGG_WEIGHT(406), SRVGG_WEIGHT(407), SRVGG_WEIGHT(408)) * i1_2_2;

    V4 i2_0_0 = inp[2][local_xy.y + 0][local_xy.x + 0];
    V4 i2_1_0 = inp[2][local_xy.y + 0][local_xy.x + 1];
    V4 i2_2_0 = inp[2][local_xy.y + 0][local_xy.x + 2];
    V4 i2_0_1 = inp[2][local_xy.y + 1][local_xy.x + 0];
    V4 i2_1_1 = inp[2][local_xy.y + 1][local_xy.x + 1];
    V4 i2_2_1 = inp[2][local_xy.y + 1][local_xy.x + 2];
    V4 i2_0_2 = inp[2][local_xy.y + 2][local_xy.x + 0];
    V4 i2_1_2 = inp[2][local_xy.y + 2][local_xy.x + 1];
    V4 i2_2_2 = inp[2][local_xy.y + 2][local_xy.x + 2];
    res0 += M4(SRVGG_WEIGHT(409), SRVGG_WEIGHT(410), SRVGG_WEIGHT(411), SRVGG_WEIGHT(412)) * i2_0_0;
    res0 += M4(SRVGG_WEIGHT(413), SRVGG_WEIGHT(414), SRVGG_WEIGHT(415), SRVGG_WEIGHT(416)) * i2_1_0;
    res0 += M4(SRVGG_WEIGHT(417), SRVGG_WEIGHT(418), SRVGG_WEIGHT(419), SRVGG_WEIGHT(420)) * i2_2_0;
    res0 += M4(SRVGG_WEIGHT(421), SRVGG_WEIGHT(422), SRVGG_WEIGHT(423), SRVGG_WEIGHT(424)) * i2_0_1;
    res0 += M4(SRVGG_WEIGHT(425), SRVGG_WEIGHT(426), SRVGG_WEIGHT(427), SRVGG_WEIGHT(428)) * i2_1_1;
    res0 += M4(SRVGG_WEIGHT(429), SRVGG_WEIGHT(430), SRVGG_WEIGHT(431), SRVGG_WEIGHT(432)) * i2_2_1;
    res0 += M4(SRVGG_WEIGHT(433), SRVGG_WEIGHT(434), SRVGG_WEIGHT(435), SRVGG_WEIGHT(436)) * i2_0_2;
    res0 += M4(SRVGG_WEIGHT(437), SRVGG_WEIGHT(438), SRVGG_WEIGHT(439), SRVGG_WEIGHT(440)) * i2_1_2;
    res0 += M4(SRVGG_WEIGHT(441), SRVGG_WEIGHT(442), SRVGG_WEIGHT(443), SRVGG_WEIGHT(444)) * i2_2_2;
    res1 += M4(SRVGG_WEIGHT(445), SRVGG_WEIGHT(446), SRVGG_WEIGHT(447), SRVGG_WEIGHT(448)) * i2_0_0;
    res1 += M4(SRVGG_WEIGHT(449), SRVGG_WEIGHT(450), SRVGG_WEIGHT(451), SRVGG_WEIGHT(452)) * i2_1_0;
    res1 += M4(SRVGG_WEIGHT(453), SRVGG_WEIGHT(454), SRVGG_WEIGHT(455), SRVGG_WEIGHT(456)) * i2_2_0;
    res1 += M4(SRVGG_WEIGHT(457), SRVGG_WEIGHT(458), SRVGG_WEIGHT(459), SRVGG_WEIGHT(460)) * i2_0_1;
    res1 += M4(SRVGG_WEIGHT(461), SRVGG_WEIGHT(462), SRVGG_WEIGHT(463), SRVGG_WEIGHT(464)) * i2_1_1;
    res1 += M4(SRVGG_WEIGHT(465), SRVGG_WEIGHT(466), SRVGG_WEIGHT(467), SRVGG_WEIGHT(468)) * i2_2_1;
    res1 += M4(SRVGG_WEIGHT(469), SRVGG_WEIGHT(470), SRVGG_WEIGHT(471), SRVGG_WEIGHT(472)) * i2_0_2;
    res1 += M4(SRVGG_WEIGHT(473), SRVGG_WEIGHT(474), SRVGG_WEIGHT(475), SRVGG_WEIGHT(476)) * i2_1_2;
    res1 += M4(SRVGG_WEIGHT(477), SRVGG_WEIGHT(478), SRVGG_WEIGHT(479), SRVGG_WEIGHT(480)) * i2_2_2;
    res2 += M4(SRVGG_WEIGHT(481), SRVGG_WEIGHT(482), SRVGG_WEIGHT(483), SRVGG_WEIGHT(484)) * i2_0_0;
    res2 += M4(SRVGG_WEIGHT(485), SRVGG_WEIGHT(486), SRVGG_WEIGHT(487), SRVGG_WEIGHT(488)) * i2_1_0;
    res2 += M4(SRVGG_WEIGHT(489), SRVGG_WEIGHT(490), SRVGG_WEIGHT(491), SRVGG_WEIGHT(492)) * i2_2_0;
    res2 += M4(SRVGG_WEIGHT(493), SRVGG_WEIGHT(494), SRVGG_WEIGHT(495), SRVGG_WEIGHT(496)) * i2_0_1;
    res2 += M4(SRVGG_WEIGHT(497), SRVGG_WEIGHT(498), SRVGG_WEIGHT(499), SRVGG_WEIGHT(500)) * i2_1_1;
    res2 += M4(SRVGG_WEIGHT(501), SRVGG_WEIGHT(502), SRVGG_WEIGHT(503), SRVGG_WEIGHT(504)) * i2_2_1;
    res2 += M4(SRVGG_WEIGHT(505), SRVGG_WEIGHT(506), SRVGG_WEIGHT(507), SRVGG_WEIGHT(508)) * i2_0_2;
    res2 += M4(SRVGG_WEIGHT(509), SRVGG_WEIGHT(510), SRVGG_WEIGHT(511), SRVGG_WEIGHT(512)) * i2_1_2;
    res2 += M4(SRVGG_WEIGHT(513), SRVGG_WEIGHT(514), SRVGG_WEIGHT(515), SRVGG_WEIGHT(516)) * i2_2_2;
    res3 += M4(SRVGG_WEIGHT(517), SRVGG_WEIGHT(518), SRVGG_WEIGHT(519), SRVGG_WEIGHT(520)) * i2_0_0;
    res3 += M4(SRVGG_WEIGHT(521), SRVGG_WEIGHT(522), SRVGG_WEIGHT(523), SRVGG_WEIGHT(524)) * i2_1_0;
    res3 += M4(SRVGG_WEIGHT(525), SRVGG_WEIGHT(526), SRVGG_WEIGHT(527), SRVGG_WEIGHT(528)) * i2_2_0;
    res3 += M4(SRVGG_WEIGHT(529), SRVGG_WEIGHT(530), SRVGG_WEIGHT(531), SRVGG_WEIGHT(532)) * i2_0_1;
    res3 += M4(SRVGG_WEIGHT(533), SRVGG_WEIGHT(534), SRVGG_WEIGHT(535), SRVGG_WEIGHT(536)) * i2_1_1;
    res3 += M4(SRVGG_WEIGHT(537), SRVGG_WEIGHT(538), SRVGG_WEIGHT(539), SRVGG_WEIGHT(540)) * i2_2_1;
    res3 += M4(SRVGG_WEIGHT(541), SRVGG_WEIGHT(542), SRVGG_WEIGHT(543), SRVGG_WEIGHT(544)) * i2_0_2;
    res3 += M4(SRVGG_WEIGHT(545), SRVGG_WEIGHT(546), SRVGG_WEIGHT(547), SRVGG_WEIGHT(548)) * i2_1_2;
    res3 += M4(SRVGG_WEIGHT(549), SRVGG_WEIGHT(550), SRVGG_WEIGHT(551), SRVGG_WEIGHT(552)) * i2_2_2;

    V4 i3_0_0 = inp[3][local_xy.y + 0][local_xy.x + 0];
    V4 i3_1_0 = inp[3][local_xy.y + 0][local_xy.x + 1];
    V4 i3_2_0 = inp[3][local_xy.y + 0][local_xy.x + 2];
    V4 i3_0_1 = inp[3][local_xy.y + 1][local_xy.x + 0];
    V4 i3_1_1 = inp[3][local_xy.y + 1][local_xy.x + 1];
    V4 i3_2_1 = inp[3][local_xy.y + 1][local_xy.x + 2];
    V4 i3_0_2 = inp[3][local_xy.y + 2][local_xy.x + 0];
    V4 i3_1_2 = inp[3][local_xy.y + 2][local_xy.x + 1];
    V4 i3_2_2 = inp[3][local_xy.y + 2][local_xy.x + 2];
    res0 += M4(SRVGG_WEIGHT(553), SRVGG_WEIGHT(554), SRVGG_WEIGHT(555), SRVGG_WEIGHT(556)) * i3_0_0;
    res0 += M4(SRVGG_WEIGHT(557), SRVGG_WEIGHT(558), SRVGG_WEIGHT(559), SRVGG_WEIGHT(560)) * i3_1_0;
    res0 += M4(SRVGG_WEIGHT(561), SRVGG_WEIGHT(562), SRVGG_WEIGHT(563), SRVGG_WEIGHT(564)) * i3_2_0;
    res0 += M4(SRVGG_WEIGHT(565), SRVGG_WEIGHT(566), SRVGG_WEIGHT(567), SRVGG_WEIGHT(568)) * i3_0_1;
    res0 += M4(SRVGG_WEIGHT(569), SRVGG_WEIGHT(570), SRVGG_WEIGHT(571), SRVGG_WEIGHT(572)) * i3_1_1;
    res0 += M4(SRVGG_WEIGHT(573), SRVGG_WEIGHT(574), SRVGG_WEIGHT(575), SRVGG_WEIGHT(576)) * i3_2_1;
    res0 += M4(SRVGG_WEIGHT(577), SRVGG_WEIGHT(578), SRVGG_WEIGHT(579), SRVGG_WEIGHT(580)) * i3_0_2;
    res0 += M4(SRVGG_WEIGHT(581), SRVGG_WEIGHT(582), SRVGG_WEIGHT(583), SRVGG_WEIGHT(584)) * i3_1_2;
    res0 += M4(SRVGG_WEIGHT(585), SRVGG_WEIGHT(586), SRVGG_WEIGHT(587), SRVGG_WEIGHT(588)) * i3_2_2;
    res1 += M4(SRVGG_WEIGHT(589), SRVGG_WEIGHT(590), SRVGG_WEIGHT(591), SRVGG_WEIGHT(592)) * i3_0_0;
    res1 += M4(SRVGG_WEIGHT(593), SRVGG_WEIGHT(594), SRVGG_WEIGHT(595), SRVGG_WEIGHT(596)) * i3_1_0;
    res1 += M4(SRVGG_WEIGHT(597), SRVGG_WEIGHT(598), SRVGG_WEIGHT(599), SRVGG_WEIGHT(600)) * i3_2_0;
    res1 += M4(SRVGG_WEIGHT(601), SRVGG_WEIGHT(602), SRVGG_WEIGHT(603), SRVGG_WEIGHT(604)) * i3_0_1;
    res1 += M4(SRVGG_WEIGHT(605), SRVGG_WEIGHT(606), SRVGG_WEIGHT(607), SRVGG_WEIGHT(608)) * i3_1_1;
    res1 += M4(SRVGG_WEIGHT(609), SRVGG_WEIGHT(610), SRVGG_WEIGHT(611), SRVGG_WEIGHT(612)) * i3_2_1;
    res1 += M4(SRVGG_WEIGHT(613), SRVGG_WEIGHT(614), SRVGG_WEIGHT(615), SRVGG_WEIGHT(616)) * i3_0_2;
    res1 += M4(SRVGG_WEIGHT(617), SRVGG_WEIGHT(618), SRVGG_WEIGHT(619), SRVGG_WEIGHT(620)) * i3_1_2;
    res1 += M4(SRVGG_WEIGHT(621), SRVGG_WEIGHT(622), SRVGG_WEIGHT(623), SRVGG_WEIGHT(624)) * i3_2_2;
    res2 += M4(SRVGG_WEIGHT(625), SRVGG_WEIGHT(626), SRVGG_WEIGHT(627), SRVGG_WEIGHT(628)) * i3_0_0;
    res2 += M4(SRVGG_WEIGHT(629), SRVGG_WEIGHT(630), SRVGG_WEIGHT(631), SRVGG_WEIGHT(632)) * i3_1_0;
    res2 += M4(SRVGG_WEIGHT(633), SRVGG_WEIGHT(634), SRVGG_WEIGHT(635), SRVGG_WEIGHT(636)) * i3_2_0;
    res2 += M4(SRVGG_WEIGHT(637), SRVGG_WEIGHT(638), SRVGG_WEIGHT(639), SRVGG_WEIGHT(640)) * i3_0_1;
    res2 += M4(SRVGG_WEIGHT(641), SRVGG_WEIGHT(642), SRVGG_WEIGHT(643), SRVGG_WEIGHT(644)) * i3_1_1;
    res2 += M4(SRVGG_WEIGHT(645), SRVGG_WEIGHT(646), SRVGG_WEIGHT(647), SRVGG_WEIGHT(648)) * i3_2_1;
    res2 += M4(SRVGG_WEIGHT(649), SRVGG_WEIGHT(650), SRVGG_WEIGHT(651), SRVGG_WEIGHT(652)) * i3_0_2;
    res2 += M4(SRVGG_WEIGHT(653), SRVGG_WEIGHT(654), SRVGG_WEIGHT(655), SRVGG_WEIGHT(656)) * i3_1_2;
    res2 += M4(SRVGG_WEIGHT(657), SRVGG_WEIGHT(658), SRVGG_WEIGHT(659), SRVGG_WEIGHT(660)) * i3_2_2;
    res3 += M4(SRVGG_WEIGHT(661), SRVGG_WEIGHT(662), SRVGG_WEIGHT(663), SRVGG_WEIGHT(664)) * i3_0_0;
    res3 += M4(SRVGG_WEIGHT(665), SRVGG_WEIGHT(666), SRVGG_WEIGHT(667), SRVGG_WEIGHT(668)) * i3_1_0;
    res3 += M4(SRVGG_WEIGHT(669), SRVGG_WEIGHT(670), SRVGG_WEIGHT(671), SRVGG_WEIGHT(672)) * i3_2_0;
    res3 += M4(SRVGG_WEIGHT(673), SRVGG_WEIGHT(674), SRVGG_WEIGHT(675), SRVGG_WEIGHT(676)) * i3_0_1;
    res3 += M4(SRVGG_WEIGHT(677), SRVGG_WEIGHT(678), SRVGG_WEIGHT(679), SRVGG_WEIGHT(680)) * i3_1_1;
    res3 += M4(SRVGG_WEIGHT(681), SRVGG_WEIGHT(682), SRVGG_WEIGHT(683), SRVGG_WEIGHT(684)) * i3_2_1;
    res3 += M4(SRVGG_WEIGHT(685), SRVGG_WEIGHT(686), SRVGG_WEIGHT(687), SRVGG_WEIGHT(688)) * i3_0_2;
    res3 += M4(SRVGG_WEIGHT(689), SRVGG_WEIGHT(690), SRVGG_WEIGHT(691), SRVGG_WEIGHT(692)) * i3_1_2;
    res3 += M4(SRVGG_WEIGHT(693), SRVGG_WEIGHT(694), SRVGG_WEIGHT(695), SRVGG_WEIGHT(696)) * i3_2_2;

    ivec2 obase = ivec2(gl_GlobalInvocationID) * ivec2(2, 2);
    V4 s0 = SRVGG_WEIGHT(697);
    res0 = max(res0, V4(0.0)) + s0 * min(res0, V4(0.0));
    imageStore(out_image, obase + ivec2(0, 0), res0);
    V4 s1 = SRVGG_WEIGHT(698);
    res1 = max(res1, V4(0.0)) + s1 * min(res1, V4(0.0));
    imageStore(out_image, obase + ivec2(1, 0), res1);
    V4 s2 = SRVGG_WEIGHT(699);
    res2 = max(res2, V4(0.0)) + s2 * min(res2, V4(0.0));
    imageStore(out_image, obase + ivec2(0, 1), res2);
    V4 s3 = SRVGG_WEIGHT(700);
    res3 = max(res3, V4(0.0)) + s3 * min(res3, V4(0.0));
    imageStore(out_image, obase + ivec2(1, 1), res3);
}

//!HOOK MAIN
//!BIND conv1
//!BIND SRVGG_WEIGHTS
//!SAVE conv2
//!DESC [k7_modernAnime_FHD_x2_TEX] conv2+PReLU
//!WIDTH HOOKED.w 2.0 *
//!HEIGHT HOOKED.h 2.0 *
//!WHEN OUTPUT.w HOOKED.w 1.2 * > OUTPUT.h HOOKED.h 1.2 * > *
//!COMPONENTS 4
//!COMPUTE 16 16 8 8

#ifdef GL_EXT_shader_explicit_arithmetic_types_float16
#extension GL_EXT_shader_explicit_arithmetic_types_float16 : enable
#define V4 f16vec4
#define M4 f16mat4
#define F float16_t
#else
#define V4 vec4
#define M4 mat4
#define F float
#endif

#define SRVGG_WEIGHT(index) V4(texelFetch(SRVGG_WEIGHTS, ivec2((index) % 256, (index) / 256), 0))

const ivec2 ksize = ivec2(3, 3);
const ivec2 offset = ksize / 2;
const ivec2 wg_size = ivec2(gl_WorkGroupSize);
const ivec2 isize = wg_size + ksize - 1;
shared V4 inp[4][isize.y][isize.x];
void hook() {
    const uvec2 local_xy = gl_LocalInvocationID.xy;
    ivec2 base = ivec2(gl_WorkGroupID) * wg_size;
    for (uint y = local_xy.y; y < isize.y; y += wg_size.y) {
        for (uint x = local_xy.x; x < isize.x; x += wg_size.x) {
            ivec2 input_pixel = base + ivec2(x, y) - offset;
            inp[0][y][x] = V4(conv1_mul * texelFetch(conv1_raw, input_pixel * ivec2(2, 2) + ivec2(0, 0), 0));
            inp[1][y][x] = V4(conv1_mul * texelFetch(conv1_raw, input_pixel * ivec2(2, 2) + ivec2(1, 0), 0));
            inp[2][y][x] = V4(conv1_mul * texelFetch(conv1_raw, input_pixel * ivec2(2, 2) + ivec2(0, 1), 0));
            inp[3][y][x] = V4(conv1_mul * texelFetch(conv1_raw, input_pixel * ivec2(2, 2) + ivec2(1, 1), 0));
        }
    }
    barrier();

    V4 res0 = SRVGG_WEIGHT(701);
    V4 res1 = SRVGG_WEIGHT(702);
    V4 res2 = SRVGG_WEIGHT(703);
    V4 res3 = SRVGG_WEIGHT(704);

    V4 i0_0_0 = inp[0][local_xy.y + 0][local_xy.x + 0];
    V4 i0_1_0 = inp[0][local_xy.y + 0][local_xy.x + 1];
    V4 i0_2_0 = inp[0][local_xy.y + 0][local_xy.x + 2];
    V4 i0_0_1 = inp[0][local_xy.y + 1][local_xy.x + 0];
    V4 i0_1_1 = inp[0][local_xy.y + 1][local_xy.x + 1];
    V4 i0_2_1 = inp[0][local_xy.y + 1][local_xy.x + 2];
    V4 i0_0_2 = inp[0][local_xy.y + 2][local_xy.x + 0];
    V4 i0_1_2 = inp[0][local_xy.y + 2][local_xy.x + 1];
    V4 i0_2_2 = inp[0][local_xy.y + 2][local_xy.x + 2];
    res0 += M4(SRVGG_WEIGHT(705), SRVGG_WEIGHT(706), SRVGG_WEIGHT(707), SRVGG_WEIGHT(708)) * i0_0_0;
    res0 += M4(SRVGG_WEIGHT(709), SRVGG_WEIGHT(710), SRVGG_WEIGHT(711), SRVGG_WEIGHT(712)) * i0_1_0;
    res0 += M4(SRVGG_WEIGHT(713), SRVGG_WEIGHT(714), SRVGG_WEIGHT(715), SRVGG_WEIGHT(716)) * i0_2_0;
    res0 += M4(SRVGG_WEIGHT(717), SRVGG_WEIGHT(718), SRVGG_WEIGHT(719), SRVGG_WEIGHT(720)) * i0_0_1;
    res0 += M4(SRVGG_WEIGHT(721), SRVGG_WEIGHT(722), SRVGG_WEIGHT(723), SRVGG_WEIGHT(724)) * i0_1_1;
    res0 += M4(SRVGG_WEIGHT(725), SRVGG_WEIGHT(726), SRVGG_WEIGHT(727), SRVGG_WEIGHT(728)) * i0_2_1;
    res0 += M4(SRVGG_WEIGHT(729), SRVGG_WEIGHT(730), SRVGG_WEIGHT(731), SRVGG_WEIGHT(732)) * i0_0_2;
    res0 += M4(SRVGG_WEIGHT(733), SRVGG_WEIGHT(734), SRVGG_WEIGHT(735), SRVGG_WEIGHT(736)) * i0_1_2;
    res0 += M4(SRVGG_WEIGHT(737), SRVGG_WEIGHT(738), SRVGG_WEIGHT(739), SRVGG_WEIGHT(740)) * i0_2_2;
    res1 += M4(SRVGG_WEIGHT(741), SRVGG_WEIGHT(742), SRVGG_WEIGHT(743), SRVGG_WEIGHT(744)) * i0_0_0;
    res1 += M4(SRVGG_WEIGHT(745), SRVGG_WEIGHT(746), SRVGG_WEIGHT(747), SRVGG_WEIGHT(748)) * i0_1_0;
    res1 += M4(SRVGG_WEIGHT(749), SRVGG_WEIGHT(750), SRVGG_WEIGHT(751), SRVGG_WEIGHT(752)) * i0_2_0;
    res1 += M4(SRVGG_WEIGHT(753), SRVGG_WEIGHT(754), SRVGG_WEIGHT(755), SRVGG_WEIGHT(756)) * i0_0_1;
    res1 += M4(SRVGG_WEIGHT(757), SRVGG_WEIGHT(758), SRVGG_WEIGHT(759), SRVGG_WEIGHT(760)) * i0_1_1;
    res1 += M4(SRVGG_WEIGHT(761), SRVGG_WEIGHT(762), SRVGG_WEIGHT(763), SRVGG_WEIGHT(764)) * i0_2_1;
    res1 += M4(SRVGG_WEIGHT(765), SRVGG_WEIGHT(766), SRVGG_WEIGHT(767), SRVGG_WEIGHT(768)) * i0_0_2;
    res1 += M4(SRVGG_WEIGHT(769), SRVGG_WEIGHT(770), SRVGG_WEIGHT(771), SRVGG_WEIGHT(772)) * i0_1_2;
    res1 += M4(SRVGG_WEIGHT(773), SRVGG_WEIGHT(774), SRVGG_WEIGHT(775), SRVGG_WEIGHT(776)) * i0_2_2;
    res2 += M4(SRVGG_WEIGHT(777), SRVGG_WEIGHT(778), SRVGG_WEIGHT(779), SRVGG_WEIGHT(780)) * i0_0_0;
    res2 += M4(SRVGG_WEIGHT(781), SRVGG_WEIGHT(782), SRVGG_WEIGHT(783), SRVGG_WEIGHT(784)) * i0_1_0;
    res2 += M4(SRVGG_WEIGHT(785), SRVGG_WEIGHT(786), SRVGG_WEIGHT(787), SRVGG_WEIGHT(788)) * i0_2_0;
    res2 += M4(SRVGG_WEIGHT(789), SRVGG_WEIGHT(790), SRVGG_WEIGHT(791), SRVGG_WEIGHT(792)) * i0_0_1;
    res2 += M4(SRVGG_WEIGHT(793), SRVGG_WEIGHT(794), SRVGG_WEIGHT(795), SRVGG_WEIGHT(796)) * i0_1_1;
    res2 += M4(SRVGG_WEIGHT(797), SRVGG_WEIGHT(798), SRVGG_WEIGHT(799), SRVGG_WEIGHT(800)) * i0_2_1;
    res2 += M4(SRVGG_WEIGHT(801), SRVGG_WEIGHT(802), SRVGG_WEIGHT(803), SRVGG_WEIGHT(804)) * i0_0_2;
    res2 += M4(SRVGG_WEIGHT(805), SRVGG_WEIGHT(806), SRVGG_WEIGHT(807), SRVGG_WEIGHT(808)) * i0_1_2;
    res2 += M4(SRVGG_WEIGHT(809), SRVGG_WEIGHT(810), SRVGG_WEIGHT(811), SRVGG_WEIGHT(812)) * i0_2_2;
    res3 += M4(SRVGG_WEIGHT(813), SRVGG_WEIGHT(814), SRVGG_WEIGHT(815), SRVGG_WEIGHT(816)) * i0_0_0;
    res3 += M4(SRVGG_WEIGHT(817), SRVGG_WEIGHT(818), SRVGG_WEIGHT(819), SRVGG_WEIGHT(820)) * i0_1_0;
    res3 += M4(SRVGG_WEIGHT(821), SRVGG_WEIGHT(822), SRVGG_WEIGHT(823), SRVGG_WEIGHT(824)) * i0_2_0;
    res3 += M4(SRVGG_WEIGHT(825), SRVGG_WEIGHT(826), SRVGG_WEIGHT(827), SRVGG_WEIGHT(828)) * i0_0_1;
    res3 += M4(SRVGG_WEIGHT(829), SRVGG_WEIGHT(830), SRVGG_WEIGHT(831), SRVGG_WEIGHT(832)) * i0_1_1;
    res3 += M4(SRVGG_WEIGHT(833), SRVGG_WEIGHT(834), SRVGG_WEIGHT(835), SRVGG_WEIGHT(836)) * i0_2_1;
    res3 += M4(SRVGG_WEIGHT(837), SRVGG_WEIGHT(838), SRVGG_WEIGHT(839), SRVGG_WEIGHT(840)) * i0_0_2;
    res3 += M4(SRVGG_WEIGHT(841), SRVGG_WEIGHT(842), SRVGG_WEIGHT(843), SRVGG_WEIGHT(844)) * i0_1_2;
    res3 += M4(SRVGG_WEIGHT(845), SRVGG_WEIGHT(846), SRVGG_WEIGHT(847), SRVGG_WEIGHT(848)) * i0_2_2;

    V4 i1_0_0 = inp[1][local_xy.y + 0][local_xy.x + 0];
    V4 i1_1_0 = inp[1][local_xy.y + 0][local_xy.x + 1];
    V4 i1_2_0 = inp[1][local_xy.y + 0][local_xy.x + 2];
    V4 i1_0_1 = inp[1][local_xy.y + 1][local_xy.x + 0];
    V4 i1_1_1 = inp[1][local_xy.y + 1][local_xy.x + 1];
    V4 i1_2_1 = inp[1][local_xy.y + 1][local_xy.x + 2];
    V4 i1_0_2 = inp[1][local_xy.y + 2][local_xy.x + 0];
    V4 i1_1_2 = inp[1][local_xy.y + 2][local_xy.x + 1];
    V4 i1_2_2 = inp[1][local_xy.y + 2][local_xy.x + 2];
    res0 += M4(SRVGG_WEIGHT(849), SRVGG_WEIGHT(850), SRVGG_WEIGHT(851), SRVGG_WEIGHT(852)) * i1_0_0;
    res0 += M4(SRVGG_WEIGHT(853), SRVGG_WEIGHT(854), SRVGG_WEIGHT(855), SRVGG_WEIGHT(856)) * i1_1_0;
    res0 += M4(SRVGG_WEIGHT(857), SRVGG_WEIGHT(858), SRVGG_WEIGHT(859), SRVGG_WEIGHT(860)) * i1_2_0;
    res0 += M4(SRVGG_WEIGHT(861), SRVGG_WEIGHT(862), SRVGG_WEIGHT(863), SRVGG_WEIGHT(864)) * i1_0_1;
    res0 += M4(SRVGG_WEIGHT(865), SRVGG_WEIGHT(866), SRVGG_WEIGHT(867), SRVGG_WEIGHT(868)) * i1_1_1;
    res0 += M4(SRVGG_WEIGHT(869), SRVGG_WEIGHT(870), SRVGG_WEIGHT(871), SRVGG_WEIGHT(872)) * i1_2_1;
    res0 += M4(SRVGG_WEIGHT(873), SRVGG_WEIGHT(874), SRVGG_WEIGHT(875), SRVGG_WEIGHT(876)) * i1_0_2;
    res0 += M4(SRVGG_WEIGHT(877), SRVGG_WEIGHT(878), SRVGG_WEIGHT(879), SRVGG_WEIGHT(880)) * i1_1_2;
    res0 += M4(SRVGG_WEIGHT(881), SRVGG_WEIGHT(882), SRVGG_WEIGHT(883), SRVGG_WEIGHT(884)) * i1_2_2;
    res1 += M4(SRVGG_WEIGHT(885), SRVGG_WEIGHT(886), SRVGG_WEIGHT(887), SRVGG_WEIGHT(888)) * i1_0_0;
    res1 += M4(SRVGG_WEIGHT(889), SRVGG_WEIGHT(890), SRVGG_WEIGHT(891), SRVGG_WEIGHT(892)) * i1_1_0;
    res1 += M4(SRVGG_WEIGHT(893), SRVGG_WEIGHT(894), SRVGG_WEIGHT(895), SRVGG_WEIGHT(896)) * i1_2_0;
    res1 += M4(SRVGG_WEIGHT(897), SRVGG_WEIGHT(898), SRVGG_WEIGHT(899), SRVGG_WEIGHT(900)) * i1_0_1;
    res1 += M4(SRVGG_WEIGHT(901), SRVGG_WEIGHT(902), SRVGG_WEIGHT(903), SRVGG_WEIGHT(904)) * i1_1_1;
    res1 += M4(SRVGG_WEIGHT(905), SRVGG_WEIGHT(906), SRVGG_WEIGHT(907), SRVGG_WEIGHT(908)) * i1_2_1;
    res1 += M4(SRVGG_WEIGHT(909), SRVGG_WEIGHT(910), SRVGG_WEIGHT(911), SRVGG_WEIGHT(912)) * i1_0_2;
    res1 += M4(SRVGG_WEIGHT(913), SRVGG_WEIGHT(914), SRVGG_WEIGHT(915), SRVGG_WEIGHT(916)) * i1_1_2;
    res1 += M4(SRVGG_WEIGHT(917), SRVGG_WEIGHT(918), SRVGG_WEIGHT(919), SRVGG_WEIGHT(920)) * i1_2_2;
    res2 += M4(SRVGG_WEIGHT(921), SRVGG_WEIGHT(922), SRVGG_WEIGHT(923), SRVGG_WEIGHT(924)) * i1_0_0;
    res2 += M4(SRVGG_WEIGHT(925), SRVGG_WEIGHT(926), SRVGG_WEIGHT(927), SRVGG_WEIGHT(928)) * i1_1_0;
    res2 += M4(SRVGG_WEIGHT(929), SRVGG_WEIGHT(930), SRVGG_WEIGHT(931), SRVGG_WEIGHT(932)) * i1_2_0;
    res2 += M4(SRVGG_WEIGHT(933), SRVGG_WEIGHT(934), SRVGG_WEIGHT(935), SRVGG_WEIGHT(936)) * i1_0_1;
    res2 += M4(SRVGG_WEIGHT(937), SRVGG_WEIGHT(938), SRVGG_WEIGHT(939), SRVGG_WEIGHT(940)) * i1_1_1;
    res2 += M4(SRVGG_WEIGHT(941), SRVGG_WEIGHT(942), SRVGG_WEIGHT(943), SRVGG_WEIGHT(944)) * i1_2_1;
    res2 += M4(SRVGG_WEIGHT(945), SRVGG_WEIGHT(946), SRVGG_WEIGHT(947), SRVGG_WEIGHT(948)) * i1_0_2;
    res2 += M4(SRVGG_WEIGHT(949), SRVGG_WEIGHT(950), SRVGG_WEIGHT(951), SRVGG_WEIGHT(952)) * i1_1_2;
    res2 += M4(SRVGG_WEIGHT(953), SRVGG_WEIGHT(954), SRVGG_WEIGHT(955), SRVGG_WEIGHT(956)) * i1_2_2;
    res3 += M4(SRVGG_WEIGHT(957), SRVGG_WEIGHT(958), SRVGG_WEIGHT(959), SRVGG_WEIGHT(960)) * i1_0_0;
    res3 += M4(SRVGG_WEIGHT(961), SRVGG_WEIGHT(962), SRVGG_WEIGHT(963), SRVGG_WEIGHT(964)) * i1_1_0;
    res3 += M4(SRVGG_WEIGHT(965), SRVGG_WEIGHT(966), SRVGG_WEIGHT(967), SRVGG_WEIGHT(968)) * i1_2_0;
    res3 += M4(SRVGG_WEIGHT(969), SRVGG_WEIGHT(970), SRVGG_WEIGHT(971), SRVGG_WEIGHT(972)) * i1_0_1;
    res3 += M4(SRVGG_WEIGHT(973), SRVGG_WEIGHT(974), SRVGG_WEIGHT(975), SRVGG_WEIGHT(976)) * i1_1_1;
    res3 += M4(SRVGG_WEIGHT(977), SRVGG_WEIGHT(978), SRVGG_WEIGHT(979), SRVGG_WEIGHT(980)) * i1_2_1;
    res3 += M4(SRVGG_WEIGHT(981), SRVGG_WEIGHT(982), SRVGG_WEIGHT(983), SRVGG_WEIGHT(984)) * i1_0_2;
    res3 += M4(SRVGG_WEIGHT(985), SRVGG_WEIGHT(986), SRVGG_WEIGHT(987), SRVGG_WEIGHT(988)) * i1_1_2;
    res3 += M4(SRVGG_WEIGHT(989), SRVGG_WEIGHT(990), SRVGG_WEIGHT(991), SRVGG_WEIGHT(992)) * i1_2_2;

    V4 i2_0_0 = inp[2][local_xy.y + 0][local_xy.x + 0];
    V4 i2_1_0 = inp[2][local_xy.y + 0][local_xy.x + 1];
    V4 i2_2_0 = inp[2][local_xy.y + 0][local_xy.x + 2];
    V4 i2_0_1 = inp[2][local_xy.y + 1][local_xy.x + 0];
    V4 i2_1_1 = inp[2][local_xy.y + 1][local_xy.x + 1];
    V4 i2_2_1 = inp[2][local_xy.y + 1][local_xy.x + 2];
    V4 i2_0_2 = inp[2][local_xy.y + 2][local_xy.x + 0];
    V4 i2_1_2 = inp[2][local_xy.y + 2][local_xy.x + 1];
    V4 i2_2_2 = inp[2][local_xy.y + 2][local_xy.x + 2];
    res0 += M4(SRVGG_WEIGHT(993), SRVGG_WEIGHT(994), SRVGG_WEIGHT(995), SRVGG_WEIGHT(996)) * i2_0_0;
    res0 += M4(SRVGG_WEIGHT(997), SRVGG_WEIGHT(998), SRVGG_WEIGHT(999), SRVGG_WEIGHT(1000)) * i2_1_0;
    res0 += M4(SRVGG_WEIGHT(1001), SRVGG_WEIGHT(1002), SRVGG_WEIGHT(1003), SRVGG_WEIGHT(1004)) * i2_2_0;
    res0 += M4(SRVGG_WEIGHT(1005), SRVGG_WEIGHT(1006), SRVGG_WEIGHT(1007), SRVGG_WEIGHT(1008)) * i2_0_1;
    res0 += M4(SRVGG_WEIGHT(1009), SRVGG_WEIGHT(1010), SRVGG_WEIGHT(1011), SRVGG_WEIGHT(1012)) * i2_1_1;
    res0 += M4(SRVGG_WEIGHT(1013), SRVGG_WEIGHT(1014), SRVGG_WEIGHT(1015), SRVGG_WEIGHT(1016)) * i2_2_1;
    res0 += M4(SRVGG_WEIGHT(1017), SRVGG_WEIGHT(1018), SRVGG_WEIGHT(1019), SRVGG_WEIGHT(1020)) * i2_0_2;
    res0 += M4(SRVGG_WEIGHT(1021), SRVGG_WEIGHT(1022), SRVGG_WEIGHT(1023), SRVGG_WEIGHT(1024)) * i2_1_2;
    res0 += M4(SRVGG_WEIGHT(1025), SRVGG_WEIGHT(1026), SRVGG_WEIGHT(1027), SRVGG_WEIGHT(1028)) * i2_2_2;
    res1 += M4(SRVGG_WEIGHT(1029), SRVGG_WEIGHT(1030), SRVGG_WEIGHT(1031), SRVGG_WEIGHT(1032)) * i2_0_0;
    res1 += M4(SRVGG_WEIGHT(1033), SRVGG_WEIGHT(1034), SRVGG_WEIGHT(1035), SRVGG_WEIGHT(1036)) * i2_1_0;
    res1 += M4(SRVGG_WEIGHT(1037), SRVGG_WEIGHT(1038), SRVGG_WEIGHT(1039), SRVGG_WEIGHT(1040)) * i2_2_0;
    res1 += M4(SRVGG_WEIGHT(1041), SRVGG_WEIGHT(1042), SRVGG_WEIGHT(1043), SRVGG_WEIGHT(1044)) * i2_0_1;
    res1 += M4(SRVGG_WEIGHT(1045), SRVGG_WEIGHT(1046), SRVGG_WEIGHT(1047), SRVGG_WEIGHT(1048)) * i2_1_1;
    res1 += M4(SRVGG_WEIGHT(1049), SRVGG_WEIGHT(1050), SRVGG_WEIGHT(1051), SRVGG_WEIGHT(1052)) * i2_2_1;
    res1 += M4(SRVGG_WEIGHT(1053), SRVGG_WEIGHT(1054), SRVGG_WEIGHT(1055), SRVGG_WEIGHT(1056)) * i2_0_2;
    res1 += M4(SRVGG_WEIGHT(1057), SRVGG_WEIGHT(1058), SRVGG_WEIGHT(1059), SRVGG_WEIGHT(1060)) * i2_1_2;
    res1 += M4(SRVGG_WEIGHT(1061), SRVGG_WEIGHT(1062), SRVGG_WEIGHT(1063), SRVGG_WEIGHT(1064)) * i2_2_2;
    res2 += M4(SRVGG_WEIGHT(1065), SRVGG_WEIGHT(1066), SRVGG_WEIGHT(1067), SRVGG_WEIGHT(1068)) * i2_0_0;
    res2 += M4(SRVGG_WEIGHT(1069), SRVGG_WEIGHT(1070), SRVGG_WEIGHT(1071), SRVGG_WEIGHT(1072)) * i2_1_0;
    res2 += M4(SRVGG_WEIGHT(1073), SRVGG_WEIGHT(1074), SRVGG_WEIGHT(1075), SRVGG_WEIGHT(1076)) * i2_2_0;
    res2 += M4(SRVGG_WEIGHT(1077), SRVGG_WEIGHT(1078), SRVGG_WEIGHT(1079), SRVGG_WEIGHT(1080)) * i2_0_1;
    res2 += M4(SRVGG_WEIGHT(1081), SRVGG_WEIGHT(1082), SRVGG_WEIGHT(1083), SRVGG_WEIGHT(1084)) * i2_1_1;
    res2 += M4(SRVGG_WEIGHT(1085), SRVGG_WEIGHT(1086), SRVGG_WEIGHT(1087), SRVGG_WEIGHT(1088)) * i2_2_1;
    res2 += M4(SRVGG_WEIGHT(1089), SRVGG_WEIGHT(1090), SRVGG_WEIGHT(1091), SRVGG_WEIGHT(1092)) * i2_0_2;
    res2 += M4(SRVGG_WEIGHT(1093), SRVGG_WEIGHT(1094), SRVGG_WEIGHT(1095), SRVGG_WEIGHT(1096)) * i2_1_2;
    res2 += M4(SRVGG_WEIGHT(1097), SRVGG_WEIGHT(1098), SRVGG_WEIGHT(1099), SRVGG_WEIGHT(1100)) * i2_2_2;
    res3 += M4(SRVGG_WEIGHT(1101), SRVGG_WEIGHT(1102), SRVGG_WEIGHT(1103), SRVGG_WEIGHT(1104)) * i2_0_0;
    res3 += M4(SRVGG_WEIGHT(1105), SRVGG_WEIGHT(1106), SRVGG_WEIGHT(1107), SRVGG_WEIGHT(1108)) * i2_1_0;
    res3 += M4(SRVGG_WEIGHT(1109), SRVGG_WEIGHT(1110), SRVGG_WEIGHT(1111), SRVGG_WEIGHT(1112)) * i2_2_0;
    res3 += M4(SRVGG_WEIGHT(1113), SRVGG_WEIGHT(1114), SRVGG_WEIGHT(1115), SRVGG_WEIGHT(1116)) * i2_0_1;
    res3 += M4(SRVGG_WEIGHT(1117), SRVGG_WEIGHT(1118), SRVGG_WEIGHT(1119), SRVGG_WEIGHT(1120)) * i2_1_1;
    res3 += M4(SRVGG_WEIGHT(1121), SRVGG_WEIGHT(1122), SRVGG_WEIGHT(1123), SRVGG_WEIGHT(1124)) * i2_2_1;
    res3 += M4(SRVGG_WEIGHT(1125), SRVGG_WEIGHT(1126), SRVGG_WEIGHT(1127), SRVGG_WEIGHT(1128)) * i2_0_2;
    res3 += M4(SRVGG_WEIGHT(1129), SRVGG_WEIGHT(1130), SRVGG_WEIGHT(1131), SRVGG_WEIGHT(1132)) * i2_1_2;
    res3 += M4(SRVGG_WEIGHT(1133), SRVGG_WEIGHT(1134), SRVGG_WEIGHT(1135), SRVGG_WEIGHT(1136)) * i2_2_2;

    V4 i3_0_0 = inp[3][local_xy.y + 0][local_xy.x + 0];
    V4 i3_1_0 = inp[3][local_xy.y + 0][local_xy.x + 1];
    V4 i3_2_0 = inp[3][local_xy.y + 0][local_xy.x + 2];
    V4 i3_0_1 = inp[3][local_xy.y + 1][local_xy.x + 0];
    V4 i3_1_1 = inp[3][local_xy.y + 1][local_xy.x + 1];
    V4 i3_2_1 = inp[3][local_xy.y + 1][local_xy.x + 2];
    V4 i3_0_2 = inp[3][local_xy.y + 2][local_xy.x + 0];
    V4 i3_1_2 = inp[3][local_xy.y + 2][local_xy.x + 1];
    V4 i3_2_2 = inp[3][local_xy.y + 2][local_xy.x + 2];
    res0 += M4(SRVGG_WEIGHT(1137), SRVGG_WEIGHT(1138), SRVGG_WEIGHT(1139), SRVGG_WEIGHT(1140)) * i3_0_0;
    res0 += M4(SRVGG_WEIGHT(1141), SRVGG_WEIGHT(1142), SRVGG_WEIGHT(1143), SRVGG_WEIGHT(1144)) * i3_1_0;
    res0 += M4(SRVGG_WEIGHT(1145), SRVGG_WEIGHT(1146), SRVGG_WEIGHT(1147), SRVGG_WEIGHT(1148)) * i3_2_0;
    res0 += M4(SRVGG_WEIGHT(1149), SRVGG_WEIGHT(1150), SRVGG_WEIGHT(1151), SRVGG_WEIGHT(1152)) * i3_0_1;
    res0 += M4(SRVGG_WEIGHT(1153), SRVGG_WEIGHT(1154), SRVGG_WEIGHT(1155), SRVGG_WEIGHT(1156)) * i3_1_1;
    res0 += M4(SRVGG_WEIGHT(1157), SRVGG_WEIGHT(1158), SRVGG_WEIGHT(1159), SRVGG_WEIGHT(1160)) * i3_2_1;
    res0 += M4(SRVGG_WEIGHT(1161), SRVGG_WEIGHT(1162), SRVGG_WEIGHT(1163), SRVGG_WEIGHT(1164)) * i3_0_2;
    res0 += M4(SRVGG_WEIGHT(1165), SRVGG_WEIGHT(1166), SRVGG_WEIGHT(1167), SRVGG_WEIGHT(1168)) * i3_1_2;
    res0 += M4(SRVGG_WEIGHT(1169), SRVGG_WEIGHT(1170), SRVGG_WEIGHT(1171), SRVGG_WEIGHT(1172)) * i3_2_2;
    res1 += M4(SRVGG_WEIGHT(1173), SRVGG_WEIGHT(1174), SRVGG_WEIGHT(1175), SRVGG_WEIGHT(1176)) * i3_0_0;
    res1 += M4(SRVGG_WEIGHT(1177), SRVGG_WEIGHT(1178), SRVGG_WEIGHT(1179), SRVGG_WEIGHT(1180)) * i3_1_0;
    res1 += M4(SRVGG_WEIGHT(1181), SRVGG_WEIGHT(1182), SRVGG_WEIGHT(1183), SRVGG_WEIGHT(1184)) * i3_2_0;
    res1 += M4(SRVGG_WEIGHT(1185), SRVGG_WEIGHT(1186), SRVGG_WEIGHT(1187), SRVGG_WEIGHT(1188)) * i3_0_1;
    res1 += M4(SRVGG_WEIGHT(1189), SRVGG_WEIGHT(1190), SRVGG_WEIGHT(1191), SRVGG_WEIGHT(1192)) * i3_1_1;
    res1 += M4(SRVGG_WEIGHT(1193), SRVGG_WEIGHT(1194), SRVGG_WEIGHT(1195), SRVGG_WEIGHT(1196)) * i3_2_1;
    res1 += M4(SRVGG_WEIGHT(1197), SRVGG_WEIGHT(1198), SRVGG_WEIGHT(1199), SRVGG_WEIGHT(1200)) * i3_0_2;
    res1 += M4(SRVGG_WEIGHT(1201), SRVGG_WEIGHT(1202), SRVGG_WEIGHT(1203), SRVGG_WEIGHT(1204)) * i3_1_2;
    res1 += M4(SRVGG_WEIGHT(1205), SRVGG_WEIGHT(1206), SRVGG_WEIGHT(1207), SRVGG_WEIGHT(1208)) * i3_2_2;
    res2 += M4(SRVGG_WEIGHT(1209), SRVGG_WEIGHT(1210), SRVGG_WEIGHT(1211), SRVGG_WEIGHT(1212)) * i3_0_0;
    res2 += M4(SRVGG_WEIGHT(1213), SRVGG_WEIGHT(1214), SRVGG_WEIGHT(1215), SRVGG_WEIGHT(1216)) * i3_1_0;
    res2 += M4(SRVGG_WEIGHT(1217), SRVGG_WEIGHT(1218), SRVGG_WEIGHT(1219), SRVGG_WEIGHT(1220)) * i3_2_0;
    res2 += M4(SRVGG_WEIGHT(1221), SRVGG_WEIGHT(1222), SRVGG_WEIGHT(1223), SRVGG_WEIGHT(1224)) * i3_0_1;
    res2 += M4(SRVGG_WEIGHT(1225), SRVGG_WEIGHT(1226), SRVGG_WEIGHT(1227), SRVGG_WEIGHT(1228)) * i3_1_1;
    res2 += M4(SRVGG_WEIGHT(1229), SRVGG_WEIGHT(1230), SRVGG_WEIGHT(1231), SRVGG_WEIGHT(1232)) * i3_2_1;
    res2 += M4(SRVGG_WEIGHT(1233), SRVGG_WEIGHT(1234), SRVGG_WEIGHT(1235), SRVGG_WEIGHT(1236)) * i3_0_2;
    res2 += M4(SRVGG_WEIGHT(1237), SRVGG_WEIGHT(1238), SRVGG_WEIGHT(1239), SRVGG_WEIGHT(1240)) * i3_1_2;
    res2 += M4(SRVGG_WEIGHT(1241), SRVGG_WEIGHT(1242), SRVGG_WEIGHT(1243), SRVGG_WEIGHT(1244)) * i3_2_2;
    res3 += M4(SRVGG_WEIGHT(1245), SRVGG_WEIGHT(1246), SRVGG_WEIGHT(1247), SRVGG_WEIGHT(1248)) * i3_0_0;
    res3 += M4(SRVGG_WEIGHT(1249), SRVGG_WEIGHT(1250), SRVGG_WEIGHT(1251), SRVGG_WEIGHT(1252)) * i3_1_0;
    res3 += M4(SRVGG_WEIGHT(1253), SRVGG_WEIGHT(1254), SRVGG_WEIGHT(1255), SRVGG_WEIGHT(1256)) * i3_2_0;
    res3 += M4(SRVGG_WEIGHT(1257), SRVGG_WEIGHT(1258), SRVGG_WEIGHT(1259), SRVGG_WEIGHT(1260)) * i3_0_1;
    res3 += M4(SRVGG_WEIGHT(1261), SRVGG_WEIGHT(1262), SRVGG_WEIGHT(1263), SRVGG_WEIGHT(1264)) * i3_1_1;
    res3 += M4(SRVGG_WEIGHT(1265), SRVGG_WEIGHT(1266), SRVGG_WEIGHT(1267), SRVGG_WEIGHT(1268)) * i3_2_1;
    res3 += M4(SRVGG_WEIGHT(1269), SRVGG_WEIGHT(1270), SRVGG_WEIGHT(1271), SRVGG_WEIGHT(1272)) * i3_0_2;
    res3 += M4(SRVGG_WEIGHT(1273), SRVGG_WEIGHT(1274), SRVGG_WEIGHT(1275), SRVGG_WEIGHT(1276)) * i3_1_2;
    res3 += M4(SRVGG_WEIGHT(1277), SRVGG_WEIGHT(1278), SRVGG_WEIGHT(1279), SRVGG_WEIGHT(1280)) * i3_2_2;

    ivec2 obase = ivec2(gl_GlobalInvocationID) * ivec2(2, 2);
    V4 s0 = SRVGG_WEIGHT(1281);
    res0 = max(res0, V4(0.0)) + s0 * min(res0, V4(0.0));
    imageStore(out_image, obase + ivec2(0, 0), res0);
    V4 s1 = SRVGG_WEIGHT(1282);
    res1 = max(res1, V4(0.0)) + s1 * min(res1, V4(0.0));
    imageStore(out_image, obase + ivec2(1, 0), res1);
    V4 s2 = SRVGG_WEIGHT(1283);
    res2 = max(res2, V4(0.0)) + s2 * min(res2, V4(0.0));
    imageStore(out_image, obase + ivec2(0, 1), res2);
    V4 s3 = SRVGG_WEIGHT(1284);
    res3 = max(res3, V4(0.0)) + s3 * min(res3, V4(0.0));
    imageStore(out_image, obase + ivec2(1, 1), res3);
}

//!HOOK MAIN
//!BIND conv2
//!BIND SRVGG_WEIGHTS
//!SAVE conv3
//!DESC [k7_modernAnime_FHD_x2_TEX] conv3+PReLU
//!WIDTH HOOKED.w 2.0 *
//!HEIGHT HOOKED.h 2.0 *
//!WHEN OUTPUT.w HOOKED.w 1.2 * > OUTPUT.h HOOKED.h 1.2 * > *
//!COMPONENTS 4
//!COMPUTE 16 16 8 8

#ifdef GL_EXT_shader_explicit_arithmetic_types_float16
#extension GL_EXT_shader_explicit_arithmetic_types_float16 : enable
#define V4 f16vec4
#define M4 f16mat4
#define F float16_t
#else
#define V4 vec4
#define M4 mat4
#define F float
#endif

#define SRVGG_WEIGHT(index) V4(texelFetch(SRVGG_WEIGHTS, ivec2((index) % 256, (index) / 256), 0))

const ivec2 ksize = ivec2(3, 3);
const ivec2 offset = ksize / 2;
const ivec2 wg_size = ivec2(gl_WorkGroupSize);
const ivec2 isize = wg_size + ksize - 1;
shared V4 inp[4][isize.y][isize.x];
void hook() {
    const uvec2 local_xy = gl_LocalInvocationID.xy;
    ivec2 base = ivec2(gl_WorkGroupID) * wg_size;
    for (uint y = local_xy.y; y < isize.y; y += wg_size.y) {
        for (uint x = local_xy.x; x < isize.x; x += wg_size.x) {
            ivec2 input_pixel = base + ivec2(x, y) - offset;
            inp[0][y][x] = V4(conv2_mul * texelFetch(conv2_raw, input_pixel * ivec2(2, 2) + ivec2(0, 0), 0));
            inp[1][y][x] = V4(conv2_mul * texelFetch(conv2_raw, input_pixel * ivec2(2, 2) + ivec2(1, 0), 0));
            inp[2][y][x] = V4(conv2_mul * texelFetch(conv2_raw, input_pixel * ivec2(2, 2) + ivec2(0, 1), 0));
            inp[3][y][x] = V4(conv2_mul * texelFetch(conv2_raw, input_pixel * ivec2(2, 2) + ivec2(1, 1), 0));
        }
    }
    barrier();

    V4 res0 = SRVGG_WEIGHT(1285);
    V4 res1 = SRVGG_WEIGHT(1286);
    V4 res2 = SRVGG_WEIGHT(1287);
    V4 res3 = SRVGG_WEIGHT(1288);

    V4 i0_0_0 = inp[0][local_xy.y + 0][local_xy.x + 0];
    V4 i0_1_0 = inp[0][local_xy.y + 0][local_xy.x + 1];
    V4 i0_2_0 = inp[0][local_xy.y + 0][local_xy.x + 2];
    V4 i0_0_1 = inp[0][local_xy.y + 1][local_xy.x + 0];
    V4 i0_1_1 = inp[0][local_xy.y + 1][local_xy.x + 1];
    V4 i0_2_1 = inp[0][local_xy.y + 1][local_xy.x + 2];
    V4 i0_0_2 = inp[0][local_xy.y + 2][local_xy.x + 0];
    V4 i0_1_2 = inp[0][local_xy.y + 2][local_xy.x + 1];
    V4 i0_2_2 = inp[0][local_xy.y + 2][local_xy.x + 2];
    res0 += M4(SRVGG_WEIGHT(1289), SRVGG_WEIGHT(1290), SRVGG_WEIGHT(1291), SRVGG_WEIGHT(1292)) * i0_0_0;
    res0 += M4(SRVGG_WEIGHT(1293), SRVGG_WEIGHT(1294), SRVGG_WEIGHT(1295), SRVGG_WEIGHT(1296)) * i0_1_0;
    res0 += M4(SRVGG_WEIGHT(1297), SRVGG_WEIGHT(1298), SRVGG_WEIGHT(1299), SRVGG_WEIGHT(1300)) * i0_2_0;
    res0 += M4(SRVGG_WEIGHT(1301), SRVGG_WEIGHT(1302), SRVGG_WEIGHT(1303), SRVGG_WEIGHT(1304)) * i0_0_1;
    res0 += M4(SRVGG_WEIGHT(1305), SRVGG_WEIGHT(1306), SRVGG_WEIGHT(1307), SRVGG_WEIGHT(1308)) * i0_1_1;
    res0 += M4(SRVGG_WEIGHT(1309), SRVGG_WEIGHT(1310), SRVGG_WEIGHT(1311), SRVGG_WEIGHT(1312)) * i0_2_1;
    res0 += M4(SRVGG_WEIGHT(1313), SRVGG_WEIGHT(1314), SRVGG_WEIGHT(1315), SRVGG_WEIGHT(1316)) * i0_0_2;
    res0 += M4(SRVGG_WEIGHT(1317), SRVGG_WEIGHT(1318), SRVGG_WEIGHT(1319), SRVGG_WEIGHT(1320)) * i0_1_2;
    res0 += M4(SRVGG_WEIGHT(1321), SRVGG_WEIGHT(1322), SRVGG_WEIGHT(1323), SRVGG_WEIGHT(1324)) * i0_2_2;
    res1 += M4(SRVGG_WEIGHT(1325), SRVGG_WEIGHT(1326), SRVGG_WEIGHT(1327), SRVGG_WEIGHT(1328)) * i0_0_0;
    res1 += M4(SRVGG_WEIGHT(1329), SRVGG_WEIGHT(1330), SRVGG_WEIGHT(1331), SRVGG_WEIGHT(1332)) * i0_1_0;
    res1 += M4(SRVGG_WEIGHT(1333), SRVGG_WEIGHT(1334), SRVGG_WEIGHT(1335), SRVGG_WEIGHT(1336)) * i0_2_0;
    res1 += M4(SRVGG_WEIGHT(1337), SRVGG_WEIGHT(1338), SRVGG_WEIGHT(1339), SRVGG_WEIGHT(1340)) * i0_0_1;
    res1 += M4(SRVGG_WEIGHT(1341), SRVGG_WEIGHT(1342), SRVGG_WEIGHT(1343), SRVGG_WEIGHT(1344)) * i0_1_1;
    res1 += M4(SRVGG_WEIGHT(1345), SRVGG_WEIGHT(1346), SRVGG_WEIGHT(1347), SRVGG_WEIGHT(1348)) * i0_2_1;
    res1 += M4(SRVGG_WEIGHT(1349), SRVGG_WEIGHT(1350), SRVGG_WEIGHT(1351), SRVGG_WEIGHT(1352)) * i0_0_2;
    res1 += M4(SRVGG_WEIGHT(1353), SRVGG_WEIGHT(1354), SRVGG_WEIGHT(1355), SRVGG_WEIGHT(1356)) * i0_1_2;
    res1 += M4(SRVGG_WEIGHT(1357), SRVGG_WEIGHT(1358), SRVGG_WEIGHT(1359), SRVGG_WEIGHT(1360)) * i0_2_2;
    res2 += M4(SRVGG_WEIGHT(1361), SRVGG_WEIGHT(1362), SRVGG_WEIGHT(1363), SRVGG_WEIGHT(1364)) * i0_0_0;
    res2 += M4(SRVGG_WEIGHT(1365), SRVGG_WEIGHT(1366), SRVGG_WEIGHT(1367), SRVGG_WEIGHT(1368)) * i0_1_0;
    res2 += M4(SRVGG_WEIGHT(1369), SRVGG_WEIGHT(1370), SRVGG_WEIGHT(1371), SRVGG_WEIGHT(1372)) * i0_2_0;
    res2 += M4(SRVGG_WEIGHT(1373), SRVGG_WEIGHT(1374), SRVGG_WEIGHT(1375), SRVGG_WEIGHT(1376)) * i0_0_1;
    res2 += M4(SRVGG_WEIGHT(1377), SRVGG_WEIGHT(1378), SRVGG_WEIGHT(1379), SRVGG_WEIGHT(1380)) * i0_1_1;
    res2 += M4(SRVGG_WEIGHT(1381), SRVGG_WEIGHT(1382), SRVGG_WEIGHT(1383), SRVGG_WEIGHT(1384)) * i0_2_1;
    res2 += M4(SRVGG_WEIGHT(1385), SRVGG_WEIGHT(1386), SRVGG_WEIGHT(1387), SRVGG_WEIGHT(1388)) * i0_0_2;
    res2 += M4(SRVGG_WEIGHT(1389), SRVGG_WEIGHT(1390), SRVGG_WEIGHT(1391), SRVGG_WEIGHT(1392)) * i0_1_2;
    res2 += M4(SRVGG_WEIGHT(1393), SRVGG_WEIGHT(1394), SRVGG_WEIGHT(1395), SRVGG_WEIGHT(1396)) * i0_2_2;
    res3 += M4(SRVGG_WEIGHT(1397), SRVGG_WEIGHT(1398), SRVGG_WEIGHT(1399), SRVGG_WEIGHT(1400)) * i0_0_0;
    res3 += M4(SRVGG_WEIGHT(1401), SRVGG_WEIGHT(1402), SRVGG_WEIGHT(1403), SRVGG_WEIGHT(1404)) * i0_1_0;
    res3 += M4(SRVGG_WEIGHT(1405), SRVGG_WEIGHT(1406), SRVGG_WEIGHT(1407), SRVGG_WEIGHT(1408)) * i0_2_0;
    res3 += M4(SRVGG_WEIGHT(1409), SRVGG_WEIGHT(1410), SRVGG_WEIGHT(1411), SRVGG_WEIGHT(1412)) * i0_0_1;
    res3 += M4(SRVGG_WEIGHT(1413), SRVGG_WEIGHT(1414), SRVGG_WEIGHT(1415), SRVGG_WEIGHT(1416)) * i0_1_1;
    res3 += M4(SRVGG_WEIGHT(1417), SRVGG_WEIGHT(1418), SRVGG_WEIGHT(1419), SRVGG_WEIGHT(1420)) * i0_2_1;
    res3 += M4(SRVGG_WEIGHT(1421), SRVGG_WEIGHT(1422), SRVGG_WEIGHT(1423), SRVGG_WEIGHT(1424)) * i0_0_2;
    res3 += M4(SRVGG_WEIGHT(1425), SRVGG_WEIGHT(1426), SRVGG_WEIGHT(1427), SRVGG_WEIGHT(1428)) * i0_1_2;
    res3 += M4(SRVGG_WEIGHT(1429), SRVGG_WEIGHT(1430), SRVGG_WEIGHT(1431), SRVGG_WEIGHT(1432)) * i0_2_2;

    V4 i1_0_0 = inp[1][local_xy.y + 0][local_xy.x + 0];
    V4 i1_1_0 = inp[1][local_xy.y + 0][local_xy.x + 1];
    V4 i1_2_0 = inp[1][local_xy.y + 0][local_xy.x + 2];
    V4 i1_0_1 = inp[1][local_xy.y + 1][local_xy.x + 0];
    V4 i1_1_1 = inp[1][local_xy.y + 1][local_xy.x + 1];
    V4 i1_2_1 = inp[1][local_xy.y + 1][local_xy.x + 2];
    V4 i1_0_2 = inp[1][local_xy.y + 2][local_xy.x + 0];
    V4 i1_1_2 = inp[1][local_xy.y + 2][local_xy.x + 1];
    V4 i1_2_2 = inp[1][local_xy.y + 2][local_xy.x + 2];
    res0 += M4(SRVGG_WEIGHT(1433), SRVGG_WEIGHT(1434), SRVGG_WEIGHT(1435), SRVGG_WEIGHT(1436)) * i1_0_0;
    res0 += M4(SRVGG_WEIGHT(1437), SRVGG_WEIGHT(1438), SRVGG_WEIGHT(1439), SRVGG_WEIGHT(1440)) * i1_1_0;
    res0 += M4(SRVGG_WEIGHT(1441), SRVGG_WEIGHT(1442), SRVGG_WEIGHT(1443), SRVGG_WEIGHT(1444)) * i1_2_0;
    res0 += M4(SRVGG_WEIGHT(1445), SRVGG_WEIGHT(1446), SRVGG_WEIGHT(1447), SRVGG_WEIGHT(1448)) * i1_0_1;
    res0 += M4(SRVGG_WEIGHT(1449), SRVGG_WEIGHT(1450), SRVGG_WEIGHT(1451), SRVGG_WEIGHT(1452)) * i1_1_1;
    res0 += M4(SRVGG_WEIGHT(1453), SRVGG_WEIGHT(1454), SRVGG_WEIGHT(1455), SRVGG_WEIGHT(1456)) * i1_2_1;
    res0 += M4(SRVGG_WEIGHT(1457), SRVGG_WEIGHT(1458), SRVGG_WEIGHT(1459), SRVGG_WEIGHT(1460)) * i1_0_2;
    res0 += M4(SRVGG_WEIGHT(1461), SRVGG_WEIGHT(1462), SRVGG_WEIGHT(1463), SRVGG_WEIGHT(1464)) * i1_1_2;
    res0 += M4(SRVGG_WEIGHT(1465), SRVGG_WEIGHT(1466), SRVGG_WEIGHT(1467), SRVGG_WEIGHT(1468)) * i1_2_2;
    res1 += M4(SRVGG_WEIGHT(1469), SRVGG_WEIGHT(1470), SRVGG_WEIGHT(1471), SRVGG_WEIGHT(1472)) * i1_0_0;
    res1 += M4(SRVGG_WEIGHT(1473), SRVGG_WEIGHT(1474), SRVGG_WEIGHT(1475), SRVGG_WEIGHT(1476)) * i1_1_0;
    res1 += M4(SRVGG_WEIGHT(1477), SRVGG_WEIGHT(1478), SRVGG_WEIGHT(1479), SRVGG_WEIGHT(1480)) * i1_2_0;
    res1 += M4(SRVGG_WEIGHT(1481), SRVGG_WEIGHT(1482), SRVGG_WEIGHT(1483), SRVGG_WEIGHT(1484)) * i1_0_1;
    res1 += M4(SRVGG_WEIGHT(1485), SRVGG_WEIGHT(1486), SRVGG_WEIGHT(1487), SRVGG_WEIGHT(1488)) * i1_1_1;
    res1 += M4(SRVGG_WEIGHT(1489), SRVGG_WEIGHT(1490), SRVGG_WEIGHT(1491), SRVGG_WEIGHT(1492)) * i1_2_1;
    res1 += M4(SRVGG_WEIGHT(1493), SRVGG_WEIGHT(1494), SRVGG_WEIGHT(1495), SRVGG_WEIGHT(1496)) * i1_0_2;
    res1 += M4(SRVGG_WEIGHT(1497), SRVGG_WEIGHT(1498), SRVGG_WEIGHT(1499), SRVGG_WEIGHT(1500)) * i1_1_2;
    res1 += M4(SRVGG_WEIGHT(1501), SRVGG_WEIGHT(1502), SRVGG_WEIGHT(1503), SRVGG_WEIGHT(1504)) * i1_2_2;
    res2 += M4(SRVGG_WEIGHT(1505), SRVGG_WEIGHT(1506), SRVGG_WEIGHT(1507), SRVGG_WEIGHT(1508)) * i1_0_0;
    res2 += M4(SRVGG_WEIGHT(1509), SRVGG_WEIGHT(1510), SRVGG_WEIGHT(1511), SRVGG_WEIGHT(1512)) * i1_1_0;
    res2 += M4(SRVGG_WEIGHT(1513), SRVGG_WEIGHT(1514), SRVGG_WEIGHT(1515), SRVGG_WEIGHT(1516)) * i1_2_0;
    res2 += M4(SRVGG_WEIGHT(1517), SRVGG_WEIGHT(1518), SRVGG_WEIGHT(1519), SRVGG_WEIGHT(1520)) * i1_0_1;
    res2 += M4(SRVGG_WEIGHT(1521), SRVGG_WEIGHT(1522), SRVGG_WEIGHT(1523), SRVGG_WEIGHT(1524)) * i1_1_1;
    res2 += M4(SRVGG_WEIGHT(1525), SRVGG_WEIGHT(1526), SRVGG_WEIGHT(1527), SRVGG_WEIGHT(1528)) * i1_2_1;
    res2 += M4(SRVGG_WEIGHT(1529), SRVGG_WEIGHT(1530), SRVGG_WEIGHT(1531), SRVGG_WEIGHT(1532)) * i1_0_2;
    res2 += M4(SRVGG_WEIGHT(1533), SRVGG_WEIGHT(1534), SRVGG_WEIGHT(1535), SRVGG_WEIGHT(1536)) * i1_1_2;
    res2 += M4(SRVGG_WEIGHT(1537), SRVGG_WEIGHT(1538), SRVGG_WEIGHT(1539), SRVGG_WEIGHT(1540)) * i1_2_2;
    res3 += M4(SRVGG_WEIGHT(1541), SRVGG_WEIGHT(1542), SRVGG_WEIGHT(1543), SRVGG_WEIGHT(1544)) * i1_0_0;
    res3 += M4(SRVGG_WEIGHT(1545), SRVGG_WEIGHT(1546), SRVGG_WEIGHT(1547), SRVGG_WEIGHT(1548)) * i1_1_0;
    res3 += M4(SRVGG_WEIGHT(1549), SRVGG_WEIGHT(1550), SRVGG_WEIGHT(1551), SRVGG_WEIGHT(1552)) * i1_2_0;
    res3 += M4(SRVGG_WEIGHT(1553), SRVGG_WEIGHT(1554), SRVGG_WEIGHT(1555), SRVGG_WEIGHT(1556)) * i1_0_1;
    res3 += M4(SRVGG_WEIGHT(1557), SRVGG_WEIGHT(1558), SRVGG_WEIGHT(1559), SRVGG_WEIGHT(1560)) * i1_1_1;
    res3 += M4(SRVGG_WEIGHT(1561), SRVGG_WEIGHT(1562), SRVGG_WEIGHT(1563), SRVGG_WEIGHT(1564)) * i1_2_1;
    res3 += M4(SRVGG_WEIGHT(1565), SRVGG_WEIGHT(1566), SRVGG_WEIGHT(1567), SRVGG_WEIGHT(1568)) * i1_0_2;
    res3 += M4(SRVGG_WEIGHT(1569), SRVGG_WEIGHT(1570), SRVGG_WEIGHT(1571), SRVGG_WEIGHT(1572)) * i1_1_2;
    res3 += M4(SRVGG_WEIGHT(1573), SRVGG_WEIGHT(1574), SRVGG_WEIGHT(1575), SRVGG_WEIGHT(1576)) * i1_2_2;

    V4 i2_0_0 = inp[2][local_xy.y + 0][local_xy.x + 0];
    V4 i2_1_0 = inp[2][local_xy.y + 0][local_xy.x + 1];
    V4 i2_2_0 = inp[2][local_xy.y + 0][local_xy.x + 2];
    V4 i2_0_1 = inp[2][local_xy.y + 1][local_xy.x + 0];
    V4 i2_1_1 = inp[2][local_xy.y + 1][local_xy.x + 1];
    V4 i2_2_1 = inp[2][local_xy.y + 1][local_xy.x + 2];
    V4 i2_0_2 = inp[2][local_xy.y + 2][local_xy.x + 0];
    V4 i2_1_2 = inp[2][local_xy.y + 2][local_xy.x + 1];
    V4 i2_2_2 = inp[2][local_xy.y + 2][local_xy.x + 2];
    res0 += M4(SRVGG_WEIGHT(1577), SRVGG_WEIGHT(1578), SRVGG_WEIGHT(1579), SRVGG_WEIGHT(1580)) * i2_0_0;
    res0 += M4(SRVGG_WEIGHT(1581), SRVGG_WEIGHT(1582), SRVGG_WEIGHT(1583), SRVGG_WEIGHT(1584)) * i2_1_0;
    res0 += M4(SRVGG_WEIGHT(1585), SRVGG_WEIGHT(1586), SRVGG_WEIGHT(1587), SRVGG_WEIGHT(1588)) * i2_2_0;
    res0 += M4(SRVGG_WEIGHT(1589), SRVGG_WEIGHT(1590), SRVGG_WEIGHT(1591), SRVGG_WEIGHT(1592)) * i2_0_1;
    res0 += M4(SRVGG_WEIGHT(1593), SRVGG_WEIGHT(1594), SRVGG_WEIGHT(1595), SRVGG_WEIGHT(1596)) * i2_1_1;
    res0 += M4(SRVGG_WEIGHT(1597), SRVGG_WEIGHT(1598), SRVGG_WEIGHT(1599), SRVGG_WEIGHT(1600)) * i2_2_1;
    res0 += M4(SRVGG_WEIGHT(1601), SRVGG_WEIGHT(1602), SRVGG_WEIGHT(1603), SRVGG_WEIGHT(1604)) * i2_0_2;
    res0 += M4(SRVGG_WEIGHT(1605), SRVGG_WEIGHT(1606), SRVGG_WEIGHT(1607), SRVGG_WEIGHT(1608)) * i2_1_2;
    res0 += M4(SRVGG_WEIGHT(1609), SRVGG_WEIGHT(1610), SRVGG_WEIGHT(1611), SRVGG_WEIGHT(1612)) * i2_2_2;
    res1 += M4(SRVGG_WEIGHT(1613), SRVGG_WEIGHT(1614), SRVGG_WEIGHT(1615), SRVGG_WEIGHT(1616)) * i2_0_0;
    res1 += M4(SRVGG_WEIGHT(1617), SRVGG_WEIGHT(1618), SRVGG_WEIGHT(1619), SRVGG_WEIGHT(1620)) * i2_1_0;
    res1 += M4(SRVGG_WEIGHT(1621), SRVGG_WEIGHT(1622), SRVGG_WEIGHT(1623), SRVGG_WEIGHT(1624)) * i2_2_0;
    res1 += M4(SRVGG_WEIGHT(1625), SRVGG_WEIGHT(1626), SRVGG_WEIGHT(1627), SRVGG_WEIGHT(1628)) * i2_0_1;
    res1 += M4(SRVGG_WEIGHT(1629), SRVGG_WEIGHT(1630), SRVGG_WEIGHT(1631), SRVGG_WEIGHT(1632)) * i2_1_1;
    res1 += M4(SRVGG_WEIGHT(1633), SRVGG_WEIGHT(1634), SRVGG_WEIGHT(1635), SRVGG_WEIGHT(1636)) * i2_2_1;
    res1 += M4(SRVGG_WEIGHT(1637), SRVGG_WEIGHT(1638), SRVGG_WEIGHT(1639), SRVGG_WEIGHT(1640)) * i2_0_2;
    res1 += M4(SRVGG_WEIGHT(1641), SRVGG_WEIGHT(1642), SRVGG_WEIGHT(1643), SRVGG_WEIGHT(1644)) * i2_1_2;
    res1 += M4(SRVGG_WEIGHT(1645), SRVGG_WEIGHT(1646), SRVGG_WEIGHT(1647), SRVGG_WEIGHT(1648)) * i2_2_2;
    res2 += M4(SRVGG_WEIGHT(1649), SRVGG_WEIGHT(1650), SRVGG_WEIGHT(1651), SRVGG_WEIGHT(1652)) * i2_0_0;
    res2 += M4(SRVGG_WEIGHT(1653), SRVGG_WEIGHT(1654), SRVGG_WEIGHT(1655), SRVGG_WEIGHT(1656)) * i2_1_0;
    res2 += M4(SRVGG_WEIGHT(1657), SRVGG_WEIGHT(1658), SRVGG_WEIGHT(1659), SRVGG_WEIGHT(1660)) * i2_2_0;
    res2 += M4(SRVGG_WEIGHT(1661), SRVGG_WEIGHT(1662), SRVGG_WEIGHT(1663), SRVGG_WEIGHT(1664)) * i2_0_1;
    res2 += M4(SRVGG_WEIGHT(1665), SRVGG_WEIGHT(1666), SRVGG_WEIGHT(1667), SRVGG_WEIGHT(1668)) * i2_1_1;
    res2 += M4(SRVGG_WEIGHT(1669), SRVGG_WEIGHT(1670), SRVGG_WEIGHT(1671), SRVGG_WEIGHT(1672)) * i2_2_1;
    res2 += M4(SRVGG_WEIGHT(1673), SRVGG_WEIGHT(1674), SRVGG_WEIGHT(1675), SRVGG_WEIGHT(1676)) * i2_0_2;
    res2 += M4(SRVGG_WEIGHT(1677), SRVGG_WEIGHT(1678), SRVGG_WEIGHT(1679), SRVGG_WEIGHT(1680)) * i2_1_2;
    res2 += M4(SRVGG_WEIGHT(1681), SRVGG_WEIGHT(1682), SRVGG_WEIGHT(1683), SRVGG_WEIGHT(1684)) * i2_2_2;
    res3 += M4(SRVGG_WEIGHT(1685), SRVGG_WEIGHT(1686), SRVGG_WEIGHT(1687), SRVGG_WEIGHT(1688)) * i2_0_0;
    res3 += M4(SRVGG_WEIGHT(1689), SRVGG_WEIGHT(1690), SRVGG_WEIGHT(1691), SRVGG_WEIGHT(1692)) * i2_1_0;
    res3 += M4(SRVGG_WEIGHT(1693), SRVGG_WEIGHT(1694), SRVGG_WEIGHT(1695), SRVGG_WEIGHT(1696)) * i2_2_0;
    res3 += M4(SRVGG_WEIGHT(1697), SRVGG_WEIGHT(1698), SRVGG_WEIGHT(1699), SRVGG_WEIGHT(1700)) * i2_0_1;
    res3 += M4(SRVGG_WEIGHT(1701), SRVGG_WEIGHT(1702), SRVGG_WEIGHT(1703), SRVGG_WEIGHT(1704)) * i2_1_1;
    res3 += M4(SRVGG_WEIGHT(1705), SRVGG_WEIGHT(1706), SRVGG_WEIGHT(1707), SRVGG_WEIGHT(1708)) * i2_2_1;
    res3 += M4(SRVGG_WEIGHT(1709), SRVGG_WEIGHT(1710), SRVGG_WEIGHT(1711), SRVGG_WEIGHT(1712)) * i2_0_2;
    res3 += M4(SRVGG_WEIGHT(1713), SRVGG_WEIGHT(1714), SRVGG_WEIGHT(1715), SRVGG_WEIGHT(1716)) * i2_1_2;
    res3 += M4(SRVGG_WEIGHT(1717), SRVGG_WEIGHT(1718), SRVGG_WEIGHT(1719), SRVGG_WEIGHT(1720)) * i2_2_2;

    V4 i3_0_0 = inp[3][local_xy.y + 0][local_xy.x + 0];
    V4 i3_1_0 = inp[3][local_xy.y + 0][local_xy.x + 1];
    V4 i3_2_0 = inp[3][local_xy.y + 0][local_xy.x + 2];
    V4 i3_0_1 = inp[3][local_xy.y + 1][local_xy.x + 0];
    V4 i3_1_1 = inp[3][local_xy.y + 1][local_xy.x + 1];
    V4 i3_2_1 = inp[3][local_xy.y + 1][local_xy.x + 2];
    V4 i3_0_2 = inp[3][local_xy.y + 2][local_xy.x + 0];
    V4 i3_1_2 = inp[3][local_xy.y + 2][local_xy.x + 1];
    V4 i3_2_2 = inp[3][local_xy.y + 2][local_xy.x + 2];
    res0 += M4(SRVGG_WEIGHT(1721), SRVGG_WEIGHT(1722), SRVGG_WEIGHT(1723), SRVGG_WEIGHT(1724)) * i3_0_0;
    res0 += M4(SRVGG_WEIGHT(1725), SRVGG_WEIGHT(1726), SRVGG_WEIGHT(1727), SRVGG_WEIGHT(1728)) * i3_1_0;
    res0 += M4(SRVGG_WEIGHT(1729), SRVGG_WEIGHT(1730), SRVGG_WEIGHT(1731), SRVGG_WEIGHT(1732)) * i3_2_0;
    res0 += M4(SRVGG_WEIGHT(1733), SRVGG_WEIGHT(1734), SRVGG_WEIGHT(1735), SRVGG_WEIGHT(1736)) * i3_0_1;
    res0 += M4(SRVGG_WEIGHT(1737), SRVGG_WEIGHT(1738), SRVGG_WEIGHT(1739), SRVGG_WEIGHT(1740)) * i3_1_1;
    res0 += M4(SRVGG_WEIGHT(1741), SRVGG_WEIGHT(1742), SRVGG_WEIGHT(1743), SRVGG_WEIGHT(1744)) * i3_2_1;
    res0 += M4(SRVGG_WEIGHT(1745), SRVGG_WEIGHT(1746), SRVGG_WEIGHT(1747), SRVGG_WEIGHT(1748)) * i3_0_2;
    res0 += M4(SRVGG_WEIGHT(1749), SRVGG_WEIGHT(1750), SRVGG_WEIGHT(1751), SRVGG_WEIGHT(1752)) * i3_1_2;
    res0 += M4(SRVGG_WEIGHT(1753), SRVGG_WEIGHT(1754), SRVGG_WEIGHT(1755), SRVGG_WEIGHT(1756)) * i3_2_2;
    res1 += M4(SRVGG_WEIGHT(1757), SRVGG_WEIGHT(1758), SRVGG_WEIGHT(1759), SRVGG_WEIGHT(1760)) * i3_0_0;
    res1 += M4(SRVGG_WEIGHT(1761), SRVGG_WEIGHT(1762), SRVGG_WEIGHT(1763), SRVGG_WEIGHT(1764)) * i3_1_0;
    res1 += M4(SRVGG_WEIGHT(1765), SRVGG_WEIGHT(1766), SRVGG_WEIGHT(1767), SRVGG_WEIGHT(1768)) * i3_2_0;
    res1 += M4(SRVGG_WEIGHT(1769), SRVGG_WEIGHT(1770), SRVGG_WEIGHT(1771), SRVGG_WEIGHT(1772)) * i3_0_1;
    res1 += M4(SRVGG_WEIGHT(1773), SRVGG_WEIGHT(1774), SRVGG_WEIGHT(1775), SRVGG_WEIGHT(1776)) * i3_1_1;
    res1 += M4(SRVGG_WEIGHT(1777), SRVGG_WEIGHT(1778), SRVGG_WEIGHT(1779), SRVGG_WEIGHT(1780)) * i3_2_1;
    res1 += M4(SRVGG_WEIGHT(1781), SRVGG_WEIGHT(1782), SRVGG_WEIGHT(1783), SRVGG_WEIGHT(1784)) * i3_0_2;
    res1 += M4(SRVGG_WEIGHT(1785), SRVGG_WEIGHT(1786), SRVGG_WEIGHT(1787), SRVGG_WEIGHT(1788)) * i3_1_2;
    res1 += M4(SRVGG_WEIGHT(1789), SRVGG_WEIGHT(1790), SRVGG_WEIGHT(1791), SRVGG_WEIGHT(1792)) * i3_2_2;
    res2 += M4(SRVGG_WEIGHT(1793), SRVGG_WEIGHT(1794), SRVGG_WEIGHT(1795), SRVGG_WEIGHT(1796)) * i3_0_0;
    res2 += M4(SRVGG_WEIGHT(1797), SRVGG_WEIGHT(1798), SRVGG_WEIGHT(1799), SRVGG_WEIGHT(1800)) * i3_1_0;
    res2 += M4(SRVGG_WEIGHT(1801), SRVGG_WEIGHT(1802), SRVGG_WEIGHT(1803), SRVGG_WEIGHT(1804)) * i3_2_0;
    res2 += M4(SRVGG_WEIGHT(1805), SRVGG_WEIGHT(1806), SRVGG_WEIGHT(1807), SRVGG_WEIGHT(1808)) * i3_0_1;
    res2 += M4(SRVGG_WEIGHT(1809), SRVGG_WEIGHT(1810), SRVGG_WEIGHT(1811), SRVGG_WEIGHT(1812)) * i3_1_1;
    res2 += M4(SRVGG_WEIGHT(1813), SRVGG_WEIGHT(1814), SRVGG_WEIGHT(1815), SRVGG_WEIGHT(1816)) * i3_2_1;
    res2 += M4(SRVGG_WEIGHT(1817), SRVGG_WEIGHT(1818), SRVGG_WEIGHT(1819), SRVGG_WEIGHT(1820)) * i3_0_2;
    res2 += M4(SRVGG_WEIGHT(1821), SRVGG_WEIGHT(1822), SRVGG_WEIGHT(1823), SRVGG_WEIGHT(1824)) * i3_1_2;
    res2 += M4(SRVGG_WEIGHT(1825), SRVGG_WEIGHT(1826), SRVGG_WEIGHT(1827), SRVGG_WEIGHT(1828)) * i3_2_2;
    res3 += M4(SRVGG_WEIGHT(1829), SRVGG_WEIGHT(1830), SRVGG_WEIGHT(1831), SRVGG_WEIGHT(1832)) * i3_0_0;
    res3 += M4(SRVGG_WEIGHT(1833), SRVGG_WEIGHT(1834), SRVGG_WEIGHT(1835), SRVGG_WEIGHT(1836)) * i3_1_0;
    res3 += M4(SRVGG_WEIGHT(1837), SRVGG_WEIGHT(1838), SRVGG_WEIGHT(1839), SRVGG_WEIGHT(1840)) * i3_2_0;
    res3 += M4(SRVGG_WEIGHT(1841), SRVGG_WEIGHT(1842), SRVGG_WEIGHT(1843), SRVGG_WEIGHT(1844)) * i3_0_1;
    res3 += M4(SRVGG_WEIGHT(1845), SRVGG_WEIGHT(1846), SRVGG_WEIGHT(1847), SRVGG_WEIGHT(1848)) * i3_1_1;
    res3 += M4(SRVGG_WEIGHT(1849), SRVGG_WEIGHT(1850), SRVGG_WEIGHT(1851), SRVGG_WEIGHT(1852)) * i3_2_1;
    res3 += M4(SRVGG_WEIGHT(1853), SRVGG_WEIGHT(1854), SRVGG_WEIGHT(1855), SRVGG_WEIGHT(1856)) * i3_0_2;
    res3 += M4(SRVGG_WEIGHT(1857), SRVGG_WEIGHT(1858), SRVGG_WEIGHT(1859), SRVGG_WEIGHT(1860)) * i3_1_2;
    res3 += M4(SRVGG_WEIGHT(1861), SRVGG_WEIGHT(1862), SRVGG_WEIGHT(1863), SRVGG_WEIGHT(1864)) * i3_2_2;

    ivec2 obase = ivec2(gl_GlobalInvocationID) * ivec2(2, 2);
    V4 s0 = SRVGG_WEIGHT(1865);
    res0 = max(res0, V4(0.0)) + s0 * min(res0, V4(0.0));
    imageStore(out_image, obase + ivec2(0, 0), res0);
    V4 s1 = SRVGG_WEIGHT(1866);
    res1 = max(res1, V4(0.0)) + s1 * min(res1, V4(0.0));
    imageStore(out_image, obase + ivec2(1, 0), res1);
    V4 s2 = SRVGG_WEIGHT(1867);
    res2 = max(res2, V4(0.0)) + s2 * min(res2, V4(0.0));
    imageStore(out_image, obase + ivec2(0, 1), res2);
    V4 s3 = SRVGG_WEIGHT(1868);
    res3 = max(res3, V4(0.0)) + s3 * min(res3, V4(0.0));
    imageStore(out_image, obase + ivec2(1, 1), res3);
}

//!HOOK MAIN
//!BIND conv3
//!BIND SRVGG_WEIGHTS
//!SAVE conv4
//!DESC [k7_modernAnime_FHD_x2_TEX] conv4+PReLU
//!WIDTH HOOKED.w 2.0 *
//!HEIGHT HOOKED.h 2.0 *
//!WHEN OUTPUT.w HOOKED.w 1.2 * > OUTPUT.h HOOKED.h 1.2 * > *
//!COMPONENTS 4
//!COMPUTE 16 16 8 8

#ifdef GL_EXT_shader_explicit_arithmetic_types_float16
#extension GL_EXT_shader_explicit_arithmetic_types_float16 : enable
#define V4 f16vec4
#define M4 f16mat4
#define F float16_t
#else
#define V4 vec4
#define M4 mat4
#define F float
#endif

#define SRVGG_WEIGHT(index) V4(texelFetch(SRVGG_WEIGHTS, ivec2((index) % 256, (index) / 256), 0))

const ivec2 ksize = ivec2(3, 3);
const ivec2 offset = ksize / 2;
const ivec2 wg_size = ivec2(gl_WorkGroupSize);
const ivec2 isize = wg_size + ksize - 1;
shared V4 inp[4][isize.y][isize.x];
void hook() {
    const uvec2 local_xy = gl_LocalInvocationID.xy;
    ivec2 base = ivec2(gl_WorkGroupID) * wg_size;
    for (uint y = local_xy.y; y < isize.y; y += wg_size.y) {
        for (uint x = local_xy.x; x < isize.x; x += wg_size.x) {
            ivec2 input_pixel = base + ivec2(x, y) - offset;
            inp[0][y][x] = V4(conv3_mul * texelFetch(conv3_raw, input_pixel * ivec2(2, 2) + ivec2(0, 0), 0));
            inp[1][y][x] = V4(conv3_mul * texelFetch(conv3_raw, input_pixel * ivec2(2, 2) + ivec2(1, 0), 0));
            inp[2][y][x] = V4(conv3_mul * texelFetch(conv3_raw, input_pixel * ivec2(2, 2) + ivec2(0, 1), 0));
            inp[3][y][x] = V4(conv3_mul * texelFetch(conv3_raw, input_pixel * ivec2(2, 2) + ivec2(1, 1), 0));
        }
    }
    barrier();

    V4 res0 = SRVGG_WEIGHT(1869);
    V4 res1 = SRVGG_WEIGHT(1870);
    V4 res2 = SRVGG_WEIGHT(1871);
    V4 res3 = SRVGG_WEIGHT(1872);

    V4 i0_0_0 = inp[0][local_xy.y + 0][local_xy.x + 0];
    V4 i0_1_0 = inp[0][local_xy.y + 0][local_xy.x + 1];
    V4 i0_2_0 = inp[0][local_xy.y + 0][local_xy.x + 2];
    V4 i0_0_1 = inp[0][local_xy.y + 1][local_xy.x + 0];
    V4 i0_1_1 = inp[0][local_xy.y + 1][local_xy.x + 1];
    V4 i0_2_1 = inp[0][local_xy.y + 1][local_xy.x + 2];
    V4 i0_0_2 = inp[0][local_xy.y + 2][local_xy.x + 0];
    V4 i0_1_2 = inp[0][local_xy.y + 2][local_xy.x + 1];
    V4 i0_2_2 = inp[0][local_xy.y + 2][local_xy.x + 2];
    res0 += M4(SRVGG_WEIGHT(1873), SRVGG_WEIGHT(1874), SRVGG_WEIGHT(1875), SRVGG_WEIGHT(1876)) * i0_0_0;
    res0 += M4(SRVGG_WEIGHT(1877), SRVGG_WEIGHT(1878), SRVGG_WEIGHT(1879), SRVGG_WEIGHT(1880)) * i0_1_0;
    res0 += M4(SRVGG_WEIGHT(1881), SRVGG_WEIGHT(1882), SRVGG_WEIGHT(1883), SRVGG_WEIGHT(1884)) * i0_2_0;
    res0 += M4(SRVGG_WEIGHT(1885), SRVGG_WEIGHT(1886), SRVGG_WEIGHT(1887), SRVGG_WEIGHT(1888)) * i0_0_1;
    res0 += M4(SRVGG_WEIGHT(1889), SRVGG_WEIGHT(1890), SRVGG_WEIGHT(1891), SRVGG_WEIGHT(1892)) * i0_1_1;
    res0 += M4(SRVGG_WEIGHT(1893), SRVGG_WEIGHT(1894), SRVGG_WEIGHT(1895), SRVGG_WEIGHT(1896)) * i0_2_1;
    res0 += M4(SRVGG_WEIGHT(1897), SRVGG_WEIGHT(1898), SRVGG_WEIGHT(1899), SRVGG_WEIGHT(1900)) * i0_0_2;
    res0 += M4(SRVGG_WEIGHT(1901), SRVGG_WEIGHT(1902), SRVGG_WEIGHT(1903), SRVGG_WEIGHT(1904)) * i0_1_2;
    res0 += M4(SRVGG_WEIGHT(1905), SRVGG_WEIGHT(1906), SRVGG_WEIGHT(1907), SRVGG_WEIGHT(1908)) * i0_2_2;
    res1 += M4(SRVGG_WEIGHT(1909), SRVGG_WEIGHT(1910), SRVGG_WEIGHT(1911), SRVGG_WEIGHT(1912)) * i0_0_0;
    res1 += M4(SRVGG_WEIGHT(1913), SRVGG_WEIGHT(1914), SRVGG_WEIGHT(1915), SRVGG_WEIGHT(1916)) * i0_1_0;
    res1 += M4(SRVGG_WEIGHT(1917), SRVGG_WEIGHT(1918), SRVGG_WEIGHT(1919), SRVGG_WEIGHT(1920)) * i0_2_0;
    res1 += M4(SRVGG_WEIGHT(1921), SRVGG_WEIGHT(1922), SRVGG_WEIGHT(1923), SRVGG_WEIGHT(1924)) * i0_0_1;
    res1 += M4(SRVGG_WEIGHT(1925), SRVGG_WEIGHT(1926), SRVGG_WEIGHT(1927), SRVGG_WEIGHT(1928)) * i0_1_1;
    res1 += M4(SRVGG_WEIGHT(1929), SRVGG_WEIGHT(1930), SRVGG_WEIGHT(1931), SRVGG_WEIGHT(1932)) * i0_2_1;
    res1 += M4(SRVGG_WEIGHT(1933), SRVGG_WEIGHT(1934), SRVGG_WEIGHT(1935), SRVGG_WEIGHT(1936)) * i0_0_2;
    res1 += M4(SRVGG_WEIGHT(1937), SRVGG_WEIGHT(1938), SRVGG_WEIGHT(1939), SRVGG_WEIGHT(1940)) * i0_1_2;
    res1 += M4(SRVGG_WEIGHT(1941), SRVGG_WEIGHT(1942), SRVGG_WEIGHT(1943), SRVGG_WEIGHT(1944)) * i0_2_2;
    res2 += M4(SRVGG_WEIGHT(1945), SRVGG_WEIGHT(1946), SRVGG_WEIGHT(1947), SRVGG_WEIGHT(1948)) * i0_0_0;
    res2 += M4(SRVGG_WEIGHT(1949), SRVGG_WEIGHT(1950), SRVGG_WEIGHT(1951), SRVGG_WEIGHT(1952)) * i0_1_0;
    res2 += M4(SRVGG_WEIGHT(1953), SRVGG_WEIGHT(1954), SRVGG_WEIGHT(1955), SRVGG_WEIGHT(1956)) * i0_2_0;
    res2 += M4(SRVGG_WEIGHT(1957), SRVGG_WEIGHT(1958), SRVGG_WEIGHT(1959), SRVGG_WEIGHT(1960)) * i0_0_1;
    res2 += M4(SRVGG_WEIGHT(1961), SRVGG_WEIGHT(1962), SRVGG_WEIGHT(1963), SRVGG_WEIGHT(1964)) * i0_1_1;
    res2 += M4(SRVGG_WEIGHT(1965), SRVGG_WEIGHT(1966), SRVGG_WEIGHT(1967), SRVGG_WEIGHT(1968)) * i0_2_1;
    res2 += M4(SRVGG_WEIGHT(1969), SRVGG_WEIGHT(1970), SRVGG_WEIGHT(1971), SRVGG_WEIGHT(1972)) * i0_0_2;
    res2 += M4(SRVGG_WEIGHT(1973), SRVGG_WEIGHT(1974), SRVGG_WEIGHT(1975), SRVGG_WEIGHT(1976)) * i0_1_2;
    res2 += M4(SRVGG_WEIGHT(1977), SRVGG_WEIGHT(1978), SRVGG_WEIGHT(1979), SRVGG_WEIGHT(1980)) * i0_2_2;
    res3 += M4(SRVGG_WEIGHT(1981), SRVGG_WEIGHT(1982), SRVGG_WEIGHT(1983), SRVGG_WEIGHT(1984)) * i0_0_0;
    res3 += M4(SRVGG_WEIGHT(1985), SRVGG_WEIGHT(1986), SRVGG_WEIGHT(1987), SRVGG_WEIGHT(1988)) * i0_1_0;
    res3 += M4(SRVGG_WEIGHT(1989), SRVGG_WEIGHT(1990), SRVGG_WEIGHT(1991), SRVGG_WEIGHT(1992)) * i0_2_0;
    res3 += M4(SRVGG_WEIGHT(1993), SRVGG_WEIGHT(1994), SRVGG_WEIGHT(1995), SRVGG_WEIGHT(1996)) * i0_0_1;
    res3 += M4(SRVGG_WEIGHT(1997), SRVGG_WEIGHT(1998), SRVGG_WEIGHT(1999), SRVGG_WEIGHT(2000)) * i0_1_1;
    res3 += M4(SRVGG_WEIGHT(2001), SRVGG_WEIGHT(2002), SRVGG_WEIGHT(2003), SRVGG_WEIGHT(2004)) * i0_2_1;
    res3 += M4(SRVGG_WEIGHT(2005), SRVGG_WEIGHT(2006), SRVGG_WEIGHT(2007), SRVGG_WEIGHT(2008)) * i0_0_2;
    res3 += M4(SRVGG_WEIGHT(2009), SRVGG_WEIGHT(2010), SRVGG_WEIGHT(2011), SRVGG_WEIGHT(2012)) * i0_1_2;
    res3 += M4(SRVGG_WEIGHT(2013), SRVGG_WEIGHT(2014), SRVGG_WEIGHT(2015), SRVGG_WEIGHT(2016)) * i0_2_2;

    V4 i1_0_0 = inp[1][local_xy.y + 0][local_xy.x + 0];
    V4 i1_1_0 = inp[1][local_xy.y + 0][local_xy.x + 1];
    V4 i1_2_0 = inp[1][local_xy.y + 0][local_xy.x + 2];
    V4 i1_0_1 = inp[1][local_xy.y + 1][local_xy.x + 0];
    V4 i1_1_1 = inp[1][local_xy.y + 1][local_xy.x + 1];
    V4 i1_2_1 = inp[1][local_xy.y + 1][local_xy.x + 2];
    V4 i1_0_2 = inp[1][local_xy.y + 2][local_xy.x + 0];
    V4 i1_1_2 = inp[1][local_xy.y + 2][local_xy.x + 1];
    V4 i1_2_2 = inp[1][local_xy.y + 2][local_xy.x + 2];
    res0 += M4(SRVGG_WEIGHT(2017), SRVGG_WEIGHT(2018), SRVGG_WEIGHT(2019), SRVGG_WEIGHT(2020)) * i1_0_0;
    res0 += M4(SRVGG_WEIGHT(2021), SRVGG_WEIGHT(2022), SRVGG_WEIGHT(2023), SRVGG_WEIGHT(2024)) * i1_1_0;
    res0 += M4(SRVGG_WEIGHT(2025), SRVGG_WEIGHT(2026), SRVGG_WEIGHT(2027), SRVGG_WEIGHT(2028)) * i1_2_0;
    res0 += M4(SRVGG_WEIGHT(2029), SRVGG_WEIGHT(2030), SRVGG_WEIGHT(2031), SRVGG_WEIGHT(2032)) * i1_0_1;
    res0 += M4(SRVGG_WEIGHT(2033), SRVGG_WEIGHT(2034), SRVGG_WEIGHT(2035), SRVGG_WEIGHT(2036)) * i1_1_1;
    res0 += M4(SRVGG_WEIGHT(2037), SRVGG_WEIGHT(2038), SRVGG_WEIGHT(2039), SRVGG_WEIGHT(2040)) * i1_2_1;
    res0 += M4(SRVGG_WEIGHT(2041), SRVGG_WEIGHT(2042), SRVGG_WEIGHT(2043), SRVGG_WEIGHT(2044)) * i1_0_2;
    res0 += M4(SRVGG_WEIGHT(2045), SRVGG_WEIGHT(2046), SRVGG_WEIGHT(2047), SRVGG_WEIGHT(2048)) * i1_1_2;
    res0 += M4(SRVGG_WEIGHT(2049), SRVGG_WEIGHT(2050), SRVGG_WEIGHT(2051), SRVGG_WEIGHT(2052)) * i1_2_2;
    res1 += M4(SRVGG_WEIGHT(2053), SRVGG_WEIGHT(2054), SRVGG_WEIGHT(2055), SRVGG_WEIGHT(2056)) * i1_0_0;
    res1 += M4(SRVGG_WEIGHT(2057), SRVGG_WEIGHT(2058), SRVGG_WEIGHT(2059), SRVGG_WEIGHT(2060)) * i1_1_0;
    res1 += M4(SRVGG_WEIGHT(2061), SRVGG_WEIGHT(2062), SRVGG_WEIGHT(2063), SRVGG_WEIGHT(2064)) * i1_2_0;
    res1 += M4(SRVGG_WEIGHT(2065), SRVGG_WEIGHT(2066), SRVGG_WEIGHT(2067), SRVGG_WEIGHT(2068)) * i1_0_1;
    res1 += M4(SRVGG_WEIGHT(2069), SRVGG_WEIGHT(2070), SRVGG_WEIGHT(2071), SRVGG_WEIGHT(2072)) * i1_1_1;
    res1 += M4(SRVGG_WEIGHT(2073), SRVGG_WEIGHT(2074), SRVGG_WEIGHT(2075), SRVGG_WEIGHT(2076)) * i1_2_1;
    res1 += M4(SRVGG_WEIGHT(2077), SRVGG_WEIGHT(2078), SRVGG_WEIGHT(2079), SRVGG_WEIGHT(2080)) * i1_0_2;
    res1 += M4(SRVGG_WEIGHT(2081), SRVGG_WEIGHT(2082), SRVGG_WEIGHT(2083), SRVGG_WEIGHT(2084)) * i1_1_2;
    res1 += M4(SRVGG_WEIGHT(2085), SRVGG_WEIGHT(2086), SRVGG_WEIGHT(2087), SRVGG_WEIGHT(2088)) * i1_2_2;
    res2 += M4(SRVGG_WEIGHT(2089), SRVGG_WEIGHT(2090), SRVGG_WEIGHT(2091), SRVGG_WEIGHT(2092)) * i1_0_0;
    res2 += M4(SRVGG_WEIGHT(2093), SRVGG_WEIGHT(2094), SRVGG_WEIGHT(2095), SRVGG_WEIGHT(2096)) * i1_1_0;
    res2 += M4(SRVGG_WEIGHT(2097), SRVGG_WEIGHT(2098), SRVGG_WEIGHT(2099), SRVGG_WEIGHT(2100)) * i1_2_0;
    res2 += M4(SRVGG_WEIGHT(2101), SRVGG_WEIGHT(2102), SRVGG_WEIGHT(2103), SRVGG_WEIGHT(2104)) * i1_0_1;
    res2 += M4(SRVGG_WEIGHT(2105), SRVGG_WEIGHT(2106), SRVGG_WEIGHT(2107), SRVGG_WEIGHT(2108)) * i1_1_1;
    res2 += M4(SRVGG_WEIGHT(2109), SRVGG_WEIGHT(2110), SRVGG_WEIGHT(2111), SRVGG_WEIGHT(2112)) * i1_2_1;
    res2 += M4(SRVGG_WEIGHT(2113), SRVGG_WEIGHT(2114), SRVGG_WEIGHT(2115), SRVGG_WEIGHT(2116)) * i1_0_2;
    res2 += M4(SRVGG_WEIGHT(2117), SRVGG_WEIGHT(2118), SRVGG_WEIGHT(2119), SRVGG_WEIGHT(2120)) * i1_1_2;
    res2 += M4(SRVGG_WEIGHT(2121), SRVGG_WEIGHT(2122), SRVGG_WEIGHT(2123), SRVGG_WEIGHT(2124)) * i1_2_2;
    res3 += M4(SRVGG_WEIGHT(2125), SRVGG_WEIGHT(2126), SRVGG_WEIGHT(2127), SRVGG_WEIGHT(2128)) * i1_0_0;
    res3 += M4(SRVGG_WEIGHT(2129), SRVGG_WEIGHT(2130), SRVGG_WEIGHT(2131), SRVGG_WEIGHT(2132)) * i1_1_0;
    res3 += M4(SRVGG_WEIGHT(2133), SRVGG_WEIGHT(2134), SRVGG_WEIGHT(2135), SRVGG_WEIGHT(2136)) * i1_2_0;
    res3 += M4(SRVGG_WEIGHT(2137), SRVGG_WEIGHT(2138), SRVGG_WEIGHT(2139), SRVGG_WEIGHT(2140)) * i1_0_1;
    res3 += M4(SRVGG_WEIGHT(2141), SRVGG_WEIGHT(2142), SRVGG_WEIGHT(2143), SRVGG_WEIGHT(2144)) * i1_1_1;
    res3 += M4(SRVGG_WEIGHT(2145), SRVGG_WEIGHT(2146), SRVGG_WEIGHT(2147), SRVGG_WEIGHT(2148)) * i1_2_1;
    res3 += M4(SRVGG_WEIGHT(2149), SRVGG_WEIGHT(2150), SRVGG_WEIGHT(2151), SRVGG_WEIGHT(2152)) * i1_0_2;
    res3 += M4(SRVGG_WEIGHT(2153), SRVGG_WEIGHT(2154), SRVGG_WEIGHT(2155), SRVGG_WEIGHT(2156)) * i1_1_2;
    res3 += M4(SRVGG_WEIGHT(2157), SRVGG_WEIGHT(2158), SRVGG_WEIGHT(2159), SRVGG_WEIGHT(2160)) * i1_2_2;

    V4 i2_0_0 = inp[2][local_xy.y + 0][local_xy.x + 0];
    V4 i2_1_0 = inp[2][local_xy.y + 0][local_xy.x + 1];
    V4 i2_2_0 = inp[2][local_xy.y + 0][local_xy.x + 2];
    V4 i2_0_1 = inp[2][local_xy.y + 1][local_xy.x + 0];
    V4 i2_1_1 = inp[2][local_xy.y + 1][local_xy.x + 1];
    V4 i2_2_1 = inp[2][local_xy.y + 1][local_xy.x + 2];
    V4 i2_0_2 = inp[2][local_xy.y + 2][local_xy.x + 0];
    V4 i2_1_2 = inp[2][local_xy.y + 2][local_xy.x + 1];
    V4 i2_2_2 = inp[2][local_xy.y + 2][local_xy.x + 2];
    res0 += M4(SRVGG_WEIGHT(2161), SRVGG_WEIGHT(2162), SRVGG_WEIGHT(2163), SRVGG_WEIGHT(2164)) * i2_0_0;
    res0 += M4(SRVGG_WEIGHT(2165), SRVGG_WEIGHT(2166), SRVGG_WEIGHT(2167), SRVGG_WEIGHT(2168)) * i2_1_0;
    res0 += M4(SRVGG_WEIGHT(2169), SRVGG_WEIGHT(2170), SRVGG_WEIGHT(2171), SRVGG_WEIGHT(2172)) * i2_2_0;
    res0 += M4(SRVGG_WEIGHT(2173), SRVGG_WEIGHT(2174), SRVGG_WEIGHT(2175), SRVGG_WEIGHT(2176)) * i2_0_1;
    res0 += M4(SRVGG_WEIGHT(2177), SRVGG_WEIGHT(2178), SRVGG_WEIGHT(2179), SRVGG_WEIGHT(2180)) * i2_1_1;
    res0 += M4(SRVGG_WEIGHT(2181), SRVGG_WEIGHT(2182), SRVGG_WEIGHT(2183), SRVGG_WEIGHT(2184)) * i2_2_1;
    res0 += M4(SRVGG_WEIGHT(2185), SRVGG_WEIGHT(2186), SRVGG_WEIGHT(2187), SRVGG_WEIGHT(2188)) * i2_0_2;
    res0 += M4(SRVGG_WEIGHT(2189), SRVGG_WEIGHT(2190), SRVGG_WEIGHT(2191), SRVGG_WEIGHT(2192)) * i2_1_2;
    res0 += M4(SRVGG_WEIGHT(2193), SRVGG_WEIGHT(2194), SRVGG_WEIGHT(2195), SRVGG_WEIGHT(2196)) * i2_2_2;
    res1 += M4(SRVGG_WEIGHT(2197), SRVGG_WEIGHT(2198), SRVGG_WEIGHT(2199), SRVGG_WEIGHT(2200)) * i2_0_0;
    res1 += M4(SRVGG_WEIGHT(2201), SRVGG_WEIGHT(2202), SRVGG_WEIGHT(2203), SRVGG_WEIGHT(2204)) * i2_1_0;
    res1 += M4(SRVGG_WEIGHT(2205), SRVGG_WEIGHT(2206), SRVGG_WEIGHT(2207), SRVGG_WEIGHT(2208)) * i2_2_0;
    res1 += M4(SRVGG_WEIGHT(2209), SRVGG_WEIGHT(2210), SRVGG_WEIGHT(2211), SRVGG_WEIGHT(2212)) * i2_0_1;
    res1 += M4(SRVGG_WEIGHT(2213), SRVGG_WEIGHT(2214), SRVGG_WEIGHT(2215), SRVGG_WEIGHT(2216)) * i2_1_1;
    res1 += M4(SRVGG_WEIGHT(2217), SRVGG_WEIGHT(2218), SRVGG_WEIGHT(2219), SRVGG_WEIGHT(2220)) * i2_2_1;
    res1 += M4(SRVGG_WEIGHT(2221), SRVGG_WEIGHT(2222), SRVGG_WEIGHT(2223), SRVGG_WEIGHT(2224)) * i2_0_2;
    res1 += M4(SRVGG_WEIGHT(2225), SRVGG_WEIGHT(2226), SRVGG_WEIGHT(2227), SRVGG_WEIGHT(2228)) * i2_1_2;
    res1 += M4(SRVGG_WEIGHT(2229), SRVGG_WEIGHT(2230), SRVGG_WEIGHT(2231), SRVGG_WEIGHT(2232)) * i2_2_2;
    res2 += M4(SRVGG_WEIGHT(2233), SRVGG_WEIGHT(2234), SRVGG_WEIGHT(2235), SRVGG_WEIGHT(2236)) * i2_0_0;
    res2 += M4(SRVGG_WEIGHT(2237), SRVGG_WEIGHT(2238), SRVGG_WEIGHT(2239), SRVGG_WEIGHT(2240)) * i2_1_0;
    res2 += M4(SRVGG_WEIGHT(2241), SRVGG_WEIGHT(2242), SRVGG_WEIGHT(2243), SRVGG_WEIGHT(2244)) * i2_2_0;
    res2 += M4(SRVGG_WEIGHT(2245), SRVGG_WEIGHT(2246), SRVGG_WEIGHT(2247), SRVGG_WEIGHT(2248)) * i2_0_1;
    res2 += M4(SRVGG_WEIGHT(2249), SRVGG_WEIGHT(2250), SRVGG_WEIGHT(2251), SRVGG_WEIGHT(2252)) * i2_1_1;
    res2 += M4(SRVGG_WEIGHT(2253), SRVGG_WEIGHT(2254), SRVGG_WEIGHT(2255), SRVGG_WEIGHT(2256)) * i2_2_1;
    res2 += M4(SRVGG_WEIGHT(2257), SRVGG_WEIGHT(2258), SRVGG_WEIGHT(2259), SRVGG_WEIGHT(2260)) * i2_0_2;
    res2 += M4(SRVGG_WEIGHT(2261), SRVGG_WEIGHT(2262), SRVGG_WEIGHT(2263), SRVGG_WEIGHT(2264)) * i2_1_2;
    res2 += M4(SRVGG_WEIGHT(2265), SRVGG_WEIGHT(2266), SRVGG_WEIGHT(2267), SRVGG_WEIGHT(2268)) * i2_2_2;
    res3 += M4(SRVGG_WEIGHT(2269), SRVGG_WEIGHT(2270), SRVGG_WEIGHT(2271), SRVGG_WEIGHT(2272)) * i2_0_0;
    res3 += M4(SRVGG_WEIGHT(2273), SRVGG_WEIGHT(2274), SRVGG_WEIGHT(2275), SRVGG_WEIGHT(2276)) * i2_1_0;
    res3 += M4(SRVGG_WEIGHT(2277), SRVGG_WEIGHT(2278), SRVGG_WEIGHT(2279), SRVGG_WEIGHT(2280)) * i2_2_0;
    res3 += M4(SRVGG_WEIGHT(2281), SRVGG_WEIGHT(2282), SRVGG_WEIGHT(2283), SRVGG_WEIGHT(2284)) * i2_0_1;
    res3 += M4(SRVGG_WEIGHT(2285), SRVGG_WEIGHT(2286), SRVGG_WEIGHT(2287), SRVGG_WEIGHT(2288)) * i2_1_1;
    res3 += M4(SRVGG_WEIGHT(2289), SRVGG_WEIGHT(2290), SRVGG_WEIGHT(2291), SRVGG_WEIGHT(2292)) * i2_2_1;
    res3 += M4(SRVGG_WEIGHT(2293), SRVGG_WEIGHT(2294), SRVGG_WEIGHT(2295), SRVGG_WEIGHT(2296)) * i2_0_2;
    res3 += M4(SRVGG_WEIGHT(2297), SRVGG_WEIGHT(2298), SRVGG_WEIGHT(2299), SRVGG_WEIGHT(2300)) * i2_1_2;
    res3 += M4(SRVGG_WEIGHT(2301), SRVGG_WEIGHT(2302), SRVGG_WEIGHT(2303), SRVGG_WEIGHT(2304)) * i2_2_2;

    V4 i3_0_0 = inp[3][local_xy.y + 0][local_xy.x + 0];
    V4 i3_1_0 = inp[3][local_xy.y + 0][local_xy.x + 1];
    V4 i3_2_0 = inp[3][local_xy.y + 0][local_xy.x + 2];
    V4 i3_0_1 = inp[3][local_xy.y + 1][local_xy.x + 0];
    V4 i3_1_1 = inp[3][local_xy.y + 1][local_xy.x + 1];
    V4 i3_2_1 = inp[3][local_xy.y + 1][local_xy.x + 2];
    V4 i3_0_2 = inp[3][local_xy.y + 2][local_xy.x + 0];
    V4 i3_1_2 = inp[3][local_xy.y + 2][local_xy.x + 1];
    V4 i3_2_2 = inp[3][local_xy.y + 2][local_xy.x + 2];
    res0 += M4(SRVGG_WEIGHT(2305), SRVGG_WEIGHT(2306), SRVGG_WEIGHT(2307), SRVGG_WEIGHT(2308)) * i3_0_0;
    res0 += M4(SRVGG_WEIGHT(2309), SRVGG_WEIGHT(2310), SRVGG_WEIGHT(2311), SRVGG_WEIGHT(2312)) * i3_1_0;
    res0 += M4(SRVGG_WEIGHT(2313), SRVGG_WEIGHT(2314), SRVGG_WEIGHT(2315), SRVGG_WEIGHT(2316)) * i3_2_0;
    res0 += M4(SRVGG_WEIGHT(2317), SRVGG_WEIGHT(2318), SRVGG_WEIGHT(2319), SRVGG_WEIGHT(2320)) * i3_0_1;
    res0 += M4(SRVGG_WEIGHT(2321), SRVGG_WEIGHT(2322), SRVGG_WEIGHT(2323), SRVGG_WEIGHT(2324)) * i3_1_1;
    res0 += M4(SRVGG_WEIGHT(2325), SRVGG_WEIGHT(2326), SRVGG_WEIGHT(2327), SRVGG_WEIGHT(2328)) * i3_2_1;
    res0 += M4(SRVGG_WEIGHT(2329), SRVGG_WEIGHT(2330), SRVGG_WEIGHT(2331), SRVGG_WEIGHT(2332)) * i3_0_2;
    res0 += M4(SRVGG_WEIGHT(2333), SRVGG_WEIGHT(2334), SRVGG_WEIGHT(2335), SRVGG_WEIGHT(2336)) * i3_1_2;
    res0 += M4(SRVGG_WEIGHT(2337), SRVGG_WEIGHT(2338), SRVGG_WEIGHT(2339), SRVGG_WEIGHT(2340)) * i3_2_2;
    res1 += M4(SRVGG_WEIGHT(2341), SRVGG_WEIGHT(2342), SRVGG_WEIGHT(2343), SRVGG_WEIGHT(2344)) * i3_0_0;
    res1 += M4(SRVGG_WEIGHT(2345), SRVGG_WEIGHT(2346), SRVGG_WEIGHT(2347), SRVGG_WEIGHT(2348)) * i3_1_0;
    res1 += M4(SRVGG_WEIGHT(2349), SRVGG_WEIGHT(2350), SRVGG_WEIGHT(2351), SRVGG_WEIGHT(2352)) * i3_2_0;
    res1 += M4(SRVGG_WEIGHT(2353), SRVGG_WEIGHT(2354), SRVGG_WEIGHT(2355), SRVGG_WEIGHT(2356)) * i3_0_1;
    res1 += M4(SRVGG_WEIGHT(2357), SRVGG_WEIGHT(2358), SRVGG_WEIGHT(2359), SRVGG_WEIGHT(2360)) * i3_1_1;
    res1 += M4(SRVGG_WEIGHT(2361), SRVGG_WEIGHT(2362), SRVGG_WEIGHT(2363), SRVGG_WEIGHT(2364)) * i3_2_1;
    res1 += M4(SRVGG_WEIGHT(2365), SRVGG_WEIGHT(2366), SRVGG_WEIGHT(2367), SRVGG_WEIGHT(2368)) * i3_0_2;
    res1 += M4(SRVGG_WEIGHT(2369), SRVGG_WEIGHT(2370), SRVGG_WEIGHT(2371), SRVGG_WEIGHT(2372)) * i3_1_2;
    res1 += M4(SRVGG_WEIGHT(2373), SRVGG_WEIGHT(2374), SRVGG_WEIGHT(2375), SRVGG_WEIGHT(2376)) * i3_2_2;
    res2 += M4(SRVGG_WEIGHT(2377), SRVGG_WEIGHT(2378), SRVGG_WEIGHT(2379), SRVGG_WEIGHT(2380)) * i3_0_0;
    res2 += M4(SRVGG_WEIGHT(2381), SRVGG_WEIGHT(2382), SRVGG_WEIGHT(2383), SRVGG_WEIGHT(2384)) * i3_1_0;
    res2 += M4(SRVGG_WEIGHT(2385), SRVGG_WEIGHT(2386), SRVGG_WEIGHT(2387), SRVGG_WEIGHT(2388)) * i3_2_0;
    res2 += M4(SRVGG_WEIGHT(2389), SRVGG_WEIGHT(2390), SRVGG_WEIGHT(2391), SRVGG_WEIGHT(2392)) * i3_0_1;
    res2 += M4(SRVGG_WEIGHT(2393), SRVGG_WEIGHT(2394), SRVGG_WEIGHT(2395), SRVGG_WEIGHT(2396)) * i3_1_1;
    res2 += M4(SRVGG_WEIGHT(2397), SRVGG_WEIGHT(2398), SRVGG_WEIGHT(2399), SRVGG_WEIGHT(2400)) * i3_2_1;
    res2 += M4(SRVGG_WEIGHT(2401), SRVGG_WEIGHT(2402), SRVGG_WEIGHT(2403), SRVGG_WEIGHT(2404)) * i3_0_2;
    res2 += M4(SRVGG_WEIGHT(2405), SRVGG_WEIGHT(2406), SRVGG_WEIGHT(2407), SRVGG_WEIGHT(2408)) * i3_1_2;
    res2 += M4(SRVGG_WEIGHT(2409), SRVGG_WEIGHT(2410), SRVGG_WEIGHT(2411), SRVGG_WEIGHT(2412)) * i3_2_2;
    res3 += M4(SRVGG_WEIGHT(2413), SRVGG_WEIGHT(2414), SRVGG_WEIGHT(2415), SRVGG_WEIGHT(2416)) * i3_0_0;
    res3 += M4(SRVGG_WEIGHT(2417), SRVGG_WEIGHT(2418), SRVGG_WEIGHT(2419), SRVGG_WEIGHT(2420)) * i3_1_0;
    res3 += M4(SRVGG_WEIGHT(2421), SRVGG_WEIGHT(2422), SRVGG_WEIGHT(2423), SRVGG_WEIGHT(2424)) * i3_2_0;
    res3 += M4(SRVGG_WEIGHT(2425), SRVGG_WEIGHT(2426), SRVGG_WEIGHT(2427), SRVGG_WEIGHT(2428)) * i3_0_1;
    res3 += M4(SRVGG_WEIGHT(2429), SRVGG_WEIGHT(2430), SRVGG_WEIGHT(2431), SRVGG_WEIGHT(2432)) * i3_1_1;
    res3 += M4(SRVGG_WEIGHT(2433), SRVGG_WEIGHT(2434), SRVGG_WEIGHT(2435), SRVGG_WEIGHT(2436)) * i3_2_1;
    res3 += M4(SRVGG_WEIGHT(2437), SRVGG_WEIGHT(2438), SRVGG_WEIGHT(2439), SRVGG_WEIGHT(2440)) * i3_0_2;
    res3 += M4(SRVGG_WEIGHT(2441), SRVGG_WEIGHT(2442), SRVGG_WEIGHT(2443), SRVGG_WEIGHT(2444)) * i3_1_2;
    res3 += M4(SRVGG_WEIGHT(2445), SRVGG_WEIGHT(2446), SRVGG_WEIGHT(2447), SRVGG_WEIGHT(2448)) * i3_2_2;

    ivec2 obase = ivec2(gl_GlobalInvocationID) * ivec2(2, 2);
    V4 s0 = SRVGG_WEIGHT(2449);
    res0 = max(res0, V4(0.0)) + s0 * min(res0, V4(0.0));
    imageStore(out_image, obase + ivec2(0, 0), res0);
    V4 s1 = SRVGG_WEIGHT(2450);
    res1 = max(res1, V4(0.0)) + s1 * min(res1, V4(0.0));
    imageStore(out_image, obase + ivec2(1, 0), res1);
    V4 s2 = SRVGG_WEIGHT(2451);
    res2 = max(res2, V4(0.0)) + s2 * min(res2, V4(0.0));
    imageStore(out_image, obase + ivec2(0, 1), res2);
    V4 s3 = SRVGG_WEIGHT(2452);
    res3 = max(res3, V4(0.0)) + s3 * min(res3, V4(0.0));
    imageStore(out_image, obase + ivec2(1, 1), res3);
}

//!HOOK MAIN
//!BIND conv4
//!BIND SRVGG_WEIGHTS
//!SAVE conv5
//!DESC [k7_modernAnime_FHD_x2_TEX] conv5+PReLU
//!WIDTH HOOKED.w 2.0 *
//!HEIGHT HOOKED.h 2.0 *
//!WHEN OUTPUT.w HOOKED.w 1.2 * > OUTPUT.h HOOKED.h 1.2 * > *
//!COMPONENTS 4
//!COMPUTE 16 16 8 8

#ifdef GL_EXT_shader_explicit_arithmetic_types_float16
#extension GL_EXT_shader_explicit_arithmetic_types_float16 : enable
#define V4 f16vec4
#define M4 f16mat4
#define F float16_t
#else
#define V4 vec4
#define M4 mat4
#define F float
#endif

#define SRVGG_WEIGHT(index) V4(texelFetch(SRVGG_WEIGHTS, ivec2((index) % 256, (index) / 256), 0))

const ivec2 ksize = ivec2(3, 3);
const ivec2 offset = ksize / 2;
const ivec2 wg_size = ivec2(gl_WorkGroupSize);
const ivec2 isize = wg_size + ksize - 1;
shared V4 inp[4][isize.y][isize.x];
void hook() {
    const uvec2 local_xy = gl_LocalInvocationID.xy;
    ivec2 base = ivec2(gl_WorkGroupID) * wg_size;
    for (uint y = local_xy.y; y < isize.y; y += wg_size.y) {
        for (uint x = local_xy.x; x < isize.x; x += wg_size.x) {
            ivec2 input_pixel = base + ivec2(x, y) - offset;
            inp[0][y][x] = V4(conv4_mul * texelFetch(conv4_raw, input_pixel * ivec2(2, 2) + ivec2(0, 0), 0));
            inp[1][y][x] = V4(conv4_mul * texelFetch(conv4_raw, input_pixel * ivec2(2, 2) + ivec2(1, 0), 0));
            inp[2][y][x] = V4(conv4_mul * texelFetch(conv4_raw, input_pixel * ivec2(2, 2) + ivec2(0, 1), 0));
            inp[3][y][x] = V4(conv4_mul * texelFetch(conv4_raw, input_pixel * ivec2(2, 2) + ivec2(1, 1), 0));
        }
    }
    barrier();

    V4 res0 = SRVGG_WEIGHT(2453);
    V4 res1 = SRVGG_WEIGHT(2454);
    V4 res2 = SRVGG_WEIGHT(2455);
    V4 res3 = SRVGG_WEIGHT(2456);

    V4 i0_0_0 = inp[0][local_xy.y + 0][local_xy.x + 0];
    V4 i0_1_0 = inp[0][local_xy.y + 0][local_xy.x + 1];
    V4 i0_2_0 = inp[0][local_xy.y + 0][local_xy.x + 2];
    V4 i0_0_1 = inp[0][local_xy.y + 1][local_xy.x + 0];
    V4 i0_1_1 = inp[0][local_xy.y + 1][local_xy.x + 1];
    V4 i0_2_1 = inp[0][local_xy.y + 1][local_xy.x + 2];
    V4 i0_0_2 = inp[0][local_xy.y + 2][local_xy.x + 0];
    V4 i0_1_2 = inp[0][local_xy.y + 2][local_xy.x + 1];
    V4 i0_2_2 = inp[0][local_xy.y + 2][local_xy.x + 2];
    res0 += M4(SRVGG_WEIGHT(2457), SRVGG_WEIGHT(2458), SRVGG_WEIGHT(2459), SRVGG_WEIGHT(2460)) * i0_0_0;
    res0 += M4(SRVGG_WEIGHT(2461), SRVGG_WEIGHT(2462), SRVGG_WEIGHT(2463), SRVGG_WEIGHT(2464)) * i0_1_0;
    res0 += M4(SRVGG_WEIGHT(2465), SRVGG_WEIGHT(2466), SRVGG_WEIGHT(2467), SRVGG_WEIGHT(2468)) * i0_2_0;
    res0 += M4(SRVGG_WEIGHT(2469), SRVGG_WEIGHT(2470), SRVGG_WEIGHT(2471), SRVGG_WEIGHT(2472)) * i0_0_1;
    res0 += M4(SRVGG_WEIGHT(2473), SRVGG_WEIGHT(2474), SRVGG_WEIGHT(2475), SRVGG_WEIGHT(2476)) * i0_1_1;
    res0 += M4(SRVGG_WEIGHT(2477), SRVGG_WEIGHT(2478), SRVGG_WEIGHT(2479), SRVGG_WEIGHT(2480)) * i0_2_1;
    res0 += M4(SRVGG_WEIGHT(2481), SRVGG_WEIGHT(2482), SRVGG_WEIGHT(2483), SRVGG_WEIGHT(2484)) * i0_0_2;
    res0 += M4(SRVGG_WEIGHT(2485), SRVGG_WEIGHT(2486), SRVGG_WEIGHT(2487), SRVGG_WEIGHT(2488)) * i0_1_2;
    res0 += M4(SRVGG_WEIGHT(2489), SRVGG_WEIGHT(2490), SRVGG_WEIGHT(2491), SRVGG_WEIGHT(2492)) * i0_2_2;
    res1 += M4(SRVGG_WEIGHT(2493), SRVGG_WEIGHT(2494), SRVGG_WEIGHT(2495), SRVGG_WEIGHT(2496)) * i0_0_0;
    res1 += M4(SRVGG_WEIGHT(2497), SRVGG_WEIGHT(2498), SRVGG_WEIGHT(2499), SRVGG_WEIGHT(2500)) * i0_1_0;
    res1 += M4(SRVGG_WEIGHT(2501), SRVGG_WEIGHT(2502), SRVGG_WEIGHT(2503), SRVGG_WEIGHT(2504)) * i0_2_0;
    res1 += M4(SRVGG_WEIGHT(2505), SRVGG_WEIGHT(2506), SRVGG_WEIGHT(2507), SRVGG_WEIGHT(2508)) * i0_0_1;
    res1 += M4(SRVGG_WEIGHT(2509), SRVGG_WEIGHT(2510), SRVGG_WEIGHT(2511), SRVGG_WEIGHT(2512)) * i0_1_1;
    res1 += M4(SRVGG_WEIGHT(2513), SRVGG_WEIGHT(2514), SRVGG_WEIGHT(2515), SRVGG_WEIGHT(2516)) * i0_2_1;
    res1 += M4(SRVGG_WEIGHT(2517), SRVGG_WEIGHT(2518), SRVGG_WEIGHT(2519), SRVGG_WEIGHT(2520)) * i0_0_2;
    res1 += M4(SRVGG_WEIGHT(2521), SRVGG_WEIGHT(2522), SRVGG_WEIGHT(2523), SRVGG_WEIGHT(2524)) * i0_1_2;
    res1 += M4(SRVGG_WEIGHT(2525), SRVGG_WEIGHT(2526), SRVGG_WEIGHT(2527), SRVGG_WEIGHT(2528)) * i0_2_2;
    res2 += M4(SRVGG_WEIGHT(2529), SRVGG_WEIGHT(2530), SRVGG_WEIGHT(2531), SRVGG_WEIGHT(2532)) * i0_0_0;
    res2 += M4(SRVGG_WEIGHT(2533), SRVGG_WEIGHT(2534), SRVGG_WEIGHT(2535), SRVGG_WEIGHT(2536)) * i0_1_0;
    res2 += M4(SRVGG_WEIGHT(2537), SRVGG_WEIGHT(2538), SRVGG_WEIGHT(2539), SRVGG_WEIGHT(2540)) * i0_2_0;
    res2 += M4(SRVGG_WEIGHT(2541), SRVGG_WEIGHT(2542), SRVGG_WEIGHT(2543), SRVGG_WEIGHT(2544)) * i0_0_1;
    res2 += M4(SRVGG_WEIGHT(2545), SRVGG_WEIGHT(2546), SRVGG_WEIGHT(2547), SRVGG_WEIGHT(2548)) * i0_1_1;
    res2 += M4(SRVGG_WEIGHT(2549), SRVGG_WEIGHT(2550), SRVGG_WEIGHT(2551), SRVGG_WEIGHT(2552)) * i0_2_1;
    res2 += M4(SRVGG_WEIGHT(2553), SRVGG_WEIGHT(2554), SRVGG_WEIGHT(2555), SRVGG_WEIGHT(2556)) * i0_0_2;
    res2 += M4(SRVGG_WEIGHT(2557), SRVGG_WEIGHT(2558), SRVGG_WEIGHT(2559), SRVGG_WEIGHT(2560)) * i0_1_2;
    res2 += M4(SRVGG_WEIGHT(2561), SRVGG_WEIGHT(2562), SRVGG_WEIGHT(2563), SRVGG_WEIGHT(2564)) * i0_2_2;
    res3 += M4(SRVGG_WEIGHT(2565), SRVGG_WEIGHT(2566), SRVGG_WEIGHT(2567), SRVGG_WEIGHT(2568)) * i0_0_0;
    res3 += M4(SRVGG_WEIGHT(2569), SRVGG_WEIGHT(2570), SRVGG_WEIGHT(2571), SRVGG_WEIGHT(2572)) * i0_1_0;
    res3 += M4(SRVGG_WEIGHT(2573), SRVGG_WEIGHT(2574), SRVGG_WEIGHT(2575), SRVGG_WEIGHT(2576)) * i0_2_0;
    res3 += M4(SRVGG_WEIGHT(2577), SRVGG_WEIGHT(2578), SRVGG_WEIGHT(2579), SRVGG_WEIGHT(2580)) * i0_0_1;
    res3 += M4(SRVGG_WEIGHT(2581), SRVGG_WEIGHT(2582), SRVGG_WEIGHT(2583), SRVGG_WEIGHT(2584)) * i0_1_1;
    res3 += M4(SRVGG_WEIGHT(2585), SRVGG_WEIGHT(2586), SRVGG_WEIGHT(2587), SRVGG_WEIGHT(2588)) * i0_2_1;
    res3 += M4(SRVGG_WEIGHT(2589), SRVGG_WEIGHT(2590), SRVGG_WEIGHT(2591), SRVGG_WEIGHT(2592)) * i0_0_2;
    res3 += M4(SRVGG_WEIGHT(2593), SRVGG_WEIGHT(2594), SRVGG_WEIGHT(2595), SRVGG_WEIGHT(2596)) * i0_1_2;
    res3 += M4(SRVGG_WEIGHT(2597), SRVGG_WEIGHT(2598), SRVGG_WEIGHT(2599), SRVGG_WEIGHT(2600)) * i0_2_2;

    V4 i1_0_0 = inp[1][local_xy.y + 0][local_xy.x + 0];
    V4 i1_1_0 = inp[1][local_xy.y + 0][local_xy.x + 1];
    V4 i1_2_0 = inp[1][local_xy.y + 0][local_xy.x + 2];
    V4 i1_0_1 = inp[1][local_xy.y + 1][local_xy.x + 0];
    V4 i1_1_1 = inp[1][local_xy.y + 1][local_xy.x + 1];
    V4 i1_2_1 = inp[1][local_xy.y + 1][local_xy.x + 2];
    V4 i1_0_2 = inp[1][local_xy.y + 2][local_xy.x + 0];
    V4 i1_1_2 = inp[1][local_xy.y + 2][local_xy.x + 1];
    V4 i1_2_2 = inp[1][local_xy.y + 2][local_xy.x + 2];
    res0 += M4(SRVGG_WEIGHT(2601), SRVGG_WEIGHT(2602), SRVGG_WEIGHT(2603), SRVGG_WEIGHT(2604)) * i1_0_0;
    res0 += M4(SRVGG_WEIGHT(2605), SRVGG_WEIGHT(2606), SRVGG_WEIGHT(2607), SRVGG_WEIGHT(2608)) * i1_1_0;
    res0 += M4(SRVGG_WEIGHT(2609), SRVGG_WEIGHT(2610), SRVGG_WEIGHT(2611), SRVGG_WEIGHT(2612)) * i1_2_0;
    res0 += M4(SRVGG_WEIGHT(2613), SRVGG_WEIGHT(2614), SRVGG_WEIGHT(2615), SRVGG_WEIGHT(2616)) * i1_0_1;
    res0 += M4(SRVGG_WEIGHT(2617), SRVGG_WEIGHT(2618), SRVGG_WEIGHT(2619), SRVGG_WEIGHT(2620)) * i1_1_1;
    res0 += M4(SRVGG_WEIGHT(2621), SRVGG_WEIGHT(2622), SRVGG_WEIGHT(2623), SRVGG_WEIGHT(2624)) * i1_2_1;
    res0 += M4(SRVGG_WEIGHT(2625), SRVGG_WEIGHT(2626), SRVGG_WEIGHT(2627), SRVGG_WEIGHT(2628)) * i1_0_2;
    res0 += M4(SRVGG_WEIGHT(2629), SRVGG_WEIGHT(2630), SRVGG_WEIGHT(2631), SRVGG_WEIGHT(2632)) * i1_1_2;
    res0 += M4(SRVGG_WEIGHT(2633), SRVGG_WEIGHT(2634), SRVGG_WEIGHT(2635), SRVGG_WEIGHT(2636)) * i1_2_2;
    res1 += M4(SRVGG_WEIGHT(2637), SRVGG_WEIGHT(2638), SRVGG_WEIGHT(2639), SRVGG_WEIGHT(2640)) * i1_0_0;
    res1 += M4(SRVGG_WEIGHT(2641), SRVGG_WEIGHT(2642), SRVGG_WEIGHT(2643), SRVGG_WEIGHT(2644)) * i1_1_0;
    res1 += M4(SRVGG_WEIGHT(2645), SRVGG_WEIGHT(2646), SRVGG_WEIGHT(2647), SRVGG_WEIGHT(2648)) * i1_2_0;
    res1 += M4(SRVGG_WEIGHT(2649), SRVGG_WEIGHT(2650), SRVGG_WEIGHT(2651), SRVGG_WEIGHT(2652)) * i1_0_1;
    res1 += M4(SRVGG_WEIGHT(2653), SRVGG_WEIGHT(2654), SRVGG_WEIGHT(2655), SRVGG_WEIGHT(2656)) * i1_1_1;
    res1 += M4(SRVGG_WEIGHT(2657), SRVGG_WEIGHT(2658), SRVGG_WEIGHT(2659), SRVGG_WEIGHT(2660)) * i1_2_1;
    res1 += M4(SRVGG_WEIGHT(2661), SRVGG_WEIGHT(2662), SRVGG_WEIGHT(2663), SRVGG_WEIGHT(2664)) * i1_0_2;
    res1 += M4(SRVGG_WEIGHT(2665), SRVGG_WEIGHT(2666), SRVGG_WEIGHT(2667), SRVGG_WEIGHT(2668)) * i1_1_2;
    res1 += M4(SRVGG_WEIGHT(2669), SRVGG_WEIGHT(2670), SRVGG_WEIGHT(2671), SRVGG_WEIGHT(2672)) * i1_2_2;
    res2 += M4(SRVGG_WEIGHT(2673), SRVGG_WEIGHT(2674), SRVGG_WEIGHT(2675), SRVGG_WEIGHT(2676)) * i1_0_0;
    res2 += M4(SRVGG_WEIGHT(2677), SRVGG_WEIGHT(2678), SRVGG_WEIGHT(2679), SRVGG_WEIGHT(2680)) * i1_1_0;
    res2 += M4(SRVGG_WEIGHT(2681), SRVGG_WEIGHT(2682), SRVGG_WEIGHT(2683), SRVGG_WEIGHT(2684)) * i1_2_0;
    res2 += M4(SRVGG_WEIGHT(2685), SRVGG_WEIGHT(2686), SRVGG_WEIGHT(2687), SRVGG_WEIGHT(2688)) * i1_0_1;
    res2 += M4(SRVGG_WEIGHT(2689), SRVGG_WEIGHT(2690), SRVGG_WEIGHT(2691), SRVGG_WEIGHT(2692)) * i1_1_1;
    res2 += M4(SRVGG_WEIGHT(2693), SRVGG_WEIGHT(2694), SRVGG_WEIGHT(2695), SRVGG_WEIGHT(2696)) * i1_2_1;
    res2 += M4(SRVGG_WEIGHT(2697), SRVGG_WEIGHT(2698), SRVGG_WEIGHT(2699), SRVGG_WEIGHT(2700)) * i1_0_2;
    res2 += M4(SRVGG_WEIGHT(2701), SRVGG_WEIGHT(2702), SRVGG_WEIGHT(2703), SRVGG_WEIGHT(2704)) * i1_1_2;
    res2 += M4(SRVGG_WEIGHT(2705), SRVGG_WEIGHT(2706), SRVGG_WEIGHT(2707), SRVGG_WEIGHT(2708)) * i1_2_2;
    res3 += M4(SRVGG_WEIGHT(2709), SRVGG_WEIGHT(2710), SRVGG_WEIGHT(2711), SRVGG_WEIGHT(2712)) * i1_0_0;
    res3 += M4(SRVGG_WEIGHT(2713), SRVGG_WEIGHT(2714), SRVGG_WEIGHT(2715), SRVGG_WEIGHT(2716)) * i1_1_0;
    res3 += M4(SRVGG_WEIGHT(2717), SRVGG_WEIGHT(2718), SRVGG_WEIGHT(2719), SRVGG_WEIGHT(2720)) * i1_2_0;
    res3 += M4(SRVGG_WEIGHT(2721), SRVGG_WEIGHT(2722), SRVGG_WEIGHT(2723), SRVGG_WEIGHT(2724)) * i1_0_1;
    res3 += M4(SRVGG_WEIGHT(2725), SRVGG_WEIGHT(2726), SRVGG_WEIGHT(2727), SRVGG_WEIGHT(2728)) * i1_1_1;
    res3 += M4(SRVGG_WEIGHT(2729), SRVGG_WEIGHT(2730), SRVGG_WEIGHT(2731), SRVGG_WEIGHT(2732)) * i1_2_1;
    res3 += M4(SRVGG_WEIGHT(2733), SRVGG_WEIGHT(2734), SRVGG_WEIGHT(2735), SRVGG_WEIGHT(2736)) * i1_0_2;
    res3 += M4(SRVGG_WEIGHT(2737), SRVGG_WEIGHT(2738), SRVGG_WEIGHT(2739), SRVGG_WEIGHT(2740)) * i1_1_2;
    res3 += M4(SRVGG_WEIGHT(2741), SRVGG_WEIGHT(2742), SRVGG_WEIGHT(2743), SRVGG_WEIGHT(2744)) * i1_2_2;

    V4 i2_0_0 = inp[2][local_xy.y + 0][local_xy.x + 0];
    V4 i2_1_0 = inp[2][local_xy.y + 0][local_xy.x + 1];
    V4 i2_2_0 = inp[2][local_xy.y + 0][local_xy.x + 2];
    V4 i2_0_1 = inp[2][local_xy.y + 1][local_xy.x + 0];
    V4 i2_1_1 = inp[2][local_xy.y + 1][local_xy.x + 1];
    V4 i2_2_1 = inp[2][local_xy.y + 1][local_xy.x + 2];
    V4 i2_0_2 = inp[2][local_xy.y + 2][local_xy.x + 0];
    V4 i2_1_2 = inp[2][local_xy.y + 2][local_xy.x + 1];
    V4 i2_2_2 = inp[2][local_xy.y + 2][local_xy.x + 2];
    res0 += M4(SRVGG_WEIGHT(2745), SRVGG_WEIGHT(2746), SRVGG_WEIGHT(2747), SRVGG_WEIGHT(2748)) * i2_0_0;
    res0 += M4(SRVGG_WEIGHT(2749), SRVGG_WEIGHT(2750), SRVGG_WEIGHT(2751), SRVGG_WEIGHT(2752)) * i2_1_0;
    res0 += M4(SRVGG_WEIGHT(2753), SRVGG_WEIGHT(2754), SRVGG_WEIGHT(2755), SRVGG_WEIGHT(2756)) * i2_2_0;
    res0 += M4(SRVGG_WEIGHT(2757), SRVGG_WEIGHT(2758), SRVGG_WEIGHT(2759), SRVGG_WEIGHT(2760)) * i2_0_1;
    res0 += M4(SRVGG_WEIGHT(2761), SRVGG_WEIGHT(2762), SRVGG_WEIGHT(2763), SRVGG_WEIGHT(2764)) * i2_1_1;
    res0 += M4(SRVGG_WEIGHT(2765), SRVGG_WEIGHT(2766), SRVGG_WEIGHT(2767), SRVGG_WEIGHT(2768)) * i2_2_1;
    res0 += M4(SRVGG_WEIGHT(2769), SRVGG_WEIGHT(2770), SRVGG_WEIGHT(2771), SRVGG_WEIGHT(2772)) * i2_0_2;
    res0 += M4(SRVGG_WEIGHT(2773), SRVGG_WEIGHT(2774), SRVGG_WEIGHT(2775), SRVGG_WEIGHT(2776)) * i2_1_2;
    res0 += M4(SRVGG_WEIGHT(2777), SRVGG_WEIGHT(2778), SRVGG_WEIGHT(2779), SRVGG_WEIGHT(2780)) * i2_2_2;
    res1 += M4(SRVGG_WEIGHT(2781), SRVGG_WEIGHT(2782), SRVGG_WEIGHT(2783), SRVGG_WEIGHT(2784)) * i2_0_0;
    res1 += M4(SRVGG_WEIGHT(2785), SRVGG_WEIGHT(2786), SRVGG_WEIGHT(2787), SRVGG_WEIGHT(2788)) * i2_1_0;
    res1 += M4(SRVGG_WEIGHT(2789), SRVGG_WEIGHT(2790), SRVGG_WEIGHT(2791), SRVGG_WEIGHT(2792)) * i2_2_0;
    res1 += M4(SRVGG_WEIGHT(2793), SRVGG_WEIGHT(2794), SRVGG_WEIGHT(2795), SRVGG_WEIGHT(2796)) * i2_0_1;
    res1 += M4(SRVGG_WEIGHT(2797), SRVGG_WEIGHT(2798), SRVGG_WEIGHT(2799), SRVGG_WEIGHT(2800)) * i2_1_1;
    res1 += M4(SRVGG_WEIGHT(2801), SRVGG_WEIGHT(2802), SRVGG_WEIGHT(2803), SRVGG_WEIGHT(2804)) * i2_2_1;
    res1 += M4(SRVGG_WEIGHT(2805), SRVGG_WEIGHT(2806), SRVGG_WEIGHT(2807), SRVGG_WEIGHT(2808)) * i2_0_2;
    res1 += M4(SRVGG_WEIGHT(2809), SRVGG_WEIGHT(2810), SRVGG_WEIGHT(2811), SRVGG_WEIGHT(2812)) * i2_1_2;
    res1 += M4(SRVGG_WEIGHT(2813), SRVGG_WEIGHT(2814), SRVGG_WEIGHT(2815), SRVGG_WEIGHT(2816)) * i2_2_2;
    res2 += M4(SRVGG_WEIGHT(2817), SRVGG_WEIGHT(2818), SRVGG_WEIGHT(2819), SRVGG_WEIGHT(2820)) * i2_0_0;
    res2 += M4(SRVGG_WEIGHT(2821), SRVGG_WEIGHT(2822), SRVGG_WEIGHT(2823), SRVGG_WEIGHT(2824)) * i2_1_0;
    res2 += M4(SRVGG_WEIGHT(2825), SRVGG_WEIGHT(2826), SRVGG_WEIGHT(2827), SRVGG_WEIGHT(2828)) * i2_2_0;
    res2 += M4(SRVGG_WEIGHT(2829), SRVGG_WEIGHT(2830), SRVGG_WEIGHT(2831), SRVGG_WEIGHT(2832)) * i2_0_1;
    res2 += M4(SRVGG_WEIGHT(2833), SRVGG_WEIGHT(2834), SRVGG_WEIGHT(2835), SRVGG_WEIGHT(2836)) * i2_1_1;
    res2 += M4(SRVGG_WEIGHT(2837), SRVGG_WEIGHT(2838), SRVGG_WEIGHT(2839), SRVGG_WEIGHT(2840)) * i2_2_1;
    res2 += M4(SRVGG_WEIGHT(2841), SRVGG_WEIGHT(2842), SRVGG_WEIGHT(2843), SRVGG_WEIGHT(2844)) * i2_0_2;
    res2 += M4(SRVGG_WEIGHT(2845), SRVGG_WEIGHT(2846), SRVGG_WEIGHT(2847), SRVGG_WEIGHT(2848)) * i2_1_2;
    res2 += M4(SRVGG_WEIGHT(2849), SRVGG_WEIGHT(2850), SRVGG_WEIGHT(2851), SRVGG_WEIGHT(2852)) * i2_2_2;
    res3 += M4(SRVGG_WEIGHT(2853), SRVGG_WEIGHT(2854), SRVGG_WEIGHT(2855), SRVGG_WEIGHT(2856)) * i2_0_0;
    res3 += M4(SRVGG_WEIGHT(2857), SRVGG_WEIGHT(2858), SRVGG_WEIGHT(2859), SRVGG_WEIGHT(2860)) * i2_1_0;
    res3 += M4(SRVGG_WEIGHT(2861), SRVGG_WEIGHT(2862), SRVGG_WEIGHT(2863), SRVGG_WEIGHT(2864)) * i2_2_0;
    res3 += M4(SRVGG_WEIGHT(2865), SRVGG_WEIGHT(2866), SRVGG_WEIGHT(2867), SRVGG_WEIGHT(2868)) * i2_0_1;
    res3 += M4(SRVGG_WEIGHT(2869), SRVGG_WEIGHT(2870), SRVGG_WEIGHT(2871), SRVGG_WEIGHT(2872)) * i2_1_1;
    res3 += M4(SRVGG_WEIGHT(2873), SRVGG_WEIGHT(2874), SRVGG_WEIGHT(2875), SRVGG_WEIGHT(2876)) * i2_2_1;
    res3 += M4(SRVGG_WEIGHT(2877), SRVGG_WEIGHT(2878), SRVGG_WEIGHT(2879), SRVGG_WEIGHT(2880)) * i2_0_2;
    res3 += M4(SRVGG_WEIGHT(2881), SRVGG_WEIGHT(2882), SRVGG_WEIGHT(2883), SRVGG_WEIGHT(2884)) * i2_1_2;
    res3 += M4(SRVGG_WEIGHT(2885), SRVGG_WEIGHT(2886), SRVGG_WEIGHT(2887), SRVGG_WEIGHT(2888)) * i2_2_2;

    V4 i3_0_0 = inp[3][local_xy.y + 0][local_xy.x + 0];
    V4 i3_1_0 = inp[3][local_xy.y + 0][local_xy.x + 1];
    V4 i3_2_0 = inp[3][local_xy.y + 0][local_xy.x + 2];
    V4 i3_0_1 = inp[3][local_xy.y + 1][local_xy.x + 0];
    V4 i3_1_1 = inp[3][local_xy.y + 1][local_xy.x + 1];
    V4 i3_2_1 = inp[3][local_xy.y + 1][local_xy.x + 2];
    V4 i3_0_2 = inp[3][local_xy.y + 2][local_xy.x + 0];
    V4 i3_1_2 = inp[3][local_xy.y + 2][local_xy.x + 1];
    V4 i3_2_2 = inp[3][local_xy.y + 2][local_xy.x + 2];
    res0 += M4(SRVGG_WEIGHT(2889), SRVGG_WEIGHT(2890), SRVGG_WEIGHT(2891), SRVGG_WEIGHT(2892)) * i3_0_0;
    res0 += M4(SRVGG_WEIGHT(2893), SRVGG_WEIGHT(2894), SRVGG_WEIGHT(2895), SRVGG_WEIGHT(2896)) * i3_1_0;
    res0 += M4(SRVGG_WEIGHT(2897), SRVGG_WEIGHT(2898), SRVGG_WEIGHT(2899), SRVGG_WEIGHT(2900)) * i3_2_0;
    res0 += M4(SRVGG_WEIGHT(2901), SRVGG_WEIGHT(2902), SRVGG_WEIGHT(2903), SRVGG_WEIGHT(2904)) * i3_0_1;
    res0 += M4(SRVGG_WEIGHT(2905), SRVGG_WEIGHT(2906), SRVGG_WEIGHT(2907), SRVGG_WEIGHT(2908)) * i3_1_1;
    res0 += M4(SRVGG_WEIGHT(2909), SRVGG_WEIGHT(2910), SRVGG_WEIGHT(2911), SRVGG_WEIGHT(2912)) * i3_2_1;
    res0 += M4(SRVGG_WEIGHT(2913), SRVGG_WEIGHT(2914), SRVGG_WEIGHT(2915), SRVGG_WEIGHT(2916)) * i3_0_2;
    res0 += M4(SRVGG_WEIGHT(2917), SRVGG_WEIGHT(2918), SRVGG_WEIGHT(2919), SRVGG_WEIGHT(2920)) * i3_1_2;
    res0 += M4(SRVGG_WEIGHT(2921), SRVGG_WEIGHT(2922), SRVGG_WEIGHT(2923), SRVGG_WEIGHT(2924)) * i3_2_2;
    res1 += M4(SRVGG_WEIGHT(2925), SRVGG_WEIGHT(2926), SRVGG_WEIGHT(2927), SRVGG_WEIGHT(2928)) * i3_0_0;
    res1 += M4(SRVGG_WEIGHT(2929), SRVGG_WEIGHT(2930), SRVGG_WEIGHT(2931), SRVGG_WEIGHT(2932)) * i3_1_0;
    res1 += M4(SRVGG_WEIGHT(2933), SRVGG_WEIGHT(2934), SRVGG_WEIGHT(2935), SRVGG_WEIGHT(2936)) * i3_2_0;
    res1 += M4(SRVGG_WEIGHT(2937), SRVGG_WEIGHT(2938), SRVGG_WEIGHT(2939), SRVGG_WEIGHT(2940)) * i3_0_1;
    res1 += M4(SRVGG_WEIGHT(2941), SRVGG_WEIGHT(2942), SRVGG_WEIGHT(2943), SRVGG_WEIGHT(2944)) * i3_1_1;
    res1 += M4(SRVGG_WEIGHT(2945), SRVGG_WEIGHT(2946), SRVGG_WEIGHT(2947), SRVGG_WEIGHT(2948)) * i3_2_1;
    res1 += M4(SRVGG_WEIGHT(2949), SRVGG_WEIGHT(2950), SRVGG_WEIGHT(2951), SRVGG_WEIGHT(2952)) * i3_0_2;
    res1 += M4(SRVGG_WEIGHT(2953), SRVGG_WEIGHT(2954), SRVGG_WEIGHT(2955), SRVGG_WEIGHT(2956)) * i3_1_2;
    res1 += M4(SRVGG_WEIGHT(2957), SRVGG_WEIGHT(2958), SRVGG_WEIGHT(2959), SRVGG_WEIGHT(2960)) * i3_2_2;
    res2 += M4(SRVGG_WEIGHT(2961), SRVGG_WEIGHT(2962), SRVGG_WEIGHT(2963), SRVGG_WEIGHT(2964)) * i3_0_0;
    res2 += M4(SRVGG_WEIGHT(2965), SRVGG_WEIGHT(2966), SRVGG_WEIGHT(2967), SRVGG_WEIGHT(2968)) * i3_1_0;
    res2 += M4(SRVGG_WEIGHT(2969), SRVGG_WEIGHT(2970), SRVGG_WEIGHT(2971), SRVGG_WEIGHT(2972)) * i3_2_0;
    res2 += M4(SRVGG_WEIGHT(2973), SRVGG_WEIGHT(2974), SRVGG_WEIGHT(2975), SRVGG_WEIGHT(2976)) * i3_0_1;
    res2 += M4(SRVGG_WEIGHT(2977), SRVGG_WEIGHT(2978), SRVGG_WEIGHT(2979), SRVGG_WEIGHT(2980)) * i3_1_1;
    res2 += M4(SRVGG_WEIGHT(2981), SRVGG_WEIGHT(2982), SRVGG_WEIGHT(2983), SRVGG_WEIGHT(2984)) * i3_2_1;
    res2 += M4(SRVGG_WEIGHT(2985), SRVGG_WEIGHT(2986), SRVGG_WEIGHT(2987), SRVGG_WEIGHT(2988)) * i3_0_2;
    res2 += M4(SRVGG_WEIGHT(2989), SRVGG_WEIGHT(2990), SRVGG_WEIGHT(2991), SRVGG_WEIGHT(2992)) * i3_1_2;
    res2 += M4(SRVGG_WEIGHT(2993), SRVGG_WEIGHT(2994), SRVGG_WEIGHT(2995), SRVGG_WEIGHT(2996)) * i3_2_2;
    res3 += M4(SRVGG_WEIGHT(2997), SRVGG_WEIGHT(2998), SRVGG_WEIGHT(2999), SRVGG_WEIGHT(3000)) * i3_0_0;
    res3 += M4(SRVGG_WEIGHT(3001), SRVGG_WEIGHT(3002), SRVGG_WEIGHT(3003), SRVGG_WEIGHT(3004)) * i3_1_0;
    res3 += M4(SRVGG_WEIGHT(3005), SRVGG_WEIGHT(3006), SRVGG_WEIGHT(3007), SRVGG_WEIGHT(3008)) * i3_2_0;
    res3 += M4(SRVGG_WEIGHT(3009), SRVGG_WEIGHT(3010), SRVGG_WEIGHT(3011), SRVGG_WEIGHT(3012)) * i3_0_1;
    res3 += M4(SRVGG_WEIGHT(3013), SRVGG_WEIGHT(3014), SRVGG_WEIGHT(3015), SRVGG_WEIGHT(3016)) * i3_1_1;
    res3 += M4(SRVGG_WEIGHT(3017), SRVGG_WEIGHT(3018), SRVGG_WEIGHT(3019), SRVGG_WEIGHT(3020)) * i3_2_1;
    res3 += M4(SRVGG_WEIGHT(3021), SRVGG_WEIGHT(3022), SRVGG_WEIGHT(3023), SRVGG_WEIGHT(3024)) * i3_0_2;
    res3 += M4(SRVGG_WEIGHT(3025), SRVGG_WEIGHT(3026), SRVGG_WEIGHT(3027), SRVGG_WEIGHT(3028)) * i3_1_2;
    res3 += M4(SRVGG_WEIGHT(3029), SRVGG_WEIGHT(3030), SRVGG_WEIGHT(3031), SRVGG_WEIGHT(3032)) * i3_2_2;

    ivec2 obase = ivec2(gl_GlobalInvocationID) * ivec2(2, 2);
    V4 s0 = SRVGG_WEIGHT(3033);
    res0 = max(res0, V4(0.0)) + s0 * min(res0, V4(0.0));
    imageStore(out_image, obase + ivec2(0, 0), res0);
    V4 s1 = SRVGG_WEIGHT(3034);
    res1 = max(res1, V4(0.0)) + s1 * min(res1, V4(0.0));
    imageStore(out_image, obase + ivec2(1, 0), res1);
    V4 s2 = SRVGG_WEIGHT(3035);
    res2 = max(res2, V4(0.0)) + s2 * min(res2, V4(0.0));
    imageStore(out_image, obase + ivec2(0, 1), res2);
    V4 s3 = SRVGG_WEIGHT(3036);
    res3 = max(res3, V4(0.0)) + s3 * min(res3, V4(0.0));
    imageStore(out_image, obase + ivec2(1, 1), res3);
}

//!HOOK MAIN
//!BIND conv5
//!BIND SRVGG_WEIGHTS
//!SAVE conv6
//!DESC [k7_modernAnime_FHD_x2_TEX] conv6+PReLU
//!WIDTH HOOKED.w 2.0 *
//!HEIGHT HOOKED.h 2.0 *
//!WHEN OUTPUT.w HOOKED.w 1.2 * > OUTPUT.h HOOKED.h 1.2 * > *
//!COMPONENTS 4
//!COMPUTE 16 16 8 8

#ifdef GL_EXT_shader_explicit_arithmetic_types_float16
#extension GL_EXT_shader_explicit_arithmetic_types_float16 : enable
#define V4 f16vec4
#define M4 f16mat4
#define F float16_t
#else
#define V4 vec4
#define M4 mat4
#define F float
#endif

#define SRVGG_WEIGHT(index) V4(texelFetch(SRVGG_WEIGHTS, ivec2((index) % 256, (index) / 256), 0))

const ivec2 ksize = ivec2(3, 3);
const ivec2 offset = ksize / 2;
const ivec2 wg_size = ivec2(gl_WorkGroupSize);
const ivec2 isize = wg_size + ksize - 1;
shared V4 inp[4][isize.y][isize.x];
void hook() {
    const uvec2 local_xy = gl_LocalInvocationID.xy;
    ivec2 base = ivec2(gl_WorkGroupID) * wg_size;
    for (uint y = local_xy.y; y < isize.y; y += wg_size.y) {
        for (uint x = local_xy.x; x < isize.x; x += wg_size.x) {
            ivec2 input_pixel = base + ivec2(x, y) - offset;
            inp[0][y][x] = V4(conv5_mul * texelFetch(conv5_raw, input_pixel * ivec2(2, 2) + ivec2(0, 0), 0));
            inp[1][y][x] = V4(conv5_mul * texelFetch(conv5_raw, input_pixel * ivec2(2, 2) + ivec2(1, 0), 0));
            inp[2][y][x] = V4(conv5_mul * texelFetch(conv5_raw, input_pixel * ivec2(2, 2) + ivec2(0, 1), 0));
            inp[3][y][x] = V4(conv5_mul * texelFetch(conv5_raw, input_pixel * ivec2(2, 2) + ivec2(1, 1), 0));
        }
    }
    barrier();

    V4 res0 = SRVGG_WEIGHT(3037);
    V4 res1 = SRVGG_WEIGHT(3038);
    V4 res2 = SRVGG_WEIGHT(3039);
    V4 res3 = SRVGG_WEIGHT(3040);

    V4 i0_0_0 = inp[0][local_xy.y + 0][local_xy.x + 0];
    V4 i0_1_0 = inp[0][local_xy.y + 0][local_xy.x + 1];
    V4 i0_2_0 = inp[0][local_xy.y + 0][local_xy.x + 2];
    V4 i0_0_1 = inp[0][local_xy.y + 1][local_xy.x + 0];
    V4 i0_1_1 = inp[0][local_xy.y + 1][local_xy.x + 1];
    V4 i0_2_1 = inp[0][local_xy.y + 1][local_xy.x + 2];
    V4 i0_0_2 = inp[0][local_xy.y + 2][local_xy.x + 0];
    V4 i0_1_2 = inp[0][local_xy.y + 2][local_xy.x + 1];
    V4 i0_2_2 = inp[0][local_xy.y + 2][local_xy.x + 2];
    res0 += M4(SRVGG_WEIGHT(3041), SRVGG_WEIGHT(3042), SRVGG_WEIGHT(3043), SRVGG_WEIGHT(3044)) * i0_0_0;
    res0 += M4(SRVGG_WEIGHT(3045), SRVGG_WEIGHT(3046), SRVGG_WEIGHT(3047), SRVGG_WEIGHT(3048)) * i0_1_0;
    res0 += M4(SRVGG_WEIGHT(3049), SRVGG_WEIGHT(3050), SRVGG_WEIGHT(3051), SRVGG_WEIGHT(3052)) * i0_2_0;
    res0 += M4(SRVGG_WEIGHT(3053), SRVGG_WEIGHT(3054), SRVGG_WEIGHT(3055), SRVGG_WEIGHT(3056)) * i0_0_1;
    res0 += M4(SRVGG_WEIGHT(3057), SRVGG_WEIGHT(3058), SRVGG_WEIGHT(3059), SRVGG_WEIGHT(3060)) * i0_1_1;
    res0 += M4(SRVGG_WEIGHT(3061), SRVGG_WEIGHT(3062), SRVGG_WEIGHT(3063), SRVGG_WEIGHT(3064)) * i0_2_1;
    res0 += M4(SRVGG_WEIGHT(3065), SRVGG_WEIGHT(3066), SRVGG_WEIGHT(3067), SRVGG_WEIGHT(3068)) * i0_0_2;
    res0 += M4(SRVGG_WEIGHT(3069), SRVGG_WEIGHT(3070), SRVGG_WEIGHT(3071), SRVGG_WEIGHT(3072)) * i0_1_2;
    res0 += M4(SRVGG_WEIGHT(3073), SRVGG_WEIGHT(3074), SRVGG_WEIGHT(3075), SRVGG_WEIGHT(3076)) * i0_2_2;
    res1 += M4(SRVGG_WEIGHT(3077), SRVGG_WEIGHT(3078), SRVGG_WEIGHT(3079), SRVGG_WEIGHT(3080)) * i0_0_0;
    res1 += M4(SRVGG_WEIGHT(3081), SRVGG_WEIGHT(3082), SRVGG_WEIGHT(3083), SRVGG_WEIGHT(3084)) * i0_1_0;
    res1 += M4(SRVGG_WEIGHT(3085), SRVGG_WEIGHT(3086), SRVGG_WEIGHT(3087), SRVGG_WEIGHT(3088)) * i0_2_0;
    res1 += M4(SRVGG_WEIGHT(3089), SRVGG_WEIGHT(3090), SRVGG_WEIGHT(3091), SRVGG_WEIGHT(3092)) * i0_0_1;
    res1 += M4(SRVGG_WEIGHT(3093), SRVGG_WEIGHT(3094), SRVGG_WEIGHT(3095), SRVGG_WEIGHT(3096)) * i0_1_1;
    res1 += M4(SRVGG_WEIGHT(3097), SRVGG_WEIGHT(3098), SRVGG_WEIGHT(3099), SRVGG_WEIGHT(3100)) * i0_2_1;
    res1 += M4(SRVGG_WEIGHT(3101), SRVGG_WEIGHT(3102), SRVGG_WEIGHT(3103), SRVGG_WEIGHT(3104)) * i0_0_2;
    res1 += M4(SRVGG_WEIGHT(3105), SRVGG_WEIGHT(3106), SRVGG_WEIGHT(3107), SRVGG_WEIGHT(3108)) * i0_1_2;
    res1 += M4(SRVGG_WEIGHT(3109), SRVGG_WEIGHT(3110), SRVGG_WEIGHT(3111), SRVGG_WEIGHT(3112)) * i0_2_2;
    res2 += M4(SRVGG_WEIGHT(3113), SRVGG_WEIGHT(3114), SRVGG_WEIGHT(3115), SRVGG_WEIGHT(3116)) * i0_0_0;
    res2 += M4(SRVGG_WEIGHT(3117), SRVGG_WEIGHT(3118), SRVGG_WEIGHT(3119), SRVGG_WEIGHT(3120)) * i0_1_0;
    res2 += M4(SRVGG_WEIGHT(3121), SRVGG_WEIGHT(3122), SRVGG_WEIGHT(3123), SRVGG_WEIGHT(3124)) * i0_2_0;
    res2 += M4(SRVGG_WEIGHT(3125), SRVGG_WEIGHT(3126), SRVGG_WEIGHT(3127), SRVGG_WEIGHT(3128)) * i0_0_1;
    res2 += M4(SRVGG_WEIGHT(3129), SRVGG_WEIGHT(3130), SRVGG_WEIGHT(3131), SRVGG_WEIGHT(3132)) * i0_1_1;
    res2 += M4(SRVGG_WEIGHT(3133), SRVGG_WEIGHT(3134), SRVGG_WEIGHT(3135), SRVGG_WEIGHT(3136)) * i0_2_1;
    res2 += M4(SRVGG_WEIGHT(3137), SRVGG_WEIGHT(3138), SRVGG_WEIGHT(3139), SRVGG_WEIGHT(3140)) * i0_0_2;
    res2 += M4(SRVGG_WEIGHT(3141), SRVGG_WEIGHT(3142), SRVGG_WEIGHT(3143), SRVGG_WEIGHT(3144)) * i0_1_2;
    res2 += M4(SRVGG_WEIGHT(3145), SRVGG_WEIGHT(3146), SRVGG_WEIGHT(3147), SRVGG_WEIGHT(3148)) * i0_2_2;
    res3 += M4(SRVGG_WEIGHT(3149), SRVGG_WEIGHT(3150), SRVGG_WEIGHT(3151), SRVGG_WEIGHT(3152)) * i0_0_0;
    res3 += M4(SRVGG_WEIGHT(3153), SRVGG_WEIGHT(3154), SRVGG_WEIGHT(3155), SRVGG_WEIGHT(3156)) * i0_1_0;
    res3 += M4(SRVGG_WEIGHT(3157), SRVGG_WEIGHT(3158), SRVGG_WEIGHT(3159), SRVGG_WEIGHT(3160)) * i0_2_0;
    res3 += M4(SRVGG_WEIGHT(3161), SRVGG_WEIGHT(3162), SRVGG_WEIGHT(3163), SRVGG_WEIGHT(3164)) * i0_0_1;
    res3 += M4(SRVGG_WEIGHT(3165), SRVGG_WEIGHT(3166), SRVGG_WEIGHT(3167), SRVGG_WEIGHT(3168)) * i0_1_1;
    res3 += M4(SRVGG_WEIGHT(3169), SRVGG_WEIGHT(3170), SRVGG_WEIGHT(3171), SRVGG_WEIGHT(3172)) * i0_2_1;
    res3 += M4(SRVGG_WEIGHT(3173), SRVGG_WEIGHT(3174), SRVGG_WEIGHT(3175), SRVGG_WEIGHT(3176)) * i0_0_2;
    res3 += M4(SRVGG_WEIGHT(3177), SRVGG_WEIGHT(3178), SRVGG_WEIGHT(3179), SRVGG_WEIGHT(3180)) * i0_1_2;
    res3 += M4(SRVGG_WEIGHT(3181), SRVGG_WEIGHT(3182), SRVGG_WEIGHT(3183), SRVGG_WEIGHT(3184)) * i0_2_2;

    V4 i1_0_0 = inp[1][local_xy.y + 0][local_xy.x + 0];
    V4 i1_1_0 = inp[1][local_xy.y + 0][local_xy.x + 1];
    V4 i1_2_0 = inp[1][local_xy.y + 0][local_xy.x + 2];
    V4 i1_0_1 = inp[1][local_xy.y + 1][local_xy.x + 0];
    V4 i1_1_1 = inp[1][local_xy.y + 1][local_xy.x + 1];
    V4 i1_2_1 = inp[1][local_xy.y + 1][local_xy.x + 2];
    V4 i1_0_2 = inp[1][local_xy.y + 2][local_xy.x + 0];
    V4 i1_1_2 = inp[1][local_xy.y + 2][local_xy.x + 1];
    V4 i1_2_2 = inp[1][local_xy.y + 2][local_xy.x + 2];
    res0 += M4(SRVGG_WEIGHT(3185), SRVGG_WEIGHT(3186), SRVGG_WEIGHT(3187), SRVGG_WEIGHT(3188)) * i1_0_0;
    res0 += M4(SRVGG_WEIGHT(3189), SRVGG_WEIGHT(3190), SRVGG_WEIGHT(3191), SRVGG_WEIGHT(3192)) * i1_1_0;
    res0 += M4(SRVGG_WEIGHT(3193), SRVGG_WEIGHT(3194), SRVGG_WEIGHT(3195), SRVGG_WEIGHT(3196)) * i1_2_0;
    res0 += M4(SRVGG_WEIGHT(3197), SRVGG_WEIGHT(3198), SRVGG_WEIGHT(3199), SRVGG_WEIGHT(3200)) * i1_0_1;
    res0 += M4(SRVGG_WEIGHT(3201), SRVGG_WEIGHT(3202), SRVGG_WEIGHT(3203), SRVGG_WEIGHT(3204)) * i1_1_1;
    res0 += M4(SRVGG_WEIGHT(3205), SRVGG_WEIGHT(3206), SRVGG_WEIGHT(3207), SRVGG_WEIGHT(3208)) * i1_2_1;
    res0 += M4(SRVGG_WEIGHT(3209), SRVGG_WEIGHT(3210), SRVGG_WEIGHT(3211), SRVGG_WEIGHT(3212)) * i1_0_2;
    res0 += M4(SRVGG_WEIGHT(3213), SRVGG_WEIGHT(3214), SRVGG_WEIGHT(3215), SRVGG_WEIGHT(3216)) * i1_1_2;
    res0 += M4(SRVGG_WEIGHT(3217), SRVGG_WEIGHT(3218), SRVGG_WEIGHT(3219), SRVGG_WEIGHT(3220)) * i1_2_2;
    res1 += M4(SRVGG_WEIGHT(3221), SRVGG_WEIGHT(3222), SRVGG_WEIGHT(3223), SRVGG_WEIGHT(3224)) * i1_0_0;
    res1 += M4(SRVGG_WEIGHT(3225), SRVGG_WEIGHT(3226), SRVGG_WEIGHT(3227), SRVGG_WEIGHT(3228)) * i1_1_0;
    res1 += M4(SRVGG_WEIGHT(3229), SRVGG_WEIGHT(3230), SRVGG_WEIGHT(3231), SRVGG_WEIGHT(3232)) * i1_2_0;
    res1 += M4(SRVGG_WEIGHT(3233), SRVGG_WEIGHT(3234), SRVGG_WEIGHT(3235), SRVGG_WEIGHT(3236)) * i1_0_1;
    res1 += M4(SRVGG_WEIGHT(3237), SRVGG_WEIGHT(3238), SRVGG_WEIGHT(3239), SRVGG_WEIGHT(3240)) * i1_1_1;
    res1 += M4(SRVGG_WEIGHT(3241), SRVGG_WEIGHT(3242), SRVGG_WEIGHT(3243), SRVGG_WEIGHT(3244)) * i1_2_1;
    res1 += M4(SRVGG_WEIGHT(3245), SRVGG_WEIGHT(3246), SRVGG_WEIGHT(3247), SRVGG_WEIGHT(3248)) * i1_0_2;
    res1 += M4(SRVGG_WEIGHT(3249), SRVGG_WEIGHT(3250), SRVGG_WEIGHT(3251), SRVGG_WEIGHT(3252)) * i1_1_2;
    res1 += M4(SRVGG_WEIGHT(3253), SRVGG_WEIGHT(3254), SRVGG_WEIGHT(3255), SRVGG_WEIGHT(3256)) * i1_2_2;
    res2 += M4(SRVGG_WEIGHT(3257), SRVGG_WEIGHT(3258), SRVGG_WEIGHT(3259), SRVGG_WEIGHT(3260)) * i1_0_0;
    res2 += M4(SRVGG_WEIGHT(3261), SRVGG_WEIGHT(3262), SRVGG_WEIGHT(3263), SRVGG_WEIGHT(3264)) * i1_1_0;
    res2 += M4(SRVGG_WEIGHT(3265), SRVGG_WEIGHT(3266), SRVGG_WEIGHT(3267), SRVGG_WEIGHT(3268)) * i1_2_0;
    res2 += M4(SRVGG_WEIGHT(3269), SRVGG_WEIGHT(3270), SRVGG_WEIGHT(3271), SRVGG_WEIGHT(3272)) * i1_0_1;
    res2 += M4(SRVGG_WEIGHT(3273), SRVGG_WEIGHT(3274), SRVGG_WEIGHT(3275), SRVGG_WEIGHT(3276)) * i1_1_1;
    res2 += M4(SRVGG_WEIGHT(3277), SRVGG_WEIGHT(3278), SRVGG_WEIGHT(3279), SRVGG_WEIGHT(3280)) * i1_2_1;
    res2 += M4(SRVGG_WEIGHT(3281), SRVGG_WEIGHT(3282), SRVGG_WEIGHT(3283), SRVGG_WEIGHT(3284)) * i1_0_2;
    res2 += M4(SRVGG_WEIGHT(3285), SRVGG_WEIGHT(3286), SRVGG_WEIGHT(3287), SRVGG_WEIGHT(3288)) * i1_1_2;
    res2 += M4(SRVGG_WEIGHT(3289), SRVGG_WEIGHT(3290), SRVGG_WEIGHT(3291), SRVGG_WEIGHT(3292)) * i1_2_2;
    res3 += M4(SRVGG_WEIGHT(3293), SRVGG_WEIGHT(3294), SRVGG_WEIGHT(3295), SRVGG_WEIGHT(3296)) * i1_0_0;
    res3 += M4(SRVGG_WEIGHT(3297), SRVGG_WEIGHT(3298), SRVGG_WEIGHT(3299), SRVGG_WEIGHT(3300)) * i1_1_0;
    res3 += M4(SRVGG_WEIGHT(3301), SRVGG_WEIGHT(3302), SRVGG_WEIGHT(3303), SRVGG_WEIGHT(3304)) * i1_2_0;
    res3 += M4(SRVGG_WEIGHT(3305), SRVGG_WEIGHT(3306), SRVGG_WEIGHT(3307), SRVGG_WEIGHT(3308)) * i1_0_1;
    res3 += M4(SRVGG_WEIGHT(3309), SRVGG_WEIGHT(3310), SRVGG_WEIGHT(3311), SRVGG_WEIGHT(3312)) * i1_1_1;
    res3 += M4(SRVGG_WEIGHT(3313), SRVGG_WEIGHT(3314), SRVGG_WEIGHT(3315), SRVGG_WEIGHT(3316)) * i1_2_1;
    res3 += M4(SRVGG_WEIGHT(3317), SRVGG_WEIGHT(3318), SRVGG_WEIGHT(3319), SRVGG_WEIGHT(3320)) * i1_0_2;
    res3 += M4(SRVGG_WEIGHT(3321), SRVGG_WEIGHT(3322), SRVGG_WEIGHT(3323), SRVGG_WEIGHT(3324)) * i1_1_2;
    res3 += M4(SRVGG_WEIGHT(3325), SRVGG_WEIGHT(3326), SRVGG_WEIGHT(3327), SRVGG_WEIGHT(3328)) * i1_2_2;

    V4 i2_0_0 = inp[2][local_xy.y + 0][local_xy.x + 0];
    V4 i2_1_0 = inp[2][local_xy.y + 0][local_xy.x + 1];
    V4 i2_2_0 = inp[2][local_xy.y + 0][local_xy.x + 2];
    V4 i2_0_1 = inp[2][local_xy.y + 1][local_xy.x + 0];
    V4 i2_1_1 = inp[2][local_xy.y + 1][local_xy.x + 1];
    V4 i2_2_1 = inp[2][local_xy.y + 1][local_xy.x + 2];
    V4 i2_0_2 = inp[2][local_xy.y + 2][local_xy.x + 0];
    V4 i2_1_2 = inp[2][local_xy.y + 2][local_xy.x + 1];
    V4 i2_2_2 = inp[2][local_xy.y + 2][local_xy.x + 2];
    res0 += M4(SRVGG_WEIGHT(3329), SRVGG_WEIGHT(3330), SRVGG_WEIGHT(3331), SRVGG_WEIGHT(3332)) * i2_0_0;
    res0 += M4(SRVGG_WEIGHT(3333), SRVGG_WEIGHT(3334), SRVGG_WEIGHT(3335), SRVGG_WEIGHT(3336)) * i2_1_0;
    res0 += M4(SRVGG_WEIGHT(3337), SRVGG_WEIGHT(3338), SRVGG_WEIGHT(3339), SRVGG_WEIGHT(3340)) * i2_2_0;
    res0 += M4(SRVGG_WEIGHT(3341), SRVGG_WEIGHT(3342), SRVGG_WEIGHT(3343), SRVGG_WEIGHT(3344)) * i2_0_1;
    res0 += M4(SRVGG_WEIGHT(3345), SRVGG_WEIGHT(3346), SRVGG_WEIGHT(3347), SRVGG_WEIGHT(3348)) * i2_1_1;
    res0 += M4(SRVGG_WEIGHT(3349), SRVGG_WEIGHT(3350), SRVGG_WEIGHT(3351), SRVGG_WEIGHT(3352)) * i2_2_1;
    res0 += M4(SRVGG_WEIGHT(3353), SRVGG_WEIGHT(3354), SRVGG_WEIGHT(3355), SRVGG_WEIGHT(3356)) * i2_0_2;
    res0 += M4(SRVGG_WEIGHT(3357), SRVGG_WEIGHT(3358), SRVGG_WEIGHT(3359), SRVGG_WEIGHT(3360)) * i2_1_2;
    res0 += M4(SRVGG_WEIGHT(3361), SRVGG_WEIGHT(3362), SRVGG_WEIGHT(3363), SRVGG_WEIGHT(3364)) * i2_2_2;
    res1 += M4(SRVGG_WEIGHT(3365), SRVGG_WEIGHT(3366), SRVGG_WEIGHT(3367), SRVGG_WEIGHT(3368)) * i2_0_0;
    res1 += M4(SRVGG_WEIGHT(3369), SRVGG_WEIGHT(3370), SRVGG_WEIGHT(3371), SRVGG_WEIGHT(3372)) * i2_1_0;
    res1 += M4(SRVGG_WEIGHT(3373), SRVGG_WEIGHT(3374), SRVGG_WEIGHT(3375), SRVGG_WEIGHT(3376)) * i2_2_0;
    res1 += M4(SRVGG_WEIGHT(3377), SRVGG_WEIGHT(3378), SRVGG_WEIGHT(3379), SRVGG_WEIGHT(3380)) * i2_0_1;
    res1 += M4(SRVGG_WEIGHT(3381), SRVGG_WEIGHT(3382), SRVGG_WEIGHT(3383), SRVGG_WEIGHT(3384)) * i2_1_1;
    res1 += M4(SRVGG_WEIGHT(3385), SRVGG_WEIGHT(3386), SRVGG_WEIGHT(3387), SRVGG_WEIGHT(3388)) * i2_2_1;
    res1 += M4(SRVGG_WEIGHT(3389), SRVGG_WEIGHT(3390), SRVGG_WEIGHT(3391), SRVGG_WEIGHT(3392)) * i2_0_2;
    res1 += M4(SRVGG_WEIGHT(3393), SRVGG_WEIGHT(3394), SRVGG_WEIGHT(3395), SRVGG_WEIGHT(3396)) * i2_1_2;
    res1 += M4(SRVGG_WEIGHT(3397), SRVGG_WEIGHT(3398), SRVGG_WEIGHT(3399), SRVGG_WEIGHT(3400)) * i2_2_2;
    res2 += M4(SRVGG_WEIGHT(3401), SRVGG_WEIGHT(3402), SRVGG_WEIGHT(3403), SRVGG_WEIGHT(3404)) * i2_0_0;
    res2 += M4(SRVGG_WEIGHT(3405), SRVGG_WEIGHT(3406), SRVGG_WEIGHT(3407), SRVGG_WEIGHT(3408)) * i2_1_0;
    res2 += M4(SRVGG_WEIGHT(3409), SRVGG_WEIGHT(3410), SRVGG_WEIGHT(3411), SRVGG_WEIGHT(3412)) * i2_2_0;
    res2 += M4(SRVGG_WEIGHT(3413), SRVGG_WEIGHT(3414), SRVGG_WEIGHT(3415), SRVGG_WEIGHT(3416)) * i2_0_1;
    res2 += M4(SRVGG_WEIGHT(3417), SRVGG_WEIGHT(3418), SRVGG_WEIGHT(3419), SRVGG_WEIGHT(3420)) * i2_1_1;
    res2 += M4(SRVGG_WEIGHT(3421), SRVGG_WEIGHT(3422), SRVGG_WEIGHT(3423), SRVGG_WEIGHT(3424)) * i2_2_1;
    res2 += M4(SRVGG_WEIGHT(3425), SRVGG_WEIGHT(3426), SRVGG_WEIGHT(3427), SRVGG_WEIGHT(3428)) * i2_0_2;
    res2 += M4(SRVGG_WEIGHT(3429), SRVGG_WEIGHT(3430), SRVGG_WEIGHT(3431), SRVGG_WEIGHT(3432)) * i2_1_2;
    res2 += M4(SRVGG_WEIGHT(3433), SRVGG_WEIGHT(3434), SRVGG_WEIGHT(3435), SRVGG_WEIGHT(3436)) * i2_2_2;
    res3 += M4(SRVGG_WEIGHT(3437), SRVGG_WEIGHT(3438), SRVGG_WEIGHT(3439), SRVGG_WEIGHT(3440)) * i2_0_0;
    res3 += M4(SRVGG_WEIGHT(3441), SRVGG_WEIGHT(3442), SRVGG_WEIGHT(3443), SRVGG_WEIGHT(3444)) * i2_1_0;
    res3 += M4(SRVGG_WEIGHT(3445), SRVGG_WEIGHT(3446), SRVGG_WEIGHT(3447), SRVGG_WEIGHT(3448)) * i2_2_0;
    res3 += M4(SRVGG_WEIGHT(3449), SRVGG_WEIGHT(3450), SRVGG_WEIGHT(3451), SRVGG_WEIGHT(3452)) * i2_0_1;
    res3 += M4(SRVGG_WEIGHT(3453), SRVGG_WEIGHT(3454), SRVGG_WEIGHT(3455), SRVGG_WEIGHT(3456)) * i2_1_1;
    res3 += M4(SRVGG_WEIGHT(3457), SRVGG_WEIGHT(3458), SRVGG_WEIGHT(3459), SRVGG_WEIGHT(3460)) * i2_2_1;
    res3 += M4(SRVGG_WEIGHT(3461), SRVGG_WEIGHT(3462), SRVGG_WEIGHT(3463), SRVGG_WEIGHT(3464)) * i2_0_2;
    res3 += M4(SRVGG_WEIGHT(3465), SRVGG_WEIGHT(3466), SRVGG_WEIGHT(3467), SRVGG_WEIGHT(3468)) * i2_1_2;
    res3 += M4(SRVGG_WEIGHT(3469), SRVGG_WEIGHT(3470), SRVGG_WEIGHT(3471), SRVGG_WEIGHT(3472)) * i2_2_2;

    V4 i3_0_0 = inp[3][local_xy.y + 0][local_xy.x + 0];
    V4 i3_1_0 = inp[3][local_xy.y + 0][local_xy.x + 1];
    V4 i3_2_0 = inp[3][local_xy.y + 0][local_xy.x + 2];
    V4 i3_0_1 = inp[3][local_xy.y + 1][local_xy.x + 0];
    V4 i3_1_1 = inp[3][local_xy.y + 1][local_xy.x + 1];
    V4 i3_2_1 = inp[3][local_xy.y + 1][local_xy.x + 2];
    V4 i3_0_2 = inp[3][local_xy.y + 2][local_xy.x + 0];
    V4 i3_1_2 = inp[3][local_xy.y + 2][local_xy.x + 1];
    V4 i3_2_2 = inp[3][local_xy.y + 2][local_xy.x + 2];
    res0 += M4(SRVGG_WEIGHT(3473), SRVGG_WEIGHT(3474), SRVGG_WEIGHT(3475), SRVGG_WEIGHT(3476)) * i3_0_0;
    res0 += M4(SRVGG_WEIGHT(3477), SRVGG_WEIGHT(3478), SRVGG_WEIGHT(3479), SRVGG_WEIGHT(3480)) * i3_1_0;
    res0 += M4(SRVGG_WEIGHT(3481), SRVGG_WEIGHT(3482), SRVGG_WEIGHT(3483), SRVGG_WEIGHT(3484)) * i3_2_0;
    res0 += M4(SRVGG_WEIGHT(3485), SRVGG_WEIGHT(3486), SRVGG_WEIGHT(3487), SRVGG_WEIGHT(3488)) * i3_0_1;
    res0 += M4(SRVGG_WEIGHT(3489), SRVGG_WEIGHT(3490), SRVGG_WEIGHT(3491), SRVGG_WEIGHT(3492)) * i3_1_1;
    res0 += M4(SRVGG_WEIGHT(3493), SRVGG_WEIGHT(3494), SRVGG_WEIGHT(3495), SRVGG_WEIGHT(3496)) * i3_2_1;
    res0 += M4(SRVGG_WEIGHT(3497), SRVGG_WEIGHT(3498), SRVGG_WEIGHT(3499), SRVGG_WEIGHT(3500)) * i3_0_2;
    res0 += M4(SRVGG_WEIGHT(3501), SRVGG_WEIGHT(3502), SRVGG_WEIGHT(3503), SRVGG_WEIGHT(3504)) * i3_1_2;
    res0 += M4(SRVGG_WEIGHT(3505), SRVGG_WEIGHT(3506), SRVGG_WEIGHT(3507), SRVGG_WEIGHT(3508)) * i3_2_2;
    res1 += M4(SRVGG_WEIGHT(3509), SRVGG_WEIGHT(3510), SRVGG_WEIGHT(3511), SRVGG_WEIGHT(3512)) * i3_0_0;
    res1 += M4(SRVGG_WEIGHT(3513), SRVGG_WEIGHT(3514), SRVGG_WEIGHT(3515), SRVGG_WEIGHT(3516)) * i3_1_0;
    res1 += M4(SRVGG_WEIGHT(3517), SRVGG_WEIGHT(3518), SRVGG_WEIGHT(3519), SRVGG_WEIGHT(3520)) * i3_2_0;
    res1 += M4(SRVGG_WEIGHT(3521), SRVGG_WEIGHT(3522), SRVGG_WEIGHT(3523), SRVGG_WEIGHT(3524)) * i3_0_1;
    res1 += M4(SRVGG_WEIGHT(3525), SRVGG_WEIGHT(3526), SRVGG_WEIGHT(3527), SRVGG_WEIGHT(3528)) * i3_1_1;
    res1 += M4(SRVGG_WEIGHT(3529), SRVGG_WEIGHT(3530), SRVGG_WEIGHT(3531), SRVGG_WEIGHT(3532)) * i3_2_1;
    res1 += M4(SRVGG_WEIGHT(3533), SRVGG_WEIGHT(3534), SRVGG_WEIGHT(3535), SRVGG_WEIGHT(3536)) * i3_0_2;
    res1 += M4(SRVGG_WEIGHT(3537), SRVGG_WEIGHT(3538), SRVGG_WEIGHT(3539), SRVGG_WEIGHT(3540)) * i3_1_2;
    res1 += M4(SRVGG_WEIGHT(3541), SRVGG_WEIGHT(3542), SRVGG_WEIGHT(3543), SRVGG_WEIGHT(3544)) * i3_2_2;
    res2 += M4(SRVGG_WEIGHT(3545), SRVGG_WEIGHT(3546), SRVGG_WEIGHT(3547), SRVGG_WEIGHT(3548)) * i3_0_0;
    res2 += M4(SRVGG_WEIGHT(3549), SRVGG_WEIGHT(3550), SRVGG_WEIGHT(3551), SRVGG_WEIGHT(3552)) * i3_1_0;
    res2 += M4(SRVGG_WEIGHT(3553), SRVGG_WEIGHT(3554), SRVGG_WEIGHT(3555), SRVGG_WEIGHT(3556)) * i3_2_0;
    res2 += M4(SRVGG_WEIGHT(3557), SRVGG_WEIGHT(3558), SRVGG_WEIGHT(3559), SRVGG_WEIGHT(3560)) * i3_0_1;
    res2 += M4(SRVGG_WEIGHT(3561), SRVGG_WEIGHT(3562), SRVGG_WEIGHT(3563), SRVGG_WEIGHT(3564)) * i3_1_1;
    res2 += M4(SRVGG_WEIGHT(3565), SRVGG_WEIGHT(3566), SRVGG_WEIGHT(3567), SRVGG_WEIGHT(3568)) * i3_2_1;
    res2 += M4(SRVGG_WEIGHT(3569), SRVGG_WEIGHT(3570), SRVGG_WEIGHT(3571), SRVGG_WEIGHT(3572)) * i3_0_2;
    res2 += M4(SRVGG_WEIGHT(3573), SRVGG_WEIGHT(3574), SRVGG_WEIGHT(3575), SRVGG_WEIGHT(3576)) * i3_1_2;
    res2 += M4(SRVGG_WEIGHT(3577), SRVGG_WEIGHT(3578), SRVGG_WEIGHT(3579), SRVGG_WEIGHT(3580)) * i3_2_2;
    res3 += M4(SRVGG_WEIGHT(3581), SRVGG_WEIGHT(3582), SRVGG_WEIGHT(3583), SRVGG_WEIGHT(3584)) * i3_0_0;
    res3 += M4(SRVGG_WEIGHT(3585), SRVGG_WEIGHT(3586), SRVGG_WEIGHT(3587), SRVGG_WEIGHT(3588)) * i3_1_0;
    res3 += M4(SRVGG_WEIGHT(3589), SRVGG_WEIGHT(3590), SRVGG_WEIGHT(3591), SRVGG_WEIGHT(3592)) * i3_2_0;
    res3 += M4(SRVGG_WEIGHT(3593), SRVGG_WEIGHT(3594), SRVGG_WEIGHT(3595), SRVGG_WEIGHT(3596)) * i3_0_1;
    res3 += M4(SRVGG_WEIGHT(3597), SRVGG_WEIGHT(3598), SRVGG_WEIGHT(3599), SRVGG_WEIGHT(3600)) * i3_1_1;
    res3 += M4(SRVGG_WEIGHT(3601), SRVGG_WEIGHT(3602), SRVGG_WEIGHT(3603), SRVGG_WEIGHT(3604)) * i3_2_1;
    res3 += M4(SRVGG_WEIGHT(3605), SRVGG_WEIGHT(3606), SRVGG_WEIGHT(3607), SRVGG_WEIGHT(3608)) * i3_0_2;
    res3 += M4(SRVGG_WEIGHT(3609), SRVGG_WEIGHT(3610), SRVGG_WEIGHT(3611), SRVGG_WEIGHT(3612)) * i3_1_2;
    res3 += M4(SRVGG_WEIGHT(3613), SRVGG_WEIGHT(3614), SRVGG_WEIGHT(3615), SRVGG_WEIGHT(3616)) * i3_2_2;

    ivec2 obase = ivec2(gl_GlobalInvocationID) * ivec2(2, 2);
    V4 s0 = SRVGG_WEIGHT(3617);
    res0 = max(res0, V4(0.0)) + s0 * min(res0, V4(0.0));
    imageStore(out_image, obase + ivec2(0, 0), res0);
    V4 s1 = SRVGG_WEIGHT(3618);
    res1 = max(res1, V4(0.0)) + s1 * min(res1, V4(0.0));
    imageStore(out_image, obase + ivec2(1, 0), res1);
    V4 s2 = SRVGG_WEIGHT(3619);
    res2 = max(res2, V4(0.0)) + s2 * min(res2, V4(0.0));
    imageStore(out_image, obase + ivec2(0, 1), res2);
    V4 s3 = SRVGG_WEIGHT(3620);
    res3 = max(res3, V4(0.0)) + s3 * min(res3, V4(0.0));
    imageStore(out_image, obase + ivec2(1, 1), res3);
}

//!HOOK MAIN
//!BIND conv6
//!BIND SRVGG_WEIGHTS
//!SAVE conv7
//!DESC [k7_modernAnime_FHD_x2_TEX] conv7
//!WIDTH HOOKED.w 3.0 *
//!WHEN OUTPUT.w HOOKED.w 1.2 * > OUTPUT.h HOOKED.h 1.2 * > *
//!COMPONENTS 4
//!COMPUTE 24 8 8 8

#ifdef GL_EXT_shader_explicit_arithmetic_types_float16
#extension GL_EXT_shader_explicit_arithmetic_types_float16 : enable
#define V4 f16vec4
#define M4 f16mat4
#define F float16_t
#else
#define V4 vec4
#define M4 mat4
#define F float
#endif

#define SRVGG_WEIGHT(index) V4(texelFetch(SRVGG_WEIGHTS, ivec2((index) % 256, (index) / 256), 0))

const ivec2 ksize = ivec2(3, 3);
const ivec2 offset = ksize / 2;
const ivec2 wg_size = ivec2(gl_WorkGroupSize);
const ivec2 isize = wg_size + ksize - 1;
shared V4 inp[4][isize.y][isize.x];
void hook() {
    const uvec2 local_xy = gl_LocalInvocationID.xy;
    ivec2 base = ivec2(gl_WorkGroupID) * wg_size;
    for (uint y = local_xy.y; y < isize.y; y += wg_size.y) {
        for (uint x = local_xy.x; x < isize.x; x += wg_size.x) {
            ivec2 input_pixel = base + ivec2(x, y) - offset;
            inp[0][y][x] = V4(conv6_mul * texelFetch(conv6_raw, input_pixel * ivec2(2, 2) + ivec2(0, 0), 0));
            inp[1][y][x] = V4(conv6_mul * texelFetch(conv6_raw, input_pixel * ivec2(2, 2) + ivec2(1, 0), 0));
            inp[2][y][x] = V4(conv6_mul * texelFetch(conv6_raw, input_pixel * ivec2(2, 2) + ivec2(0, 1), 0));
            inp[3][y][x] = V4(conv6_mul * texelFetch(conv6_raw, input_pixel * ivec2(2, 2) + ivec2(1, 1), 0));
        }
    }
    barrier();

    V4 res0 = SRVGG_WEIGHT(3621);
    V4 res1 = SRVGG_WEIGHT(3622);
    V4 res2 = SRVGG_WEIGHT(3623);

    V4 i0_0_0 = inp[0][local_xy.y + 0][local_xy.x + 0];
    V4 i0_1_0 = inp[0][local_xy.y + 0][local_xy.x + 1];
    V4 i0_2_0 = inp[0][local_xy.y + 0][local_xy.x + 2];
    V4 i0_0_1 = inp[0][local_xy.y + 1][local_xy.x + 0];
    V4 i0_1_1 = inp[0][local_xy.y + 1][local_xy.x + 1];
    V4 i0_2_1 = inp[0][local_xy.y + 1][local_xy.x + 2];
    V4 i0_0_2 = inp[0][local_xy.y + 2][local_xy.x + 0];
    V4 i0_1_2 = inp[0][local_xy.y + 2][local_xy.x + 1];
    V4 i0_2_2 = inp[0][local_xy.y + 2][local_xy.x + 2];
    res0 += M4(SRVGG_WEIGHT(3624), SRVGG_WEIGHT(3625), SRVGG_WEIGHT(3626), SRVGG_WEIGHT(3627)) * i0_0_0;
    res0 += M4(SRVGG_WEIGHT(3628), SRVGG_WEIGHT(3629), SRVGG_WEIGHT(3630), SRVGG_WEIGHT(3631)) * i0_1_0;
    res0 += M4(SRVGG_WEIGHT(3632), SRVGG_WEIGHT(3633), SRVGG_WEIGHT(3634), SRVGG_WEIGHT(3635)) * i0_2_0;
    res0 += M4(SRVGG_WEIGHT(3636), SRVGG_WEIGHT(3637), SRVGG_WEIGHT(3638), SRVGG_WEIGHT(3639)) * i0_0_1;
    res0 += M4(SRVGG_WEIGHT(3640), SRVGG_WEIGHT(3641), SRVGG_WEIGHT(3642), SRVGG_WEIGHT(3643)) * i0_1_1;
    res0 += M4(SRVGG_WEIGHT(3644), SRVGG_WEIGHT(3645), SRVGG_WEIGHT(3646), SRVGG_WEIGHT(3647)) * i0_2_1;
    res0 += M4(SRVGG_WEIGHT(3648), SRVGG_WEIGHT(3649), SRVGG_WEIGHT(3650), SRVGG_WEIGHT(3651)) * i0_0_2;
    res0 += M4(SRVGG_WEIGHT(3652), SRVGG_WEIGHT(3653), SRVGG_WEIGHT(3654), SRVGG_WEIGHT(3655)) * i0_1_2;
    res0 += M4(SRVGG_WEIGHT(3656), SRVGG_WEIGHT(3657), SRVGG_WEIGHT(3658), SRVGG_WEIGHT(3659)) * i0_2_2;
    res1 += M4(SRVGG_WEIGHT(3660), SRVGG_WEIGHT(3661), SRVGG_WEIGHT(3662), SRVGG_WEIGHT(3663)) * i0_0_0;
    res1 += M4(SRVGG_WEIGHT(3664), SRVGG_WEIGHT(3665), SRVGG_WEIGHT(3666), SRVGG_WEIGHT(3667)) * i0_1_0;
    res1 += M4(SRVGG_WEIGHT(3668), SRVGG_WEIGHT(3669), SRVGG_WEIGHT(3670), SRVGG_WEIGHT(3671)) * i0_2_0;
    res1 += M4(SRVGG_WEIGHT(3672), SRVGG_WEIGHT(3673), SRVGG_WEIGHT(3674), SRVGG_WEIGHT(3675)) * i0_0_1;
    res1 += M4(SRVGG_WEIGHT(3676), SRVGG_WEIGHT(3677), SRVGG_WEIGHT(3678), SRVGG_WEIGHT(3679)) * i0_1_1;
    res1 += M4(SRVGG_WEIGHT(3680), SRVGG_WEIGHT(3681), SRVGG_WEIGHT(3682), SRVGG_WEIGHT(3683)) * i0_2_1;
    res1 += M4(SRVGG_WEIGHT(3684), SRVGG_WEIGHT(3685), SRVGG_WEIGHT(3686), SRVGG_WEIGHT(3687)) * i0_0_2;
    res1 += M4(SRVGG_WEIGHT(3688), SRVGG_WEIGHT(3689), SRVGG_WEIGHT(3690), SRVGG_WEIGHT(3691)) * i0_1_2;
    res1 += M4(SRVGG_WEIGHT(3692), SRVGG_WEIGHT(3693), SRVGG_WEIGHT(3694), SRVGG_WEIGHT(3695)) * i0_2_2;
    res2 += M4(SRVGG_WEIGHT(3696), SRVGG_WEIGHT(3697), SRVGG_WEIGHT(3698), SRVGG_WEIGHT(3699)) * i0_0_0;
    res2 += M4(SRVGG_WEIGHT(3700), SRVGG_WEIGHT(3701), SRVGG_WEIGHT(3702), SRVGG_WEIGHT(3703)) * i0_1_0;
    res2 += M4(SRVGG_WEIGHT(3704), SRVGG_WEIGHT(3705), SRVGG_WEIGHT(3706), SRVGG_WEIGHT(3707)) * i0_2_0;
    res2 += M4(SRVGG_WEIGHT(3708), SRVGG_WEIGHT(3709), SRVGG_WEIGHT(3710), SRVGG_WEIGHT(3711)) * i0_0_1;
    res2 += M4(SRVGG_WEIGHT(3712), SRVGG_WEIGHT(3713), SRVGG_WEIGHT(3714), SRVGG_WEIGHT(3715)) * i0_1_1;
    res2 += M4(SRVGG_WEIGHT(3716), SRVGG_WEIGHT(3717), SRVGG_WEIGHT(3718), SRVGG_WEIGHT(3719)) * i0_2_1;
    res2 += M4(SRVGG_WEIGHT(3720), SRVGG_WEIGHT(3721), SRVGG_WEIGHT(3722), SRVGG_WEIGHT(3723)) * i0_0_2;
    res2 += M4(SRVGG_WEIGHT(3724), SRVGG_WEIGHT(3725), SRVGG_WEIGHT(3726), SRVGG_WEIGHT(3727)) * i0_1_2;
    res2 += M4(SRVGG_WEIGHT(3728), SRVGG_WEIGHT(3729), SRVGG_WEIGHT(3730), SRVGG_WEIGHT(3731)) * i0_2_2;

    V4 i1_0_0 = inp[1][local_xy.y + 0][local_xy.x + 0];
    V4 i1_1_0 = inp[1][local_xy.y + 0][local_xy.x + 1];
    V4 i1_2_0 = inp[1][local_xy.y + 0][local_xy.x + 2];
    V4 i1_0_1 = inp[1][local_xy.y + 1][local_xy.x + 0];
    V4 i1_1_1 = inp[1][local_xy.y + 1][local_xy.x + 1];
    V4 i1_2_1 = inp[1][local_xy.y + 1][local_xy.x + 2];
    V4 i1_0_2 = inp[1][local_xy.y + 2][local_xy.x + 0];
    V4 i1_1_2 = inp[1][local_xy.y + 2][local_xy.x + 1];
    V4 i1_2_2 = inp[1][local_xy.y + 2][local_xy.x + 2];
    res0 += M4(SRVGG_WEIGHT(3732), SRVGG_WEIGHT(3733), SRVGG_WEIGHT(3734), SRVGG_WEIGHT(3735)) * i1_0_0;
    res0 += M4(SRVGG_WEIGHT(3736), SRVGG_WEIGHT(3737), SRVGG_WEIGHT(3738), SRVGG_WEIGHT(3739)) * i1_1_0;
    res0 += M4(SRVGG_WEIGHT(3740), SRVGG_WEIGHT(3741), SRVGG_WEIGHT(3742), SRVGG_WEIGHT(3743)) * i1_2_0;
    res0 += M4(SRVGG_WEIGHT(3744), SRVGG_WEIGHT(3745), SRVGG_WEIGHT(3746), SRVGG_WEIGHT(3747)) * i1_0_1;
    res0 += M4(SRVGG_WEIGHT(3748), SRVGG_WEIGHT(3749), SRVGG_WEIGHT(3750), SRVGG_WEIGHT(3751)) * i1_1_1;
    res0 += M4(SRVGG_WEIGHT(3752), SRVGG_WEIGHT(3753), SRVGG_WEIGHT(3754), SRVGG_WEIGHT(3755)) * i1_2_1;
    res0 += M4(SRVGG_WEIGHT(3756), SRVGG_WEIGHT(3757), SRVGG_WEIGHT(3758), SRVGG_WEIGHT(3759)) * i1_0_2;
    res0 += M4(SRVGG_WEIGHT(3760), SRVGG_WEIGHT(3761), SRVGG_WEIGHT(3762), SRVGG_WEIGHT(3763)) * i1_1_2;
    res0 += M4(SRVGG_WEIGHT(3764), SRVGG_WEIGHT(3765), SRVGG_WEIGHT(3766), SRVGG_WEIGHT(3767)) * i1_2_2;
    res1 += M4(SRVGG_WEIGHT(3768), SRVGG_WEIGHT(3769), SRVGG_WEIGHT(3770), SRVGG_WEIGHT(3771)) * i1_0_0;
    res1 += M4(SRVGG_WEIGHT(3772), SRVGG_WEIGHT(3773), SRVGG_WEIGHT(3774), SRVGG_WEIGHT(3775)) * i1_1_0;
    res1 += M4(SRVGG_WEIGHT(3776), SRVGG_WEIGHT(3777), SRVGG_WEIGHT(3778), SRVGG_WEIGHT(3779)) * i1_2_0;
    res1 += M4(SRVGG_WEIGHT(3780), SRVGG_WEIGHT(3781), SRVGG_WEIGHT(3782), SRVGG_WEIGHT(3783)) * i1_0_1;
    res1 += M4(SRVGG_WEIGHT(3784), SRVGG_WEIGHT(3785), SRVGG_WEIGHT(3786), SRVGG_WEIGHT(3787)) * i1_1_1;
    res1 += M4(SRVGG_WEIGHT(3788), SRVGG_WEIGHT(3789), SRVGG_WEIGHT(3790), SRVGG_WEIGHT(3791)) * i1_2_1;
    res1 += M4(SRVGG_WEIGHT(3792), SRVGG_WEIGHT(3793), SRVGG_WEIGHT(3794), SRVGG_WEIGHT(3795)) * i1_0_2;
    res1 += M4(SRVGG_WEIGHT(3796), SRVGG_WEIGHT(3797), SRVGG_WEIGHT(3798), SRVGG_WEIGHT(3799)) * i1_1_2;
    res1 += M4(SRVGG_WEIGHT(3800), SRVGG_WEIGHT(3801), SRVGG_WEIGHT(3802), SRVGG_WEIGHT(3803)) * i1_2_2;
    res2 += M4(SRVGG_WEIGHT(3804), SRVGG_WEIGHT(3805), SRVGG_WEIGHT(3806), SRVGG_WEIGHT(3807)) * i1_0_0;
    res2 += M4(SRVGG_WEIGHT(3808), SRVGG_WEIGHT(3809), SRVGG_WEIGHT(3810), SRVGG_WEIGHT(3811)) * i1_1_0;
    res2 += M4(SRVGG_WEIGHT(3812), SRVGG_WEIGHT(3813), SRVGG_WEIGHT(3814), SRVGG_WEIGHT(3815)) * i1_2_0;
    res2 += M4(SRVGG_WEIGHT(3816), SRVGG_WEIGHT(3817), SRVGG_WEIGHT(3818), SRVGG_WEIGHT(3819)) * i1_0_1;
    res2 += M4(SRVGG_WEIGHT(3820), SRVGG_WEIGHT(3821), SRVGG_WEIGHT(3822), SRVGG_WEIGHT(3823)) * i1_1_1;
    res2 += M4(SRVGG_WEIGHT(3824), SRVGG_WEIGHT(3825), SRVGG_WEIGHT(3826), SRVGG_WEIGHT(3827)) * i1_2_1;
    res2 += M4(SRVGG_WEIGHT(3828), SRVGG_WEIGHT(3829), SRVGG_WEIGHT(3830), SRVGG_WEIGHT(3831)) * i1_0_2;
    res2 += M4(SRVGG_WEIGHT(3832), SRVGG_WEIGHT(3833), SRVGG_WEIGHT(3834), SRVGG_WEIGHT(3835)) * i1_1_2;
    res2 += M4(SRVGG_WEIGHT(3836), SRVGG_WEIGHT(3837), SRVGG_WEIGHT(3838), SRVGG_WEIGHT(3839)) * i1_2_2;

    V4 i2_0_0 = inp[2][local_xy.y + 0][local_xy.x + 0];
    V4 i2_1_0 = inp[2][local_xy.y + 0][local_xy.x + 1];
    V4 i2_2_0 = inp[2][local_xy.y + 0][local_xy.x + 2];
    V4 i2_0_1 = inp[2][local_xy.y + 1][local_xy.x + 0];
    V4 i2_1_1 = inp[2][local_xy.y + 1][local_xy.x + 1];
    V4 i2_2_1 = inp[2][local_xy.y + 1][local_xy.x + 2];
    V4 i2_0_2 = inp[2][local_xy.y + 2][local_xy.x + 0];
    V4 i2_1_2 = inp[2][local_xy.y + 2][local_xy.x + 1];
    V4 i2_2_2 = inp[2][local_xy.y + 2][local_xy.x + 2];
    res0 += M4(SRVGG_WEIGHT(3840), SRVGG_WEIGHT(3841), SRVGG_WEIGHT(3842), SRVGG_WEIGHT(3843)) * i2_0_0;
    res0 += M4(SRVGG_WEIGHT(3844), SRVGG_WEIGHT(3845), SRVGG_WEIGHT(3846), SRVGG_WEIGHT(3847)) * i2_1_0;
    res0 += M4(SRVGG_WEIGHT(3848), SRVGG_WEIGHT(3849), SRVGG_WEIGHT(3850), SRVGG_WEIGHT(3851)) * i2_2_0;
    res0 += M4(SRVGG_WEIGHT(3852), SRVGG_WEIGHT(3853), SRVGG_WEIGHT(3854), SRVGG_WEIGHT(3855)) * i2_0_1;
    res0 += M4(SRVGG_WEIGHT(3856), SRVGG_WEIGHT(3857), SRVGG_WEIGHT(3858), SRVGG_WEIGHT(3859)) * i2_1_1;
    res0 += M4(SRVGG_WEIGHT(3860), SRVGG_WEIGHT(3861), SRVGG_WEIGHT(3862), SRVGG_WEIGHT(3863)) * i2_2_1;
    res0 += M4(SRVGG_WEIGHT(3864), SRVGG_WEIGHT(3865), SRVGG_WEIGHT(3866), SRVGG_WEIGHT(3867)) * i2_0_2;
    res0 += M4(SRVGG_WEIGHT(3868), SRVGG_WEIGHT(3869), SRVGG_WEIGHT(3870), SRVGG_WEIGHT(3871)) * i2_1_2;
    res0 += M4(SRVGG_WEIGHT(3872), SRVGG_WEIGHT(3873), SRVGG_WEIGHT(3874), SRVGG_WEIGHT(3875)) * i2_2_2;
    res1 += M4(SRVGG_WEIGHT(3876), SRVGG_WEIGHT(3877), SRVGG_WEIGHT(3878), SRVGG_WEIGHT(3879)) * i2_0_0;
    res1 += M4(SRVGG_WEIGHT(3880), SRVGG_WEIGHT(3881), SRVGG_WEIGHT(3882), SRVGG_WEIGHT(3883)) * i2_1_0;
    res1 += M4(SRVGG_WEIGHT(3884), SRVGG_WEIGHT(3885), SRVGG_WEIGHT(3886), SRVGG_WEIGHT(3887)) * i2_2_0;
    res1 += M4(SRVGG_WEIGHT(3888), SRVGG_WEIGHT(3889), SRVGG_WEIGHT(3890), SRVGG_WEIGHT(3891)) * i2_0_1;
    res1 += M4(SRVGG_WEIGHT(3892), SRVGG_WEIGHT(3893), SRVGG_WEIGHT(3894), SRVGG_WEIGHT(3895)) * i2_1_1;
    res1 += M4(SRVGG_WEIGHT(3896), SRVGG_WEIGHT(3897), SRVGG_WEIGHT(3898), SRVGG_WEIGHT(3899)) * i2_2_1;
    res1 += M4(SRVGG_WEIGHT(3900), SRVGG_WEIGHT(3901), SRVGG_WEIGHT(3902), SRVGG_WEIGHT(3903)) * i2_0_2;
    res1 += M4(SRVGG_WEIGHT(3904), SRVGG_WEIGHT(3905), SRVGG_WEIGHT(3906), SRVGG_WEIGHT(3907)) * i2_1_2;
    res1 += M4(SRVGG_WEIGHT(3908), SRVGG_WEIGHT(3909), SRVGG_WEIGHT(3910), SRVGG_WEIGHT(3911)) * i2_2_2;
    res2 += M4(SRVGG_WEIGHT(3912), SRVGG_WEIGHT(3913), SRVGG_WEIGHT(3914), SRVGG_WEIGHT(3915)) * i2_0_0;
    res2 += M4(SRVGG_WEIGHT(3916), SRVGG_WEIGHT(3917), SRVGG_WEIGHT(3918), SRVGG_WEIGHT(3919)) * i2_1_0;
    res2 += M4(SRVGG_WEIGHT(3920), SRVGG_WEIGHT(3921), SRVGG_WEIGHT(3922), SRVGG_WEIGHT(3923)) * i2_2_0;
    res2 += M4(SRVGG_WEIGHT(3924), SRVGG_WEIGHT(3925), SRVGG_WEIGHT(3926), SRVGG_WEIGHT(3927)) * i2_0_1;
    res2 += M4(SRVGG_WEIGHT(3928), SRVGG_WEIGHT(3929), SRVGG_WEIGHT(3930), SRVGG_WEIGHT(3931)) * i2_1_1;
    res2 += M4(SRVGG_WEIGHT(3932), SRVGG_WEIGHT(3933), SRVGG_WEIGHT(3934), SRVGG_WEIGHT(3935)) * i2_2_1;
    res2 += M4(SRVGG_WEIGHT(3936), SRVGG_WEIGHT(3937), SRVGG_WEIGHT(3938), SRVGG_WEIGHT(3939)) * i2_0_2;
    res2 += M4(SRVGG_WEIGHT(3940), SRVGG_WEIGHT(3941), SRVGG_WEIGHT(3942), SRVGG_WEIGHT(3943)) * i2_1_2;
    res2 += M4(SRVGG_WEIGHT(3944), SRVGG_WEIGHT(3945), SRVGG_WEIGHT(3946), SRVGG_WEIGHT(3947)) * i2_2_2;

    V4 i3_0_0 = inp[3][local_xy.y + 0][local_xy.x + 0];
    V4 i3_1_0 = inp[3][local_xy.y + 0][local_xy.x + 1];
    V4 i3_2_0 = inp[3][local_xy.y + 0][local_xy.x + 2];
    V4 i3_0_1 = inp[3][local_xy.y + 1][local_xy.x + 0];
    V4 i3_1_1 = inp[3][local_xy.y + 1][local_xy.x + 1];
    V4 i3_2_1 = inp[3][local_xy.y + 1][local_xy.x + 2];
    V4 i3_0_2 = inp[3][local_xy.y + 2][local_xy.x + 0];
    V4 i3_1_2 = inp[3][local_xy.y + 2][local_xy.x + 1];
    V4 i3_2_2 = inp[3][local_xy.y + 2][local_xy.x + 2];
    res0 += M4(SRVGG_WEIGHT(3948), SRVGG_WEIGHT(3949), SRVGG_WEIGHT(3950), SRVGG_WEIGHT(3951)) * i3_0_0;
    res0 += M4(SRVGG_WEIGHT(3952), SRVGG_WEIGHT(3953), SRVGG_WEIGHT(3954), SRVGG_WEIGHT(3955)) * i3_1_0;
    res0 += M4(SRVGG_WEIGHT(3956), SRVGG_WEIGHT(3957), SRVGG_WEIGHT(3958), SRVGG_WEIGHT(3959)) * i3_2_0;
    res0 += M4(SRVGG_WEIGHT(3960), SRVGG_WEIGHT(3961), SRVGG_WEIGHT(3962), SRVGG_WEIGHT(3963)) * i3_0_1;
    res0 += M4(SRVGG_WEIGHT(3964), SRVGG_WEIGHT(3965), SRVGG_WEIGHT(3966), SRVGG_WEIGHT(3967)) * i3_1_1;
    res0 += M4(SRVGG_WEIGHT(3968), SRVGG_WEIGHT(3969), SRVGG_WEIGHT(3970), SRVGG_WEIGHT(3971)) * i3_2_1;
    res0 += M4(SRVGG_WEIGHT(3972), SRVGG_WEIGHT(3973), SRVGG_WEIGHT(3974), SRVGG_WEIGHT(3975)) * i3_0_2;
    res0 += M4(SRVGG_WEIGHT(3976), SRVGG_WEIGHT(3977), SRVGG_WEIGHT(3978), SRVGG_WEIGHT(3979)) * i3_1_2;
    res0 += M4(SRVGG_WEIGHT(3980), SRVGG_WEIGHT(3981), SRVGG_WEIGHT(3982), SRVGG_WEIGHT(3983)) * i3_2_2;
    res1 += M4(SRVGG_WEIGHT(3984), SRVGG_WEIGHT(3985), SRVGG_WEIGHT(3986), SRVGG_WEIGHT(3987)) * i3_0_0;
    res1 += M4(SRVGG_WEIGHT(3988), SRVGG_WEIGHT(3989), SRVGG_WEIGHT(3990), SRVGG_WEIGHT(3991)) * i3_1_0;
    res1 += M4(SRVGG_WEIGHT(3992), SRVGG_WEIGHT(3993), SRVGG_WEIGHT(3994), SRVGG_WEIGHT(3995)) * i3_2_0;
    res1 += M4(SRVGG_WEIGHT(3996), SRVGG_WEIGHT(3997), SRVGG_WEIGHT(3998), SRVGG_WEIGHT(3999)) * i3_0_1;
    res1 += M4(SRVGG_WEIGHT(4000), SRVGG_WEIGHT(4001), SRVGG_WEIGHT(4002), SRVGG_WEIGHT(4003)) * i3_1_1;
    res1 += M4(SRVGG_WEIGHT(4004), SRVGG_WEIGHT(4005), SRVGG_WEIGHT(4006), SRVGG_WEIGHT(4007)) * i3_2_1;
    res1 += M4(SRVGG_WEIGHT(4008), SRVGG_WEIGHT(4009), SRVGG_WEIGHT(4010), SRVGG_WEIGHT(4011)) * i3_0_2;
    res1 += M4(SRVGG_WEIGHT(4012), SRVGG_WEIGHT(4013), SRVGG_WEIGHT(4014), SRVGG_WEIGHT(4015)) * i3_1_2;
    res1 += M4(SRVGG_WEIGHT(4016), SRVGG_WEIGHT(4017), SRVGG_WEIGHT(4018), SRVGG_WEIGHT(4019)) * i3_2_2;
    res2 += M4(SRVGG_WEIGHT(4020), SRVGG_WEIGHT(4021), SRVGG_WEIGHT(4022), SRVGG_WEIGHT(4023)) * i3_0_0;
    res2 += M4(SRVGG_WEIGHT(4024), SRVGG_WEIGHT(4025), SRVGG_WEIGHT(4026), SRVGG_WEIGHT(4027)) * i3_1_0;
    res2 += M4(SRVGG_WEIGHT(4028), SRVGG_WEIGHT(4029), SRVGG_WEIGHT(4030), SRVGG_WEIGHT(4031)) * i3_2_0;
    res2 += M4(SRVGG_WEIGHT(4032), SRVGG_WEIGHT(4033), SRVGG_WEIGHT(4034), SRVGG_WEIGHT(4035)) * i3_0_1;
    res2 += M4(SRVGG_WEIGHT(4036), SRVGG_WEIGHT(4037), SRVGG_WEIGHT(4038), SRVGG_WEIGHT(4039)) * i3_1_1;
    res2 += M4(SRVGG_WEIGHT(4040), SRVGG_WEIGHT(4041), SRVGG_WEIGHT(4042), SRVGG_WEIGHT(4043)) * i3_2_1;
    res2 += M4(SRVGG_WEIGHT(4044), SRVGG_WEIGHT(4045), SRVGG_WEIGHT(4046), SRVGG_WEIGHT(4047)) * i3_0_2;
    res2 += M4(SRVGG_WEIGHT(4048), SRVGG_WEIGHT(4049), SRVGG_WEIGHT(4050), SRVGG_WEIGHT(4051)) * i3_1_2;
    res2 += M4(SRVGG_WEIGHT(4052), SRVGG_WEIGHT(4053), SRVGG_WEIGHT(4054), SRVGG_WEIGHT(4055)) * i3_2_2;

    ivec2 obase = ivec2(gl_GlobalInvocationID) * ivec2(3, 1);
    imageStore(out_image, obase + ivec2(0, 0), res0);
    imageStore(out_image, obase + ivec2(1, 0), res1);
    imageStore(out_image, obase + ivec2(2, 0), res2);
}

//!HOOK MAIN
//!BIND conv7
//!BIND HOOKED
//!DESC [k7_modernAnime_FHD_x2_TEX] PixelShuffle x2 + Residual
//!WIDTH HOOKED.w 2.0 *
//!HEIGHT HOOKED.h 2.0 *
//!WHEN OUTPUT.w HOOKED.w 1.2 * > OUTPUT.h HOOKED.h 1.2 * > *
//!COMPUTE 32 32 32 32

#ifdef GL_EXT_shader_explicit_arithmetic_types_float16
#extension GL_EXT_shader_explicit_arithmetic_types_float16 : enable
#define V4 f16vec4
#define M4 f16mat4
#define F float16_t
#else
#define V4 vec4
#define M4 mat4
#define F float
#endif

void hook() {
    ivec2 opos = ivec2(gl_GlobalInvocationID.xy);
    ivec2 ipos = opos / 2;
    ivec2 sub = opos % 2;
    int idx = sub.y * 2 + sub.x;
    ivec2 base_pixel = ipos * ivec2(3, 1);
    V4 orig = V4(texelFetch(HOOKED_raw, ipos, 0) * HOOKED_mul);
    V4 tileR = V4(texelFetch(conv7_raw, base_pixel + ivec2(0, 0), 0) * conv7_mul);
    V4 tileG = V4(texelFetch(conv7_raw, base_pixel + ivec2(1, 0), 0) * conv7_mul);
    V4 tileB = V4(texelFetch(conv7_raw, base_pixel + ivec2(2, 0), 0) * conv7_mul);
    V4 result;
    result.r = tileR[idx];
    result.g = tileG[idx];
    result.b = tileB[idx];
    result.a = orig.a;
    result.rgb += orig.rgb;
    imageStore(out_image, opos, vec4(clamp(result, V4(0.0), V4(1.0))));
}

//!TEXTURE SRVGG_WEIGHTS
//!SIZE 256 16
//!FORMAT rgba16hf
//!FILTER NEAREST
//!BORDER CLAMP
4E317D0C13AE48AC342CFEB0BC2E9DB146B13AB210A9AD30D9B0803141ADE02B029DF3B12B31A3318D2A02B0FE2CBB2C4AB0BBAF942DC9AE0000000000000000902EDFAE15ADC130D3AA9231CE2F292EA0AD3F30DD310932FCB0C4A6CB2CFAB149A77C2ED6A15B308B2C2F30EC316C30EBB028ACC7AEF12829B2352EF628A52C993080AD623207ADFAAC3D3191AFCCA904B0B2154529A6B26FAA4D9C422AD7AAB12A2FB0F6AD0BAA98AC3FAF2B2EC8B07D30AB2FBFB139B27C213FAC10305BADD426FF29E632562EBEA66832642A3818AA31BDB0032EDD2BD82E6CB2B9B009262F28552C9AAEDAB0B89B92B25AAE32B055309EB15CADACB1B0317515C0B144B1731A95A631B1202FDC2475B18FAC36AFDDA1052F83247831DF211C99A2B03931199DE9AD4B32721912AFC52E33A88C2D3BAA95A431A44E30C72C5F30972DA61E08A9C0B192304E2838304B28202379B0192E1C124AB1512F56AF0530672A0B8BCDB0422FECAAB213D3A85EAE0C310DB128ADC7B0212F9BA87033D931662ECAB01AA888B0CC21DEB03A2E15A89F2DB6244A31202F4AB13BAF3C30E7B137ADE5AFF6ABD7AC57AAA6A980B10C31E41F01B0A5B2E9B1A6318C2F94A68EAAB7A75C9B442406A7D1319C2AA6A953AA62B0B0AD61326BA9C5B0D72458B0082314AE37B0052F33314A2AAD284E30F82EB1AA233092AE022F5CAFEE2DBAB045AB37A6442D35B0642EA0A8F5ADE031BCB13FB23DA92AA885AFCEB0462D842E7B3068B014224AB04A30402BADAC60A979AD9CB098A16BAF032B942CDA2D0BA454B12EAFDE273DA9ACB28F30A3B13BAE1CAD5F2A921E7B32EF188EB178AE4D1CEF2C07257CAA502A33ACAEA411176B2F75A85631BE2DA83281AEE030EF2E6C2EC729EFAA772B542AFAAE33B0912BB12BA7B0EFACE3AB633183302CB072B048B0A826C7A32AB03A32A9AF062B2B2C2EABFD2824303F2010319A304D31ADB0A83035B07E3155B03C31D8A42C31E52DF43144ACEF317F32A2AF45B312A1D4A8E62EDCB0FB224A2FEB2D9B2DBB30D330BE2A49B0F72CB5A890B0AB3071B04CB1452D272A8BA59DAD3D3297319B2C14AB973233AFA731E3AA6A30682B1630E12FA033C62CE72444290C3077AF763120B077AD99AA30311AAE85316532C9AE9032C82EB0B1971FC2AB89B10630AA2598A8CF2F4B321CB0D71C6BB0F5ABB6AFFD2BACB11CB0FC31B031DFAB73B119B040AE712A23311032F0AF9431FC2B2B2E432488AD08AFB030F8273CAC3931332E982D8231E83441369534A93522344A3566345B3541343F347633C035FB35083473343BA0D49C90A9312E22A84A29A3AB85A18F2419AD36295BACC725C9A4FF2AB52CA31924ADDCA915AEA829C4AA642E3430ED250B27F229DA9B5BADDA257C2EAEA92FACE52DC9ABAFAF65AC34ACFF29E0A97FAC37AC0222E6A854AD04A26E1919AC9F2C3928072C70AFBEA6402D45ADA72CEBA9E32D76B05CA4AB27702D67AE41AB6B2B632DAEAC732C2DAD90ADA717002A1AA7D3AC5E30D8304EAB09A276284B2F4C2E57A68FA84F2DC4A6EDAB96A9E72A62254FA930159F2FB5267CAE5C2CC42CCC292D2D2A2C492BC725032979AD59ABC92E722C97B0402C31AC0AA9FFAD422C08AAED2C972D242CE8ABBFAAFBA7FFA4AC27EB1DB4278D294AAB84AEEFA2DC23C02C922A2926ABA413298EA742270DAEF2A6ACA90E2C07A123ADCC2A2A9F6C2A4D1952AF942D531CC52A41A6DB2DA829342A042C6AB061AB392903A929AE9C2C1B2059A5BCABAEA9B8AAEA9DDE29E8A998A042AC3D2C7A1B1FAB3BAC6928E1A849AD9DA1FCAD05ABF41FF5A8A61B9D2C29A60CA7A4ACF09E382F2A26EDA9AF2EABAC4EA7B59D01A8BE2750ABC0A93428EB26952C8F2DFBACFD20C1A4582AE22B2A2DB92C5223282875AE97A435AB882E112174B05030A920A3AEB5265D2C2C2C5EA3CEA8C8AA88A87413CBA8B32ABEA43D2D03AF0FAD702F842BABAB472EBBA4942925ADF4A87B271CAB642C1F9F26A01D2614282AA8029DF4278D29EC220C2BF32C4EA8AF2CADA4D32662AC18A9442680AD6917982CBB2D7AA0D52C75A3121466A5701B652D7CAB56A490A86AA6ED2C2C2D4BA141B0902A8230272C6525192861A81697CC25F524872D17AC2EA7252D0AAA2E9ED7A863ABD5AC64AA17ADF29E2D239FA370AB47A5ECA83EACCE9E64A1C2AE19ACA92928AD10A10EAAA72E0328CE3071A953A5A69F6DA06E19A5269E2C8BAD06A16D1AB028A424F9A4DA20C029A62776A49924A3A0B42B4AA45E2BFF2CF123B42D2DADF422EA2A9527E924ED29DC9E34AC6B2C0A285BAA20A8A823C329E4AF28A71E2DABAAA9ADE4A48C2865A5ECA6EBAFEA2D0924AC2CFE946521A025ADAF412659A61D9998A8522EF4291127EFAC55AC8FA736A888A965A9CD1AE329232EE02DC8AB071E1529A4AA5CA26925BDA468A5E7ACC82A602B7E2A60A769A72B2CAD2CF22C8A2D911C9E97E8AAC42D16AC832BEEA6691C4A3010A9811D33AB862B188891AB852D8C28C12C08A5B0AC52AD8E2CA1AAFD9AF8A493A025A857A8612D0AA842287AA9EAA9962BE02C8AA71E2C9B213F2C46A3CA2CF39D08A2C0AE0A2520AB4EAAD827E528AEAA22213C2ABD218E2EC525CFAE7B233524422CFC2B71276EA848A499ABA5AC962CD2287BA48BA0A92C2224AEADA423ECA8EBA8D92992A4BC2C56AC9696522B4CA8212DB62B7F21DD271A26FEA30C26CAACBF2DACA849ADC2AEF8AD6929A8AECBAA14AD9F25262C9BAC5CA8C3AF97A6F9AC66A9BB25CAA8DFA6A9241328ACA812166AA5B6212E2383A4E92CDF2570A73F9AE8AC551CE7AC962F7D9F57A4D7ACF2276B2899A43B2CE21EE72BD1AC4F25C6295B29B825A32557AAD2AC6DAB
41AEFDAEF02BFA1D4CAA72286BA96AAA4FA7601589AAA9A677AC412C2EA8C82154A6D21705ADC3260EA8EA99ABACA32059A85D2A1CA1F1AED62AC126E3ACF9A8E5ABEDA93A269FA8F91F9FAC032A3220E7AAFBAC8E2BC2A98E28E4ACFF207830422B10A712A678A6C42926AC31303F27672CCAABC2218F2B542C452CEC2A602D13A50F28202588ACAF27482D0AA795A1D3A39E2923A050A73E2DF6AD4B317C2A3EA8442D62A9D0A6032BB22AA7AE12A350ACC0AAECA9052C95A985A862A5D4AD3625F9AA162DE4AA8AA437AB6F3110303DAA3F1EB3A86024EE2A762BE7A7BF29A1266221D2AB95AA04A9A22753AFE9B0322C4C2811AA632C4A2A69AD712C04ADF6A9C6A9AF95E12C30A46D2E9A2366B1372D551F52AD44AC33A4902EDBAED7241E1A9CABB22C96A98B9F47AADDA90D2EEBACF0AAD01C3AACB12AFBA103AC84A985292A28FE2AD4ADF828781D63AF7324072BF02D4010662CDAA34EAFBD2D2D2551A267AD98AC80A99712E7A4E727A929192AC4AB43A830ABCD2C20A5DB24BF257AA2D12D50219AA5A4A322ACE32D61AC361BF6ACA328BA285626822CBAA192A77F20BCA65B262F2D0B2D26ADF2AA6FAAEB9D7AAD66276FA74126529E5AAB2AA63BA8E7A5432A572C882F2630CD2D70249226B02A8F2986A772AA8D29A5A549AF92A98729A2280B2129B009A9132D4FA3A1ACA629182DD9A13C290F2866AB2AADA72B2FACFA2C4A962AA199ADCF9D15AE842DB2AA9CAA54A88DA92E2B3A29F3AA35A265285A30C62C06266F23481FAE2BC2ADFA284E2A1C2B0A2CAA2BD8B0A7AA43263227E4AAD82C95B0ACABDE2E651F90AD472C2728529E1F2CDC292127FBA893A8412C03A34AADFC2D742405AFA6296198D321392A272CE61B3A2EA5282F294094F3AAFAA81FA8062ED82DCCA474AB7D98E8295A28B2A96B1F212A36ADA8ABC92966A7751C35A5C2A9B0A4302ED9A536ABB51F4C2B6D25BA2F0A987EA9552852A91DA9B92C5528BD2CBC297C1A9B2A2D26BD2C9519FBA755A83DA6372630AD4825032CE9A5E9259E2EF8A26F28A22A91A6552C9A2879A8BE249425241DCEA9EDADE1AAA2A97EAC01A58626C6224DAA2CAC362A162962AA2D318FACF8264FAEE029EF2B16AC022D56A855A4EA21A42D31297D2916ACC1AB9CA8D1A6C32D1EAE45290F2BBC2B7DAD39A679A524AC4A2DE824BDA6DFAC572B09A2B5AB022C982A5025F92CB3A84424F7AE99ADF9ACFBA98AAC422921AC0BA33218FA24D9A925AE152D512A8EA97F1F043039AC6927CF1EA2ABF5287720AE9505A90AAD10A823A7182D9E2B342BE8A4D928EB272323AD2AACA9BC19B4297AAC10A9CBA464288A2CD2254FA653AC01A29FAB90AA05273229D7A392A9C3A02E2849A1BE2A2FA7922368A0C2286C992826B629DF2B5AAAB42B07A5E714A927C1189A297AA8E0A377A767ACF0A66A23AC2512298C2CFA2B6B27A021B22C0D2C40A195A329A5D52ABF2CE6AD7EA16026CAA9E72C63AD28ABC923BCAC58A4D8242EA7BCACFA2D9CA952A46CADD1AE7BAB072B0CA9E928D8AAFC28D42B59AC7FAC8E2A602D4EA490A985A904AA37AC6796C52CD3A95C2FEA271F2687AC0DA9ECA6712DFC2D2230812A5EA6B826BF20BC26AC270FAB49ADF32A2D22842C2C2C5F21C4ABA92B6E2AE0AA179BF5AB4EA2A72B57218C2BEEA7BFAC712D7CA9FCA5A5ACEA295C2EB2AD4D2C322610A7E1AAEBAC072CE226719F081AFAAD63A84F29612B7B9FE5A7DE1CE4A1ED24371453A58129542166A43C2D07A6A6B1082D6128B89C612C411FBB8B02A9B8288DAAC82B6328BDABB128CB28C8AE08AE912C812C68226FADCDAA8029249CB82F152C7C2E9BAD7AB15BA9182E0AAC652BBFAB74A16D2DC4ADE124B62C2B18CC2548AD2C1CDF20023064A7920E2C2CE52B05AD32A806A1B928EAA6A911EF284CADF5ADFBAEFA2D092C79A8742FAAABE5ADCCACC8290424242D14AA24AAA7AA8797AF2CF72C69A7A324B12D7EA816AB6AAA01948DA945A528ACC4223629612670296EAC68AD8B2905ADE4A497AC6D2EA72D23A88928E9A3E31A1F2C4A27FBA8022C770F3CA85A2A6B1C849CD4AC95A5C1ACE5AB8FAB9EAB3128B5AB322A40AE07AD49A4FBA4332BBA24D52378AA092CA12323299D9F522D7D28B4AD672A8FAD4EA24F21892C431F3D190EB0542CF7276CAB27AD3928402DF72AA5AD2E2A17257DACEAAD98204B29AAAB002B162B92A86B2BCDAA2E2CDEA87422861BA0ADF71EFCAB4AAB582949289FAEFC2A2AAA6AA783248224E429652C2A2E9FACE520C71EBB2852AA86A87A3074AB6AA972A613A63A2D75A647AEB51A18A79CAC572A382A4BA6DCAA8F9A169126ACE629CBAD022E952BC6A3C026042C91296EA66FACB7A95C20B31D80AF05245CA1212F89A7AA99299F5FAE63297F25752D1CA77925AC2ACC2E17AE63AA36ACA9A30DA414A9F0300EA65EAB252A411D179A1DAC4E20D8A89C2A67AC03AC85AEE0AC3FA87E27232B1928492B6DAD23AD712AFAA8AF1F092767A133A1B8AAD4AB3AB06BA40C2D1C2B972D162ED6A456AAE02C622D8625010B95AAF19DA9A558A2F6242D2CEB1DCD27F82CF1ACDB27C7AB4122AE1DADABCFA87E1523A8E9AC752C2DACA52F902851A66018B1AC8F2D46A6A294B32BC52CD8ACBCA195A9BBA88E2DF029592C51AB1524A6A681A3ADAC6F29EBAC2EAB462CDDA8C22A2721C127B8AB38AC1C283BAD2320AB2880AF992A2FACA7A8702BA01FE425292D46AEBF2358A8A62371AE74A005A9382C62A86BAA0DA2B92C6D2FC92CBE24B92B74AADF2D002D5E2C8626C52695AB6D25E228A4AC76A63419EFA337AA6E29512CA5A48123B78D34AAB6AF41AAF1A695A620AC4FA89B270E219D2B52A89CA260AC
7C2CD42B91A8BD295CAF3CAA65AFB22AA92EA622AA2C3229E2ACF5A2BE2B18A83FACB69D802C1A2A51A01CAB7AA9A2AA26A83E97F0AC1CA85D246CAB232DD324512CE3280EA56623D6AA602DA51B06ACE3A8C2ACE715392CF229EE2CB82B40286321F41FC91F3E268D9C622696A00AAB982BA9294A2A6C1DC3A5C9204BAD912818A9C79CF9297429092CB1AB44AC1E2E279FE2A8B6A91BA9CBA815A89AA1C9A49A2662B027A8C8AAC12C9C290CAEF0AFD2AC7BA85817A3286C2CBC28790CFA2392268EA6B422E5AC122C6C292CAC91256E293CAA08A03B2C792888ABC2A7B3AC5A28712C6A2CAAAE49A44CA59AA9BFABB094D6ADA628E120C325D7AAB1AAF2AB6AA41FA68AA78F24119D7DB000A7D21D9C25D1AC5BAC792D9A212428BCABBB1DFCA22BAFB52545AE5E25592C1FAA242F4BAED20F2E9E6BAA2EA0EAABB72AAEA2939C4EABA922BEAF85A363A62F2603A8D42C452AAAA4B31DD09ECD2B571DF3AC822511AD92A7842D99A21824299E2D2E2CA804A8792C1B26BB2C2C2C0D0A58A9921D562878A66130282CDCADD32BC228E7A56DA6A1AE38A10BA5022BE82EA4A4E7A813AA562BA3ADB1158925D6292B29572CF0AB0625E42114AD0DAB23A903A68A23271D91A9CFA931AD63AC7FA12A2006280FADB71D93AC832867A31DA0F526FC29E72CB12A2D30D4A8EAA63A24BBA4032C4430461E32AD952DD4ABE3A47528A42C46A94B31732D99A7AA260B1CE82C672AB32031AC04AAC5A6EEA9C197662C942B4C26C92828AE7E29E32D1F29E69B5EA85C9FF92FCD2B7AAC0126B324EAAA509B99A8D3AA4CA89AA931A2CAAA0E1D14ACF92B6B2C1E219BAC622D7421F1A4B0AC3E26F82DEB2D0128882C3728E9292E2A40A7A3AC90ABFC2BF8AB26AC47AC122CCB2D96A7AF25112D14297DA83CA8AFAED4AAD7AD71ABE5AC72AB0F2EFA287CAD712E51A111A9E0A6CB2B21A59A2002A8A929B2A6F9AAF0AC372933A8DA292CAB632985AFD9201EA9172A25A895AD052C01A35E298822042157A943A33BA541A111A649286E2CA0A4A1ABCBADD9AB90B0DAAD26ADD8ACFA2BC62C94A4F1ACB52DAFA0ED2D9DA0C4A3AC1F62A07526FB266F25BAAE58A665AD1FAB97ACB728D397AAAC4A2B90A8BD2C2299802B44AD08A8C42C0AA62926C9A71CA629A4032A94A9F12076ACEDA72AAD4B2563244DAB77A1E6AB129A34173D2C5A1B3125D9A5F3257F309F2C8B22B0A2D52B6EAAE62A78AB02ACEDAE6D2053A7D22AD3A8AD289DAA859233AB5E9E539E7E293B217BAC3928A22CA9A59112862DDB2C9C2B0AA925200AA571AA17A42424269F529AD62B4C28292D671E0D2D7DAAC5A5541F50A8E61FC529791CC6A521282E2B82A84CADBEA5532FC626F82CD7945BA81BA31A2BE4AD94AE6A21142C5928042A592D6FABC52D41AA00A7B52A16AC09271A2C119F302EECA76C2BB4AC23A0DC2CA329D9A9CEAD89ACAB2E852757243A26A3ABC5A94A2C2FAE7DABEBAC9F17D8291C1877A1A1229C26FAA9A229842C0CAA7DAC3A2131B1B7A318A7EA2C2E295D9C9B260524C21A3F25442A6DAC382AD72088AB75AC822D5CAAE62BB824E925062CCF298CA651AFDD2203AA3128182C0FAC19AA22A5732A3B28D0A451A9782E44AB0B2A7DAD6CA51A2A702931AC882B8AA5A29CF125E3AC44AC0B2C93285D22401FEE2982A8BC22D7A8062CE299F6A816A41329FCA9432CF3A3BE2524AB8DAC82A1532BDFAAC026AAA96BA521A75D2A75A2E81F21AB97AB99ABBF2C302701ADC8211E2614A36BA4C12274259CA8BFAC99AB46AC80ABC22D311421A9ECA73A274725711D68AA9F26F926D6A573ADDCACA2A8A0A89FAC6D27FC2FC6A3569F77AAC51B34AC84A7872BE926DE2A2E24222A172602AD2A2DF0A9CB24CDACD4A5ABA0202AB728022E8F2CE2293F2EA3A817AA1928762B7E2CE12973A550A24F2895272F2D8E2A0EA750ACDFAA442B43AE362CA1A8482DFE19ADA2A52891230A2A9225AA2DAEA6552BECA175AE32A7002A6F2849A5CA2AC1AC04A68F2C0228B2252C2C1D2ED0ACE29EB1AB0D2F712CE593DF27042DE8271CA5E81F24AE09AC26976B34B232DF32D13449344B336334323499337B345A332934A6319A36EC3510347F2185286EAD60A75425A80F572BD0A6852CBBA3452791AA3A24A0AC22ACFEA35C26762C0815F5A5982A20A2692A102ED8A86A9D97AF63A1B42C6DA01124191A3C2093AC9B22D0AC2DA0592EB22C7C27212C95AD05ADCF2D76ABE5AD3DA9322EF1A7A42900AD5EA44F2830A74DAC382AF4A8F52C992A17A21D2C7B244528ED2B5728DA2C2F9F70ADC7AC24A5DA2504A56EA184A45FADEE1FD92CD825D3243A9C52A532AC2E28FAAFF52CA9AB81262FABE4285AAA22A42E2F2FA68B2883A7FCA1C52AA62DE8ACC7A4CCA318A8B826A5A94B20A4AC8FA44E2952A018A71FAB1F2CD9A95DA77A9B1CA24328C42DDC28622895AC0A2C578BE8ADBAAC90A8942CA9A8A62B0E2448AAB6AF841D8C2CA62DC22107AF0927072297A18CA1902DACA8DE247E2BC82CA7AD839B9CA5E0277A2DCC2344AAD8245E243D2AD6A3B625A328E0A71CAC27ABEB2CB4ACCB26E12BF9A553A8CCA646A6E32537AC89AB0C26ED2BC7AC5F2C92263428C194192A289A54A982108AA462275EADE589979F20AA64A6FCABB42D99A5161F19225A3041A84D2CE6AC9BAE6C26BB2B922B33AC272C26217F2CDB283228FEA436A899AAA92C862C222C492CA1A8C50B3D2A33A7982B45AC6AA525A882A271A4DBA888280D26D7A8C02EE4A267AF9DAC04AFA0A6D08AFF2A8B298F26BA9F4D99172CC52D19A8D829362ED5B14C299EAC492D02AF6D2F4CAAFD272A1FECA7AEA645A511A341AC41A99BAA322C61A9A62B8CA7
4B2D762C8A29CA28C22D36ACBEA89E2E96AE6AAC508CE42E52205EACE1A86BA8E0294DACFD2238A9B3A926AD51A37FAD51AC7D287C2CC32D95A70A22622613AE75248FA76F2B27AB53AEEFA4D523FBA64B2BB9A91F2795A427AE3CA61F2D61AEF219B5AD5FA3299F23AC5A2B6E2CD5245F2E35238A2F5C2CE2AFE22BEE28332D08AC282826AA3B2A8124D2AA3BABFF2C40ACC2AB9F2859A4C7AC962C28A8B72E18A45825C02C1C2B23AC84ACDFA7452361282199C4A7F12EA41C352E6C93D6AF872A8A25D4A6A928F6283A23FDA861AB902837285D2F22219FAC222CFCAE44A7701D07ADADAD58ADF5AD05AC87AE13A266A34AA876ACEDA5E3A5122AB12286A859AC1A2CD3A83D2A372400AA11A250AEDDACF02936AABE28522DC1AA032CF7A9752E15A43829F2ABD31B5429EFA8E2ADB02349AC00288A9BE4A809AC24240A2BE32C3AAA6525BBAC20A8A82CC9AFDAAB0529A1A8BA2721A834A978295DA9212C6AAB9728522DEFA674A9152D04AA2428D0AD0F2F01286317DE2DC3188F26F61DC32B9CA4EDA9B8AF492D0B2AC925FAA63B2DAF28921C56AEC6A3772A64A40BA4552CD022D62BFFADF92BB42D9F244D12822A042BF21A34A4F4AB69AC2FACCF919B2B66A9EEAB4BAFABA0AC258D271CA618282DA8F5AC8DAA132C6E2D4DA44EA9C3A900AA222DAA32EA2A332552272528EE28E6AF45A929B1C02618A8262A1431EF2355A1EC2BEE30E90D779FA721362F472D9D1DC52BB22D6BA66DACE5A9969F38AD1DA2D9A1792CD42CDC16842AA52C722C6EACA9A964316E0CC818DC2ED8A3462A6FACEB2A21A9C1298CA5542B081DFF98DCAE6D2C5B2CE7A8452C43A0342FD2AC44A52D2C34AD1F2B092DDBA7462B73AB2BA5F829E930CB29F228D8ACC9AD9CAD182ECDA7ABABCA9462AA332CCA291E2CB2A48CA8FCAC079C132CBDA86D26161639A95EA4B6ABC4253F2105A874A018A1AB25A987A1ADA2263E1E4CA9DF28D6283B2BC12DE32CAB25C0AA34AE1C2174917CAC38A6F229842C872A37A69716E82CDEA1D5A93C28D2A60DA51A289425C2ACA52B342CB09C24A8EC261B247DAD302C9F210DA587ACC21FA22B14AB87AC02AC1EAA4AA8DE253CA9452BCB28C3AB7721982AB8AA55AB2024DCAC6520F3AC5015399D05AE092B20A48229E7A8D11E9999002B392CBBAC12A12F2C13A5092DA1A000AC0C2B45A3F79C02AD371722297E25F9287CA997236D217E2CFB28731C58A8BB2AD02719ACD8A90820819FD2A8099FD5A3E6291CA955AA141D6CAE0D20AD28672BFE2AFDADB3A5A2A8EF2C72AAB2A3C9ACB7A70C9E8725C0A874AA73A8252EAC278D299529C49F9FA4A6288125CC2CF58A372DCCA31C2D4BA63025CBA8E595B7A23B2DDEABDD2C5EA91F2A552AB5A76D1E729EBBACBF30579B2B2AEF2D1EA0D9AD7D1350299519F9AA3C23FAAA891D10A004A930AC4DA6C429D6A06916B4ABCBABE62597A83AAEC8292B22722D6E2CC8AC30ADE3A316AA5EAA2524E89E5B2D8C2660A802AC5DAD9BA7049F07ADA92481A706ADB12BA22E1DADE72766AAAB2EBFADBE9F5DADB9AF4723A6ACECAB8BA64A2CD52767268F2988AA18AC7A9F7C9F46AC57A9D7278AA4A2200F245A2BE52B42ACEFA8C024C72426B0FC2127AC412A0FAB9E2B79A98C25D520D7A44B14E6ACDAABC9A8EBA68830C7A9B12867248E29642C14A2982A96A9572974ACCBAA04259CAE14AA4E2C74292A9FD01E09A0872C70A893ADB3AD8F2C76A4092905A57C29F11D4E287725132AFDAA492800AF272135AC47A961AF1AAAB8A6382A3CA8AAACC3A97EA5052CB9ADDA14FBA9DD0F23AE18A9D0A1DEACB62B2A2837A8F0251B2280AB722C622C3FAB05ABEF1F9D2132A256AB222D62AC31A8612A4A22E4ABA4AC69A8B6ACDDA64AAB952CB39C43AC642AB92C19A00AAD3C9B35AC4BADE5284DAC0C9073AA45AB8315DF2B9224AA25C099B1298A21B62084AD4A2CFD1300A09DACC2A664AC47A990256E28402ADE2AEEA12A2B5B29E71EB1A7E49DD82320ACDAA602AACDACC7AB452A5A276DA9E9A9BFABBBA7AEAC63278F2CE226DA916DACAC233D2CFC2B41A82AAC68AE18AF0FAA8BAC4B2B10AE7828FFAC54AD0FA4DFAA0AACF5260BA5A4AD7EAD9E2824A8382CA9AA8325FAA6DFA8542C67A703292DAE0AAB4C2678A80BA8CB2C369EC32D97AD0613E825BE230428A41D0EAD232CABA3F3A929ACE5A869263029F629BA2CDCAC3A2CE62D49290CA210A855A6B1ADC62CF52B0F2B96AC95A6B6A057A1E8AAE72957AC0227F32231AAA3A8EBAD77AD75ADD92C96A76E1130A68328FD9FACA0549B172BCB1B85AA72220A1B99AB9BA8EC272EA733AD812C39A6E8A0EFA6902EF02EC1AA1C26B89FD9AC2AAC6DACF12CE1ABA2ACF9A6962690ACB1A738A649289924D5A8C62A3C2E612886AC392BC8A97C20B3A83628CA2BA4AB59A8E8AC092882AF26261AA6C5AA772CE8A848AD1E1CECAD682774AD1D9E0CA70D1657A4091F142F7025B49A0EAA5F2E6495E02C372CAB26E12579A0DEA19DACEE2850ADD72C0E1A0BA115AE61947230E421D6A603A9C52CC3ACEC9C7DA4792C4CACFA269B1E08AE3DA0E62550A124A91A29E12C5C2CD42C0EA79CA7AF2CD29C32AC6DA4AFAD0AAD902871ADD92A1D2BDF1C2E2A79AE4628A7AA392B2A299B9E7E1B0DAB1623C4AAC4AA072815A46C2208284FAD46AE07256DAA7FACFAAB37AA44A7B1281919CDAB14988BA80D2EA2AD48A890A4E2A8332E76AA7D2C14AC19A92FA93B2C42AE802338A116A80B2D4084192885266920C52D33AD8F2D552C291DB6AC372AE82034A8DD25BAAD6B2BD39CC9285F2D0EAE9EAD3E21D9A5D3A0542CFC2B92A0AE2C56A42C2A25A9F9A82C24D3A4F4A04AADCA23
53A405276DA8FAA8C4997D24FE25FD9DD1A63DA00FACC0AB802C582CF72503A965AC392D4D27E71D372BF30F2C2C6B14969C04B0A1AB24293FA84F2EAC268D224AA9BCAD2C2C382B12AA8EAC9EA5BC24F7ADBDAD6724BC2E7E2B9E257DA9959C6FA2D8288DA9D82D01ACCBA97F2B719F08234E2B4823DA26FC2D25AE6FACFB273E288FA5CDA853AA5A28162EE82B551F95A77BAB13A87F2EA4A9EF2FE4ABFFA92A216F24B599159C1C24082A05AC81260DAD1F2D3F2C07204224CD9ADB98422CE3AAB4A47F230DAA8E249328F62B072C3AA926A964AB40AD98A095A4702AB128D9ABCC2500156CA28A27F82617A4D1297E27ADAC9DA94F24962ACCA98625632C5B2BBEA18D28BE21A9A314AC3A2DA12759AD272EBE2D822C742C40AC0DA4E52C6BADD224E42B9F29352F8DA86D28022AB32F00AA952D0E3065ABC92B402B5BABF7AD23AA1BA028A4E625FBAC9AACEF28C7A5EF29749C5898842728280E297E275BADDAA61CA7A825F22A2728CC2384AE662D87ABCE25F6284DA0122B38253B9DF9A84928222C1127062B1327C9AC6EAC2FAC202B52AB01A5702A95A6940BF12A63243320F3AB5EA82B2D7A1EC620312C7C2C822C24A4119D512B8125BDA8692943246DABF416F528422C8F28732A95ACE42D0FACF32405A4C722242C9C2087AB4CA3DEA9902BB82D1EA875953CA778201FA892A50E9932A4BE2DD098041C1F2B9728C0A40DAB5F24BDA1A827742A7A2CBBAAAA2D8325A92C6D2B0FAD6F2748A8D1259DA5B99FA127AB2C5DAB70252A2DFC2E2829E6A9ED282B252226D1A917A82EADF0A4EF2866ACEA27F3A90BADEB274C2F062B032C94281E2BC8A59920C32C90265FABB128272BB9A7B92A3E1F773079AAB3AB24A9A63133A9C3A6972C472B5A2934A90DAD47A4DBAC28A5EC2B43AAC02D74240CA7A2300B2C36246A2938AB0FA79DA6A32A7B2C2FA6EE26009006A8B699FDAD272C4A2E75AD50A7572D322E97A663AB3629A89997A568A5E7AA1A9EF629B62E1330F92E1629C0ACC4ACAEAE25A981292AAA17AC512BE9A9ABA62AB047A95329ED2B27A9A42D091F85AC0EAA6FADD4286B946BAD9CA8AC2D022ACD23D3ABF725872C2A923992ED2E13292E2A3E280CAD27A844AD9F2A89AB122D81A8C2AC32ACBC2C7C942BAA04A6EDA4042930ACD6253F2C732420267B9D18A541AD86A471A89B273DB108215B2051ADC22AAFA947A9B3ADE4ACFAA073287FAB42296120F219CE283AA7ED208AA961AAFD2D300E42AB7CACADAA37186629CCA7672C632DFEA77DAA7529B7A08E2836ACD82B802A2A25B6AC61A52CA0A92B1D27572C8DA79329DE2910269D2BCFA96824CD9D2E2476A9CA2C532B3E28762B1323AEA6F82A719EEAAC08AF269842A6AA1D20AC55A517ABD92CE2AB44AB82A383ACB12A922C7B29AC24FC2CE3ABA7A2172C42A9FC242D1CFC29EF254DA0AE29DAAD502685ACF7A5D21FEAADED2B08227EA4742B6FABA927D62C62A95525C6A1C029452C172517AA5C24E926172622A6FC1D422CAC17D894E5A46B2BB229502E20ADB4A91B2ABD28B0AD832DAA2B9DA561A9F62400A7B82A0C283AA67026DEA1C0A493ADBF9994A9101D9F23DC2462A468A6F7AB0F1A6C2C0B2277A56627B829882801AA5E2A4EAB812902A8122ABB2B8E2699AC27AC9B254FAB26ADDEA4A89FC5282CAC9B250D26B6ABA6A4ACABA3A97721B52A842DE3AC28134E27D42B9F294E25212AF2A5972D3F2BBFA534A2622154A0B72CCD2AAF280D2C822A952D0EAAD1280A294CA85C27182958AA8BA481A98DA673A522ACBDAA5DAC2AA74D2E1691342A462052A8CAABFAA613ABD8A88E2C63294C1CDC26AFA8F8A9C1221E2965A8B195192F94A5F324922A7C2A45A7AD2C0A28BD2C76AE7AA8B4A5B32C1B292E2323A6FC2D86299CA553A665A506A3102E9228D2AB9E2B73AD4EACE0A903AC13A9C22B472872A588A907246DA9752139A1F72A14A916AF9D1CF6AB09AB33AEEC2D66A89B2C7C1D112973273E2EC8AB0A291FA96C1B77AE9923B32B49AC0BB1E42E012CBE2C822CE9A5BE1E63284729321AC5A2B39DAEAC82A52521482B0BA0A62CAD2A69289B2CC627242D442DB32A842DFC2AFA2126A9E7ACDBAA09A992A9FA29652CEC27DB1231ACA32DA79828A1A6274B2BA92C40A99D2CA7ABF12887253027C4A87A2420AC52281BAD46AEDAA69FA537AB681DE898A09DAAA93BAD71A88E1C782EB418FCAC91ACE924372666AB012B6C2ACCAB55AA11AA55296A2A51A986A5C227C5242B267CA619A9C8A2AF26A1ACC7A1B2A75B28C998BCAC4DA31DAA5729FD2CAE2DFBA9AB29102AB628A5A9AEA900AC37A618A60CA9E11FA42A491C32A58421192C030A0BACDC2C0AAD7724ADAA642298224B288B2622A8DE2A26AFC0A991A575A91C25602B27AADC2662A27F203329322A432A2E289928B0147FA2CCADAD28E02CC5A8F8ABACA0B7A4792B10229B2ACB968C2ABAA5E124FA24442C690F52AE99A50BACAB2BC4A3F7A92EA9592C01A9962A81283D9A2E24A0A6E52CF99A6C296BABD3A98B2D1D296B24B22AF42CF2ABA52BD92B0F1F7226D625DEAB60A23AA8B024B0200C25BB2409A123204DA514A48D1D722A0E295BAE71AB772EC321381F1B2AA4ABBE231DAB46AAB1220A2933AB992EF1A72B2C402AFD2A732E372A5321CFA8AAA44C2CDEAA1EAED4A82A26A7AC8B2DF1AC2E196822621C5B2D41A1BEA9EA193F2DCB2DD9A948AC3D2941ACE5AC8D29FD22E8254F27D3A4EC286BA651ACFA2E9129D3AB8729B42C15AC0B2A40AAB42C342A7AA7F3A5D2ACAF2DCFA5CBAAAF2E412D6EAA17248DA2362CE929E1AC9E2C2BA160291B2721AD822BEDAC171F0A2EAA2220AD4720F1A90A2D941F49272B25
3F21EBA8D4AD4B285B385233B4348633D7334C34DD32993416344834B83353324A303A35013463346EAADEA0EB2BC12BAB2CE5A4C8244B17C52AC1A8BE2C42A49729DD2B9AAD4022FC250129E62CCE22AFA6DDA97B2B5D217620DDADF32AE52A91AABD210D2BC1A2931570AADB2C0E2DF0245E24862B07ACBCA9B8AA3BA98129D729F1277CADBCAFCB1DBA9BD5A408ADB32CBE25112B242A0DACB5AA63194FAB7E2EEDACFBA5B0AC0DA1BE2C1EA935A2851D502D01A49CAEEE2DBE91DDA56B1F912A9C2A0929402E732C91A85DA9D1272FAC53A6E72A8D2A8C2C9CA008A8752A7528742DF3A97EAB362D462C4128CD28B525069C8EA64324E0ACEBAC24AC3E20972A07AC54A158AC81286A2A10A73C2BC4A0A1A9B9A3A3A4EB1DE0A4C6A5B92864A5C1A91F221AA60C2CA8A2891C96AB89A8D7AD3B1D272B3F231DA972ADBAAB9D2A9729A62D20AA149F1D289B255CA214289A2A67A9C02C7428FFAC45AA6B2B25318EA890A0C1A7AFA80FA13D283D2C682BD52C1DA66C9E9C2AE0296E2739AC8929FE28B4A559A9AEAD392CF3A9612AAAAC212B10A5552C882751A98CAB6D2AB6AD5FAC2AB04394832680A7B9A8C6A919ADBE2744282D2D8E29C7A82E2B92AC582668A9AC2FF99D0FAA92283722C42C78AB492C40AA6DAC5529FF9A0021832AA0A86D2E5A2A4CAE2AAC709CC02911A6C0AC662CC9A90F25722BB7A4072434AA262963A4E1A95AAA902AE72DF3A0E02C05AC0D2209A7332C05A8DC2C0CAA18A7C32C48AB2B2C7DA04D954020BD24F7A1F628EDA8E224A79FC42394A3FEA8B522FB2B07294A26E12500A4A4A9C0AA732D88ABD2AA712C172C0A2D2DA47429DFAC7DA542AC3CACE3ACBB2DCB9C3A281E2A6F2B432C442CC62C0E2F5FACEE1C2115D22C27170C2916AB282CA3AA90A5B6AA812BB9A89A298DAB76A9E8A409AA452C8E2DAAA863AEAA2E6AAA12AC3BAB5F28702B6BA071A54C28BF27BD255424C5A65126262D58AB3BAE142D1E29052791AA51200FABDA2D1DAC5C2C7E242F29BA28579FB82BBF2096A58A29F0A3E7269D259992AA2C931EE2A9BEAE3E2E3F2D8CADFF2754A2BC20862D142857A7232C742A0A9C1E2C6AAC1D31BFAD3D2E60AB022B648CDD279BAC2DAD65A1B32C28AEE92C3EA8AEACF8A97930222C4AA2EDACA22CFC96652969AA1EA3E820FE92EDABBE0C54ACCE2AB62488A376ABC12E4EAAE82D7DAC7A274EA3EBA0A523B0A8592AE82D61A0E494E2A7A518EFA25EA9A0AC062457AC112C9424BC9E97A82EA38B957325C2ACD2A92EAAD49FD52A82A61A2C6DAD01257E175EA93EB012A9732BDFA60D20F22CB1281F246E2CB32CE52D88A79B2CBEA9F22F44322821A8246C2DA1AA62AC842D4028CF2DD42A4622692BBD2C2D2AD4A9848F0A28BA962DABE02CD29C8B2655A911AE951F5CAB1BA69BABC92CD828B8AA0B2A522A5E9E0625C6A88CA713AB402987280A2E1EACCFA0BA2570A7F1266D1F3B2ADE2CFBA707A77E2C7DA8DE2AB3AD50A64F9A39A59329CE2255A81F20E4A00BA519280E9D352290A7FD24752C5626ABA95B2B7628702B772AD52901AD1D20B3A64DACA7A5632A58AC7B286522EAA7249C2EAD94A16CACA8A57BA58DAEB42FAA21702F3CAECE23742AE3A99D2C5C228D28C5291EA4D4AD1228C1A561AD26ACB0AF2D281128B2ACDCA9B028ED94CFAAFCAC1CAB402A77AA66277EABDFAC5CACAC27562C292B53A843ACCE2A1A29091A5326B1A9F51D692C662B672920AB5CACAE2C1DA86E2746AE9F2E4123FCA1D12C8E1A60A9749F272228A278AC7A28422DE9AD05A4502CD028C229F428B9A55EA9132DBD2141A2C028AD26222BFBAB432997A84FA8012A9AA9F9AD31285695272DB4185FAD8B2B80ABE5A09BABCD15262DD99D692E0F282CAC68A896AC04AE0C2CAF2725A34E2DAA29642C802AF72BE02AEDA6B5A864A6DA26812E3EA7F4AC242CC4AC34277A2A30ADC71DF72C3A2B5726232A1D2739A8982591A105A59C8D5725F6A3DA827F27B42C63212523D62C09A74E2CC1ACDCA46821C5A6BC2C00AD7EA00F9D908E49A8CE282E2CDEA50C28CFA41A1C4C2A4129132D9928182A2D2904296FA5162AAD299E1DAA2D57A8A82889280A96642D3FA78CA63F2B072F152948AC362C68ADE4AC40A9359E722D06ADD8A0A0A994AEB02D1BAC24A0B38FD1A91F257BA28128672CD927052E052BE422CD22E229A7AA852705AB4A2BC2ACAAA022228C2B9D2866AD0123862C4EADA9AC47251F2509AE9327252E412CC8A869AC59A3CDA7DB2C84A7BDADE42D930D67AAEF2419AC2AA8DCA77FA3472B162924A20B29801ED7A1582A4DAB6BAA7498F02B31A35F20C928EAA869AA8128AE2615AB50A7572D8E9C652926A63AA6CA2CED9DE7A6E3229EA95C2B1128F424AB29672873A4222C46297A2861AC07AB4FADAE28DAAB31A479AD9AAB7DA9CEA21BAC042D63A7AD28FEA111A4112A0326D6282EAB930DB3A95EA6B51F321D892474AC0A28722F312CCE237FAB962A1F2DFDAD5D25732C682C6AAC14ACA9AC1FAB2EAEB02EE8AD2E286396F5AF642435AAB29A022DBD2C0EAB01ADFC2BB32A962841A8CC2AB325552E92AC67A8B12C3C2A4DAD332571AAE3AD8CAAA4289E2BF8A93F2FF1A60B22A52232B0992E342C9DAC49AC229D9B20382C1A2CFB1DC02C712315AD422A7C21682B192ED4AA38ABDCA899ACA126F79DA024DB28E6A9712688A42DAC7D2716ADF12EE4ADC61D4F2D7D20BDA317AB8690B0AB1EAAB2AA0E157BA09030C021B89E5EAC05B032309221E8A890A6152DB2A6CBAC862AA026342AA1277B28D22127AD172D412DEE2C732C5620992B312D662BF42CD5A8D92FB0282F2C199833AEB5A03AA563ACE32C91248A2CBE2A5BAC
BBA4DD2D6C2DEFAAD096461E8C29569C0E2D231ED9AC7E240EA081AD3A2D48A8D528F3ACEBAD4C2984A64BA85B2533A636A096A90DA9792A46A555278789EFABACA4AC1C2D24D09830AAC327F59582A8A0AD112CFE2CDCA2712657A41F1BF22CE92D501BADACDF2C0E2A4FA2D42D641FCD283E2D351A71A4D4293CACF8A30FAA1AA9A228B1A14002F8AAE92D822B152CC6A4A1A7FC20D129EE265924392C4F2ABFAB4FAC7629B0A5BCA26FACB72938AD42242B1ECB1DA9A8582B1C1AC32AAC266F2CDC2CA12A8B2B4FA7699F14A09CA8982DB12E08A9052AAAA8B0136A26C21F8D28AD242A2E19A135A926AE8B2ED0A22418282D242B292B832BEE2CD5A8772610245CAE9322B7A957A946AEC41AFC2CAAAC762A641EC6268D2AC32873A61AADEF2981ACF72030248626502751211191222FB2A880A08D2AA5AC602A4D2D392DD79C232A882C0EAE4026392776AB4D2709AD442103AEABAC81A7E92B54ACB6AD7E267927122A472650A05D2D46A5052DBBA5FFA9B1AC56A5FD2BEB2405A98EAC102E7EAC1B26D9ADAF1FFC2B6F29A62CE8A553AA052DADA5B1A420A22DA701AAC92C08AACD25FE27C92702A82BAD99AB792471257F2954AA1D2CFC2286A0AEA881AB5C2AF22D092B94AC93AA43ACB027C22CA32C65A92324BB2D9CAC7B2CD72A76302DAEC5AC1EAE8BAD1D29BA28772B081EBC2B79ADAA235D1E3AA69327A2AAE92D3627BAAC202808A819234F2D90ACC9ACD32A37A9DD250A2CAF1D96AC7AA9E0ACB92FDEABBBAC8E2C69AC6BA44E2CAC933DAB151DEF299FA117A8F72DD92C7C2B671DC4A1731D732906AE901F71A8BBA77429FCAF6FAB202C4BAE822C02A829A719A903AD122C30A56798682C231EE02093AB0D2C7025C22C0BAB56280FA8A22AC1A53AAA352CC02CB621B928FDAC862AF0A8F72765A959AC342C6AA801ACDD28DBA56A28E0A72C263616852D9E28FAA8E9A8192CB31C47AB2329A72543A738978AAABA2D27AD8CAA359E5A29DF1F432AB11E8F263CAA821CDB1C3C2BA2ABF52AE8AC4328E82CAE29D98ECB2978AA3129352B8426622E8B29FC2D5DA4B4A8EDA1A6B046A92C27DD2847A14F2906A82EAD9CACC02607A94B99DBA6182C27AC252723AC1929362EEBA86D2AE42CE6A50F2B27A15E2B4F28DDAC7CA8182D602C079F56AA3521C52180152F22C9AB0EA52EA1D32BDA287BACD829042EF020F22AD9A343ACA42784A3A71BA7A846AC5A9EEB2B4CAC02AE7CAD9FAA7AA53EAE2AA3362CA8AE8B2F6E30E028EF27D7271823062D6A2CCA2B35A9F5AEC02D0EAC3F2D78AB0FA60EA00A2E472D88A636A432A5B0A86BAAD29E042C1EAB98249FAFC82CEBACD22B472B51AB722779292EAC459D9D2968AAE6287E2C452472ABFEA8BD2C21253AA773AC182E1DAEECA27A2834A7B1A4B5AC322C2E26F9281B2B0AA4FA1D9A2DF9A83826D32796AC812BEEAB272D1B2DD32AFE276BAE3B2B2AA738B0082E471EB62D0A2D72A6E4AC1D2C64A7132FA7296CA4EB28F914B7262DAC209DD32EF9A715ABF72782A263AD1B2DA8A886253A291B2D55A5A41489A623A8AE2A972571A3F01FCF92002AF4ABE0A3BFA818AC852BD01A53AA112A89A816290C2A85ABB399112F5EA414A39D2075A4E3AADAA8B9AD0626D7AC8026022D02265CA4E1ACBFADC429E2A0F1A4C02D262549ADC2ABAEADF42319AD942AE4A4432C1AA597A353A7F824272CE9A4E8A97629601F6AAC9C281F28372818A88AAA069A582ECDA9C128FBAA30A71428DEABA2ADBEADA11FA226482983AC042B2A21712EAFA873A8C6A955ACB1A5072460A6DA998CAD25AB701383285FAA15AC6DAE97A8FF2773AB6A2347ADB42C422BD72C5C2C44AD0FA38E2C1CA54B2D9828682C992A4C2D39285C2C04A53B2A70263DAD822C38A6E5ACBE2CCF28C42792ADD0A4B61C41A736296F2EFCA79C92BB2405228F1C36ADC0AC80AC3B2BC0218D2B4DACD4A8E22D332B762535AE972A7A25F8235CAC322B14A2ABADCD24F32898A9D72149A3EC2194A72CAD99AE822297A520A5542E6BAB481329AB1EAB58A9D226ADA95928479521A9792C72AAD830E8A1512808AB48AD47AD041B95A527AB9FA74729999C422C34295AAAEDAD36300C2925240F1F06AB3C28312B3F2CC32363A756A8C42B31ACBB2B55AB46AD1821882C54ADD2273D9EFB2A3FA17F2E80258DAC94AC6AA8CAAA57AC7D25C4A6289F8A2D5C28BAA97D2D2F2D8509C5AAB52DB2A1252A59AC972775AD272A9920E42B399C24A50226EA2C192D61A9DE2D6FA487A9F8ACBF2C5BABF12AEDA50E2DC5ABDBAC5E2D081E8A279725BB9F1F248B2D69AAC79892A7B92A1DA53D29B5AE941CBEA8752D75A48DA8D52194A621ACCE2283A632ACE42888AABD22B2A4AB98D9AC5F2C5B28761F53A56E278EA91E1B1BAC28AE6E2CF42933A90029191C222F75AD5D20652C35ACFF227CA9DA2901267F2CC12C372C8F1FEFA80810A6A8BD2A959C192DA3ABF0A7CEAA0925A0AB9F21BA2D25AAE12D86245CA66A26F029B4A8311D9326302C96281DACA8270E26F0A6DA2D8BA1D12726A0342BF82093A2DEA5D81E2EAB55AA662EF02999998E1DF9A7C92E0BACBBAB54A10A2B96A2F5A9E8A4D024412569AD152EE82408ACB9A4B5270528A9AC972CA82B732DE6A8DB249A2450A9EC1F05A9F92DA829C4284C98FEAA25ACC4A52BA274996B2629AD67AEB4AC1BA3D326BEAD0D2635AE6C208D269025AAA194A0399A5F2503ACFFAC71AAF22A8C14C4A93C1E4D2C6BAB6DA9B7AA90279C98362D1426052A00A6DB28772C14AB30262E2B889EA79BD2A62D2C3FA943ACCDAAF72AEC9EAC989CAAEFAA31AD6E29EBA51AAD99A61DA929AC5DAC24A90928F9218E2DA72C7A2C31275EA8
0A1C90AAA92CE4AD7F2CA8ACBA1E43AC12251D9837A50B1E932DCAABDE222E274E2E55AE6FA5FD28D42D5B2B1CA4962C03A40B23692EC2ACAC9EAA2CAC2CC8AA38A808A6FDAB64AD9CA57A2B002C28A8A9AB41AB642972A3F521D0AC672D1B2B76A7303099926DB0F52B36AC1C2C08A8DF2C1C2BB0ABCE2900AD662CFFA71FA01029FEAAC52CA8A8BE98BFAE54AA8827D82B712C7028372D9A253F2C152C9E2B001D5E280929AD2735AB3BAC5E2D062C0E27EF28422F512CE6A8A2AAA799CC2A27AB522991AEB12BD42421A82BA6CBA7B223E29F6729C5ABCEA2F0AC54225BA92425282F4F1763AD5DA01EA3D525EBA9AFA4E9A95CA16A1FCDA8CD22AB16562B859C122D6BAAB8275E2C73262E2D41A8292900998D2EA623122DEBAC1A218DA6A22AE32C35A8153090A9B2AA8E24C9960A2ACE288AAA500063269CA0BD9C1FA5F2296E1E482EB98FE4A8EC2ABC2B5FAD6DA8A8AB4AAE0E2CB49C2A9D082B12AC489FD4AE4AA96DA7B2931E19BEAC512141A7DBA93DA5C19C9E219DAA2C2C012D8E2C6B1A6C24CFA924A8C42C5A1F24284589892CB1242A188725B22A702BCAAB312F19A71C2A30216F2EACAC1DAAC3923C20719CADAD84AC56AA201E392B5A2CC71D46AAB92BC7AC4C9097AA14A0EE9E54AB12A9302C3AAAEBA5CEAACEACDE9E49A6E1A9EE2DBE2B47AC9B217A2D9422542D2A25AC9D24239D29C222D7290C21B12894275FA3BA9A0D950E277A2D8A27DB202B2D082D5F9E79AC3928AEAA7BADABAA53A8B0ADD9267F289EAB7DA4A7A8EC2C1C2BD419B92E8FA2E286B12A992C50AFAD295FAB5328FF367D3423364934313485330B33DC331C35E43373320135D6355C34E9314432312AA92A08ACDB2203AC16A01224092DBF2AC529782099ACB7A54D2C0B1B99A204AC749DC42963A2F82B692748A7EA244F273A261EA78F25172D69A127A8E229F7274F2A1E2E152E8E2BC12771245C9DE6ABCB24FC21632CB6A747198E2A5F2CDF2B2B28CEAB2CA8159F6C2BA0239FA41F2A7A2B3EA43CA3BFAB5EAC3C2DCCAA38A7E5A661A7EAA9468BABA9F0AE37ADB328862B62A45C2A3A2D5D2B862DB92706AC122D71A7D0A1CF205EA86E9F94AB9121C52C5CA4D1AAA0AB0FA4A4A4012D68AA932C33A8539B332D20A8292AB2A9002BE22A312DC1AC672C492C71A99BA9CA2B57ACB3AA222F2B2940AC2DA9452B4BA4129C1CACEE18C32CD728682B8D2C55A42729D924A22C1422B8AAFFAC7EADE5ACC5272AA2592B45A0D4A8642C2BAA04AC80A42F2C5D2E9115F524E729A9AC47AC30A94BA8022C592A792705AC3E2C2DAAE1AA30AAD62CD7ACD42EDD23EE2A85ABFA27A72D6CA8A72FF2A47C1D92A6E52DA799382DCE2A989BC31910AAA884262A1B2965A83CAC66A49CAB8D2C12AD3B27DE98B3A8BBACF0AABA2B3D205EACE3A897AB172C2E2D741E39251E2BED2C35293BAC51A8AFAC8C2C16A5382DCAAA96AC6327FA288429672C9714B1A9FEAC502C372AE026C8AC2A1C961B36ACDD2841A772259F2D249C50AA1FA553280CA8A22BCF28F82CB3A167305E2964AD1926F9A9E82922AD02268FAA42ACC11F752A1429F0A82926E1A7B8AABD27B2A4F6A8B427462DE22CC82CCD14A2221628C42CB229042551AC6DAEA72E17A8221ADEABED2BFF2BC89F21AC9A288B23B4203CA5839E95AC5FAADFA9192C3B2978A3C4288CAB4D2E5EA6CF9DDF21AB2CBEA2CF2C84AAC9A122ADAA25E92C09AF05AC4F246FAB8FAACA2CEE28BCA94E2C2F2DF4281E1717A1051E32A80D2D29A412ACA7AC6DADA99E97A365A07728832B222A242C82240D2D84A3C924A8A4A58C5E2C9DA88028972A731E2F270AA992A02F2B702CE1AA02B01C25D1A71221FA2B092BAC227C2B1CA4E629E72A94AC609BA326CD2AEFA89DA100297E2C8A2DE2ACAF2CC81D721C04AD332958A722AAC12CC0A69E276EAD8D28ECAAAEACC5262CAD6D2D3AA9FEA527AD02AC05270A2966AC75A51B2A342544ADD1A89729E3288F23CBABCC2A16AD48ABA6ACA12C38A954A5362C0B2B15AEE52141ABEBA7DA249D2C8D1B83A8582B442A36A88B258FA6AB2CDB1EFF214A2C922CE42AA226132E97AABB218EA81DAD09AF2227D42CE6A713ACAA23FB23C327F3A600A6E128E8A9BD99152A5CA1D5ACC8A60BA3592B6625A3ACC626AAA38B2762A1F72973ADBAAA998915AD6C30E7295F25252D79ABC4AB0F9C95ACA0ADDC2E0E2E71282DA0DA278F2869AA969A1C284EA567ACBEACEFAB45AC771B86A8002A96A6BBA9382F3BA57425422810AB662268A45CABDB2135A89A9F71298C28672D56AED5AC4A9C1F2C98A3BCA7242E431C30A278A6FBA97CAA172E7025A22C3EA3D1A54D2374AD9FAA8DA7292B9F2D512D372C08200A247CA9979B06A9862D592BECAE272CC8A90EAAAC29D98FA3234EA8E22558A5A89E12A6562C43A80F25792A90AAA0AACA26091F19271F2CEB2D11288427D1274726411759AAA4246A9F442D6A2CF0A395A51AAC8B24ED18EB20A427B7A28AA9081810240D2BEEAB1E2D4E2D59A8A1AB6F29E1ADADACB3A8A12BF82E1FAD2E2C642E541E28A17723BCAD22ACDCA38FAB112D4726412A282D69A83799F5ADB8A367A5DFA40BACF2A33B240FA8F6274CA887A799AAB32B8EA498AC942F8EA2251DE82EB629462AE5AA0B245F2859291AAC41A086A9F92C5F2C7B9C3A2719A296A76B1E65AD1C2C8DAACFA1AF29D0A501ADD9A989A9A2AB70A8B5285C2816A55F29BD2AA0AB95A9D029761A4AA95BA95FAA222B432C7122DAA89222322EE5A822916228E42B692A4BAD6C2EEAA9142C40ACF1A04224E020F82B8C9EEA24D1AF7A28E1AB50AAB8A77DAF28AD6E2E159ED41D07A4582C8921A129C827CBA39EA48DA9312D
1AAD20ADF49E5F23D4A63DAB5EA9CA9A66A9942447AC951D07AC06B0222B10A0092CEF9CB1998EA0D92A0918CE2639A5A7A95A9D7027F8A0A425562D87A33EA9B42513A64BACF2A700255E186B2C59AD5EA5DBA99B2CB829C02D623000B1BAABACABF0A59B207AAA17AD5F2C4A285CADF524ACA0A8A48E174F28E42E4DA29FAAB1AC852CDE285EA598ACA6A954AA24ABCE28C2201B2C0FA603A28B30E0AC4FACDD984F238824F7263AA19229829C879D6CA50D2BD89CE6A97AA84F2DBEA9CA199F25C5AAE61D46211CA564ACC51D2F2C5C26492A3B2CE82DE92BAE30D6A1E3A8F0A657A6D52BA42D8CAA9BA8A0AC18AAB6270AACBAA9C7A8792DC99FE026072548A865A9F51C322C8D1C8BAB9F2A8AA2FAAD17A8E5AC3324F42E452B70A8B227809D3112349601A62712592C77276F2B10AE61A8B4291D2962A0552E3822E6210C29F0246FAEAF2C022BE31B672628A96BA7EAA64BA9D421AD2EEFAD322AF1AB0B2DD32CAE2B262C3F2C642EBE2A3AA3749EA02A002D80A087A5672C81A9EEAF612E082B9325AB2CC922B5ABFD256A2757AA99A94FA42B2DC7ADB6247FAD5EAC81A64793BD285A9DC78E3F1E36A7DEA41728CC288DA3DEA99C2F1028B2AC909F1D2C7F2CC621B32DEDA4C22AD1A9FBA8E2A8E6AA1C2872AA6D27EA2F102CFAA5C9AB2BA9F6A5F3261A2A2CA406AB231F502009AE29ACA99CE19F1BAB0A252DABA2AC17A9012DA6262D2C502B06AC7AA420AD092A0AAA1125DC2D562286AC2C28882D0EAC94AA0B275818292D1E2AED9F231F652966A37D2CD2293B2FBEABB72E6FA81A2C2D2C88ADE629EE21DD2A77A862284CAE7EA58B2888A91DAF94A3AE280EA54EAB7929D225CBA65D2CA1AD4F1CC5AA9CA8891BD0A0B625812ABFAF5226FF2D6BA4CC2A412BD0ACA0A84B9FFB20A42587AD3A2DF52399ACFAA3A4ACC4256C9F902EA52D42282EA904AE1DAD7724972D2EA769A529AB0FABB522AAAFAAA00FA4DCAC02A74F2DA52BCA9F3FA112AC5DA89922EA28FC9C0B2151A830AEEDAC2628E7A7F6AA4F2C8A28AF2924AC02A862187CAD4E2BA5A75C2E82AA632CF4A0E923B8151AAD1125D62C2B2DD728EFAC68ABD3A74B1F7FA97CA8B42300294E2E33177D2C25A57E2A9129ECA8E82697A5742CB128E9A3E42C6B9C2CAF79AF6A256A25CEACC62996AAFE2AA0A8E12A7BADC6AA3129352894AC9CAF411E3DAEBBAC62AC98A136282508949E6D2820ACAF1FECA523A89527F22CDDA749B0CEADCE2BC3A40EA81EAACEA756A5B4AB3AACA1AB5E2BC02B9FAA0E2B41A548AB8E2F58AAD524F624D2A63C2AE01697246A2AF028E72547A7192414A8C32E542DAD2FEE2D4FAAAF18331F5FADCF2AF3242D229EACFCAC4FAB0622622E35AF771622314CA2C228BAA08D2C9E279C2788A85FA8EB1BFF2A31255DACB029DF2AE6AE2F1DDEAD08A49499332A7F2A1BAD32A6282BB2A2472B75A7B1AAB9A6172A99AC14A9A531001F5E2BFFA8E6A833248227B9299F2ABE26EBACB4AD44A63CA1AFA4E82E252E622B54A6222C4DAA4A2D00AA59AB7FA4FEA3272DC3AC642C999364B088B03A2569A93CACFD2D9F29B49D0F28ABA0ADAC9BAA8AA805A89FA8A02A3CA7D6250D2F9CAC0A2C5EACCA9BB92BCFABFEAB6CA06A28FB2B2FA5881E1EAD23A8FD3173ADA3A853AA14ADEC25462A83A544A9DFA825ACF9ACBE1A37A93DACF42FEBAC3DA8DCA4402518A6C72BD6A7822936293DA5192CA1291B2C89AC4321CAA9482AB526C7A0472D82A63E28022468AB2429862C3C9D962D7A2C5527E5ADC8AC572993AB2A296FA7BAAB92246D284B2A9D2910AB51AE1C22252B33AC74ACA62DE3A4062F3F2E69A59DA4FA29301F3DACA929A1A4482F12AC04A80BA9562CA932709DFEA79EA5352B772E962809261CA58EAB9CABED255FAC50254AADD198DE2C262CC09E4329C9AE44ACC0A782277C228428862945B022A57728412B5CAEFB2CD02C71A52CAAD7A964ACA7A97724D4917BA31B2C7124D5A75829F69E1C2B532D7C2938A8A82448AF20A9DB24752B072C3F9C532DD02D39A7699469A0072A98A28CAC6429D5A5E6ACCFA8942AB486962CA426852CEF2C752C5A2127A98830882B22A01AB0B22B632CD524DA27121C77AC292B5C24C02CD5A639A03A2D87AB0CA409A8D9A4C028EC2D372756272817B8254BA22420B4AC8CA92AB0D8A5DE1D4526B82F2B2802A496A390239DAC13A526A991A8D7A25225BDAD3DA919A5A62F96ACEBAE85A9FC00BA2C982C82205527892C07A5EBAB40A038AC15ACC9A9BCAF87B26CB0392CE32DE92D93A558A31C2D52ADE6AB8F239BA6122CD02D81AB26B1DD2DBF2302ADBE29E0AB9A1963A908A90FAC101D7F28F2A614A8BFAA3D24462BDB2058287BAA6C22D82FBF23632297291CA92A2AB9280F21412CCF28FEA436ADB4B0642A3E296F2C142CC11DAA28262513AEEA251C2D682A2924D625B323FFA2512D782EC42CAA2ABCAC4CA931ABF0AC9C29E8A8F4A5162C6EAC6F2C46ACAFA7C11D1B2BC32F1723AA9B6429992790AA012A2724B2ACBD26082B2711072F9F2CF12FC3A8C72F93AE93AC7C9E712C10AA2693E028C72AE222EB2A402C52AA63AB8E2E07A17A287FA811AE43AC6DA83B21A724362C53A92C25EE2C292C1C2DC6324E2C7F249932C124832B8B2839ADD424862C4625BE25E7ABE828D9245615402F1FAD06B1312D34A86C1A5D215CAD112E08ADEF29502D5DA1D4A29EAC62AC45B030A99BAACD2ABDAD51A5B22A922A172736A1742C9B263B2A8AAAAD297BA88AA97B20679F402B54298F1B202177A2C10F622C261B121F481B9EADEDA828A961B15AB126AC362FD82F8127292FB5ADE5A699A771A41B2E8B26672C90A8E8296FAD12AF2495EDA5
F22E2AA8BB2C1225C12CB82A4A2B7291D72A8029A728E72129A4202E9BA73214A9AB7CACDAA61BAD5CACAFA11B211F26E927EC29902A432DC9A6B526172C102D6F19DAA5452EB9A9D62B2EA7CC27F7A84112422BBFA3DCAEE71C979E3FAA60A7A32C08269D28A1A5DDA32F2DA1A5C1A5A9225EAC742CD6282DA5CDA7C020F02D99ABC62792A4F62931223525AA24032C54287F2B0AAC4EAC7AACD7275D2A032F8EA99A28472E18291D291EAE6421042CD627392D0EADDC24292934B1B02D832784250A9CA3A3CA27A8A41AADC8ABF929B6A89328EC284B2B112CCEA950ACE6ACACAA522AA5A67F2423AA9FACC2A4A89DFC2B32A6B4A7762CFCAE40AECC2B872A56A80DA8312BFF2FD227ABAC652960267CA18DACF8A9B8A88A28691F22ACB5AC4AAC340F992C962F083069AE6028292B4DA73DA9A3A081ABDAA7FDA314AD29AB73ABA020572D83A781294B20AE2D54A003A7DE2B2E26712B8BAE1DAAAD248328352CB9A9352A50AB99A4919B6CA3372D5EAA532C97259D29CEABCEA851AFEE2A6AAB4C2A61AC3D2BB12C0427A0AC14AB282BB4A7C3A9182A8FAE252CACAD2C20C6ABDE2B69ACB0A3FFAF4AA27D2C022817AC45AC2A2E8E29942ABD2DC7AADB2A91AEA72B3B9F9E2D9DAD0B2AE4A1F12C57A4E6A85E2C3F2B4C28DC27C3AB50A469ADE12A482571284B2FEEA910A87A21532D1AAD621823287A262CAC99AC8C2CA024DFA3302A1EA6451CFAA8B9A5042A67ACB6AC0F2C242A4F2BB6AE82A4DFA0ABA8432E8C2D252E03A802A6FF26D52C21296AA686A05BACAFAF6AA4ADAAC429D2295C26FCA9CE2D10230621B62C45A17D25C024B02CFCA8B12618B00FB25DAC2428DAA0F4986420B0A91630E9A9FB2669A56C2D142DEE9D62AFABAEED21C329882E3F29F8A842ACE7A810B005A76B2DF32C6A2C6C266823FA24AAAA69A5B0AC8F2201AA43AA74ACDAAFA1A9DFAD4DACFAAE9A2AC528BE2C37A7B9A9BAA63CA8352A6798F32453A306288CAC7D011F2DC3AD19A97B2681A16625DB298F1E71AA452120A8692CF6169AA9C8A791AA429EFC2D722CB32AF32BBB2B3AACF22A9AA81D2EA12654AD892952AA25A6152C9524E9AAD62CBA8C9AAC79300DAFB12CD52B812491AEA928F728A4A646AD3AABA0ACD415FF1E28AC672A462CE3295BA7992C3B2DA928DA293D25C1A181AB1D29D5AC3D2870AEFB2C64AC5630E7A54A2C9CA9292E6B2643AC102BBB1534A8B12C2BA40BACED9F24A657AC1D2FBC2B19A9D82BF42BF9A5132CF029D1A00A2A1D27E2AC392809A752AC0029002D832E4929032A6026C62DF429752AF528432B782A5C2DFA27EE2B1B2CD7ACB829432B9EAEE7A6F22DFC2C8429C2248F2D2EA8BEA40F2CB2AD5F2205ADFEAB4CA579A43D203C2AF01DDEAB222C102EB52C17299C26062C3921A12B932C5D9CCAAC77B035A807A1569D28121FAA4194D9A8252888A8D594932A12285526C12579261EAB049ED728242E342D4F9C6328EC2923266FAC38A8B7228F2B28AB029C55A72BAC742A2D2C63AC17299F2A8424B929242012AD97AC692B5726DB2CB5A598AD43AAE0A087AE3921CF2A45A9982448ADD8A7E5ACD3229029FB1EE6283BA9CF27BFAD99247C2CCB2898A8FE26DCA999334C3474313436C133FB324F35513424341833253472365333EB34C735B83487290F2D3C9F7D2C321EFD2A1DAD0F2CF8A649A8ACAA1929A62C1329932856A933A528123EAA7B295A28CDA7C9A9B02A8CA88221B9A4E02ABAAD03A4BD2AF92A2C2ACB2B192CB92720268DAC412A12ADBEAE971C099EAEB0A0A615A838AD6E94E42BF92C6E25E12CFBACB42B8C18B9AE25215CAAED2C64AFC3A9DFAC8328A91D099AEE28B12B00247DA2CF1AC022BE2A1CA9A021BF2B973010A61CA1D3AC822C452889AC9E236A2957A57EAA1F1540AB3EB1DA9D77983DAD0398EDA050A8A22A862C4C2D18A8C42B6C27BF255A1A95A1B6B095A4712A8BAF1A2CC7A426A0FD27232B98ACB28C8CAA73A6252AD2AC382D442A37ABD2211C2ABA1F8D2A89ACC92ED429A1AD92A3362DE3AC6DA4D4A8B027A42839A9D3A88424CB2CFE2A92A5722D472B612048AD2EA2C72C712B32A92EABA6301625DA25302C551D432857ABFCAC68AAF7A656AA78A96EA9172AF2AA23AAC9AB2620F526DA10DBAAE2814BA63AA6122C4A2C0FA8792B842B242C33A7532DB0AE0731992C4A27861D5FACCB2967254627BB26F0ACD323292CFE2C9CAA5FA785AC72AD212C1AAC9B279E277B9022288B24472B8C2B942898A770AB9BAC12A7232805A12C2B8B297C2C39A81B2C70A5542C7B2BF1A118AC429F092D312CDE202DA7362B2F1F0A29202AF52CF92CFFA7FE26542DD5A6F82471A397A67FAB4FA6EF29DD2A23AF46A96528D9A693282F9C27AD6125B92D082D982C14244B2A1C9EF99D17A86E2C692E7F2ADA1946244EACA62833AB96226929F228272BB42B43A6FD0CABADD2AADE25992CD0A97D2C052D3D2D83AC52263B95262C0FAC892C8EAB192C70AB13A70023CC22DC2D3EA85D1F9029229FFF9079A6842C0393C3ACD61CE3260C2C732C26262423AC2776AB7D9F8EA57FA8401F92ACFE29BFA1EBA92DA9C32C55A801A1863173A436AC6DA42AA9562A722DADA88421C82C0EAD43A27F25441511B0ADAE12261E26212C872892274221F6AA2EAA2E2DC72DD82C2AA9392CA9A88B2951309022CDACE42EBAA97E2A0DAD7D1C2BA92F2CDC27622637AA402AB717599C83AB672600A489A89F26D5AA551EECA91F29ACA838A4C71D0B28AFA9D51D44270324B6A1E22B2925582BFF2A8AA43A2C17A2752D7028892C382A4925FCA4DBAC202C2D2161A8472A0E2CA22BF6AB862B582D3EAA71AA30299E202828FF2E6329912CFE1D
AD9057255F28FE2B51AAE0A83BA41D2DEE2BCB2964AB94A527AF0F29762C22AC2028372ACCA91FA9AAAB352C802079AD42ABA528AEABC22B8D1AB12EB3A88EB00DA8AA2C1A2DCB2D59297DAD262119AD872CC9AA162AD2AA04A958AAF2AB0C281C96CC28CCA77D285BA590AA02A68E267C2661A460ABD8AAC02C5FAADEABFFA916A48BA5252AC81EDC24A82AF82CA82971AD12A719AEE01B5C2BFCAF382F051FCFA92E25759658A2C5ABC92C64AD5BAAAC9EF7AC0E28BCAA6DAE1D2F75ACEEA5CDAC0128E1A6EDA93D2821ADE0AD9B28F517F7AC82AC98AA2E2D8622EBA9962B9BAC9FA8CE296AA46A2AE623EE025A9E742532296D195E27F1AB6A9E3931BB2CF52D282EAA2C1F29302884AD51AB99AB2121E32AD3A87A244F2A8921872D8B94BE298E25242C412DDE2443AC8CAB0729172C01A49029B1294E9AA9A824AC2D2190A70321692BBA2C9E0972290B2BADA57F2FDDA7E52410A11DAA7CA533A86DAC86AC8D27CB263829232AB28DFD29DE2CF52867A24A2C782D35ACCFA63FADD2247928DC2C20AED7AD332CA3A104A8AFA8922A2328AF1C76A6429B79AD501C80AAD52CC2AC16ADD3A7032BE4A01223DC8E6920DBA9FBA5B830E7A6CE25882AF9A96A2502287BAD06A97BA7E12536AC23AA242C312E0227852D0AAD8426CB2A07AD592A35AB8DA53329E5A8EAA005240DABE0AA49A894A5CF2B802A2927B6ADF9AC8CA4D426AE21FBABF6AC342F79A918ACEA2906253D22312F641E80AC932806A723AD7DA765AC71AA88AB382C3A2FC02ABA2DE7AC96AE122694A43E17E8ACE724D12C042741A42CAE25A930AAE42824ACA720F5248FA8DEAA402B6FA94726F5AF41ADE6AB47A902A84F2C9526782CFDA5ACA4C22937B0143049A8F9279CA65A1FC41EA8AA4C288D2AF2ACD42F0B29F4A2B900AB2F9FAFEA2358AC0B2C5FA8C92CCD29BEA52BACB1AB7B28622B370E62A530A9D82D88B28725EE9C06A200A9A7ABA4ACCDAB942AB92C8D268AAEAC1E46A75EA910A6342304A9022C5EACE3A9FE258F2B2325C42CB122972C482E15223CAD48ACE72DF11D59AE58ADABACF42524AA16A0E42BB6278AA8A4AC4AA47B2EBE2435240F1E2128AD29C029C8A0FF2826ADADAC17A663AB9314DA2923253A9B792A3026161DC42A8030112BCF984C0E522C9AA5CE1C441700A4DCAC292419ADC2A49CAE672F592B94215F2BD02B6D2C8D2C281D5E9DD6AC239A22A9152CFBA3682D66AD37A9961A931C63AA122C42A5EFAC09A85CAC0FAD77ABC92D2E24891F73AC6A2D592D81B037294C2C1228DD207F29022D472ABF9B9B29D1AC3D2D41A73BA3EF29F22B7A2CE0A9362D86A796AB1F2DA72BDB2C67A8CC2847AD0529282D8823C9A8752E952A1124802C14AB2A2D522D112DFDA59625B2282EAAE2ACD727E727C82F86A3932FA02206A84928892CFA2C192C93283CA5982C62AE282BBD2417ADB32B1C2EC62E0A2ADA24CC2950A44B26F72C932C752A132D9EAE3A24B2297A2BF7ACB82CC5A8072E422806AC9829742D39ADDB18C02CCFAC3E2B04288BA28A2B94246E1EAF21E0A9ADAC0795D6222A9EF4AC992A12A8D0A0C92801238F20ABA5962F1830A7AE7F2C3625D1980E980F1D90ACEC2D322769ABBEA8C9A51D22A624362E9C2EA02F2523DEA9D79ED52846AAF42BF51BAB246E2C3A2BED2E262AF8AD3E2846A42DB0F7AF57ABBAA7D02A54211BAB9BA8D9AAE3297CA3C8A5ED244DAB9DA81020AEAD9EA228A9F9AC799CFC28C3A69BA2132B64AAED962D2A6528382C2FABBCA54CB276A9BA287F293EA727A661ACE9AC6DA6D12557A924134B1471A89CA7B9AD742B55AB5B2CB1A79CA61B2D66248A1E5D29CAA8D6A9E1A9EEA12CAC72296E294131A2B011A2A09CBCAB902BAFA80CA99D2B31AD0C2A39A9312C8927002E122CF02C64AEC0A4D599E929182C3C1F702B0BA9062B162E05A2B51B8324BB2C88B027310F02E12145223FAD46A443AB882C72A080AC8EABEE2D6F282A284EA9F524CE31952CF9AD03278727872C4429A023B5ACDD2CB81DBC1D798ABF2CED282EA8452A95AA582A6AA58EADA22CB9AB9DA84CA85EA585A3232F8029562404294C2D1B2E0D2F47AA6AA3D82C312D2CA7369674AC68A8442DB12AA0AE022A502EB89CAC2068A8DA29F52CE0A7852C662B05A4F49E27A3B6A384AE7CA9402F46271BAA18307E993FABC7AA28A9EF26CCABB1AA5CADA6190CA82BA8571B60AE949C2629ADA7D730702BBA2B16268C264FA96B2940AA7FA9C8AB162D1AADCDAF23A101A489ACD6B06228DE2A8F25FFAC9FA93EA8C3A915AAC72953AC002D052DB5ACFC20139B09AE76AC53272CAD53AF60A4B99A3B2C442452A4F3284DADCD22562D61304DAD3F2828296728C9A863A9F99F2EAD14A840A9DC25962411ACD31763AD302259AB52AC07AD7EACB02C88ACB1ACCB2AF22BD09C112E3AA45AAB3E2DC6ABDCA10629A52D921806260D2ACD145DA193AC1AADAFA8469AE52CBA2E742BF72BB030CAA87B2CC829F022AA28F02AB22AE7AC44A70727299E321D942C29A9AEA56730722E961F2E2ABF2785A710A8FCA707A689252CA2F720BD2E0E253AA1EB99092F60A9232C2D2B32A9129B83ACE0AC51AD742BADA4CB2A45AD142E0FA829A85F30822FC327AF2B349F2B2C642201AE0CAE70A45427B5ACCFAB801CC3A90EAD2A3000A327A95CAADFA8A3276FACF7A034298F2E25AD3AA5BBA40D9A3AA79B9BA6ACC3A74DAAD029F3A6D92C402AFA150BAD36A3F2AB4227612977AA24A2462AFB293E2EA32C1DADF4A9F8AA650FEA1F032A252C11AD702D19AABBACD4ACA52ED29EEAADE1A898A93DA905285628E7A7C19FDE2406A859287CABC1A9ED9F3AA411ACF2AC7DAF07A4C4ABA11C2BAD
BC2607A794A97729C5AC54AEDAA71DA15AA66AAC4A2096A11FADE225D22852ABE2A8D2ABFC2811AA722CBAACFFA974AC06A99623A6A4E72461A469235E2CF198212A30AD4A25A4A3872A0D2ED81FDA2914AC0F21F22F4EAC90AC1CAA422910A914AB6C2A3FAC6521852A42ADCAA8A4A959194CAF2826B4A27BA995A8FA9A4221A3A9FC28532970A91AA52B2D14AF3222EE2C8223D8A9302EDE1EEC1C14A768A7002B3BA4412A0CACEC29DC286D2832282F27B32A992DEE251FAD0D2B0828F02C27A04429022043A74BADA8AC80AF7C28DFABC8ADECAC58AF57AC31212D21F0298A2635A6F3AA0CAD7BADEF2C49A8B0293B2C0A24BE247FA4AA2476ADAF232FA262AB8F28362D241CAEAC6D2CD42BE1A0192C732EFF3130245B2CEB2801AD32AC012720ADA3ACF4AD31AC76A96027F8AC1C2E66280E2D122199AD34A72EACA2ACE49D21288F2C952C7FAB5B2D482A55B0812015208B31FD29B92B62AB392C862CEDAA52ABFAA1782C442DAEA140296FB0472F89A991AB13AE3BA49B28942C422B2D26A92D172BCDAC5226349D939C30A5CE2DC22F232703A353A56FA4F0AAA121A72611AC8AA1D82904AA56AACD2C5BB08FB0C4257227EB29712CF1A9FAA0E2A42E27E62C6C2574218E1FC5A2192884AB259AC5A91DAA60B0572A2DAD409FF62798AA73A26D2527290C2AB2A1E4AA2D82BA2ED22D4428592F48278AA7DDAE75287FA1102A252991A81C270E299CA65D2360A78D2FDDAA26309925FD2290AE6B9C64A6C89DD4A900A5442DC3A6BFA81DB1159EB8ACFAAC42AD27142CAD132A7027EFABEFA8DC2C182C29AF3B2FF5A247294821149C642CECA9E2A7BA24B3A1CAA539AB25A1F82868A105B10C2A702E659EB797922C0D2BE72167A26D2E2BA805AE5CA043B0E42C232DCCAC53A16AA2249CFB287C2BF5A924A53DA0D82B1E29BD9D14A5BC2570AE48A9082A4CACBD2288A404A9F0A900212EAF64A8349D1E2810ADA421BCA4F8AC7824052A60ABF8A435AA90ADEC290AA510AFE1AB7EA929AC75B10E2CD6AD761BD42E0D2A492689A7242E06AB6622832C781C0928B9A7492934AE43AB532474AE4B31549E55AA12ACA529DAAB4029E5ADBB2C61A669148A2894AC77AC922932ABF12DC3A57798BBAE098E222CD9AC1EAEBA2C94ABB51C63A9E7A07B2B4A2D132C5329532E6D2352AF9530A52B8EAAB4249E2AF7217DA958AECFA2A398BF2FAC9E4D3168296025CB2567245029512BE72BEC2A8129672C37AABCA1EC27D4AD65A5389C81A402AE9C292825242DA1A68D2A81284FAD95ACA8A8FCA8DDADE92657AB202CD32BA62B102AAEA4DA2C7F2AA9281C21EE82231ABFA9B126A02BDD289D27A1298CAD3F2832A6F22DF1213DA7CEAD672A022A8D2CB02B7AAB432C34AE2F2B891F58AC7B2D6DAE132C9FAB17A81DA8E3AB4AAD05AABF2C6BA7909DDD2B57AE2AAD0418B5A9249535A432A7582892AB63A959A798ACC0AC2B2B0025FA2BE0AD38A80E20D9A03D2A2EAB97A99F26952B8BAC5229162E5CAC242B6DA7E61D6B91E629E424CF96012C64AD2AA5592B4D25C4A481A78BACCB2C0B21B127BCAEB9ACD6AF93AA37A8E929F1AA88A99C290F9C6CAA5AA9AEACF22041AA98A987ACFCA94AA83AA5EDA9C12BC1A9D0AD3EA0C1AA6628AB26DBA8B2A3C325D82E4CA968AA8CAA3FA355A9E8A5EFAAEEAB842C4CA4BF92EE9F8628D3A4501EFE29CF2FFC2BCBA37B27222321A558A01F2A8AA5A82D8CACE6AA2B9ADC2A53A0B71CD824D22451A9832694A4B4AD2A269D28CDAD37A5E6A048A77DADC4A480286A24722F9A2C46291D2D7520BF2C3024C9A8782C0C2D5516692896A5EAA57E2B2830E830C62904AAE1AAB7A6BD301AA89E2A602B98AB202757A38729CD2A2CA43CADA82AB127D2A3BFA7B92B78ABC5212328E62971A100AAD02899B054A7C326CF2514306F2D91983B2BB52BBA216FAAE3255225BE278C2C752DE1A7902B5E28282BF129FF2A4BAE1DACCFA475A30C9877A08F17ADA473277E2A2828292DBB255529E42EF32CC1A06C222FAB98A8322C4B27CF20EEAB3D2C2E2BA0AD2823F82879A013A63AA48E9AAD2C801A9830A128B4AC2AA91DABD829C6A7D4A5FCA415AFA5284A2CAC16ECAC622282219BAD8F2B1727E9234225C726C6A87FAA8EA63AA9A1A9F1A219B1A2AB59A5902D879EE19DEC9718269BAEB6AAFDA6C729E1AD532DD529252CF52DB1B02E2D322ADF2E4E306BAC2BA6B7AC232D00A79A28AA29A92C9124AE2403AC7BB17CA62A281DB057A9772BDAA72F2570AA7E288A28D22BEAAC9EADFA2CCAAF6AA69916C72DBF2F3126781FC32C94A52E27719F342C64AD9E2881AD47AC6B9E5BAF73A4AE1FA82FFE2B59A63027BEAD03AC4728142B46250F2E7E29312976A84BB1E627B598552B2F2C1A924AAD2EA900AD79AC0F2C282C71ACC89C93A13B30BDAFDD3187366434B02A9F37F9337B3406379C3612367832583524360733413257332226E5A827ADF714672CF926292576AB9CAC1CACAEA79E9E95A761289D2A9DA136A87CA6782CA52A18269224C42A402BD49F4FAD58AD62AA6AAAD62ED62E0DADF425EFAD46308A2D31A170A8F92A21218190AB2DBF2670ACE2258A2CE3AC332B71A5F5A106AD10AACA2CF622C228A7AD282C512B3BAD0A2B64A6743076AA48AA0C2D5929F2A2BB2C09292128612A1629DC265D2A7A20E72BEBA1072AD02C5DACBC206AACF02A7AA6F9A99D2A28A5372D3429BDA51C2DD494312ECDA62AAB9B30DDA907A507A009AF2E23DEA7919F6E2512A95626A0ACA52C6128552578AC172F2DAA982218AC72281FAA4E2B1E2A2DAC312D4FA72BA5BCACD2AB46A8F332E88A9D1D642FF72151AA05A7C6AD8E29B69F0C2A03288C2DE829
432C06AF0E2FACAC52AC1A2B0F28122083299A24B01DFB2D25A9162A7828AFAD6E98909CE9AAE2A435A9672BFBA472A8E92A53AC492188AD6D2C8EA5C9298BAC852922A87F8E98A7E2A17AA8DA28F3A99C2BB7A60BA8182302A05DAE01276EACAC2A731A662F62249925502AC4A674243D278EAC402B6DAB5DA785A19CABDE1FEDA345AA482FFB2A4FACC3280EA808A8FBAA151A90A563A827249CA72726A229C7288CADEFAE562C0BACCC2CDFA8062459AD4A9898AAF0AAD8A6DEAA3B29E4A7D6A71E2A30AC923098AAF128B0214CA928AC802900A435AB4B1E05A87B1F80283A2E84A4BC2E2DA453A7CAA506A17E1D9BAC04AD4BAC7E242F270BA4F8ABEB9E67AFE2233E27E92AA42D1EA8702EED2CE92B302C25271D2C14ADB9A7A9A93728BAAC943273A4562CDE2916A7A9A1D0242EAA5628502D17A19CAC998FFBAC511E779F3CAAB6A825B2720FDDAA8B206C230EA5BDAC02A99B2C54AC482866A6F5ADDD31EFB1B4AC862D9AA4362AA117BDAFAF2CA7A69F2A032CDC122A295C2DB4A9B92979AC6B2FB7A7842C1C288C299BAE57A96AACED9E1EAD75ACB72B9E2AE3A591A871A172AE6F2DB32992A256AC9CAC2E2DB8280B25DA1C2CA5B5A8551F18AE76A83BAFC72ADEAA41AC99AD0C2DE4AB72A520AECCA8C0AB2EA7F129BB2D521CC4A4252CD13189AF22AEEBAA38A981ACC6ACFAA6A12C31A864A9D02C949787AB1D2D69AEB9A8CBAE431951AB3A276422A2AAA7A454A51DA9BE9C75A45D1893A8E4AFD42E5C2949A300A552A464A0A31612AA3AAA8BA9B8AA6BAC0C9A23960E26A31FD830C32D17B169AD0E27602DCBA99DAB242B0DA993AAA9A6BD21D0A6E22CA12ADF2C94ADEAA99DA08A27332C42296F1DCDA240A6CBA2F42A6128D9A7A7A58F2D19300394A42CC8A491299822AE1B29ABDFABA2294A29031A2FA7872CE12CF4A826A9172E922BB42C02A4DBA2EA2CE8AABD293428852C44A873A8F827BBAA96AC6BA232AB23B14A28FFA01EAE1A2A892DC0A4C1AB9F27A7A44D2CB02B572A5F23452BB29935304E2C60A5A8AE342D89AC03ACFE24BFAAA8238EA9552CB21CAF29AF293930452DF0A886A57CAD482BA7AC5825691D5C91CCAD342A5D28DAA1A9AA0C24F82BA1AFF5223CAAD596B424562D8826E1282DAB39AD25179CAB0C2CED293B270A2229A2BF299AA9C12BACA59B2BB2A56923C6AC24A84CA222213AAC52A61525FFA4612152A7F120E01EEC301528E0AB98A5562AF99565AA492A092D50227D9B26AE6DAB6A26D5AC2E2CB02C8CA8BA2CAB26572AE5A47B29142D0CA8332C87242124F3AEC6A23FA674AB9DA910ACAAA4D71E182B662D0F283B245DAD642C70A1DFA1892C192A842EB2AD34A6B32B49A97FAC4128AE287A2A51226C1D212B0E2A82AC68AAA22C5F2DBB267E292FA19426332D332C4CAC53A85B2A4D2C50A585AC6014A2181E2CEB2A672D1C26602A822DDE2DA5AD58296E1CCAA9B8AC17A648ADFAA3CEAA32AD47A8852803AB53A8C52A5727132797ABBB28BFAA66A41D1E292528ADCAA59CA9DB2C0EA8789E012CABA6E32C681CFE9996ACB928DDA4A62A702C6D30D32C302C4EA98D988B26551E97218FA47CAB99A7532494A973AB8F2CE32C89A923A7A0294EA4312AD323AAA591A0B5AE30A144ACCEAC30ADC129532D078C82A54B288DA12E2DD4A40F26EDA81D2CB59E262CAE2931291EA99FA6FEADA1AAE7251FA988A47C2595A08D282BA80C2715A928A99BAAF2285726F4A5C6203AAAA427302C52A267AB6A2DB42A7BA6052CF3ABC3A97F2CF72B772CF21CAC2423AA1C2ACB2B5F2425AC0729609D0C29912A602EE6ABAFAC6C2C442C0D28B5AD6A2C502B899ACC2B81A7212E051D60AC0F20FBAAD6AE7D289A224821A22CF9A3262D88A076274D2C0D2D412D9D2C682A6E288C9BF7A00D2EF2A6252C6BA374A60A1DE3A44EAA74AB912CC7A32126AC2B4AA2F329ECAA5D1D0626912EC590FFAA56AC962354ADD7A9F928F7A6BFA7D12CD6AB7FA8BFAC6B206428A72D61ACB8219529ED24C72577A0872CF4289D2D122A9429ED902E2D8EAB29AC1FA782AD4EAC7B20FFA2CCAB82A9D729EF2FC92CD128772DFF2CE72775A60F2A152D0DAB6B24F01D6E2C399CFB2CBE24A3AC4E26A92A29261CAEC6AE1B2D8B1DA72D692768A43C2ABCA422ACDD2ADFAA3EAC722CBD2C78AA982172A50925C19C53AD052C48A31327C3A5A6AC282689AC2929EC27902BCDA8452A4DAACBA838A9142D39AD7C20F8A1922C1BAC262C5CA9B82A94A538ACB02DA6AA74A1FC2462ABAE2CA5A5A2AEF22BD02B432270254DABF020A71A9F22D8276E2491AB3F2E83AB8BA8F62403221B2651B0542C852A03AAB1ABACA7E12F4C9C2B2D39A874ADF3AC3F298EAC6925FDAC56AB102CE2255AA719298FA8902BB0ABBF26C9A4A3A46D2D05A7259AE625792C43A586252E29FA2C2AADCBAD42290FA7262621AD6C2C3524B8AA8CA42421B1A8A7A6002F90A6B426722751A96F2CD69801AC119E7E24272D16A8B727E8A807A82F2C902DA6AB71ABB92C94A76B263323352B63A9AFA1292C5AA7A32B4C2CF726E22B6BAA0128C024E0A8EE2A44A0622822A96EADBEA480ACC121DA1A1AA8C92087289727AE183928711FD7AB0107CAA3561DBC2BBB2B1CACA42D951B39271BA9B029AC2C862A3E29C1241EA8C02D5A2A9F16832523AA2EAD44A866ACC42C08A66FAAF9AD601F65A790ACB1ABC02C23A94524132B7AAA72A8B3AC2A1D2EAC3FA5AAACDDAC7A2ABD283214CA26052CA6188AAC22276D24102A2A28BDAA7226932D1F2AF62CE5285D2C5F26922A13A82C2CBAA6A81DFAA795A85A2D882953A750AC4C24712879A813AA1D1E39AD119FFC1A9F9C58A910AA6DA794ACB620
42AAD1ADDFAADA2AB3A54AA056AA1EA518AAE2292D288B22512DD62AE72B83AD8DAABFAB692D6CA6A72786ABC1A8F9220CA6F11F4325492D792980A45BAC35AD5B2BA7A8222BA3A567A02B2897ADB4A7192C771DBAA8781C162D41A7DBAFF7A005217024351ADDA90228E129ABA9102D472CD223EFA82AAC459FB72D942479A6292899A93F27D5AC6D28C72A16ABFAAB822C552962A468AACEAE393036A42EACEB26252CF7A1281E21ACBD236F2DED1EBAAD9CA38D253B25BFAB7FA165B083A4BEAC17A6FD28DD28522C95A98AAD752C2C2D3FA9422CE22C0AAAB623882F7F2A5B1C00A57F26AE2076A830A4852C73A907ABBC2C1F9FC3AB2BA82DA830A1BD2B24AD61AA1C28802CD3A6A491A42F211E92A5A9ABDEAA8AA990AAACA5EDAFCD1CBC236629F9ACA22DC024DF1E6F287DA84F2AED21FF263DAA9B282EA2A3B02B280B20AFABA0A839AB9FAC0BA802A848AC192CA3A3A2AFC8213525E6A963AC4BA94F2A8B293D2214A60728372FC82B7129072524A9A0AC9325A8A45FA87FA5C0AB26ACB6A849AADE2677284827F3ABE22887AC082A63AF66A75CA7C2AB8BB22AACD620622B98A52CAC3C2799A94BABB3ACC9A4DD9C87AB932CF59A8EAA4DAD579AEF28FFA2C32A3B2DDCAD222C459A8726089D36ACB0A8122C062D5EABADA9232D02A6E0287E2B982A512B0A18A8AA3E2A122C9C1F2FAD4A289C2D28A741A91A2C1BAC692665A4C3261926AAAACFA716255AAC5FADD2AF25AA772D332C5628412A04A936A4F8AA3CAADEAB3EAC1AACB3A82DABCA2A1E26B5A5DF28E326BA29470D1BADE42392A7C42CFA25E5AA8BAB1CA68F9D1626F628552A0FA07E1716ACFA28FD2C67282AA0A428B59233A30EAC672D239F1F2D362C032B3BA50D292E297BA936A9ACACBC9DAEAC382D9C274A23F92843A8EB29FB242BA489274214A4ADC42BC02CA69D71261DAB6127D72C8C9CD4A8CB27302B9C264B2E0227D0ACC325082F60ACB02C292CF9A08DA948AC97A96F262C2DF2A9D72AF42D20AF3DAD192B26A17E2BBA2927AC63AC669E3FAC2F250F2F7EA47A28B62E6FAC2CA8A39629B096AC541FA1A8AAAA72A5802C36AC099F9C26892C4A28471EB129BDA3C228E72C5028C02C0EACCFA3D82AEF259DAB18AEEC9C482C9225AD8D7D2CEB2428A9E12007AC0F2D75245F26D02D4BA6632BF4AA5B3053AC50AC33AA03AE8D2C1D2737B1492C94A6B228132DD11E2C233E2981AC2FA823AE122AC7ADEF288129FC2385AE4C2BEBA5E828652C47AD6E277D28292838A866AD34A2632AD2ABEAACBB22CA25F2A0DE2090252DAD3C9D782C63067C2CEB2CCB2A1DAB1E1E642D6DABC8A4B79D09A55B20999F18A776200B2D50ACDC2B0FACC22140AB76AE7CA6BB2B582A1BAA592B23294E2BD8A360AA83206EAA22980A2D4F2B95A512AB2CA3E4286CA7EE28042DAD24D82905A6B2A4AD0C942BE0298B2E342B14AB121B41280CA4AA28D09C35B1FB276F9D5EAA4EA126AB972CF827832BF128A72CA88C00277AAC9DACF11C1225732C8F17B41EBAADD9A9A3A0D128E82B6E1F23204DAC4824D5ADCA9DCCA4A4AC18260628921742AADFAC1E2DF1A72B21132A4CABC72C162B20AC5BA4939E08B2BB1803AD0A2B54AA362C562E43A02E215629CBAC73A6E72F5B1BF822191F87AC6328852D82ACDD2CE320612D5B2D33AA81A9712002AA32AC5F28012F80A85330C628D82BCBACC11EA725A1A8E1207B8A2BA356AC7C2C5A9CED2DBE30D625BB2ACAA198A867AC3D269A2642A225293E2C05A22525B7A84D2F18AF66A5F9AF1B9F4B25DD2A45237CA80FA810A9D71DA321672DE0A8851A062EC6AE66224C2C43A1A5B0672F6F2ABFAFEFA50DA8EC94CDADE0A79C2BD02DF9226A9FECAF752C26247BAB2AACC2A985255B1CE8AED9A46CAAF32C642272A46E1F26234DAC2DB2B02B1F280F2C49A45A25C428002A869FC92CB8A3E4A74F2E132C3E279C30C9AA78250CAC5731222741A46B1BBF2666AE4FAEE0AD0AA9D82ACBA170AC1E2285245A2C5F2AD6285F289DAAEC96842073AE58A995A91A2C162E072732254DAEB2AA19A5B59C9E283A2FB4218224A1285B2A68AA84A6AA200CA307125720F3202624AF2916A0EAAD16276828D79FF3A0FC2D0F2C9EA90F27FBAF77AAAA2D64ABD326D32756AAE1A746A5132D8B2D0D247EA74C2335A8162D253057AFBC9C4C2C3D2FB62790295A29A53009A47FAD8B22F7A45F2B8014A52F222B5CAB6CA90D2DCBAAAC273E2DB5292DA4E52A862F192AE12FF92708A4CE260825E71D6BABBDA7E6289AAC29A79C2D45ADF02ACCA47FA606AAE5A9202C2AAD382E132E672A5B239C2D791B6322081AFA3141A846ADDD9F43192DAC99A9059D1C9841AB48A3121FFC2D6FA48B2FCE264A319520702D6F223BA86CA85DA013A3D59C212F02A93AAC68A94B282128D69B54A6B7AE9F2886A858AAF0A9CFADB92C2D2D77A8252AE3AAE02E68A2162422A90F313AAB181C68ADA5170CAE67A4C529C8149FA9AD2DD7A76D2EE3258B209B22EF2380A77996822ED8A533A8A7AD4EA626A536A9F62AAFA12EA68E2EA7A356AC6998FC9E32A82F23C5AC0FA028B0AA20752A8229C3A9FC22092706AEDF2B342F782506A9B9A46BAF3C28012159A6F9275D249829CBAC8526ADAFAFAB9F20FBA376B0022BF4ACC39D7C2C09AFC7B2EA9666AE3730A02D3E266A2EAAA977274CA95320F02C982C15A4E329CF9A622EB424A42E5420023175A61D22A628C01C18ACE7301D28DC2A302D4B2C45A9F32B08A969A6EE2BF23012ABA0B2AF3059AA452CCEAD8A31CEA5AC2B679CE4AA1CAD71B06927FF2DEDAFD8AC0E25182B182DBC2E34268F316228050C7022AD2843249D241C28C31CBD2AE329F42F792F
F5A83C2A442952A0B825D41EB127792F2488C025A82126AB53AA4B27992B862EDF2C3B1E19A9BD2A0929DF22E8AC2228162A9CABE0AC589C43AAA9A502A896A28524B3AB7325F52DA09F97A7DC2C292D2BAB95AC4621492728A62AAE1A2AD3AFCD26BAADAC264EAD5FAC8AA673A769304DAE8CA104A4CEA430ABFEAB51ACBEB033A3DD255EABFFAFF1A33D2AD8197396692EAFA96C234730C0223722EF2A29A5412C44ACC52CBEACF72CB9AC572801A2132550AC1223B322DE1FA7A7E32038AA7B227D2AD620C617B4A53829B8A45DA6EFA9F3A9DA25272FD0AD1D2CC82AC7AF898F292C02AA4EAE43A78DAB14A7D92279A812296A2F1EA59A293426E62BD1A15BA4C1A89DA9C69C02353A343D33D7371037C1378634363422354434CA303E3431342135DC35663183275826A126B0280498B81C05A82120AEA5682692A615284DAD26A757A4B6ABFA2DAFA93F27C81C9E9DDBA682285C2ABEADD7219D29CC9B5FA9EEA9D6AB632A082C932A0D9C9FAC28AD8BA42DA8592A182AD7AC1088182E492BC42126AB6CA734A858A425A86628802DB8ADAFA37FA6F0AC45A1F8259622E4ACA12844AAECA6372DCC99DD2F86A0572F5BA45F2CF5AE87A51BAD3FA16A2812A929A8132997ACA9ABC4A54E2C00306028872CF3AC862D94A2ACA581A97BAD1D28C38991149C204E2BD7A9EA29219EA0304024F62DDAA57C24B0AB9F2F8225A598A187289F44A912AC5A2116A1DDAE7329FFA46C2AB11D39A566A7ACA506A4EC2C412C94A7F6ADCBA6EC260C93C8A55B2CB62F028C8C2D61A60D2C6226E72662A42C99E09F71265E261B249CA2DEAB2D9F9C17A4240B2841A617282721EC283BAAC2A6A4270BABA2AA47AA15AA3D284D2B96AC711F04A679AA5024B620D526F82CE5AA7A2175ACCA2A3C2BE7AD07AE08AE3D9628215D2898292EA5C72BF92D0EA3BC9F7EAC7096CA2605A6722C7CA8172D4FAE96A7DD27772C27A61523F32898A958AB0E1A88ADC92993AA032B87A1D72CD59EFF26812734AB3BADD1AC7DA7E30CD72D4B184D2581A9112EE225D82D20AB91274CA9DA2B73285EADA62C7BA82B2979ABE12CB92B64A8CAAD162595A8512D1EA2DA9D21B0962A222A2E2CE5A20CA92C2A4DAA0F282DA98FA976ABBEAD4B2B9D1E8B2E28ADBA28542693ACAF28802C9424D5A5782B5022D1AC40A81CADE59AF02AF4A955280FA9012131285DAC741E3824E129C3A9862C272BFC29CD218CA2F728DB9A69A8362B3F2CA525882B72A4BFA678195AA4A22BBB2522ADAB25222C5C23B91B42AC7CAE9B2BC9247BAA07AA7A2873A40FAD1FAB232B742702AC8BAD89A959AA67AC3F2782AD9C24FC2D6FA898A6BCA9312CE5A44BACD6272C291C9E0BAEC7A5042B2D1105235D2964A92F283BAD9C28D1ACA99D17AC13A166292D2A4D2A622E92A457A6BDAC4BA814A5192C892C042B009D7AAE6D26A0A6722A5BAA6F2E89AC7D2FBE9252A2FBA83299212C27A4602C91163C977CA8102C8C160628EA980D927BADAD2B6E25D32DA425042DDC2843AC1EA7F92068A90E26CBAF12255BA86D2CB4AC8629B32452A484AC91A029AB2AA478ACC3A92EA147A57EAC7118721BD229FD29C529B6208925BCA866AA252BDFA6F52973A69E1FA6A8E5A481A4A827982A6AA23D2D0E23EA2938ACEA29142CB62B362D4AAC7826351D391F562CCAAA522A6BA4D02C452DE8A9712A09ACC624C2A83597FCAA35AC9DA553AE0D2F4E27E021BC9936A9D9AABA28EA234DAC6A2BE32320A5E82B1224A2AC18A3FB284AA4F69D4327BB2C2D2D62A9FC2E542B3AA9632C29226B2C1E2C57A960AC0BAE54B0A12A63AD822734175B2ACF2AE2A54F223AAB8D19AEA109AC2DA381A9462DB3AA8630BDA4651BBEA947A709AD2AA88FAC0926D62A74A687AA6A281824CBA50D2DE82526A59FA8722AF62A1EA989251BA87328691FA127D6AB09A096AC9DA638AC1FAD41A6872A8D2CFAA607ACC9AA88AD46A58DAB502683A391A8542B82AB75ABE02EE2A44CAA8FA6FE29E8A91429482A5DA8B627AEA9392CB72D6FA4132851A8F62C7D2C2F29742770A55120742714ACC92AA8274BAA6CA8CAA0071B6925A5AA1D231623DB20962CB01DCD281EAC3829A710EB1891AB41A8FEA25CAA2C3000A81B2DECA79AADBC1FF4AC73241BA2AE291E2B992CC0A40E2986A86CAB2828C2298DA3B52140A5612C7F28CD27EC2397A94C9D59A38615452B1FAC51A1C79A02B1C12AA4AC67AF9AAC37A850AC6B29269C8926FA297F209FAD112C46AD8C30DDA51A30EAA3A8A991A5F7ABA0A689AC0728602971284BA94E27D3A316A5072999AAB129252A90AA85A74DA94928E928DCA8541837AD58A8F4AAAA2C51284FAC7DA57DAE0CB0E9ACE22504A921A98CADD121E22021AAF2A36025672DF62B36AC5CAAB02AC128712CD7AC942BA12CB92ADFA77AAA252CB428689D092C922C3AA9ECA6CD24D22456050BA752266027A62C74AA802CF327832426AB8DA979191AAA57A9E52900A8662CFF293D2AB72BA52186A0042193ADBBA5B6AE2C2553AC452CC224C72634A9A8A169AA34A8452A8829CB2BF2A8C3148A1C982BFDA5E4A6E32851258EAAF0AC04A0D52B7025439E011D921A972DECA8BC23CAA76020F8ACA2A9B1AE1EA365A85123D490E12A4AAAFBABCCAC6C261B2BC32A8FAD952CEEA6C02A48A4142D132730A8EAAC89215721719E70ADA92D1A29B32B442BFBA915A695297127D12BEB2CDF29C426A0A18328C724B928D51E0BA8EA9ECEA846A512293AAC43A4A6A828AD9B2B72ABB9288E28DD2850AE192921A5902B7026A82E59250924FCAFD52872A88EA9CCA9502CE1A57028A029212636AC7FAC84A85427392978A4932000A40B2CFAAC5DAACBA5C7A5
F5AE13AD67A06CA5532CC72A38ADD02860285A25E6280A250B26B7A8C9A812270F2A8AA5602591ADD0A9BD23C0A33A2C5A252EAE492DC228012CAF2FE22CC22CE02780309F1E9E2BB8A626ACBF2B6F281828E329E922DF2B59ABB92A689E6120F223622C20AA08A6FE27F29EC52BB72C2CAD352FB1AB7A2AEDA540ABEC2D3A2D91A729AC4C30BC2407A97FABB121DC273EA579AD28AC78B0F72A452EE2309E30E728F4A1DD2B2F2F33267F990EA94B9D899C3EA6C020F329B4AE95A58D2A81319595D0A475A8AFA6092537272B292F2DB8A88D903CABA52E1D9B6FA916AA1C24EDA497A757AC03174E290CAD3D2EEF283B260EAB0CA84EAFC1AB48ADC32AB59E331C06A8FBA84AAC5828892C112A892A9C28802BA82BDB2DA4AC22AC06A9D125F7AFE7A966A44B1D4E1FDBA92BAE6AA5F1A92F1D71A36B28272F43A931211B25262F762C6CA7E5A495274C1C73AACDAA871F5DADCFAB2CA94E280C308F99B927312B4929B527389F882B25AC5BACA7A6D9A1EB2E6CA85925E0AA0426B429882C05A8A5A963B0F1A39CAC0CA1E1ACD8254CA83F2F5FA8052A2FA9029A342B11276EA732AB122D1322C29E7EABF8A840AB14AFF6AC8EA9A7B1B628CF2826324732012329A580AC622C2D1D842C2421B82CFA260FA8F32A6CA0AEAD9FA7A99407315324A09DF39D5CAB6727832C64AAA628022A08225C9C352CBBAA3BACC91F67ABD7A0F52503B084A8512B77A9532A7E2C5821D09FC3267BA9C0AAC1955324D2290EA51FA60DAC61A8632A5B2511ACB725BA275A2D1C25D53095AA38ADFCA9C6A604AD0BADA30DDFA0CFAAA0ACA6AADFA97D1E8529D22ADA2B5122022865ACB3091D2FB621B4AB812022AE10AAE1AD802AD020F5AE0F2A60A0181FDE23822AEDA715AB652D212B8929169DB120FEA83199D72CFF2BC2A9212E0A13612912274A2DFEA867A276B090AC462A8D1E2FABAB2C00AD952612B0CB2F9CA038AD162F042BE7A60728F42DB0275D295C2D57A767AB76AD83ADCA248DA80BA8922CB3303630ED25442CACA7412E281A2C2B68A4089E99A2C3223A2A55A4C2AF01A8F720682E3DAD4CA4EB860B29682CE62BA329CBAB0A9F082F6B21D72D46AD13A1D2A887A9D5A0A62D1AAF86277E296F26AFA6E02BD42B71ACD3AC38AC13ADC3AB0328112DC2259AA9FDAC7DA86122802848A54F293CA60228EC236C2FDC27A4A535AC2129B62C87291CA81C24A12AF725F4A9C527F22431ABC024662C2729C12C1BAA1EA8B128DA2444AC541D8427F41C25AEE4A84EACA7AAB5A7902ACFA9AF2AC52923263BA4B4A43B24122937AE85858B280D265C2ABFA73C2913AB8529B82ABDA75DA862A539A3A9A7DD2C2828C8AB0525D4AC4B24EBA838AC2E2841267B2E8A9FD42E2E1C7FA7B39CB8AAC3AD99A5032730AB5AAE7CAC8C28D0AC5DB194A054AFC3A7CEAB8DAC75AD9FA823ACC6A929ACA1AC3AA365ABE0AB48ABA4AEDEAFA1A8D8A4822CF22C882D391C072B622C9A296BA59FAC5D2CBFA2482CD5291B989E2D272C7AA7E2ACF92BF9AB3CAD949A31AC182A4E2AC3AA3F29E1AE7124E326E4B0FBAC622AE4A7111BE7A535A569A88BAC60262E92A7A2D0A3F0ACA126D22D0B244DAE982BFAA61EAB789BBEA4F0295B2B6926862599A8802979A4382C1D270DA5E7ACC729AA24C3AC5F2A321FD62909958023562C47987B2CF1A3BE11C3252D215D261C2D7421E12949ADC5ACEF20F6291E9EF0A5E9A745272C9FA6A8182A3D16382B371B7C2AD7247FA8881E312BAEAACF2B26A8EEAAF2275C2B7CA2022D022C742FA2AC062254AD33ADD3A2DF2C7320B4282DA790A0C82C999F61AE202959A8631F102701ACEAAC931A142314A89C26722659AA77ACABAAF9AB56A456B09D2D6E25F7A28E9CAC294DA7F22CC1A987297FAC2EA7832449AD83A93D217E289628DE29A31FEA2861292D9DD52CEAA9BA9EBC9F3F1DD52743A8AD237229A62D8EAC20298C2BF5ADE0231CA9882CF0283AACDBABC2A82FA8B7296E9839A0C6141DA6D2AE4929EA29B9AB1E2C5F2A9829E92BEBA35129BEA605243229DDA681267DA8042485AC09A70BA5B0217FA10FA8F21E5AA0892E3529FA2A13A91B237C2605A93024AF2DDCA9632C00AD03A7142A249743AC18A67DA6A425992B932965282E25A2A2B1ABB68C5A2C80AAF42A3F25DD28AD245BA94BA9192B2E26B32D2228EF2CD029A2207E29F2A9B8AC61280226521E5C2828A5C4A8552ACBABDBAC1D2EA6A685A5DCA9E8ACE6A7E3AD94AB97AD99ACBAAC37A6A2AD9DA693AC93A7ACAB3F9E82AB3C2E6820C72C542CA4A9CAA8BBABD7A734A14E2656A8782AB72D18A2EA24592BE5A831A969A51EACEF9F082C13AC9AA737A99E1812241528DDA49B2420AF31AC8CA44CAC1AA6528DE82AED1BDCA96E29132518296A2B042BCB2D0E27172916AD0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000

