
TARGET := iphone:clang:latest:15.0
ARCHS := arm64

include $(THEOS)/makefiles/common.mk

TWEAK_NAME := YWPAccountManager

YWPAccountManager_FILES := \
    Sources/Tweak.xm \
    sources/Glassmenu.mm

YWPAccountManager_FRAMEWORKS := UIKit
YWPAccountManager_CFLAGS := -fobjc-arc
YWPAccountManager_CCFLAGS := -std=c++17

include $(THEOS_MAKE_PATH)/tweak.mk
