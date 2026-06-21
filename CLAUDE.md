# CLAUDE.md

本文件为 Claude Code (claude.ai/code) 在此仓库中工作时提供指导。

## 项目概述

Sokit 是一款 TCP/UDP 数据包发送/接收/转发工具，使用 **C++ 和 Qt 5.x**（widgets、network 模块）开发。支持 Windows（VS 2026）和 Linux（GCC）。许可证：GPLv3。

## 构建命令

### CMake（推荐，跨平台）

```bash
# 配置并编译 (Windows / MSVC)
cmake -B build/cmake/build -S build/cmake \
    -DCMAKE_PREFIX_PATH=D:/Qt/5.14.2/5.14.2/msvc2017_64 \
    -G "Visual Studio 17 2022" -A x64
cmake --build build/cmake/build --config Release

# 配置并编译 (Linux / GCC)
cmake -B build/cmake/build -S build/cmake -DCMAKE_BUILD_TYPE=Release
cmake --build build/cmake/build -- -j$(nproc)

# 便捷脚本
./build/cmake/build.ps1              # Windows (Release)
./build/cmake/build.ps1 -Debug       # Windows (Debug)
./build/cmake/build.ps1 -Static      # Windows (静态链接 Qt)
./build/cmake/build.sh               # Linux (Release)
./build/cmake/build.sh debug         # Linux (Debug)
```

### qmake（传统）

#### Linux

```bash
cd build/general/qmake
qmake sokit.pro
make                    # release 构建
make debug              # debug 构建
```

#### Windows (Visual Studio)

打开 `build/win32/vs2026/sokit.sln`，或：

```bash
msbuild build/win32/vs2026/sokit.sln /p:Configuration=release /p:Platform=x64
```

### Qt 依赖

- Qt 5.0+，需要模块：`gui`、`widgets`、`network`
- Linux：`sudo apt-get install qt5-default qttools5-dev-tools`
- `.pro` 文件在链接前自动运行 `lupdate`，链接后自动运行 `lrelease` 来编译翻译文件

## 架构

### 应用入口

`src/sokit/main.cpp` — `Sokit` 类继承自 `QApplication`。`main()` 从内嵌资源、exe 所在目录或当前工作目录加载 `.qm` 翻译文件，调用 `initUI()`，然后进入事件循环。

`initUI()` 创建 `QMainWindow`，内含一个 `QTabWidget`，包含 4 个标签页：**Server**（服务器）、**Transfer**（转发）、**Client**（客户端）、**Notepad**（记事本）。同时注册 F1→帮助 和 F10→切换窗口置顶 快捷键。

### 窗体层级

`BaseForm`（`src/sokit/baseform.h/.cpp`）是三种网络操作窗体的抽象基类，提供：
- 基于 `QMutex` 的锁机制（`lock()`/`unlock()`）
- `Logger` 集成，支持树形日志 + 纯文本详情输出
- 发送/接收字节计数器
- 快捷键绑定辅助方法（`bindFocus`、`bindClick`、`bindSelect`）
- 纯虚函数：`initForm()`、`initHotkeys()`、`initConfig()`、`saveConfig()`、`send()`

具体窗体类：
- **`ServerForm`** — TCP/UDP 服务器监听模式，持有 `ServerSktTcp` 和 `ServerSktUdp`，以及 `MsgListPanel`
- **`ClientForm`** — TCP/UDP 客户端连接模式，持有一个 `ClientSkt` 指针（在 TCP/UDP 之间切换），以及 `MsgListPanel`
- **`TransferForm`** — 源端与目标端之间的双向转发，持有一个 `TransferSkt` 指针
- **`NotepadForm`** — 独立的纯文本编辑器标签页（非 `BaseForm` 子类，结构更简单）

### Socket 层（模板方法模式）

每种操作模式都有独立的 socket 继承体系，包含抽象基类 + TCP/UDP 具体实现：

| 基类 | TCP 实现 | UDP 实现 |
|---|---|---|
| `ClientSkt` | `ClientSktTcp` | `ClientSktUdp` |
| `ServerSkt` | `ServerSktTcp` | `ServerSktUdp` |
| `TransferSkt` | `TransferSktTcp` | `TransferSktUdp` |

基类定义了公开 API（`start()`、`stop()`、`send()`、`kill()`）和纯虚函数（`open()`、`close()`、`send()`）。TCP 变体使用 `QTcpSocket`/`QTcpServer`，UDP 变体使用 `QUdpSocket` + `QTimer` 进行连接跟踪。

所有 socket 类发射以下信号：`message()`、`dumpbin()`、`connOpen()`/`connClose()`、`countRecv()`/`countSend()`。

### 消息列表面板

`MsgListPanel`（`src/sokit/msglistpanel.h/.cpp`）— 可折叠的右侧面板（通过 `>>`/`<<` 按钮切换，展开宽度：280px）。功能：
- `MsgListModel` — 继承 `QAbstractTableModel`，列：勾选、数据内容、描述、序号、延迟(ms)
- `MsgItem` — 数据结构，序列化为自定义的行文本格式（存储在 `sokit.txt` 中）
- **搜索** — 按数据内容和描述列过滤，Enter=下一个匹配项，Shift+Enter=上一个匹配项
- **批量发送** — 按顺序发送已勾选的消息，遵循每条消息的延迟设置
- **循环发送** — 无限循环重复批量发送，显示当前循环轮次
- 延迟步进对齐到 500ms 增量

### 工具类

- **`TK`**（toolkit.h）— 静态方法：hex↔ascii 转换、缓冲区管理（`createBuffer`/`releaseBuffer`，最大 1MB）、IP 地址下拉框辅助方法、网卡枚举
- **`Setting`**（setting.h）— 封装 `QSettings` 实现持久化配置（INI 格式）；管理下拉框历史记录（最多 10 项）
- **`Logger`**（logger.h）— 双视图输出：树形控件 + 纯文本控件；右键菜单复制（自动去除时间戳，非打印字符转为 `[XX]` 格式）；可选写入日志文件；日志条目超阈值时批量删除

### UI 文件

Qt Designer `.ui` 文件定义了窗体布局：
- `clientform.ui` — 客户端标签页：IP、端口、协议选择、连接按钮、发送区、消息列表面板占位
- `serverform.ui` — 服务器标签页：监听 IP、端口、协议选择、客户端列表、发送区、消息列表面板占位
- `transferform.ui` — 转发标签页：源/目标 IP+端口对、启动/停止按钮、连接列表
- `helpform.ui` — F1 帮助对话框

### 数据流

```
用户输入 (QLineEdit) → TK::ascii2bin() → QByteArray → Socket::send()
Socket::readyRead() → TK::bin2hex()/bin2ascii() → Logger::output() → UI 显示
```

消息列表面板通过回调发送：
```
MsgListPanel → SendCallback → Form::send() → Socket::send()
```

## 关键约定

- 成员变量：`m_` 前缀（如 `m_wnd`、`m_door`、`m_cntRecv`）
- 设置键宏：`SET_SEC_CFG`、`SET_KEY_*`、`SET_PFX_*`
- `PROP_DIRT`（"dirt"）Q_PROPERTY 用于区分自动保存的下拉框状态与用户输入
- 字节序：hex 显示使用网络字节序，TK 中通过 `hextab` 查找表实现
