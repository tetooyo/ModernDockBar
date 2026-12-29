ARCHS = armv7
TARGET = iphone:clang:latest:9.0

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = ModernDockBar
ModernDockBar_FILES = Tweak.x
ModernDockBar_FRAMEWORKS = UIKit QuartzCore
ModernDockBar_CFLAGS = -fobjc-arc
ModernDockBar_LDFLAGS = -lSystem -Wl,-undefined,dynamic_lookup

include $(THEOS_MAKE_PATH)/tweak.mk