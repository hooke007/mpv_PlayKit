// 文档 https://github.com/hooke007/mpv_PlayKit/wiki/4_GLSL

/*
MIT License

The main logic is based on Anime4K
Copyright (c) 2019 bloc97

The embedded model weights are derived from:
https://github.com/sb2702/websr/blob/main/LICENSE

Converted by: hooke007
License inherited from upstream
*/


//!HOOK MAIN
//!BIND MAIN
//!SAVE websr_xs_stem
//!DESC [WebSR_CNN_XS_x2] 3x3 RGB stem
//!WIDTH MAIN.w 2 *
//!HEIGHT MAIN.h 2 *
//!WHEN OUTPUT.w HOOKED.w 1.2 * > OUTPUT.h HOOKED.h 1.2 * > *
//!COMPONENTS 4
//!COMPUTE 16 16 8 8

void hook() {
    ivec2 pixel = ivec2(gl_GlobalInvocationID.xy);
    ivec2 packed_size = imageSize(out_image);
    ivec2 source_size = packed_size / ivec2(2, 2);
    if (any(greaterThanEqual(pixel, source_size))) return;
    vec4 result0 = vec4(0.0);
    vec4 result1 = vec4(0.0);
    vec4 result2 = vec4(0.0);
    vec4 result3 = vec4(0.0);
    {
        ivec2 q = pixel + ivec2(-1, -1);
        if (all(greaterThanEqual(q, ivec2(0))) && all(lessThan(q, source_size))) {
            vec4 value = MAIN_mul * texelFetch(MAIN_raw, ivec2(floor(MAIN_off)) + q, 0);
            result0 += mat4(-0.0156631023, 0.0254974756, -0.4124493, -0.304728448, -0.22993575, 0.209669948, -0.438510984, 0.252290219, -0.223371983, -0.194902495, -0.21464175, -0.0381986871, 0.0, 0.0, 0.0, 0.0) * value;
            result1 += mat4(-0.0287872851, -0.119316332, -0.110989228, 0.0455702581, 0.057589218, -0.0269578882, -0.31624186, 0.244403362, -0.320567042, -0.0195638202, -0.340313554, 0.0817655995, 0.0, 0.0, 0.0, 0.0) * value;
            result2 += mat4(0.36425209, 0.159965217, 0.0737055466, -0.204089537, -0.0591947287, 0.220299631, -0.0157402921, 0.0174146332, 0.303705722, 0.0584470443, -0.0102223279, 0.128346294, 0.0, 0.0, 0.0, 0.0) * value;
            result3 += mat4(-0.175470024, -0.0808928236, 0.102540851, 0.000674340583, 0.0705474988, -0.0569265857, 0.100514866, -0.331667274, 0.133864716, 0.0162203908, 0.127815768, -0.0570650399, 0.0, 0.0, 0.0, 0.0) * value;
        }
    }
    {
        ivec2 q = pixel + ivec2(-1, 0);
        if (all(greaterThanEqual(q, ivec2(0))) && all(lessThan(q, source_size))) {
            vec4 value = MAIN_mul * texelFetch(MAIN_raw, ivec2(floor(MAIN_off)) + q, 0);
            result0 += mat4(-0.0137449093, -0.0802885517, 0.0238422528, 0.172450334, 0.130312636, -0.265412837, 0.0617333539, -0.0839100257, -0.416441381, 0.0320113003, -0.0839936435, -0.114010759, 0.0, 0.0, 0.0, 0.0) * value;
            result1 += mat4(0.197081044, 0.203890696, -0.340471238, 0.101087995, 0.295381486, 0.171450332, -0.159736007, -0.0919724777, 0.0399788097, 0.303084373, 0.00969992578, -0.140416309, 0.0, 0.0, 0.0, 0.0) * value;
            result2 += mat4(-0.179639682, -0.105206728, 0.0296677556, -0.399083018, 0.217724174, -0.0350055769, -0.0534684248, -0.245674089, 0.0340686217, -0.201907173, 0.276311338, -0.179158643, 0.0, 0.0, 0.0, 0.0) * value;
            result3 += mat4(0.0662128553, 0.292478502, -0.142688468, 0.428049266, -0.292438567, 0.207822204, -0.025454063, -0.101777434, -0.112272128, 0.436069757, -0.108325727, -0.152631626, 0.0, 0.0, 0.0, 0.0) * value;
        }
    }
    {
        ivec2 q = pixel + ivec2(-1, 1);
        if (all(greaterThanEqual(q, ivec2(0))) && all(lessThan(q, source_size))) {
            vec4 value = MAIN_mul * texelFetch(MAIN_raw, ivec2(floor(MAIN_off)) + q, 0);
            result0 += mat4(0.221888587, -0.00719843851, 0.0860264972, 0.339818835, 0.206560403, -0.0787167475, 0.0439803973, 0.071940124, -0.0616022348, -0.123813763, -0.0103341332, 0.0914261565, 0.0, 0.0, 0.0, 0.0) * value;
            result1 += mat4(-0.0046673473, 0.0595671013, -0.105282113, 0.192099556, -0.215222478, 0.27262482, -0.0465763919, -0.0275180954, 0.239807814, 0.278597713, -0.0639765784, 0.138870299, 0.0, 0.0, 0.0, 0.0) * value;
            result2 += mat4(0.153912306, 0.388270885, -0.0555141941, -0.0414835177, -0.114625312, 0.00473592151, -0.11749135, -0.226766109, -0.175456658, 0.106129393, 0.0404413566, -0.0471115522, 0.0, 0.0, 0.0, 0.0) * value;
            result3 += mat4(-0.07932055, 0.131234795, 0.25812912, 0.134117439, 0.0895729885, 0.27856645, -0.172098443, 0.260565102, 0.0245978087, 0.0181924589, -0.129911169, 0.496131688, 0.0, 0.0, 0.0, 0.0) * value;
        }
    }
    {
        ivec2 q = pixel + ivec2(0, -1);
        if (all(greaterThanEqual(q, ivec2(0))) && all(lessThan(q, source_size))) {
            vec4 value = MAIN_mul * texelFetch(MAIN_raw, ivec2(floor(MAIN_off)) + q, 0);
            result0 += mat4(0.0484311841, 0.0779536888, 0.0464050472, 0.530498087, 0.0272333957, 0.0924392045, 0.187594205, 0.0443722643, 0.12595585, 0.241808921, -0.296997219, 0.257875085, 0.0, 0.0, 0.0, 0.0) * value;
            result1 += mat4(-0.060032811, -0.149293303, 0.341926187, 0.130201757, -0.235879362, -0.245602548, 0.193571359, 0.168255195, -0.0144940242, 0.0215304401, 0.359802604, 0.315959275, 0.0, 0.0, 0.0, 0.0) * value;
            result2 += mat4(-0.153214723, -0.175867841, -0.303575814, 0.0825636461, -0.013227812, 0.117968962, -0.0968324468, -0.118843533, -0.141010508, -0.0341000706, -0.205713287, -0.0190475434, 0.0, 0.0, 0.0, 0.0) * value;
            result3 += mat4(0.141624242, 0.0662515163, -0.0958798006, -0.17569232, -0.0121541563, -0.196532801, -0.24869749, -0.0202838164, -0.306527913, -0.100080781, -0.214722425, -0.244643643, 0.0, 0.0, 0.0, 0.0) * value;
        }
    }
    {
        ivec2 q = pixel + ivec2(0, 0);
        if (all(greaterThanEqual(q, ivec2(0))) && all(lessThan(q, source_size))) {
            vec4 value = MAIN_mul * texelFetch(MAIN_raw, ivec2(floor(MAIN_off)) + q, 0);
            result0 += mat4(-0.137071311, -0.0947239473, 0.0892963931, 0.166144684, 0.0432145782, 0.04350622, 0.376399845, 0.232450202, 0.185874179, -0.12599799, 0.146049991, 0.19190149, 0.0, 0.0, 0.0, 0.0) * value;
            result1 += mat4(-0.147899866, -0.0928834379, -0.101512946, -0.108425006, -0.33712253, -0.167769343, -0.169666991, -0.57428354, -0.288194805, -0.50622344, -0.176133692, -0.435509741, 0.0, 0.0, 0.0, 0.0) * value;
            result2 += mat4(-0.324961454, -0.0290043186, 0.175707608, -0.0103788236, -0.117069259, -0.221090376, 0.020788325, -0.0125320246, 0.144997701, -0.359519452, -0.0196779203, -0.0208526943, 0.0, 0.0, 0.0, 0.0) * value;
            result3 += mat4(0.210758418, 0.147973746, 0.103580393, -0.169034928, 0.348864496, 0.0149295721, 0.246540189, 0.451697826, 0.411056161, 0.215707064, -0.0539991111, 0.0687325448, 0.0, 0.0, 0.0, 0.0) * value;
        }
    }
    {
        ivec2 q = pixel + ivec2(0, 1);
        if (all(greaterThanEqual(q, ivec2(0))) && all(lessThan(q, source_size))) {
            vec4 value = MAIN_mul * texelFetch(MAIN_raw, ivec2(floor(MAIN_off)) + q, 0);
            result0 += mat4(-0.246825114, 0.301496148, -0.0886356384, 0.0065302439, -0.377704293, 0.109567203, -0.237788081, -0.102555819, 0.211879671, 0.0736213401, 0.212686598, -0.238794968, 0.0, 0.0, 0.0, 0.0) * value;
            result1 += mat4(-0.260791659, 0.184736446, 0.234711081, 0.0208999272, 0.0371742994, 0.121213749, 0.208470315, -0.115762822, 0.0508183837, 0.256739825, 0.0976100042, -0.0756847039, 0.0, 0.0, 0.0, 0.0) * value;
            result2 += mat4(-0.0443768948, -0.146477818, -0.0146747287, -0.131406784, -0.0347893946, 0.00641106954, 0.0196238961, 0.0513813458, -0.151080772, 0.0287361834, -0.348741561, -0.197347879, 0.0, 0.0, 0.0, 0.0) * value;
            result3 += mat4(-0.169655219, -0.259728521, 0.0917546153, 0.142944202, -0.165718302, -0.253997028, 0.215528816, -0.107122049, 0.24438256, -0.299545676, 0.0565118901, 0.320161611, 0.0, 0.0, 0.0, 0.0) * value;
        }
    }
    {
        ivec2 q = pixel + ivec2(1, -1);
        if (all(greaterThanEqual(q, ivec2(0))) && all(lessThan(q, source_size))) {
            vec4 value = MAIN_mul * texelFetch(MAIN_raw, ivec2(floor(MAIN_off)) + q, 0);
            result0 += mat4(0.0581530109, 0.115647674, -0.237101853, 0.0758199319, -0.0352502465, 0.0927931741, -0.145264402, -0.239928171, -0.0432927832, 0.158800662, 0.0937507078, 0.140364617, 0.0, 0.0, 0.0, 0.0) * value;
            result1 += mat4(0.251074791, -0.124339059, 0.0107208025, -0.132041067, 0.443913847, -0.100561433, 0.0335341506, 0.00674968911, 0.181873575, -0.296901524, -0.228497595, -0.131547853, 0.0, 0.0, 0.0, 0.0) * value;
            result2 += mat4(-0.246458992, 0.0312824212, -0.25280571, -0.00902373623, 0.142593145, -0.0240160413, -0.205577403, -0.13090232, -0.55039382, 0.258923888, -0.227780223, -0.0532293655, 0.0, 0.0, 0.0, 0.0) * value;
            result3 += mat4(-0.270105898, 0.15018791, -0.37036401, 0.114544958, -0.00693120435, -0.297876418, -0.191721886, 0.0875167325, -0.054920245, 0.0307797566, 0.0794634372, -0.161311522, 0.0, 0.0, 0.0, 0.0) * value;
        }
    }
    {
        ivec2 q = pixel + ivec2(1, 0);
        if (all(greaterThanEqual(q, ivec2(0))) && all(lessThan(q, source_size))) {
            vec4 value = MAIN_mul * texelFetch(MAIN_raw, ivec2(floor(MAIN_off)) + q, 0);
            result0 += mat4(0.0889271498, -0.0478051975, -0.0462968722, 0.0309975855, 0.301306874, 0.299500644, -0.032931935, -0.00648006145, 0.164377347, 0.329602867, 0.00691781612, 0.382026851, 0.0, 0.0, 0.0, 0.0) * value;
            result1 += mat4(0.191183254, 0.0435704626, -0.0219606087, -0.270088434, -0.120236434, 0.36484018, 0.0633437112, -0.117894858, 0.392527699, 0.169537172, 0.135241404, -0.213690221, 0.0, 0.0, 0.0, 0.0) * value;
            result2 += mat4(-0.413023382, -0.215800002, 0.193696231, 0.148429647, -0.246213123, -0.328029364, 0.205388814, 0.4057464, 0.0733773559, 0.117469266, 0.0586052798, 0.0716982484, 0.0, 0.0, 0.0, 0.0) * value;
            result3 += mat4(0.0208755452, -0.265464723, -0.296912342, 0.0315829329, 0.026544854, 0.109866664, 0.0786128193, 0.168190658, -0.315188348, -0.0247167032, -0.0284565799, 0.237966597, 0.0, 0.0, 0.0, 0.0) * value;
        }
    }
    {
        ivec2 q = pixel + ivec2(1, 1);
        if (all(greaterThanEqual(q, ivec2(0))) && all(lessThan(q, source_size))) {
            vec4 value = MAIN_mul * texelFetch(MAIN_raw, ivec2(floor(MAIN_off)) + q, 0);
            result0 += mat4(0.0332883224, -0.154979259, 0.277847499, -0.245832592, 0.306545138, -0.224218056, -0.0885433853, 0.0177907161, 0.33138594, -0.264479935, -0.0259960797, -0.118701763, 0.0, 0.0, 0.0, 0.0) * value;
            result1 += mat4(0.126090869, 0.0962178707, -0.174739689, 0.0799500719, -0.0146657676, -0.195277318, -0.125287831, 0.293162704, 0.211389512, 0.200536668, 0.108612724, 0.209330663, 0.0, 0.0, 0.0, 0.0) * value;
            result2 += mat4(0.25856024, 0.0406333171, -0.0724977553, 0.00509115076, 0.0916533694, 0.057679791, 0.195497781, 0.11064373, 0.0631853715, 0.190707043, 0.161364391, 0.0780191422, 0.0, 0.0, 0.0, 0.0) * value;
            result3 += mat4(0.175930724, -0.00622611959, -0.0194020756, -0.0168523956, -0.0486258194, 0.229163289, -0.103302315, -0.12748912, -0.138320163, 0.0413796641, 0.253695667, -0.0420400277, 0.0, 0.0, 0.0, 0.0) * value;
        }
    }
    result0 += vec4(-0.0709387437, -0.0545612462, 0.0347614139, 0.0752558634);
    result1 += vec4(0.0490313768, -0.01609548, -0.0385777019, -0.0689098164);
    result2 += vec4(0.144670188, -0.132865921, -0.0275422037, 0.119075663);
    result3 += vec4(0.00811110996, -0.0734792724, 0.0618209541, 0.0380433314);
    imageStore(out_image, ivec2(pixel.x * 2 + 0, pixel.y * 2 + 0), result0);
    imageStore(out_image, ivec2(pixel.x * 2 + 1, pixel.y * 2 + 0), result1);
    imageStore(out_image, ivec2(pixel.x * 2 + 0, pixel.y * 2 + 1), result2);
    imageStore(out_image, ivec2(pixel.x * 2 + 1, pixel.y * 2 + 1), result3);
}

//!HOOK MAIN
//!BIND websr_xs_stem
//!SAVE websr_xs_depthwise
//!DESC [WebSR_CNN_XS_x2] CReLU depthwise 3x3
//!WIDTH MAIN.w 2 *
//!HEIGHT MAIN.h 2 *
//!WHEN OUTPUT.w HOOKED.w 1.2 * > OUTPUT.h HOOKED.h 1.2 * > *
//!COMPONENTS 4
//!COMPUTE 16 16 8 8

void hook() {
    ivec2 pixel = ivec2(gl_GlobalInvocationID.xy);
    ivec2 packed_size = imageSize(out_image);
    ivec2 source_size = packed_size / ivec2(2, 2);
    if (any(greaterThanEqual(pixel, source_size))) return;
    vec4 result0 = vec4(0.0);
    vec4 result1 = vec4(0.0);
    vec4 result2 = vec4(0.0);
    vec4 result3 = vec4(0.0);
    {
        ivec2 q = pixel + ivec2(-1, -1);
        if (all(greaterThanEqual(q, ivec2(0))) && all(lessThan(q, source_size))) {
            vec4 value0 = websr_xs_stem_mul * texelFetch(websr_xs_stem_raw, ivec2(floor(websr_xs_stem_off)) + ivec2(q.x * 2 + 0, q.y * 2 + 0), 0);
            result0 += vec4(-0.308222771, 0.598207593, 0.0851987302, 0.515216827) * max(value0, vec4(0.0));
            result0 += vec4(0.0161481816, -1.01775336, -0.13070412, 0.0277995504) * max(-value0, vec4(0.0));
            vec4 value1 = websr_xs_stem_mul * texelFetch(websr_xs_stem_raw, ivec2(floor(websr_xs_stem_off)) + ivec2(q.x * 2 + 1, q.y * 2 + 0), 0);
            result1 += vec4(0.115187451, 0.0559947081, 0.484502941, 0.0729608312) * max(value1, vec4(0.0));
            result1 += vec4(-0.364937514, 0.120549217, 0.162758306, -0.296865791) * max(-value1, vec4(0.0));
            vec4 value2 = websr_xs_stem_mul * texelFetch(websr_xs_stem_raw, ivec2(floor(websr_xs_stem_off)) + ivec2(q.x * 2 + 0, q.y * 2 + 1), 0);
            result2 += vec4(0.86669594, 0.189706385, 0.0963895693, 0.0701936632) * max(value2, vec4(0.0));
            result2 += vec4(0.171961293, -0.259787887, 0.568807185, -0.206071541) * max(-value2, vec4(0.0));
            vec4 value3 = websr_xs_stem_mul * texelFetch(websr_xs_stem_raw, ivec2(floor(websr_xs_stem_off)) + ivec2(q.x * 2 + 1, q.y * 2 + 1), 0);
            result3 += vec4(-0.0627599955, -0.179914728, -0.268259972, 0.547768772) * max(value3, vec4(0.0));
            result3 += vec4(0.048990909, -0.0172775947, -0.298675835, -0.314764649) * max(-value3, vec4(0.0));
        }
    }
    {
        ivec2 q = pixel + ivec2(-1, 0);
        if (all(greaterThanEqual(q, ivec2(0))) && all(lessThan(q, source_size))) {
            vec4 value0 = websr_xs_stem_mul * texelFetch(websr_xs_stem_raw, ivec2(floor(websr_xs_stem_off)) + ivec2(q.x * 2 + 0, q.y * 2 + 0), 0);
            result0 += vec4(-0.236543506, -0.236818314, 0.167453289, -0.373555183) * max(value0, vec4(0.0));
            result0 += vec4(-0.226459742, 0.877367377, 0.0911568031, -0.416873008) * max(-value0, vec4(0.0));
            vec4 value1 = websr_xs_stem_mul * texelFetch(websr_xs_stem_raw, ivec2(floor(websr_xs_stem_off)) + ivec2(q.x * 2 + 1, q.y * 2 + 0), 0);
            result1 += vec4(-0.065729633, -0.0901125818, 0.744558692, 0.0765330046) * max(value1, vec4(0.0));
            result1 += vec4(0.331577092, 0.232343614, -0.110912673, 0.178498238) * max(-value1, vec4(0.0));
            vec4 value2 = websr_xs_stem_mul * texelFetch(websr_xs_stem_raw, ivec2(floor(websr_xs_stem_off)) + ivec2(q.x * 2 + 0, q.y * 2 + 1), 0);
            result2 += vec4(-0.420951307, -0.149652496, 0.837738633, -0.327230543) * max(value2, vec4(0.0));
            result2 += vec4(-0.674761832, 0.308923423, -0.0819860101, 0.47674799) * max(-value2, vec4(0.0));
            vec4 value3 = websr_xs_stem_mul * texelFetch(websr_xs_stem_raw, ivec2(floor(websr_xs_stem_off)) + ivec2(q.x * 2 + 1, q.y * 2 + 1), 0);
            result3 += vec4(-0.879405797, 0.228035033, 0.792184651, -0.406533211) * max(value3, vec4(0.0));
            result3 += vec4(0.488373071, -0.156170487, -0.171277776, 0.827740908) * max(-value3, vec4(0.0));
        }
    }
    {
        ivec2 q = pixel + ivec2(-1, 1);
        if (all(greaterThanEqual(q, ivec2(0))) && all(lessThan(q, source_size))) {
            vec4 value0 = websr_xs_stem_mul * texelFetch(websr_xs_stem_raw, ivec2(floor(websr_xs_stem_off)) + ivec2(q.x * 2 + 0, q.y * 2 + 0), 0);
            result0 += vec4(-0.244623467, -0.278511584, 0.0474796183, -0.618089139) * max(value0, vec4(0.0));
            result0 += vec4(0.343783319, -0.226319417, -0.224527732, -0.175356835) * max(-value0, vec4(0.0));
            vec4 value1 = websr_xs_stem_mul * texelFetch(websr_xs_stem_raw, ivec2(floor(websr_xs_stem_off)) + ivec2(q.x * 2 + 1, q.y * 2 + 0), 0);
            result1 += vec4(-0.278244257, 0.0457691886, 0.423056364, 0.0837929472) * max(value1, vec4(0.0));
            result1 += vec4(-0.0251879655, -0.116406068, 0.517662048, 0.184059694) * max(-value1, vec4(0.0));
            vec4 value2 = websr_xs_stem_mul * texelFetch(websr_xs_stem_raw, ivec2(floor(websr_xs_stem_off)) + ivec2(q.x * 2 + 0, q.y * 2 + 1), 0);
            result2 += vec4(-0.0826063827, -0.912062347, -0.990113497, 0.050447572) * max(value2, vec4(0.0));
            result2 += vec4(-0.275703669, -0.087937586, -0.291241825, -0.331417739) * max(-value2, vec4(0.0));
            vec4 value3 = websr_xs_stem_mul * texelFetch(websr_xs_stem_raw, ivec2(floor(websr_xs_stem_off)) + ivec2(q.x * 2 + 1, q.y * 2 + 1), 0);
            result3 += vec4(0.0732844099, 0.13870284, -0.45739761, 0.568964243) * max(value3, vec4(0.0));
            result3 += vec4(0.747221351, -0.0888842419, -0.538356423, -0.650561571) * max(-value3, vec4(0.0));
        }
    }
    {
        ivec2 q = pixel + ivec2(0, -1);
        if (all(greaterThanEqual(q, ivec2(0))) && all(lessThan(q, source_size))) {
            vec4 value0 = websr_xs_stem_mul * texelFetch(websr_xs_stem_raw, ivec2(floor(websr_xs_stem_off)) + ivec2(q.x * 2 + 0, q.y * 2 + 0), 0);
            result0 += vec4(0.0618740693, -0.41824472, 0.231835395, 0.227146536) * max(value0, vec4(0.0));
            result0 += vec4(0.677242875, 0.13220489, 0.0631147623, -0.106281236) * max(-value0, vec4(0.0));
            vec4 value1 = websr_xs_stem_mul * texelFetch(websr_xs_stem_raw, ivec2(floor(websr_xs_stem_off)) + ivec2(q.x * 2 + 1, q.y * 2 + 0), 0);
            result1 += vec4(-0.166843832, 0.00599893602, -0.419595867, 0.184008315) * max(value1, vec4(0.0));
            result1 += vec4(0.330876857, -1.02613974, -0.0605584271, -0.123324275) * max(-value1, vec4(0.0));
            vec4 value2 = websr_xs_stem_mul * texelFetch(websr_xs_stem_raw, ivec2(floor(websr_xs_stem_off)) + ivec2(q.x * 2 + 0, q.y * 2 + 1), 0);
            result2 += vec4(0.365157187, 0.201022252, 0.0775056556, 0.194818109) * max(value2, vec4(0.0));
            result2 += vec4(-0.42367214, 0.296770602, 0.503720045, -0.150837198) * max(-value2, vec4(0.0));
            vec4 value3 = websr_xs_stem_mul * texelFetch(websr_xs_stem_raw, ivec2(floor(websr_xs_stem_off)) + ivec2(q.x * 2 + 1, q.y * 2 + 1), 0);
            result3 += vec4(0.138522804, 0.420568943, -0.603329837, -0.311408788) * max(value3, vec4(0.0));
            result3 += vec4(-0.630939245, 0.193711162, 0.36066553, -0.810176373) * max(-value3, vec4(0.0));
        }
    }
    {
        ivec2 q = pixel + ivec2(0, 0);
        if (all(greaterThanEqual(q, ivec2(0))) && all(lessThan(q, source_size))) {
            vec4 value0 = websr_xs_stem_mul * texelFetch(websr_xs_stem_raw, ivec2(floor(websr_xs_stem_off)) + ivec2(q.x * 2 + 0, q.y * 2 + 0), 0);
            result0 += vec4(0.14687033, -0.172744259, -0.0171938408, -0.146513864) * max(value0, vec4(0.0));
            result0 += vec4(0.960200727, 0.508411169, 0.441172957, 0.601796746) * max(-value0, vec4(0.0));
            vec4 value1 = websr_xs_stem_mul * texelFetch(websr_xs_stem_raw, ivec2(floor(websr_xs_stem_off)) + ivec2(q.x * 2 + 1, q.y * 2 + 0), 0);
            result1 += vec4(0.326150715, -0.0616392083, -0.12930572, 0.24496749) * max(value1, vec4(0.0));
            result1 += vec4(0.0237165093, 0.458282381, -0.346759766, 0.500799894) * max(-value1, vec4(0.0));
            vec4 value2 = websr_xs_stem_mul * texelFetch(websr_xs_stem_raw, ivec2(floor(websr_xs_stem_off)) + ivec2(q.x * 2 + 0, q.y * 2 + 1), 0);
            result2 += vec4(0.44695282, -0.227762803, 0.130876914, 0.1957964) * max(value2, vec4(0.0));
            result2 += vec4(-0.227405369, 0.608099818, -0.0306682456, 0.41501832) * max(-value2, vec4(0.0));
            vec4 value3 = websr_xs_stem_mul * texelFetch(websr_xs_stem_raw, ivec2(floor(websr_xs_stem_off)) + ivec2(q.x * 2 + 1, q.y * 2 + 1), 0);
            result3 += vec4(0.256888509, -0.457787007, 0.24053131, 0.410802603) * max(value3, vec4(0.0));
            result3 += vec4(-0.537550151, 0.366912782, 0.276399046, 0.302773327) * max(-value3, vec4(0.0));
        }
    }
    {
        ivec2 q = pixel + ivec2(0, 1);
        if (all(greaterThanEqual(q, ivec2(0))) && all(lessThan(q, source_size))) {
            vec4 value0 = websr_xs_stem_mul * texelFetch(websr_xs_stem_raw, ivec2(floor(websr_xs_stem_off)) + ivec2(q.x * 2 + 0, q.y * 2 + 0), 0);
            result0 += vec4(-0.252046287, -0.421175629, -0.426655442, 0.151010066) * max(value0, vec4(0.0));
            result0 += vec4(0.323521525, 0.748305559, 0.243781656, 0.122571357) * max(-value0, vec4(0.0));
            vec4 value1 = websr_xs_stem_mul * texelFetch(websr_xs_stem_raw, ivec2(floor(websr_xs_stem_off)) + ivec2(q.x * 2 + 1, q.y * 2 + 0), 0);
            result1 += vec4(0.259086967, 0.452153593, -0.548083484, -0.479951948) * max(value1, vec4(0.0));
            result1 += vec4(-0.202071428, -0.441611618, -0.0146084009, 0.0190299433) * max(-value1, vec4(0.0));
            vec4 value2 = websr_xs_stem_mul * texelFetch(websr_xs_stem_raw, ivec2(floor(websr_xs_stem_off)) + ivec2(q.x * 2 + 0, q.y * 2 + 1), 0);
            result2 += vec4(0.560011029, -0.332733512, -0.548335493, -0.235699743) * max(value2, vec4(0.0));
            result2 += vec4(0.46285072, 0.0683017299, -0.374653488, 0.021110205) * max(-value2, vec4(0.0));
            vec4 value3 = websr_xs_stem_mul * texelFetch(websr_xs_stem_raw, ivec2(floor(websr_xs_stem_off)) + ivec2(q.x * 2 + 1, q.y * 2 + 1), 0);
            result3 += vec4(-0.641026795, 0.329666883, 0.115160383, 0.117438063) * max(value3, vec4(0.0));
            result3 += vec4(0.540253639, 0.168408364, -0.0689500347, 0.0716131926) * max(-value3, vec4(0.0));
        }
    }
    {
        ivec2 q = pixel + ivec2(1, -1);
        if (all(greaterThanEqual(q, ivec2(0))) && all(lessThan(q, source_size))) {
            vec4 value0 = websr_xs_stem_mul * texelFetch(websr_xs_stem_raw, ivec2(floor(websr_xs_stem_off)) + ivec2(q.x * 2 + 0, q.y * 2 + 0), 0);
            result0 += vec4(0.485159278, 0.0185841452, -0.412288725, 0.492816538) * max(value0, vec4(0.0));
            result0 += vec4(-0.755074322, -0.31683442, -0.170753628, -0.32857424) * max(-value0, vec4(0.0));
            vec4 value1 = websr_xs_stem_mul * texelFetch(websr_xs_stem_raw, ivec2(floor(websr_xs_stem_off)) + ivec2(q.x * 2 + 1, q.y * 2 + 0), 0);
            result1 += vec4(-0.147432327, 0.291816264, -0.306276888, 0.203269184) * max(value1, vec4(0.0));
            result1 += vec4(0.927917302, -0.159148961, -0.307242334, -0.161552012) * max(-value1, vec4(0.0));
            vec4 value2 = websr_xs_stem_mul * texelFetch(websr_xs_stem_raw, ivec2(floor(websr_xs_stem_off)) + ivec2(q.x * 2 + 0, q.y * 2 + 1), 0);
            result2 += vec4(-0.452490419, -0.00530016981, 0.906965733, -0.618116796) * max(value2, vec4(0.0));
            result2 += vec4(-0.114672288, -0.42003268, -0.46175915, 0.458752394) * max(-value2, vec4(0.0));
            vec4 value3 = websr_xs_stem_mul * texelFetch(websr_xs_stem_raw, ivec2(floor(websr_xs_stem_off)) + ivec2(q.x * 2 + 1, q.y * 2 + 1), 0);
            result3 += vec4(-0.446219951, -0.37570405, -0.100509726, 0.501625061) * max(value3, vec4(0.0));
            result3 += vec4(-0.322558373, -0.199733332, -0.246115282, -0.295676827) * max(-value3, vec4(0.0));
        }
    }
    {
        ivec2 q = pixel + ivec2(1, 0);
        if (all(greaterThanEqual(q, ivec2(0))) && all(lessThan(q, source_size))) {
            vec4 value0 = websr_xs_stem_mul * texelFetch(websr_xs_stem_raw, ivec2(floor(websr_xs_stem_off)) + ivec2(q.x * 2 + 0, q.y * 2 + 0), 0);
            result0 += vec4(0.551787555, 0.115099438, 0.457618088, 0.398281306) * max(value0, vec4(0.0));
            result0 += vec4(-0.205817923, -0.392081529, 0.254749149, -0.214653969) * max(-value0, vec4(0.0));
            vec4 value1 = websr_xs_stem_mul * texelFetch(websr_xs_stem_raw, ivec2(floor(websr_xs_stem_off)) + ivec2(q.x * 2 + 1, q.y * 2 + 0), 0);
            result1 += vec4(-0.724463642, -0.489483893, -0.608254969, 0.0663634613) * max(value1, vec4(0.0));
            result1 += vec4(0.338879704, 0.369922459, 0.268950105, -0.151578665) * max(-value1, vec4(0.0));
            vec4 value2 = websr_xs_stem_mul * texelFetch(websr_xs_stem_raw, ivec2(floor(websr_xs_stem_off)) + ivec2(q.x * 2 + 0, q.y * 2 + 1), 0);
            result2 += vec4(-0.19504644, -0.408297688, -0.381402135, -0.731997609) * max(value2, vec4(0.0));
            result2 += vec4(0.213314071, 0.00364021119, 0.430792123, -0.485800415) * max(-value2, vec4(0.0));
            vec4 value3 = websr_xs_stem_mul * texelFetch(websr_xs_stem_raw, ivec2(floor(websr_xs_stem_off)) + ivec2(q.x * 2 + 1, q.y * 2 + 1), 0);
            result3 += vec4(-0.21486637, -0.161093816, 0.384963632, 0.502052784) * max(value3, vec4(0.0));
            result3 += vec4(0.0286802296, -0.52879256, 0.340191931, 0.407761753) * max(-value3, vec4(0.0));
        }
    }
    {
        ivec2 q = pixel + ivec2(1, 1);
        if (all(greaterThanEqual(q, ivec2(0))) && all(lessThan(q, source_size))) {
            vec4 value0 = websr_xs_stem_mul * texelFetch(websr_xs_stem_raw, ivec2(floor(websr_xs_stem_off)) + ivec2(q.x * 2 + 0, q.y * 2 + 0), 0);
            result0 += vec4(0.443765253, 0.20185183, -0.134504482, 0.235842556) * max(value0, vec4(0.0));
            result0 += vec4(-0.510940552, -0.0782102644, -1.02498996, -0.10040471) * max(-value0, vec4(0.0));
            vec4 value1 = websr_xs_stem_mul * texelFetch(websr_xs_stem_raw, ivec2(floor(websr_xs_stem_off)) + ivec2(q.x * 2 + 1, q.y * 2 + 0), 0);
            result1 += vec4(0.00964101776, 0.00898455922, -0.767414749, 0.80939436) * max(value1, vec4(0.0));
            result1 += vec4(1.21583104, -0.0686178282, -0.661647797, -0.300325066) * max(-value1, vec4(0.0));
            vec4 value2 = websr_xs_stem_mul * texelFetch(websr_xs_stem_raw, ivec2(floor(websr_xs_stem_off)) + ivec2(q.x * 2 + 0, q.y * 2 + 1), 0);
            result2 += vec4(-0.613743424, -0.421632379, 0.146362245, 0.0490494072) * max(value2, vec4(0.0));
            result2 += vec4(0.29177919, -0.402324229, 0.0319914408, 0.22518155) * max(-value2, vec4(0.0));
            vec4 value3 = websr_xs_stem_mul * texelFetch(websr_xs_stem_raw, ivec2(floor(websr_xs_stem_off)) + ivec2(q.x * 2 + 1, q.y * 2 + 1), 0);
            result3 += vec4(0.251792222, 0.189318329, -0.0246645231, -0.545648992) * max(value3, vec4(0.0));
            result3 += vec4(-0.057001058, -0.0803145692, 0.0872806907, -0.305436254) * max(-value3, vec4(0.0));
        }
    }
    result0 += vec4(0.0465129204, 0.00249249768, 0.00420237705, -0.0729971603);
    result1 += vec4(-0.00644068979, 0.0474126115, 0.0381946303, -0.104901262);
    result2 += vec4(0.00811061356, 0.0814564899, 0.0690146387, -0.000159681033);
    result3 += vec4(0.121742427, -0.0522947945, -0.00187940092, -0.0436608978);
    imageStore(out_image, ivec2(pixel.x * 2 + 0, pixel.y * 2 + 0), result0);
    imageStore(out_image, ivec2(pixel.x * 2 + 1, pixel.y * 2 + 0), result1);
    imageStore(out_image, ivec2(pixel.x * 2 + 0, pixel.y * 2 + 1), result2);
    imageStore(out_image, ivec2(pixel.x * 2 + 1, pixel.y * 2 + 1), result3);
}

//!HOOK MAIN
//!BIND websr_xs_depthwise
//!SAVE websr_xs_pointwise
//!DESC [WebSR_CNN_XS_x2] CReLU pointwise 1x1
//!WIDTH MAIN.w 2 *
//!HEIGHT MAIN.h 2 *
//!WHEN OUTPUT.w HOOKED.w 1.2 * > OUTPUT.h HOOKED.h 1.2 * > *
//!COMPONENTS 4
//!COMPUTE 16 16 8 8

void hook() {
    ivec2 pixel = ivec2(gl_GlobalInvocationID.xy);
    ivec2 packed_size = imageSize(out_image);
    ivec2 source_size = packed_size / ivec2(2, 2);
    if (any(greaterThanEqual(pixel, source_size))) return;
    vec4 result0 = vec4(0.0);
    vec4 result1 = vec4(0.0);
    vec4 result2 = vec4(0.0);
    vec4 result3 = vec4(0.0);
    vec4 value0 = websr_xs_depthwise_mul * texelFetch(websr_xs_depthwise_raw, ivec2(floor(websr_xs_depthwise_off)) + ivec2(pixel.x * 2 + 0, pixel.y * 2 + 0), 0);
    vec4 positive0 = max(value0, vec4(0.0));
    vec4 negative0 = max(-value0, vec4(0.0));
    result0 += mat4(-0.0153739369, -0.0252499878, -0.0277507287, -0.0661996379, 0.0423614793, 0.113423891, -0.137667015, -0.0410283916, -0.198149264, -0.141061589, 0.0473493785, 0.156197041, -0.0465801358, 0.0229546707, -0.068885982, 0.0135425432) * positive0;
    result0 += mat4(-0.0266545136, 0.0520340614, -0.0106075602, 0.0895129368, -0.0355513208, 0.103658997, 0.065670833, 0.167900786, 0.105147675, 0.11548125, 0.0766989514, 0.0515506342, -0.0239543393, -0.0324544571, -0.00668002479, -0.0262141377) * negative0;
    result1 += mat4(-0.0230147894, -0.0293135252, -0.0340883918, -0.0702632219, 0.0396317989, 0.116718672, -0.144135743, -0.0419383012, -0.179955959, -0.12529017, 0.0697704107, 0.178398967, -0.0507688783, 0.0213938076, -0.0748703554, 0.0106359292) * positive0;
    result1 += mat4(-0.00456993049, 0.0703784451, 0.0101344362, 0.107500769, -0.018484829, 0.123197064, 0.0883065611, 0.190950722, 0.106417447, 0.109584816, 0.0697404891, 0.0378353223, -0.00406239973, -0.0231905319, 0.00675015384, -0.0215499531) * negative0;
    result2 += mat4(-0.0250137784, -0.0311651379, -0.0357072316, -0.0696736276, -0.0021969825, 0.0674739853, -0.180208847, -0.0858908221, -0.141638875, -0.0803844705, 0.103161782, 0.216024339, -0.0581194274, 0.00920287799, -0.0820124745, -0.00236166175) * positive0;
    result2 += mat4(-0.00436336733, 0.0720044076, 0.0103756683, 0.107464775, -0.0200067367, 0.121902898, 0.0810323358, 0.186621889, 0.110831402, 0.117101453, 0.0752179176, 0.046339646, 0.00853257161, -0.00232083164, 0.0190437362, -0.00366242533) * negative0;
    result3 += mat4(0.000792441075, 0.000473820255, 0.00100067095, -0.000638059457, -0.000307646231, 3.10555806e-05, 0.000704872189, 0.000533677172, 0.00067602162, -0.000148935986, -0.000697840471, 0.000168067578, 0.00268057641, -0.000365203829, 0.000472860964, -0.00108057749) * positive0;
    result3 += mat4(-0.00173868868, 0.000983069651, -1.06616471e-05, 0.000110080611, 0.00173323764, -0.00165034842, 0.000326356036, -0.000499335176, 0.00073353725, -0.000844738854, -0.00039913159, 0.0014105431, 0.000993864727, -0.0017777601, -0.000545810384, 0.000909736322) * negative0;
    vec4 value1 = websr_xs_depthwise_mul * texelFetch(websr_xs_depthwise_raw, ivec2(floor(websr_xs_depthwise_off)) + ivec2(pixel.x * 2 + 1, pixel.y * 2 + 0), 0);
    vec4 positive1 = max(value1, vec4(0.0));
    vec4 negative1 = max(-value1, vec4(0.0));
    result0 += mat4(0.0403575189, -0.0326209366, 0.0190268029, -0.0513289757, 0.0922442228, 0.116507754, -0.125703961, -0.126812637, -0.03550639, -0.0227090716, -0.0192205999, 0.0130426679, -0.0885215998, 0.0388841517, -0.0207305476, 0.0571074896) * positive1;
    result0 += mat4(0.108054787, 0.00501986081, 0.119159721, 0.0339327566, 0.00530957105, 0.00889490638, -0.0977788419, -0.0816332176, 0.103143796, -0.0746185705, 0.0843417197, -0.0753867552, -0.00380994636, -0.108932845, -0.20194827, -0.196477383) * negative1;
    result1 += mat4(0.0299258865, -0.0427995436, 0.00812120829, -0.061780341, 0.077732265, 0.0999877378, -0.152836829, -0.157084033, -0.0278403964, -0.0179523211, -0.0115165524, 0.018481981, -0.127128497, 0.00706769107, -0.0558125712, 0.0254662037) * positive1;
    result1 += mat4(0.110693723, -0.000364980515, 0.121670596, 0.028802447, -0.0009875783, 0.00592127163, -0.107236534, -0.0878547654, 0.107164711, -0.0758063346, 0.0867577717, -0.0774612129, 0.0159046557, -0.092442371, -0.192584023, -0.184627429) * negative1;
    result2 += mat4(0.0300241318, -0.0419728048, 0.00944909453, -0.0596759692, 0.0718981549, 0.0956992507, -0.14801456, -0.150325179, -0.00184873142, 0.0082474798, 0.0178966355, 0.0463692024, -0.10881386, 0.0283930991, -0.0412677005, 0.0470212847) * positive1;
    result2 += mat4(0.119455181, 0.0200394839, 0.132509217, 0.0504423156, 0.00790752657, 0.0121534066, -0.0900202543, -0.0730974823, 0.109640844, -0.063807711, 0.0913386792, -0.0646347404, -0.00934530515, -0.121050388, -0.208210498, -0.209847152) * negative1;
    result3 += mat4(-0.000870776945, -0.00181563874, -0.000656653254, 0.000865267066, 3.610567e-05, 0.00111294072, -0.000867815223, 0.000982319587, 0.00109897554, 0.00117160694, -0.000104315768, 0.000724041718, -0.000280021311, -0.00171794917, 0.000975555857, 0.000133016365) * positive1;
    result3 += mat4(8.0196578e-06, 0.00167975086, -0.000949276029, 0.000836045656, -0.000283455884, -0.000307568116, -0.000582637731, -0.000454668712, -0.00107105053, 0.000178182643, 0.000608481641, -0.00014347308, -0.000395345705, 0.000305980677, 0.00185866642, 0.000108895038) * negative1;
    vec4 value2 = websr_xs_depthwise_mul * texelFetch(websr_xs_depthwise_raw, ivec2(floor(websr_xs_depthwise_off)) + ivec2(pixel.x * 2 + 0, pixel.y * 2 + 1), 0);
    vec4 positive2 = max(value2, vec4(0.0));
    vec4 negative2 = max(-value2, vec4(0.0));
    result0 += mat4(-0.0774322227, -0.0670780912, -0.0476882979, 0.00845086016, 0.114682242, 0.0711097047, 0.0443183333, 0.0822351202, -0.111825757, -0.120928004, 0.0332484618, -0.00195166329, -0.0723148063, -0.0919735655, -0.111315653, -0.208091781) * positive2;
    result0 += mat4(0.101298697, 0.0350669734, 0.0426606648, -0.0350706801, 0.137261093, 0.113216102, 0.110637695, 0.0154416291, 0.0579185411, 0.0344069004, -0.176041305, -0.182406574, -0.00489915116, 0.0308383387, 0.0204791036, 0.0739486367) * negative2;
    result1 += mat4(-0.0754133835, -0.0675405711, -0.0434820987, 0.0108392769, 0.13052386, 0.0891940594, 0.0601322129, 0.102630645, -0.117018677, -0.127898753, 0.0354980156, -0.00244075432, -0.0708988458, -0.101414651, -0.114710689, -0.225057214) * positive2;
    result1 += mat4(0.0952874646, 0.0318908803, 0.0391364507, -0.0363312028, 0.134027243, 0.108712196, 0.110466078, 0.0105469171, 0.070529066, 0.0431610271, -0.170291081, -0.179298699, -0.0187225044, 0.0206417758, 0.00617990922, 0.0646780357) * negative2;
    result2 += mat4(-0.0678567141, -0.0597024821, -0.04130622, 0.0111860307, 0.078291744, 0.0258424729, 0.007646563, 0.0357725285, -0.0837727636, -0.094878979, 0.061304111, 0.0248292554, -0.0540916957, -0.0656147003, -0.090939559, -0.179423064) * positive2;
    result2 += mat4(0.0950074866, 0.0299730096, 0.0406188779, -0.0345564559, 0.133261472, 0.110017307, 0.111317396, 0.0168426353, 0.0592871644, 0.0345002711, -0.17206566, -0.180346131, -0.0114950873, 0.0196693838, 0.0134275816, 0.0623743199) * negative2;
    result3 += mat4(0.000531093159, 0.00102398917, -0.000882922031, -0.000627750414, 0.000532043865, -0.0010365824, -0.000706257881, -0.000145917918, -0.00158530218, -0.00199780054, -0.00127999985, -0.000423596939, 0.00242204079, 0.00150878984, 0.000135929018, -0.00148816837) * positive2;
    result3 += mat4(0.00072410563, 0.000646975474, -0.00204939931, 0.00069148402, 0.00113498035, 0.00130009337, 0.00122044829, 0.000433874811, 0.000137264185, 0.000643098261, 0.00137512432, 0.000164700614, -0.000283240748, -0.0013191594, 0.000496965717, 0.000929924659) * negative2;
    vec4 value3 = websr_xs_depthwise_mul * texelFetch(websr_xs_depthwise_raw, ivec2(floor(websr_xs_depthwise_off)) + ivec2(pixel.x * 2 + 1, pixel.y * 2 + 1), 0);
    vec4 positive3 = max(value3, vec4(0.0));
    vec4 negative3 = max(-value3, vec4(0.0));
    result0 += mat4(0.103109375, 0.196812719, -0.0186708663, 0.0613306612, -0.1891689, -0.0964208618, -0.134269044, -0.0186573695, -0.125929639, -0.128473595, -0.0975199789, -0.161330462, -0.0507966243, -0.0360063799, 0.0116787162, 0.044440046) * positive3;
    result0 += mat4(0.0201820787, -0.0242026802, 0.10826052, 0.0474242046, 0.116877966, 0.019890137, 0.155893847, 0.0209378581, 0.128875241, 0.0881137103, 0.0723812655, 0.11162468, 0.0454686098, -0.00230891141, 0.0669566244, 0.057060834) * negative3;
    result1 += mat4(0.0850853771, 0.183139175, -0.0372570939, 0.0460172035, -0.221481383, -0.122700922, -0.161314651, -0.0393679552, -0.128037363, -0.133541182, -0.0950700566, -0.161242351, -0.0443597175, -0.0270321276, 0.0216315575, 0.0575823374) * positive3;
    result1 += mat4(0.0181619078, -0.027850518, 0.105490513, 0.0428558849, 0.143796891, 0.0413132459, 0.181378588, 0.0405462831, 0.103177853, 0.0665565655, 0.0395664833, 0.0861434489, 0.0462078154, -0.00574391894, 0.0675362796, 0.0583693534) * negative3;
    result2 += mat4(0.143531695, 0.235047296, 0.0363312848, 0.115293398, -0.188779727, -0.100157931, -0.130962729, -0.0185588878, -0.0771702901, -0.0826918334, -0.0424032062, -0.106555283, -0.0456384756, -0.0333538726, 0.0165319275, 0.0466867611) * positive3;
    result2 += mat4(-0.00237468956, -0.0473790579, 0.0772069767, 0.0155441053, 0.135533482, 0.0441420823, 0.172582313, 0.0424501374, 0.0528786965, 0.0141505133, -0.0121054444, 0.0266299602, 0.0565240048, 0.00703714276, 0.0837007016, 0.071863085) * negative3;
    result3 += mat4(0.00047723038, 0.000196526395, -0.000281071174, 0.000858206477, 0.000595675083, 0.00106854877, 0.0017253462, 0.00303512136, 0.0002792663, 0.000485088385, 0.000126994943, -0.00114875392, 0.000239329311, 5.96229029e-06, -0.000881029293, 0.000227098368) * positive3;
    result3 += mat4(0.000844977738, -0.000569389667, -0.000505009259, 0.000431129913, -0.00166517112, -0.0018995991, 0.00131032371, -0.00224063778, 0.000901337946, 0.00025208178, -8.34401217e-05, 0.000347939611, 0.000292005396, 0.00072485843, 0.000215789172, -0.0014978504) * negative3;
    result0 += vec4(-0.0200638119, -0.0108046504, 0.0135295819, 0.00297601265);
    result1 += vec4(-0.0220343284, -0.0127641205, 0.0127016231, 0.00132713548);
    result2 += vec4(-0.0230162237, -0.0115808444, 0.00929281767, 0.00106185907);
    result3 += vec4(0.0, 0.0, 0.0, 0.0);
    imageStore(out_image, ivec2(pixel.x * 2 + 0, pixel.y * 2 + 0), result0);
    imageStore(out_image, ivec2(pixel.x * 2 + 1, pixel.y * 2 + 0), result1);
    imageStore(out_image, ivec2(pixel.x * 2 + 0, pixel.y * 2 + 1), result2);
    imageStore(out_image, ivec2(pixel.x * 2 + 1, pixel.y * 2 + 1), result3);
}

//!HOOK MAIN
//!BIND MAIN
//!BIND websr_xs_pointwise
//!DESC [WebSR_CNN_XS_x2] depth-to-space + bilinear residual
//!WIDTH MAIN.w 2 *
//!HEIGHT MAIN.h 2 *
//!WHEN OUTPUT.w HOOKED.w 1.2 * > OUTPUT.h HOOKED.h 1.2 * > *
//!COMPONENTS 4
//!COMPUTE 8 8 8 8

void hook() {
    ivec2 output_pixel = ivec2(gl_GlobalInvocationID.xy);
    if (any(greaterThanEqual(output_pixel, imageSize(out_image)))) return;
    ivec2 lowres_pixel = output_pixel / 2;
    int subpixel = (output_pixel.y & 1) * 2 + (output_pixel.x & 1);
    vec4 red = websr_xs_pointwise_mul * texelFetch(websr_xs_pointwise_raw, ivec2(floor(websr_xs_pointwise_off)) + ivec2(lowres_pixel.x * 2 + 0, lowres_pixel.y * 2 + 0), 0);
    vec4 green = websr_xs_pointwise_mul * texelFetch(websr_xs_pointwise_raw, ivec2(floor(websr_xs_pointwise_off)) + ivec2(lowres_pixel.x * 2 + 1, lowres_pixel.y * 2 + 0), 0);
    vec4 blue = websr_xs_pointwise_mul * texelFetch(websr_xs_pointwise_raw, ivec2(floor(websr_xs_pointwise_off)) + ivec2(lowres_pixel.x * 2 + 0, lowres_pixel.y * 2 + 1), 0);
    vec4 base_color = MAIN_tex(MAIN_pos);
    vec3 residual = vec3(red[subpixel], green[subpixel], blue[subpixel]);
    imageStore(out_image, output_pixel, vec4(base_color.rgb + residual, base_color.a));
}

