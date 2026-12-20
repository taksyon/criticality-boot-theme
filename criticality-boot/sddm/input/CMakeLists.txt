# criticality-boot/sddm/input/CMakeLists.txt
# Criticality.Input: touchpad swipes, lock keys and keyboard layout for the
# SDDM theme (see README).
# Build against the same Qt 6 as sddm-greeter-qt6, then install into a QML
# import path the greeter sees.
cmake_minimum_required(VERSION 3.21)
project(criticality-input LANGUAGES CXX)

find_package(Qt6 6.5 REQUIRED COMPONENTS Quick DBus)
qt_standard_project_setup(REQUIRES 6.5)

include(GNUInstallDirs)
set(QML_INSTALL_DIR "${CMAKE_INSTALL_LIBDIR}/qt6/qml"
    CACHE STRING "QML import directory to install the module into")

qt_add_qml_module(criticalityinput
    URI Criticality.Input
    VERSION 1.0
    PLUGIN_TARGET criticalityinput
    OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/qml/Criticality/Input"
    SOURCES touchpadswipe.h touchpadswipe.cpp lockkeys.h lockkeys.cpp xkblayout.h xkblayout.cpp
)
target_link_libraries(criticalityinput PRIVATE Qt6::Quick Qt6::DBus)

install(TARGETS criticalityinput
    LIBRARY DESTINATION "${QML_INSTALL_DIR}/Criticality/Input")
install(FILES
    "${CMAKE_BINARY_DIR}/qml/Criticality/Input/qmldir"
    "${CMAKE_BINARY_DIR}/qml/Criticality/Input/criticalityinput.qmltypes"
    DESTINATION "${QML_INSTALL_DIR}/Criticality/Input")
