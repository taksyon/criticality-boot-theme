# Criticality.Gestures: touchpad swipes for the SDDM theme (see README).
# Build against the same Qt 6 as sddm-greeter-qt6, then install into a QML
# import path the greeter sees.
cmake_minimum_required(VERSION 3.21)
project(criticality-gestures LANGUAGES CXX)

find_package(Qt6 6.5 REQUIRED COMPONENTS Quick)
qt_standard_project_setup(REQUIRES 6.5)

include(GNUInstallDirs)
set(QML_INSTALL_DIR "${CMAKE_INSTALL_LIBDIR}/qt6/qml"
    CACHE STRING "QML import directory to install the module into")

qt_add_qml_module(criticalitygestures
    URI Criticality.Gestures
    VERSION 1.0
    PLUGIN_TARGET criticalitygestures
    OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/qml/Criticality/Gestures"
    SOURCES touchpadswipe.h touchpadswipe.cpp
)
target_link_libraries(criticalitygestures PRIVATE Qt6::Quick)

install(TARGETS criticalitygestures
    LIBRARY DESTINATION "${QML_INSTALL_DIR}/Criticality/Gestures")
install(FILES
    "${CMAKE_BINARY_DIR}/qml/Criticality/Gestures/qmldir"
    "${CMAKE_BINARY_DIR}/qml/Criticality/Gestures/criticalitygestures.qmltypes"
    DESTINATION "${QML_INSTALL_DIR}/Criticality/Gestures")
