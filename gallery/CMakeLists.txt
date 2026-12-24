qt_add_executable(krelantis-ui-gallery WIN32 main.cpp)
qt_add_qml_module(krelantis-ui-gallery
    URI KrelantisGallery
    QML_FILES
        Main.qml ThemeSample.qml TextFieldSamples.qml SelectionSamples.qml
        SwitchSamples.qml NavigationSamples.qml ListSamples.qml PanelSamples.qml DialogSamples.qml
        StatusSamples.qml LedSamples.qml MenuSamples.qml ToolTipSamples.qml IconSamples.qml SymbolSamples.qml HotkeySamples.qml KeyValueSamples.qml SliderSamples.qml ProgressSamples.qml EffectSamples.qml GridSamples.qml
        EffectsPage.qml LightingSamples.qml CharacterSamples.qml CrtSamples.qml InstrumentSamples.qml
)
target_link_libraries(krelantis-ui-gallery PRIVATE Qt6::Quick)
add_dependencies(krelantis-ui-gallery krelantis_ui)

install(TARGETS krelantis-ui-gallery RUNTIME DESTINATION bin)

if(WIN32)
    qt_generate_deploy_qml_app_script(
        TARGET krelantis-ui-gallery
        OUTPUT_SCRIPT deploy_gallery
        NO_TRANSLATIONS
        DEPLOY_TOOL_OPTIONS --skip-plugin-types qmltooling
    )
    install(SCRIPT "${deploy_gallery}")
endif()
