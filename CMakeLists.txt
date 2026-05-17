cmake_minimum_required(VERSION 3.16)

project(TTAI VERSION 0.1 LANGUAGES CXX)

if(WIN32 AND NOT MSVC)
    message(FATAL_ERROR "This project must be built with MSVC on Windows because the bundled third_party libraries are MSVC .lib/.dll binaries.")
endif()

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Quick QuickDialogs2 QuickEffects)

set(THIRD_PARTY_DIR "${CMAKE_CURRENT_SOURCE_DIR}/third_party")
set(ONNXRUNTIME_DIR "${THIRD_PARTY_DIR}/onnxruntime")
set(OPENCV_DIR "${THIRD_PARTY_DIR}/opencv")

file(GLOB THIRD_PARTY_RUNTIME_DLLS CONFIGURE_DEPENDS
    "${ONNXRUNTIME_DIR}/bin/*.dll"
    "${OPENCV_DIR}/bin/*.dll"
)

qt_standard_project_setup(REQUIRES 6.10)

qt_add_executable(appTTAI
    ImageRecognizer.cpp
    ImageRecognizer.h
    WindowController.cpp
    WindowController.h
    app_icon.rc
    main.cpp
)

qt_add_resources(appTTAI app_icons
    PREFIX
        /
    FILES
        logo.png
)

qt_add_qml_module(appTTAI
    URI TTAI
    QML_FILES
        Main.qml
)

target_include_directories(appTTAI
    PRIVATE
        "${ONNXRUNTIME_DIR}/include"
        "${OPENCV_DIR}/include"
)

# Qt for iOS sets MACOSX_BUNDLE_GUI_IDENTIFIER automatically since Qt 6.1.
# If you are developing for iOS or macOS you should consider setting an
# explicit, fixed bundle identifier manually though.
set_target_properties(appTTAI PROPERTIES
#    MACOSX_BUNDLE_GUI_IDENTIFIER com.example.appTTAI
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(appTTAI
    PRIVATE
        Qt6::Quick
        Qt6::QuickDialogs2
        Qt6::QuickEffects
        "${ONNXRUNTIME_DIR}/lib/onnxruntime.lib"
        debug "${OPENCV_DIR}/lib/opencv_world4130d.lib"
        optimized "${OPENCV_DIR}/lib/opencv_world4130.lib"
)

add_custom_command(TARGET appTTAI POST_BUILD
    COMMAND ${CMAKE_COMMAND} -E copy_directory
        "${CMAKE_CURRENT_SOURCE_DIR}/models"
        "$<TARGET_FILE_DIR:appTTAI>/models"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        ${THIRD_PARTY_RUNTIME_DLLS}
        "$<TARGET_FILE_DIR:appTTAI>"
    COMMAND_EXPAND_LISTS
    VERBATIM
)

install(TARGETS appTTAI
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
