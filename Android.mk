# This is the Android makefile for libyuv for NDK.
#
# UVCAndroid fork: source list mirrors upstream Android.bp (which is the
# up-to-date one; upstream Android.mk has fallen behind and misses SVE/SME).
# The static/shared module split, the jpeg-turbo dependency and the 16KB page
# size alignment are UVCAndroid specific.
LOCAL_PATH:= $(call my-dir)

include $(CLEAR_VARS)

LOCAL_CPP_EXTENSION := .cc

LOCAL_SRC_FILES := \
    source/compare.cc           \
    source/compare_common.cc    \
    source/compare_gcc.cc       \
    source/compare_hvx.cc       \
    source/compare_la.cc        \
    source/compare_neon.cc      \
    source/compare_neon64.cc    \
    source/compare_win.cc       \
    source/convert.cc           \
    source/convert_argb.cc      \
    source/convert_from.cc      \
    source/convert_from_argb.cc \
    source/convert_to_argb.cc   \
    source/convert_to_i420.cc   \
    source/cpu_id.cc            \
    source/planar_functions.cc  \
    source/rotate.cc            \
    source/rotate_any.cc        \
    source/rotate_argb.cc       \
    source/rotate_common.cc     \
    source/rotate_gcc.cc        \
    source/rotate_hvx.cc        \
    source/rotate_la.cc         \
    source/rotate_neon.cc       \
    source/rotate_neon64.cc     \
    source/rotate_rvv.cc        \
    source/rotate_sme.cc        \
    source/rotate_sve.cc        \
    source/rotate_win.cc        \
    source/row_any.cc           \
    source/row_common.cc        \
    source/row_gcc.cc           \
    source/row_hvx.cc           \
    source/row_la.cc            \
    source/row_neon.cc          \
    source/row_neon64.cc        \
    source/row_rvv.cc           \
    source/row_sme.cc           \
    source/row_sve.cc           \
    source/row_win.cc           \
    source/scale.cc             \
    source/scale_any.cc         \
    source/scale_argb.cc        \
    source/scale_common.cc      \
    source/scale_gcc.cc         \
    source/scale_hvx.cc         \
    source/scale_la.cc          \
    source/scale_neon.cc        \
    source/scale_neon64.cc      \
    source/scale_rgb.cc         \
    source/scale_rvv.cc         \
    source/scale_sme.cc         \
    source/scale_uv.cc          \
    source/scale_win.cc         \
    source/video_common.cc

common_CFLAGS := -Wall -fexceptions
# NDK clang defines CLANG_HAS_SME on Android arm64 but cannot compile SME code
# (__arm_new("za") / za register), so fall back to the NEON/SVE2 paths.
common_CFLAGS += -DLIBYUV_DISABLE_SME
ifneq ($(LIBYUV_DISABLE_JPEG), "yes")
LOCAL_SRC_FILES += \
    source/convert_jpeg.cc      \
    source/mjpeg_decoder.cc     \
    source/mjpeg_validate.cc
common_CFLAGS += -DHAVE_JPEG
# LOCAL_SHARED_LIBRARIES := libjpeg
LOCAL_SHARED_LIBRARIES := jpeg-turbo
endif

LOCAL_CFLAGS += $(common_CFLAGS)
LOCAL_EXPORT_C_INCLUDES := $(LOCAL_PATH)/include
LOCAL_C_INCLUDES += $(LOCAL_PATH)/include
LOCAL_EXPORT_C_INCLUDE_DIRS := $(LOCAL_PATH)/include

LOCAL_MODULE := libyuv_static
LOCAL_MODULE_TAGS := optional

include $(BUILD_STATIC_LIBRARY)

include $(CLEAR_VARS)

LOCAL_WHOLE_STATIC_LIBRARIES := libyuv_static
# 模块名需与产物名 libyuv.so 去掉 lib 前缀后一致（AGP 传 yuv 目标）
LOCAL_MODULE := yuv
ifneq ($(LIBYUV_DISABLE_JPEG), "yes")
# LOCAL_SHARED_LIBRARIES := libjpeg
LOCAL_SHARED_LIBRARIES := jpeg-turbo
endif
LOCAL_LDFLAGS += -Wl,-z,max-page-size=16384
LOCAL_LDFLAGS += -Wl,-z,common-page-size=16384
include $(BUILD_SHARED_LIBRARY)
