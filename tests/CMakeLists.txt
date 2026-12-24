cmake_minimum_required(VERSION 3.21)
project(KrelantisUiConsumer LANGUAGES CXX)

find_package(Qt6 6.8 REQUIRED COMPONENTS Gui Qml QuickTest)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

set(KRELANTIS_UI_IMPORT_PATH "" CACHE PATH "QML import root from the installed module")
if(NOT EXISTS "${KRELANTIS_UI_IMPORT_PATH}/krelantis/ui/qmldir")
    message(FATAL_ERROR "Set KRELANTIS_UI_IMPORT_PATH to the installed module's qml directory")
endif()

add_executable(krelantis-ui-consumer main.cpp)
set_target_properties(krelantis-ui-consumer PROPERTIES AUTOMOC ON)
target_link_libraries(krelantis-ui-consumer PRIVATE Qt6::Gui Qt6::Qml Qt6::QuickTest)

enable_testing()
foreach(backend IN ITEMS default software)
    add_test(NAME consumer-${backend}
        COMMAND krelantis-ui-consumer
            -input "${CMAKE_CURRENT_SOURCE_DIR}"
            -import "${KRELANTIS_UI_IMPORT_PATH}"
            -o "consumer-${backend}.txt,txt"
    )
    set_tests_properties(consumer-${backend} PROPERTIES
        TIMEOUT 30
        ENVIRONMENT "QT_ENABLE_HIGHDPI_SCALING=0;QT_SCALE_FACTOR=1"
    )
endforeach()
set_property(TEST consumer-default APPEND PROPERTY ENVIRONMENT "QT_QUICK_BACKEND=")
set_property(TEST consumer-software APPEND PROPERTY ENVIRONMENT "QT_QUICK_BACKEND=software")

if(WIN32)
    # Synchronous Qt Quick test captures can stall on Direct3D's vsync pacing.
    set_property(TEST consumer-default APPEND PROPERTY ENVIRONMENT "QSG_NO_VSYNC=1")
endif()

# A multisampled window is where Qt's recursive layers lose their history.
add_test(NAME consumer-multisampled
    COMMAND krelantis-ui-consumer
        -input "${CMAKE_CURRENT_SOURCE_DIR}/tst_crt.qml"
        -import "${KRELANTIS_UI_IMPORT_PATH}"
        -o "consumer-multisampled.txt,txt"
)
set_tests_properties(consumer-multisampled PROPERTIES
    TIMEOUT 30
    ENVIRONMENT "QT_ENABLE_HIGHDPI_SCALING=0;QT_SCALE_FACTOR=1;QT_QUICK_BACKEND=;QSG_SAMPLES=4;QSG_NO_VSYNC=1"
)
