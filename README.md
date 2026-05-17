<div align="center">
  <h1 style="font-size: 48px; margin: 0;">TTAI-Image-Recognition</h1>
  <p style="font-size: 20px; margin: 8px 0 2px;"><strong>Author: Taotao Lyu</strong></p>
  <p style="font-size: 18px; margin: 0;">
    <a href="#english">English</a>
    |
    <a href="#中文">中文</a>
  </p>
</div>

<h2 id="english">🌐 English</h2>

## ✨ Project Description

TTAI-Image-Recognition is a Qt desktop application for local image classification. It includes a built-in EfficientNet-B0 ONNX model and runs completely offline, so images stay on the user's device and privacy is better protected. The application is developed in C++ for fast local inference, uses OpenCV for image preprocessing, and adopts modern Qt Quick / QML to deliver an elegant interface with smooth animations.

## 🚀 Features

- Local image selection and preview.
- ONNX-based image classification with EfficientNet-B0.
- Top recognition label display.
- Confidence percentage visualization.
- Frameless desktop window with custom minimize and close controls.
- Automatic post-build copying of model files and runtime DLLs.

## 🛠️ Tech Stack

| Technology | Role in this project |
| --- | --- |
| C++17 | Implements the core application logic, image recognition workflow, file path handling, and Qt backend classes. |
| Qt 6 | Provides the desktop application framework, window lifecycle, resource system, and C++/QML integration. |
| Qt Quick / QML | Builds the user interface, welcome screen, image preview workspace, animations, and custom frameless window controls. |
| Qt Quick Dialogs | Opens the native file picker for selecting local image files. |
| Qt Quick Effects | Adds visual polish to the QML interface. |
| CMake | Configures the project, links Qt and third-party libraries, and copies models and runtime DLLs after build. |
| ONNX Runtime | Loads the EfficientNet-B0 ONNX model and runs local inference. |
| OpenCV | Decodes image files, converts color channels, resizes input, normalizes data, and prepares tensors for inference. |
| EfficientNet-B0 ONNX model | Performs image classification and outputs class logits. |
| ImageNet class labels | Maps the model output index to a readable recognition result. |
| MSVC | Required Windows compiler toolchain because the bundled OpenCV and ONNX Runtime libraries are MSVC binaries. |

## 🖼️ Screenshots

| Welcome Screen | Recognition Result |
| --- | --- |
| ![Welcome screen](docs/assets/welcome-screen.png) | ![Recognition result](docs/assets/recognition-result.png) |

## ⚙️ Build Instructions

> This project must be built with MSVC on Windows because the bundled third-party libraries are MSVC `.lib` / `.dll` binaries. MinGW is not supported.

### 📋 Requirements

- Windows
- Visual Studio 2022 or Visual Studio Build Tools with MSVC
- Qt 6.10 or later, installed with the MSVC 64-bit kit
- CMake 3.16 or later

### 🧱 Build with CMake

Update `CMAKE_PREFIX_PATH` to match your local Qt installation:

```powershell
cmake -S . -B build -G "Visual Studio 17 2022" -A x64 -DCMAKE_PREFIX_PATH="C:\Qt\6.10.0\msvc2022_64"
cmake --build build --config Release
```

Run the application:

```powershell
.\build\Release\appTTAI.exe
```

You can also open the project in Qt Creator, select an MSVC kit, configure the project, and build it from the IDE.

## 📄 License

This project is licensed under the Apache License 2.0.

## 🙏 Acknowledgements

Thanks to the developers and contributors of the following open-source projects and models:

- [OpenCV](https://opencv.org/) for image decoding and preprocessing.
- [ONNX Runtime](https://onnxruntime.ai/) for efficient local model inference.
- [EfficientNet](https://arxiv.org/abs/1905.11946) and its authors for the image classification model architecture.

<h2 id="中文">🌐 中文</h2>

## ✨ 项目描述

TTAI-Image-Recognition 是一个用于本地图像分类的 Qt 桌面应用。项目内置 EfficientNet-B0 ONNX 模型，完全在本地运行，无需联网，图片不会离开用户设备，更好地保障用户隐私。应用采用 C++ 开发，以获得更高的本地推理速度；同时使用 OpenCV 完成图片预处理，并基于现代 Qt Quick / QML 构建优雅界面与流畅动画。

## 🚀 项目功能

- 选择并预览本地图片。
- 基于 ONNX 的 EfficientNet-B0 图像分类。
- 显示识别出的主要类别。
- 显示识别置信概率。
- 自定义无边框窗口，支持最小化和关闭。
- 构建后自动复制模型文件和运行时 DLL。

## 🛠️ 技术栈

| 技术 | 在本项目中的作用 |
| --- | --- |
| C++17 | 实现核心应用逻辑、图片识别流程、文件路径处理，以及 Qt 后端类。 |
| Qt 6 | 提供桌面应用框架、窗口生命周期、资源系统，以及 C++ 与 QML 的集成能力。 |
| Qt Quick / QML | 构建用户界面、欢迎页、图片预览工作台、动画效果和自定义无边框窗口控件。 |
| Qt Quick Dialogs | 调用原生文件选择器，用于选择本地图片文件。 |
| Qt Quick Effects | 为 QML 界面提供视觉效果和界面细节增强。 |
| CMake | 负责项目配置、Qt 与第三方库链接，并在构建后复制模型文件和运行时 DLL。 |
| ONNX Runtime | 加载 EfficientNet-B0 ONNX 模型，并在本地执行模型推理。 |
| OpenCV | 解码图片、转换颜色通道、调整输入尺寸、归一化数据，并准备推理所需的张量数据。 |
| EfficientNet-B0 ONNX 模型 | 执行图像分类任务，输出类别预测结果。 |
| ImageNet 类别标签 | 将模型输出的类别索引映射为可读的识别内容。 |
| MSVC | Windows 上必须使用的编译工具链，因为项目内置的 OpenCV 和 ONNX Runtime 库是 MSVC 二进制文件。 |

## 🖼️ 截图展示

| 欢迎界面 | 识别结果 |
| --- | --- |
| ![欢迎界面](docs/assets/welcome-screen.png) | ![识别结果](docs/assets/recognition-result.png) |

## ⚙️ 编译方法

> 本项目在 Windows 上必须使用 MSVC 编译，因为仓库中的第三方库是 MSVC 版本的 `.lib` / `.dll` 二进制文件。不支持 MinGW。

### 📋 环境要求

- Windows
- Visual Studio 2022 或带有 MSVC 的 Visual Studio Build Tools
- Qt 6.10 或更高版本，并安装 MSVC 64-bit Kit
- CMake 3.16 或更高版本

### 🧱 使用 CMake 编译

请根据你的 Qt 安装路径修改 `CMAKE_PREFIX_PATH`：

```powershell
cmake -S . -B build -G "Visual Studio 17 2022" -A x64 -DCMAKE_PREFIX_PATH="C:\Qt\6.10.0\msvc2022_64"
cmake --build build --config Release
```

运行程序：

```powershell
.\build\Release\appTTAI.exe
```

也可以使用 Qt Creator 打开项目，选择 MSVC Kit，配置后直接构建运行。

## 📄 开源协议

本项目使用 Apache License 2.0 开源协议。

## 🙏 致谢

感谢以下开源项目、模型及其开发者对本项目的支持：

- [OpenCV](https://opencv.org/)：用于图片解码与预处理。
- [ONNX Runtime](https://onnxruntime.ai/)：用于高效的本地模型推理。
- [EfficientNet](https://arxiv.org/abs/1905.11946)：感谢其作者提出的图像分类模型架构。
