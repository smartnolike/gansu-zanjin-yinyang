# 甘肃攒劲阴阳

**[下载 Windows 版](https://github.com/smartnolike/gansu-zanjin-yinyang/releases/download/v0.7.0/Gansu-Windows-x64.zip)　·　[下载 macOS 版](https://github.com/smartnolike/gansu-zanjin-yinyang/releases/download/v0.7.0/Gansu-macOS-universal.zip)**　·　[查看所有版本](https://github.com/smartnolike/gansu-zanjin-yinyang/releases)

下载 ZIP 后先解压，无需编译或安装 Python。

| 系统 | 打开方式 |
| --- | --- |
| Windows 10 / 11 x64 | 双击「甘肃攒劲阴阳.exe」 |
| macOS 14 及以上，支持 Apple 芯片和 Intel | 把「甘肃攒劲阴阳.app」拖到「应用程序」后打开 |

两个版本均未使用商业开发者证书签名。Mac 版未经 Apple 公证，首次打开可能被系统拦截。Windows 版尚未在 Windows 实机试跑。

![柳师](avatar.png)

一个离线运行的 macOS / Windows 桌面宠物。柳师盘腿坐在桌面上，单击上炕拍脚，笑完再坐好。右键可以点播五条柳师语录和九条「红霞登场」，也可以挥手、掐指一算、静音、开启随机动作或退出。按住角色拖动可换位置。随机动作之间间隔两秒，避免连续重复。

## 从源码构建 V0.7

使用 Python 3.12，在项目目录执行下面的命令。程序运行时不需要 Python。

### Windows x64

可从 macOS 交叉编译。构建会将动画、语音和头像写入单个图形界面程序。

```sh
python -m pip install Pillow ziglang==0.13.0
python build.py windows
```

产物为 `build/甘肃攒劲阴阳.exe`。双击启动，右键退出。

### macOS

需要 Xcode Command Line Tools。默认生成适合当前 Mac 架构的应用并在本地签名。

```sh
python3 -m pip install Pillow
python3 build.py mac
open build/甘肃攒劲阴阳.app
```

## 修改角色和动作

- `mac.m` 和 `windows.c` 分别实现两个平台的窗口、菜单、声音与播放控制。
- `assets/seq.json` 记录每个动作的帧序列，每项为 `[图片编号, 显示毫秒数]`。编号对应同目录的透明 PNG。音频文件与动作同名。
- `idle` 是待机，`kang` 是拍脚，`wave` 和 `think` 是挥手、掐指。语录为 `q0` 至 `q13`，其中 `q5` 起是双人动作。
- `avatar.png` 是从盘腿原型截取的头像。构建脚本据此生成平台图标。

本仓库提供桌宠运行源码和成品素材。原始手机录屏和开发环境不随包分发。角色和语音源自提供的短视频片段，使用或再分发前请确认相应授权。

## ChatGPT Pets

![Pets 动画预览](pet/preview.gif)

`pet/spritesheet.png` 是通过 Pets 结构校验的透明 v2 精灵表，包含 9 组动作和 16 个视线方向。此版仅显示单人动画。需要原声、红霞双人互动和右键点播时，请使用独立桌宠。
