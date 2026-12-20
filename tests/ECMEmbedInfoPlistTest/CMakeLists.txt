# SPDX-FileCopyrightText: 2026 Till Adam <adam@kde.org>
#
# SPDX-License-Identifier: BSD-3-Clause

cmake_minimum_required(VERSION 3.16)
project(ECMEmbedInfoPlistTest C)

set(CMAKE_MODULE_PATH ${CMAKE_CURRENT_SOURCE_DIR}/../../modules)

include(ECMEmbedInfoPlist)

# KDECMakeSettings turns app bundles on by default
set(CMAKE_MACOSX_BUNDLE ON)

function(add_probe target)
    add_executable(${target} main.c)
    if(APPLE)
        target_link_libraries(${target} PRIVATE "-framework CoreFoundation")
    endif()
endfunction()

# all options, with a name that needs XML escaping
add_probe(agent)
ecm_embed_info_plist(agent
    IDENTIFIER org.kde.ecmtest.agent
    NAME "ECM & <Test>"
    AGENT
)

# NAME taken from OUTPUT_NAME, no LSUIElement
add_probe(name_fallback)
set_target_properties(name_fallback PROPERTIES OUTPUT_NAME fallback-output)
ecm_embed_info_plist(name_fallback
    IDENTIFIER org.kde.ecmtest.fallback
)

# no Info.plist embedded at all, so the test notices if one is found anyway
add_probe(no_plist)
set_target_properties(no_plist PROPERTIES MACOSX_BUNDLE FALSE)

file(GENERATE OUTPUT "${CMAKE_CURRENT_BINARY_DIR}/check.cmake" INPUT "${CMAKE_CURRENT_SOURCE_DIR}/check.cmake.in")
