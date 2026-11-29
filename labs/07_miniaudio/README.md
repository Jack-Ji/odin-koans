# Lab 07 · `vendor:miniaudio`

## 准备

`vendor:miniaudio` 需要与绑定版本匹配的静态库。若实验失败（版本不匹配或
文件缺失）：

```sh
(cd "$ODIN_ROOT/vendor/miniaudio/src" && ./build_miniaudio.sh)
```

## 实验

```sh
cd labs/07_miniaudio
odin run .
```

它生成 2 秒、440 Hz、16-bit 单声道 WAV 文件 `koans_tone.wav`，无需音频
设备（只用 waveform 生成器与 WAV 编码器）。

用任意播放器试听：

```sh
ffplay koans_tone.wav
# 或
aplay koans_tone.wav
```

## 观察

- `waveform_config_init` + `waveform_read_pcm_frames` 是纯数据处理，可在
  CI/无声卡环境使用。
- `encoder_config_init(.wav, .s16, ...)` 要求输入格式与编码器配置一致；
  miniaudio 不替你做采样格式转换。
- 所有 miniaudio 句柄都要 `uninit`；这是手动资源管理。
- 真正播放需要 `ma.device` / `ma.engine` 并打开音频后端（ALSA/PulseAudio/
  WASAPI/CoreAudio）。

## 练习

1. 改成 220 Hz、0.5 秒、双声道（注意 frames 的每个采样包含两个通道）。
2. 播放生成的文件，或接一个 `ma.engine` 播放。
3. 用 `waveform_set_frequency` 生成扫频。
