# 002 – Qt build and Rust integration

**Status:** Proposed

**Date:** 2026-12-06

## Context

The library needs to be usable by an independent Qt Quick application. Qt Quick covers interaction and rendering. Rust is suitable for logic with contracts that can be tested independently. The 2D component API can be exercised before the library needs a Qt-to-Rust bridge.

## Proposed decision

Use CMake and `qt_add_qml_module` for the reusable Qt 6 module and its resources. Use Cargo for Rust code. When the first Rust-backed UI feature is needed, evaluate CXX-Qt as the typed adapter. Compare it with a narrow C ABI and C++ adapter if the typed adapter cannot meet a concrete requirement. Keep either implementation behind the Qt boundary.

## Consequences and acceptance

- Accept the packaging approach after a clean build and an import by a separate Qt application using the built package and its resources. Test one normal backend and the 2D software fallback. Document deployment and verify it on each platform claimed for the first release.
- Decide the bridge based on a representative interaction, such as passing a Rust-generated avatar descriptor to QML and propagating a change safely to the Qt thread. Verify type conversion, thread affinity, lifetime and packaging before adopting it.
- Record the pinned toolchain and supported platform matrix. Resolve applicable distribution terms for the selected Qt modules, bridge, fonts and other assets before distribution.

## References

- [Qt guide to reusable QML modules](https://doc.qt.io/qt-6/cmake-build-reusable-qml-module.html)
- [Qt Quick software renderer limitations](https://doc.qt.io/qt-6/qtquick-visualcanvas-adaptations-software.html)
- [CXX-Qt CMake integration](https://kdab.github.io/cxx-qt/book/getting-started/5-cmake-integration.html)
