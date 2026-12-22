THEOS_PACKAGE_SCHEME = rootless
ARCHS = arm64
FINALPACKAGE = 1
TARGET := iphone:clang:16.5:15.0
INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = TwoUI

TwoUI_FILES = Tweak.x
TwoUI_CFLAGS = -fobjc-arc
TwoUI_FRAMEWORKS = UIKit CoreGraphics CoreText

include $(THEOS_MAKE_PATH)/tweak.mk
