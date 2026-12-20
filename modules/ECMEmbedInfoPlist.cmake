# SPDX-FileCopyrightText: 2026 Till Adam <adam@kde.org>
#
# SPDX-License-Identifier: BSD-3-Clause

#[=======================================================================[.rst:
ECMEmbedInfoPlist
-----------------

Embed an ``Info.plist`` into a macOS executable that is not an app bundle.

::

  ecm_embed_info_plist(<target>
                       IDENTIFIER <bundle identifier>
                       [NAME <bundle name>]
                       [AGENT])

Helper processes such as daemons, agents or KIO workers are installed as
plain executables rather than as app bundles, but macOS still reads some
of their properties from an ``Info.plist``. Without one the process has no
bundle identifier, which for example the macOS notification center
requires, and a GUI process gets a Dock icon. This function writes an
``Info.plist`` and links it into the executable's ``__TEXT,__info_plist``
section, where macOS and ``codesign`` find it.

``<target>`` must be an executable created with ``add_executable()`` and
not be an alias. Its ``MACOSX_BUNDLE`` property is set to ``FALSE``, as
:kde-module:`KDECMakeSettings` turns app bundles on by default.

``IDENTIFIER`` is the ``CFBundleIdentifier``, e.g. ``org.kde.myagent``.

``NAME`` is the ``CFBundleName``. It defaults to the target's
``OUTPUT_NAME``, or to the target name if that is not set.

``AGENT`` sets ``LSUIElement``, so that a process with a user interface
does not get a Dock icon or menu bar. Note that Qt then leaves a process
that is not an app bundle background-only
(``NSApplicationActivationPolicyProhibited``), in which it cannot show
windows; set the activation policy to
``NSApplicationActivationPolicyAccessory`` after creating the
``QApplication`` if the process needs to show dialogs.

On platforms other than macOS the call has no effect.

Since 6.34
#]=======================================================================]

cmake_policy(VERSION 3.16)

set(_ECM_EMBED_INFO_PLIST_DIR "${CMAKE_CURRENT_LIST_DIR}")

function(ecm_embed_info_plist target)
    set(options AGENT)
    set(oneValueArgs IDENTIFIER NAME)
    cmake_parse_arguments(ARG "${options}" "${oneValueArgs}" "" ${ARGN})

    if(ARG_UNPARSED_ARGUMENTS)
        message(FATAL_ERROR "Unexpected arguments to ecm_embed_info_plist: ${ARG_UNPARSED_ARGUMENTS}")
    endif()
    if(NOT ARG_IDENTIFIER)
        message(FATAL_ERROR "No IDENTIFIER argument given to ecm_embed_info_plist")
    endif()
    if(NOT TARGET ${target})
        message(FATAL_ERROR "ecm_embed_info_plist called with a non-existing target: ${target}")
    endif()
    get_target_property(target_type ${target} TYPE)
    if(NOT target_type STREQUAL "EXECUTABLE")
        message(FATAL_ERROR "Target argument passed to ecm_embed_info_plist is not an executable: ${target}")
    endif()
    get_target_property(aliased_target ${target} ALIASED_TARGET)
    if(aliased_target)
        message(FATAL_ERROR "Target argument passed to ecm_embed_info_plist must not be an alias: ${target}")
    endif()

    if(NOT APPLE OR IOS)
        return()
    endif()

    set_target_properties(${target} PROPERTIES MACOSX_BUNDLE FALSE)

    if(NOT ARG_NAME)
        get_target_property(ARG_NAME ${target} OUTPUT_NAME)
        if(NOT ARG_NAME)
            set(ARG_NAME ${target})
        endif()
    endif()

    # the plist is XML; the identifier is limited to alphanumerics, '-' and '.'
    string(REPLACE "&" "&amp;" ARG_NAME "${ARG_NAME}")
    string(REPLACE "<" "&lt;" ARG_NAME "${ARG_NAME}")
    string(REPLACE ">" "&gt;" ARG_NAME "${ARG_NAME}")

    set(ECM_INFO_PLIST_IDENTIFIER "${ARG_IDENTIFIER}")
    set(ECM_INFO_PLIST_NAME "${ARG_NAME}")
    set(ECM_INFO_PLIST_AGENT_KEY "")
    if(ARG_AGENT)
        set(ECM_INFO_PLIST_AGENT_KEY "    <key>LSUIElement</key>\n    <true/>\n")
    endif()

    set(plist "${CMAKE_CURRENT_BINARY_DIR}/${target}_Info.plist")
    configure_file("${_ECM_EMBED_INFO_PLIST_DIR}/ECMEmbedInfoPlist.plist.in" "${plist}" @ONLY)

    target_link_options(${target} PRIVATE "LINKER:-sectcreate,__TEXT,__info_plist,${plist}")
    set_property(TARGET ${target} APPEND PROPERTY LINK_DEPENDS "${plist}")
endfunction()
