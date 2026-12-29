### https://github.com/playeriv65/rife.cpp
### RIFE (v4.25 lite) 补帧，性能要求较高，Vulkan显卡通用

import vapoursynth as vs
from vapoursynth import core
import k7sfunc as k7f

core.num_threads = k7f.vs_t_dft
clip = video_in

############
# 用户选项 #
############

H_Pre = 1440
Fps_Num = 2
Fps_Den = 1
Level = "quality"
Sc_Mode = 1
Gpu = None
Lk_Fmt = False
## 整数，预降低处理源高度（填你的显示器高度）
## 整数，Fps_Num/Fps_Den 的值即帧率倍数
## 整数
## <"smooth"|"balanced"|"quality"> 画质档位的上限，显卡跟不上时自动降档
## <0|1> 场景切换检测的模式，0为禁用
## 使用的显卡序号，0为排序一号，None为自动选择
## <True|False> 锁定像素格式为yuv420p8

if not hasattr(core, "rifecpp") :
	raise ModuleNotFoundError("MEMC_RIFE_VK 依赖错误：缺失插件 rifecpp.dll，从 https://github.com/playeriv65/rife.cpp/releases 获取")

ret = k7f.FPS_CTRL(clip, fps_in=container_fps, fps_ret=True)
clip = k7f.FMT_CTRL(clip, h_max=0, fmt_pix=1 if Lk_Fmt else 0)
clip = core.rifecpp.RIFE(clip, factor_num=Fps_Num, factor_den=Fps_Den, max_height=H_Pre, level=Level, realtime=0.7, cut=0.8 if Sc_Mode else 1.0, gpu_id=Gpu)

clip.set_output()
