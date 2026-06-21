cmake_minimum_required(VERSION 3.16)

# CMP0111: 静态 Qt 构建中部分导入目标（如 Qt5::Zlib）可能缺少
# IMPORTED_LOCATION 属性，设为 OLD 允许构建继续而不会产生
# "无法打开文件 Qt5::Zlib-NOTFOUND.obj" 链接错误
cmake_policy(SET CMP0111 OLD)

project(sokit VERSION 3.0.1 LANGUAGES CXX)

# ============================================================
# C++ 标准
# ============================================================
set(CMAKE_CXX_STANDARD 11)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# ============================================================
# Qt5 自动预处理 (MOC / UIC / RCC)
# ============================================================
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTOUIC ON)
set(CMAKE_AUTORCC ON)

# ============================================================
# 查找 Qt5 依赖
# ============================================================
# 默认使用静态 Qt (D:/Qt/5.14.2_static) + /MT CRT
# 切换到动态 Qt:
#   cmake -B build -DSTATIC_CRT=OFF -DCMAKE_PREFIX_PATH=D:/Qt/5.14.2/5.14.2/msvc2017_64
#
# 可用配置:
#   - 静态链接: D:/Qt/5.14.2_static (默认)
#   - 动态链接: D:/Qt/5.14.2/5.14.2/msvc2017_64 (加 -DSTATIC_CRT=OFF)
find_package(Qt5 COMPONENTS Widgets Network LinguistTools REQUIRED)

# ============================================================
# 修复: 静态 Qt 构建中 Qt5::Zlib 没有单独的 .lib 文件
# Zlib 的符号被编译进 Qt5Core.lib，但 TIFF 等图片插件仍引用了
# Qt5::Zlib，导致链接时出现 "Qt5::Zlib-NOTFOUND.obj" 错误。
# 此处将其 IMPORTED_LOCATION 指向 Qt5Core.lib 满足链接器；
# 链接器会自动去除重复引用，不会产生符号冲突。
# ============================================================
if(TARGET Qt5::Zlib)
    get_target_property(_zloc Qt5::Zlib IMPORTED_LOCATION_RELEASE)
    if(NOT _zloc)
        # 从 Qt5::Core 获取实际的 .lib 完整路径
        get_target_property(_core_loc_release Qt5::Core IMPORTED_LOCATION_RELEASE)
        get_target_property(_core_loc_debug Qt5::Core IMPORTED_LOCATION_DEBUG)
        set_target_properties(Qt5::Zlib PROPERTIES
            IMPORTED_LOCATION_RELEASE "${_core_loc_release}"
            IMPORTED_LOCATION_DEBUG "${_core_loc_debug}"
        )
        message(STATUS "Qt5::Zlib IMPORTED_LOCATION fixed (-> ${_core_loc_release})")
    endif()
endif()

message(STATUS "Qt5 version: ${Qt5_VERSION}")
message(STATUS "Qt5 install prefix: ${_qt5_install_prefix}")

# ============================================================
# 路径简写
# ============================================================
set(SRC ../../src/sokit)

# ============================================================
# 源文件
# ============================================================
set(SOKIT_SOURCES
    ${SRC}/baseform.cpp
    ${SRC}/clientform.cpp
    ${SRC}/clientskt.cpp
    ${SRC}/helpform.cpp
    ${SRC}/logger.cpp
    ${SRC}/main.cpp
    ${SRC}/msgitem.cpp
    ${SRC}/msglistmodel.cpp
    ${SRC}/msglistpanel.cpp
    ${SRC}/notepadform.cpp
    ${SRC}/serverform.cpp
    ${SRC}/serverskt.cpp
    ${SRC}/setting.cpp
    ${SRC}/toolkit.cpp
    ${SRC}/transferform.cpp
    ${SRC}/transferskt.cpp
)

# 头文件 — 仅用于 IDE 工程展示，非编译必需
set(SOKIT_HEADERS
    ${SRC}/baseform.h
    ${SRC}/clientform.h
    ${SRC}/clientskt.h
    ${SRC}/helpform.h
    ${SRC}/logger.h
    ${SRC}/main.h
    ${SRC}/msgitem.h
    ${SRC}/msglistmodel.h
    ${SRC}/msglistpanel.h
    ${SRC}/notepadform.h
    ${SRC}/resource.h
    ${SRC}/serverform.h
    ${SRC}/serverskt.h
    ${SRC}/setting.h
    ${SRC}/toolkit.h
    ${SRC}/transferform.h
    ${SRC}/transferskt.h
)

# Qt Designer UI 文件
set(SOKIT_UI
    ${SRC}/clientform.ui
    ${SRC}/helpform.ui
    ${SRC}/serverform.ui
    ${SRC}/transferform.ui
)

# Qt 资源文件 (嵌入 sokit.png + sokit.qm)
set(SOKIT_RESOURCES
    ${SRC}/icons.qrc
)

# ============================================================
# 翻译: .ts → .qm
# ============================================================
# 在构建目录生成 sokit.qm (89 条翻译)
# 注意: qt5_add_translation 需作为目标依赖才能触发编译
qt5_add_translation(SOKIT_QM_FILES ${SRC}/sokit.ts)

# ============================================================
# 可执行目标
# ============================================================
add_executable(sokit
    ${SOKIT_SOURCES}
    ${SOKIT_HEADERS}
    ${SOKIT_UI}
    ${SOKIT_RESOURCES}
    ${SOKIT_QM_FILES}
)

# ============================================================
# 头文件搜索路径
# ============================================================
target_include_directories(sokit PRIVATE
    ${SRC}
    ${CMAKE_CURRENT_BINARY_DIR}   # ui_*.h 生成目录
)

# ============================================================
# 链接 Qt 库
# ============================================================
target_link_libraries(sokit
    Qt5::Widgets
    Qt5::Network
)

# ============================================================
# MSVC 编译选项
# ============================================================
if(MSVC)
    # /utf-8: 源文件和执行字符集均为 UTF-8，消除 C4819 警告
    target_compile_options(sokit PRIVATE /utf-8)
endif()

# ============================================================
# Windows 平台配置
# ============================================================
if(WIN32)
    # Win32 应用 (隐藏控制台)
    set_target_properties(sokit PROPERTIES WIN32_EXECUTABLE TRUE)

    # Windows SDK 库
    target_link_libraries(sokit ws2_32 winmm imm32)

    # 程序图标 (sokit.rc 引用 resource.h + sokit.ico)
    target_sources(sokit PRIVATE ${SRC}/sokit.rc)

    # /MT 静态链接 CRT (配合静态 Qt — 默认)
    # /MD 动态链接 CRT (配合动态 Qt: cmake -DSTATIC_CRT=OFF ...)
    option(STATIC_CRT "Use static CRT (/MT) instead of dynamic (/MD)" ON)
    if(STATIC_CRT)
        set_property(TARGET sokit PROPERTY
            MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>")
    endif()
endif()

# ============================================================
# Linux 平台配置
# ============================================================
if(UNIX AND NOT APPLE)
    find_package(Threads REQUIRED)
    target_link_libraries(sokit Threads::Threads)
endif()

# ============================================================
# 构建后步骤: 复制翻译文件到输出目录
# ============================================================
# main.cpp 运行时翻译加载优先级:
#   1. :/sokit.qm     — 嵌入资源 (icons.qrc, 始终可用)
#   2. <exe目录>/sokit.qm
#   3. sokit.qm       — 当前工作目录
# 注意: qm 已嵌入 exe，此处复制仅供外部加载路径使用
add_custom_command(TARGET sokit POST_BUILD
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_CURRENT_BINARY_DIR}/sokit.qm"
        "$<TARGET_FILE_DIR:sokit>/sokit.qm"
    COMMAND_EXPAND_LISTS
    COMMENT "Copy sokit.qm to output directory"
)
