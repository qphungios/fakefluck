ARCHS = arm64
DEBUG = 0
FINALPACKAGE = 1
FOR_RELEASE = 1
THEOS_PACKAGE_SCHEME = rootless
TARGET = iphone:clang:latest:14.0

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = qphungios

# Cờ biên dịch chung
COMMON_FLAGS = -I. -Wall -Wno-deprecated-declarations -Wno-unused-variable \
               -Wno-unused-function -Wno-unused-value \
               -Os -flto -fvisibility=hidden -fvisibility-inlines-hidden \
               -fmerge-all-constants -ffunction-sections -fdata-sections \
               -fstack-protector-strong

CXX_FLAGS = -std=c++17 -fno-rtti -DNDEBUG

$(TWEAK_NAME)_CCFLAGS = $(COMMON_FLAGS) $(CXX_FLAGS)
$(TWEAK_NAME)_CFLAGS  = $(COMMON_FLAGS) -fobjc-arc

$(TWEAK_NAME)_FRAMEWORKS = UIKit Foundation Security QuartzCore CoreGraphics CoreText AVFoundation Accelerate GLKit SystemConfiguration GameController

# Dùng đường dẫn tuyệt đối theo thư mục project để build được trên CI (GitHub Actions)
$(TWEAK_NAME)_LDFLAGS = -Wl,-x -Wl,-S -Wl,-dead_strip -flto \
                        $(THEOS_PROJECT_DIR)/Other/libdobby_fixed.a \
                        $(THEOS_PROJECT_DIR)/libAPIClient.a

$(TWEAK_NAME)_FILES = ImGuiDrawView.mm \
                      oxorany/oxorany.cpp \
                      $(wildcard Esp/*.mm) \
                      $(wildcard Esp/*.m) \
                      $(wildcard IMGUI/*.cpp) \
                      $(wildcard IMGUI/*.mm)

include $(THEOS_MAKE_PATH)/tweak.mk
