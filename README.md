<p align="center">
  <!-- 状态徽章 -->
  <img src="https://img.shields.io/badge/version-3.0.1-blue" alt="Version">
  <img src="https://img.shields.io/badge/license-GPLv3-green" alt="License">
  <img src="https://img.shields.io/badge/platform-Windows%20%7C%20Linux-lightgrey" alt="Platform">
  <img src="https://img.shields.io/badge/language-C%2B%2B11%20%7C%20Qt5-orange" alt="Language">
  <img src="https://img.shields.io/badge/CI-build%20pending-yellow" alt="CI Status">
</p>

<p align="center">
  <img src="src/sokit/sokit.png" width="96" height="96" alt="Sokit Logo">
</p>

<h1 align="center">Sokit</h1>

<p align="center"><strong>简单、高效的跨平台 TCP/UDP 网络调试工具</strong></p>

---

## 📖 1. 项目介绍

### 一句话简介

> 零配置的 TCP/UDP 数据包收发与转发利器——网络调试从未如此简单。

### 痛点与场景

网络协议开发与调试过程中，开发者和运维人员经常需要验证 TCP/UDP 连接的可用性、构造特定格式的测试报文、或在两节点间建立双向数据中转。Sokit 将这三种高频场景整合为单一 GUI 工具，免去反复编写临时脚本的成本。

- **网络协议调试**：手写 Socket 脚本效率低下，Sokit 提供可视化界面，一键发送/接收报文，数据以 HEX 和 ASCII 双模式实时呈现。
- **中间人转发测试**：需要在 A、B 两节点之间插入透明代理进行数据截获时，Sokit 的转发模式可快速架设双向通道。
- **批量压力测试**：内置消息列表支持按序批量发送，配合循环模式和可配置延迟，轻松模拟连续数据流。

### 核心特性

- **支持 TCP/UDP 双协议**，覆盖客户端、服务器、转发三种工作模式
- **实现消息列表批量发送**，支持循环发送和 500ms 步进延迟控制，实时显示循环轮次
- **实现 HEX/ASCII 双模实时日志**，树形视图 + 文本详情联动，日志自动落盘并支持批量清理策略
- **实现智能复制与搜索**：复制日志自动去除时间戳，消息列表支持按内容/描述搜索，快捷键导航匹配项
- **实现跨平台兼容**：同一套源码支持 Windows 和 Linux，Qt5 原生渲染保证一致的交互体验

### 视觉演示

![Demo](demo.gif)

*操作示意：左侧为协议/连接控制与收发日志区，右侧为可折叠的消息列表面板，顶部标签页在 Server / Transfer / Client / 记事本之间切换。*

---

## 🚀 2. 快速上手指南

### 环境依赖

| 依赖项 | 最低版本 | 说明 |
|--------|----------|------|
| Qt | 5.0 | 需包含 gui、widgets、network 模块 |
| C++ 编译器 | GCC 4.8 / MSVC 2010 | 支持 C++11 |
| CMake 或 qmake | — | 构建工具（二选一） |

Linux 平台额外依赖：

```bash
sudo apt-get install qt5-default qttools5-dev-tools
```

### 安装命令

#### 从源码构建（推荐）

**Linux：**

```bash
git clone https://github.com/AomeNero/sokit.git
cd sokit/build/general/qmake
qmake sokit.pro
make            # Release 构建
make debug      # Debug 构建
./sokit
```

**Windows：**

```powershell
git clone https://github.com/AomeNero/sokit.git
# 在 Visual Studio 中打开 build/win32/vs2026/sokit.sln
# 选择 Release/Debug 配置，构建解决方案
```

#### 直接下载二进制包

访问 [Releases](https://github.com/AomeNero/sokit/releases) 页面下载对应平台的预编译包，解压后直接运行。

### 最小可运行示例

启动 Sokit 后，快速验证 TCP 客户端模式：

```
1. 启动程序 → 切换到 "Client" 标签页
2. 协议：TCP，目标 IP：127.0.0.1，端口：8080
3. 点击 "Connect" 建立连接（需先有对端监听）
4. 在输入框中输入 "Hello Sokit"，点击 "Send"
5. 日志区实时显示发送/接收的数据
```

CLI 方式验证版本：

```bash
./sokit --version    # 显示版本 3.0.1
```

### 消息列表面板快速体验

```
1. 点击右侧 ">>" 按钮展开消息列表面板
2. 点击 "+" 添加消息：输入数据内容、描述和延迟
3. 勾选需发送的消息 → 点击 "Send" 批量发送
4. 点击 "Loop" 进入循环发送模式
```

### 进阶配置

| 配置项 | 说明 | 存储位置 |
|--------|------|----------|
| 字体/字号 | 自定义 UI 字体 | `sokit.ini` → `[config] /font/name, /font/size` |
| 语言切换 | 中/英界面 | `sokit.ini` → `[config] /lang` |
| 日志路径 | 日志文件输出目录 | `sokit.ini` → `[dir] /log` |
| 下拉框历史 | 自动保存最近 10 条 IP 和端口 | `sokit.ini` → 对应 section |

> 配置文件会自动生成在 `sokit.ini` 中，首次启动后即可编辑。

---

## 🤝 3. 贡献引导

### 贡献流程

我们欢迎 Issue 和 Pull Request，请在提交前阅读：

1. **提交 Issue**：描述重现步骤、预期行为和实际行为，附上平台和 Qt 版本信息
2. **发起 PR**：确保代码通过编译，提交信息遵循约定式提交格式，详阅 [CONTRIBUTING.md](CONTRIBUTING.md)
3. **PR 合并标准**：无编译警告、与现有功能无回归冲突、代码风格与项目保持一致

### 本地开发

```bash
# 克隆仓库
git clone https://github.com/AomeNero/sokit.git
cd sokit

# 创建特性分支
git checkout -b feature/my-feature

# 编译
cd build/general/qmake
qmake sokit.pro && make

# 运行验证
./sokit
```

项目结构速览：

```
sokit/
├── src/sokit/          # 源码（.h/.cpp/.ui）
├── build/              # 构建配置（qmake .pro + VS .sln）
├── bin/                # 二进制输出及运行时文件（sokit.ini, sokit.qm）
├── doc/sokit/          # 版本变更日志
└── LICENSE             # GPLv3 许可证
```

### 社区渠道

- **GitHub Issues**：[提交问题或建议](https://github.com/AomeNero/sokit/issues)
- **GitHub Discussions**：[技术讨论与问答](https://github.com/AomeNero/sokit/discussions)

---

## 📄 4. 元信息与信任背书

### 开源协议

本项目基于 **GNU General Public License v3.0** 开源，详细信息请阅读 [LICENSE](LICENSE) 文件。

```
Sokit - TCP & UDP 数据包发送/接收/转发工具
Copyright (C) 2026 AomeNero. 版权所有。
```

### 版本历史

| 版本 | 日期 | 重要变更 |
|------|------|----------|
| 3.0.1 | 2026-05 | 消息列表面板重构：搜索高亮、500ms 步进对齐、循环发送、数据持久化 |
| 2.0.1 | 2026-05 | 初始版本 2.0 |
| 1.3.1 | 2015-05 | 仓库从 Google Code 迁移至 GitHub |
| 1.0 | 2010-11 | 首个正式版本 |

### 核心依赖致谢

Sokit 建立在以下优秀开源项目之上：

| 项目 | 用途 | 许可 |
|------|------|------|
| [Qt Framework](https://www.qt.io) | 跨平台 GUI + 网络模块 | LGPLv3 / GPLv3 |
| [GitHub](https://github.com) | 源码托管与社区协作 | — |

### 贡献者

<p align="center">
  <a href="https://github.com/AomeNero/sokit/graphs/contributors">
    <img src="https://contrib.rocks/image?repo=AomeNero/sokit" alt="Contributors">
  </a>
</p>

> 感谢所有为本项目做出贡献的开发者！

---

<p align="center">
  <sub>Built with ❤️ by <a href="https://github.com/AomeNero">AomeNero</a> and contributors.</sub>
</p>
