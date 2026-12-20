/*
    SPDX-FileCopyrightText: 2026 Till Adam <adam@kde.org>

    SPDX-License-Identifier: BSD-3-Clause
*/

#include <stdio.h>

#ifdef __APPLE__
#include <CoreFoundation/CoreFoundation.h>

static void print_key(CFBundleRef bundle, const char *label, CFStringRef key)
{
    char buffer[256] = "(none)";
    CFTypeRef value = CFBundleGetValueForInfoDictionaryKey(bundle, key);
    if (value && CFGetTypeID(value) == CFStringGetTypeID()) {
        CFStringGetCString((CFStringRef)value, buffer, sizeof(buffer), kCFStringEncodingUTF8);
    } else if (value && CFGetTypeID(value) == CFBooleanGetTypeID()) {
        snprintf(buffer, sizeof(buffer), "%s", CFBooleanGetValue((CFBooleanRef)value) ? "true" : "false");
    }
    printf("%s=%s\n", label, buffer);
}
#endif

int main(void)
{
#ifdef __APPLE__
    CFBundleRef bundle = CFBundleGetMainBundle();
    print_key(bundle, "identifier", kCFBundleIdentifierKey);
    print_key(bundle, "name", kCFBundleNameKey);
    print_key(bundle, "agent", CFSTR("LSUIElement"));
#endif
    return 0;
}
