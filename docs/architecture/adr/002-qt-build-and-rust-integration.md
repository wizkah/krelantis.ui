# 002 – Qt build and Rust integration

**Status:** Accepted for the build, packaging and distribution of the QML module; the Rust integration is still proposed

**Date:** 2026-12-06

## Context

The library needs to be usable by an independent Qt Quick application. Qt Quick covers interaction and rendering. Rust is suitable for logic with contracts that can be tested independently. The 2D component API can be exercised before the library needs a Qt-to-Rust bridge.

## Decision

Build the reusable Qt 6 module and its resources with CMake and `qt_add_qml_module`, and compile shaders at build time with Qt Shader Tools. Qt 6.8.3 is the reference toolchain. Distribute one module package each for Windows x64 (MSVC 2022), Linux x64 (GCC, Ubuntu 22.04) and macOS on Apple Silicon. Hosts supply the matching Qt runtime. The library is licensed under the MIT License; the packages include it and the third-party notices for Qt. The [Windows packaging decision](004-windows-qml-module-packaging.md) describes the module layout.

## Proposed: Rust integration

Use Cargo for Rust code. When the first Rust-backed UI feature is needed, evaluate CXX-Qt as the typed adapter. Compare it with a narrow C ABI and C++ adapter if the typed adapter cannot meet a concrete requirement. Keep either implementation behind the Qt boundary.

## Consequences and acceptance

- The build workflow builds the module, tests an independent host against the installed module and packages it on all three platforms. Two pixel comparisons are skipped on the Linux runner, which has no GPU. The Gallery and the visual appearance have only been verified on Windows. The macOS library is not signed or notarised.
- Decide the bridge based on a representative interaction, such as passing a Rust-generated avatar descriptor to QML and propagating a change safely to the Qt thread. Verify type conversion, thread affinity, lifetime and packaging before adopting it.
- Resolve distribution terms for the bridge and for any fonts or other assets before distributing them.

## References

- [Qt guide to reusable QML modules](https://doc.qt.io/qt-6/cmake-build-reusable-qml-module.html)
- [Qt Quick software renderer limitations](https://doc.qt.io/qt-6/qtquick-visualcanvas-adaptations-software.html)
- [CXX-Qt CMake integration](https://kdab.github.io/cxx-qt/book/getting-started/5-cmake-integration.html)
