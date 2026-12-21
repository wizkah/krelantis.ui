# 004 – Windows QML module packaging

**Status:** Accepted for the development package

**Date:** 2026-12-07

## Context

The theme and first control consist of QML and a JavaScript token catalogue. The Gallery and independent hosts need the same import and resources. The build and release toolchain is recorded in [ADR 002](002-qt-build-and-rust-integration.md).

## Decision

Build `krelantis.ui 1.0` with CMake and `qt_add_qml_module`. Use a single runtime-loaded plugin with the compiled QML and embedded token catalogue. Install the plugin, `qmldir` and type metadata under `qml/krelantis/ui`. Use Qt 6.8.3 MSVC 2022 x64 as the Windows reference kit with Ninja and a Release build.

Build the Gallery as a separate executable. Stage its matching Qt runtime using Qt's CMake deployment script.

## Consequences

- Consumers add the installed import root to their engine and deploy the module with a matching Qt runtime.
- The Gallery and independent test host use the same public import. The initial package exported `Theme` and `UiButton`.
- This package establishes a Windows development configuration. Release licensing and the macOS and Linux packages are covered by [ADR 002](002-qt-build-and-rust-integration.md).
