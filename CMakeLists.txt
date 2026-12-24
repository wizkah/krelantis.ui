cmake_minimum_required(VERSION 3.21)
project(KrelantisUi VERSION 0.1.0 LANGUAGES CXX)

find_package(Qt6 6.8 REQUIRED COMPONENTS Quick ShaderTools)
qt_standard_project_setup(REQUIRES 6.8)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")
set(QT_QML_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/qml")

set_source_files_properties(qml/Theme.qml PROPERTIES QT_RESOURCE_ALIAS Theme.qml)
set_source_files_properties(qml/EffectSettings.qml PROPERTIES QT_RESOURCE_ALIAS EffectSettings.qml)
set_source_files_properties(qml/UiGrid.qml PROPERTIES QT_RESOURCE_ALIAS UiGrid.qml)
set_source_files_properties(qml/UiSignalSurface.qml PROPERTIES QT_RESOURCE_ALIAS UiSignalSurface.qml)
set_source_files_properties(qml/PhosphorTrail.qml PROPERTIES
    QT_RESOURCE_ALIAS PhosphorTrail.qml
    QT_QML_INTERNAL_TYPE TRUE
)
set_source_files_properties(qml/PanelCrt.qml PROPERTIES
    QT_RESOURCE_ALIAS PanelCrt.qml
    QT_QML_INTERNAL_TYPE TRUE
)
set_source_files_properties(qml/CrtPhase.qml PROPERTIES
    QT_RESOURCE_ALIAS CrtPhase.qml
    QT_QML_INTERNAL_TYPE TRUE
)
set_source_files_properties(qml/CrtTimeline.qml PROPERTIES
    QT_RESOURCE_ALIAS CrtTimeline.qml
    QT_QML_SINGLETON_TYPE TRUE
)
set_source_files_properties(qml/UiSceneEffects.qml PROPERTIES QT_RESOURCE_ALIAS UiSceneEffects.qml)
set_source_files_properties(qml/SceneBloom.qml PROPERTIES
    QT_RESOURCE_ALIAS SceneBloom.qml
    QT_QML_INTERNAL_TYPE TRUE
)
set_source_files_properties(qml/EmissiveText.qml PROPERTIES
    QT_RESOURCE_ALIAS EmissiveText.qml
    QT_QML_INTERNAL_TYPE TRUE
)
set_source_files_properties(qml/GridLayer.qml PROPERTIES
    QT_RESOURCE_ALIAS GridLayer.qml
    QT_QML_INTERNAL_TYPE TRUE
)
set_source_files_properties(qml/UiButton.qml PROPERTIES QT_RESOURCE_ALIAS UiButton.qml)
set_source_files_properties(qml/UiTextField.qml PROPERTIES QT_RESOURCE_ALIAS UiTextField.qml)
set_source_files_properties(qml/UiSelect.qml PROPERTIES QT_RESOURCE_ALIAS UiSelect.qml)
set_source_files_properties(qml/UiSwitch.qml PROPERTIES QT_RESOURCE_ALIAS UiSwitch.qml)
set_source_files_properties(qml/UiToggleButton.qml PROPERTIES QT_RESOURCE_ALIAS UiToggleButton.qml)
set_source_files_properties(qml/UiTabBar.qml PROPERTIES QT_RESOURCE_ALIAS UiTabBar.qml)
set_source_files_properties(qml/UiListView.qml PROPERTIES QT_RESOURCE_ALIAS UiListView.qml)
set_source_files_properties(qml/UiPanel.qml PROPERTIES QT_RESOURCE_ALIAS UiPanel.qml)
set_source_files_properties(qml/UiDialog.qml PROPERTIES QT_RESOURCE_ALIAS UiDialog.qml)
set_source_files_properties(qml/UiTitle.qml PROPERTIES QT_RESOURCE_ALIAS UiTitle.qml)
set_source_files_properties(qml/UiStatusIndicator.qml PROPERTIES QT_RESOURCE_ALIAS UiStatusIndicator.qml)
set_source_files_properties(qml/UiKeyValue.qml PROPERTIES QT_RESOURCE_ALIAS UiKeyValue.qml)
set_source_files_properties(qml/UiSlider.qml PROPERTIES QT_RESOURCE_ALIAS UiSlider.qml)
set_source_files_properties(qml/UiProgressBar.qml PROPERTIES QT_RESOURCE_ALIAS UiProgressBar.qml)
set_source_files_properties(qml/UiStatusLed.qml PROPERTIES QT_RESOURCE_ALIAS UiStatusLed.qml)
set_source_files_properties(qml/UiMenu.qml PROPERTIES QT_RESOURCE_ALIAS UiMenu.qml)
set_source_files_properties(qml/UiMenuItem.qml PROPERTIES QT_RESOURCE_ALIAS UiMenuItem.qml)
set_source_files_properties(qml/UiMenuSeparator.qml PROPERTIES QT_RESOURCE_ALIAS UiMenuSeparator.qml)
set_source_files_properties(qml/UiToolTip.qml PROPERTIES QT_RESOURCE_ALIAS UiToolTip.qml)
set_source_files_properties(qml/UiIcon.qml PROPERTIES QT_RESOURCE_ALIAS UiIcon.qml)
set_source_files_properties(qml/UiHotkeyField.qml PROPERTIES QT_RESOURCE_ALIAS UiHotkeyField.qml)
set_source_files_properties(qml/UiSegmentMeter.qml PROPERTIES QT_RESOURCE_ALIAS UiSegmentMeter.qml)
set_source_files_properties(qml/UiReadout.qml PROPERTIES QT_RESOURCE_ALIAS UiReadout.qml)
set_source_files_properties(qml/UiVuMeter.qml PROPERTIES QT_RESOURCE_ALIAS UiVuMeter.qml)
set_source_files_properties(qml/UiCompass.qml PROPERTIES QT_RESOURCE_ALIAS UiCompass.qml)
set_source_files_properties(qml/UiWaveform.qml PROPERTIES QT_RESOURCE_ALIAS UiWaveform.qml)
set_source_files_properties(qml/UiSpectrum.qml PROPERTIES QT_RESOURCE_ALIAS UiSpectrum.qml)
set_source_files_properties(qml/UiChart.qml PROPERTIES QT_RESOURCE_ALIAS UiChart.qml)
set_source_files_properties(qml/UiSymbol.qml PROPERTIES QT_RESOURCE_ALIAS UiSymbol.qml)
set_source_files_properties(qml/SymbolLabel.qml PROPERTIES
    QT_RESOURCE_ALIAS SymbolLabel.qml
    QT_QML_INTERNAL_TYPE TRUE
)
set_source_files_properties(qml/ChamferFrame.qml PROPERTIES
    QT_RESOURCE_ALIAS ChamferFrame.qml
    QT_QML_INTERNAL_TYPE TRUE
)
set_source_files_properties(qml/InstrumentFrame.qml PROPERTIES
    QT_RESOURCE_ALIAS InstrumentFrame.qml
    QT_QML_INTERNAL_TYPE TRUE
)
set_source_files_properties(qml/PanelFrame.qml PROPERTIES
    QT_RESOURCE_ALIAS PanelFrame.qml
    QT_QML_INTERNAL_TYPE TRUE
)
set_source_files_properties(qml/PanelMaterial.qml PROPERTIES
    QT_RESOURCE_ALIAS PanelMaterial.qml
    QT_QML_INTERNAL_TYPE TRUE
)
set_source_files_properties(qml/BackdropRefraction.qml PROPERTIES
    QT_RESOURCE_ALIAS BackdropRefraction.qml
    QT_QML_INTERNAL_TYPE TRUE
)
set_source_files_properties(qml/FocusRing.qml PROPERTIES
    QT_RESOURCE_ALIAS FocusRing.qml
    QT_QML_INTERNAL_TYPE TRUE
)
set_source_files_properties(qml/Tokens.js PROPERTIES QT_RESOURCE_ALIAS Tokens.js)
set_source_files_properties(qml/Symbols.js PROPERTIES QT_RESOURCE_ALIAS Symbols.js)

qt_add_qml_module(krelantis_ui
    URI krelantis.ui
    VERSION 1.0
    PLUGIN_TARGET krelantis_ui
    NO_PLUGIN_OPTIONAL
    DEPENDENCIES QtQuick QtQuick.Layouts QtQuick.Shapes QtQuick.Templates
    QML_FILES
        qml/Theme.qml qml/EffectSettings.qml qml/UiGrid.qml qml/UiSceneEffects.qml qml/UiSignalSurface.qml
        qml/UiButton.qml qml/UiTextField.qml
        qml/UiSelect.qml qml/UiSwitch.qml qml/UiToggleButton.qml qml/UiTabBar.qml
        qml/UiListView.qml qml/UiPanel.qml qml/UiDialog.qml qml/UiTitle.qml
        qml/UiStatusIndicator.qml qml/UiKeyValue.qml qml/UiSlider.qml qml/UiProgressBar.qml
        qml/UiStatusLed.qml qml/UiMenu.qml qml/UiMenuItem.qml qml/UiMenuSeparator.qml qml/UiToolTip.qml qml/UiIcon.qml qml/UiSymbol.qml qml/UiHotkeyField.qml
        qml/UiSegmentMeter.qml qml/UiReadout.qml qml/UiVuMeter.qml qml/UiCompass.qml qml/UiChart.qml qml/InstrumentFrame.qml qml/UiWaveform.qml qml/UiSpectrum.qml
        qml/FocusRing.qml qml/SymbolLabel.qml qml/ChamferFrame.qml qml/PanelFrame.qml qml/PanelMaterial.qml qml/BackdropRefraction.qml qml/GridLayer.qml
        qml/SceneBloom.qml qml/EmissiveText.qml qml/PhosphorTrail.qml qml/PanelCrt.qml
        qml/CrtPhase.qml qml/CrtTimeline.qml
    RESOURCES qml/Tokens.js qml/Symbols.js
)
target_link_libraries(krelantis_ui PRIVATE Qt6::Quick)
qt_add_shaders(krelantis_ui ui_shaders
    PREFIX "/qt/qml/krelantis/ui"
    FILES shaders/panel-signal.frag shaders/panel-depth.frag shaders/panel-glow.frag shaders/dialog-refraction.frag
        shaders/ambient.frag shaders/signal-distortion.frag shaders/phosphor-trail.frag
)
# These need GLSL ES 3.00 on WebGL 2, together with their own vertex stage (ADR 016).
qt_add_shaders(krelantis_ui ui_es3_shaders
    PREFIX "/qt/qml/krelantis/ui"
    BATCHABLE
    GLSL "100es,300es,120,150"
    FILES shaders/effect.vert shaders/grid.frag shaders/bloom-blur.frag shaders/bloom-streak.frag shaders/panel-crt.frag
)

set(module_destination qml/krelantis/ui)
install(TARGETS krelantis_ui
    LIBRARY DESTINATION "${module_destination}" COMPONENT qml-module
    RUNTIME DESTINATION "${module_destination}" COMPONENT qml-module
)
install(FILES
    "${QT_QML_OUTPUT_DIRECTORY}/krelantis/ui/qmldir"
    "${QT_QML_OUTPUT_DIRECTORY}/krelantis/ui/krelantis_ui.qmltypes"
    DESTINATION "${module_destination}"
    COMPONENT qml-module
)

install(FILES LICENSE THIRD-PARTY-NOTICES.md
    DESTINATION "${module_destination}"
    COMPONENT qml-module
)
install(DIRECTORY licenses
    DESTINATION "${module_destination}"
    COMPONENT qml-module
)

option(KRELANTIS_UI_BUILD_GALLERY "Build the component gallery" ON)
if(KRELANTIS_UI_BUILD_GALLERY)
    add_subdirectory(gallery)
endif()
