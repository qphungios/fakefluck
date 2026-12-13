// Code By qphungios (tele : @qphungios)
#import <Metal/Metal.h>
#import <MetalKit/MetalKit.h>
#import <Foundation/Foundation.h>
#include <iostream>
#include <UIKit/UIKit.h>
#include <vector>
#import "pthread.h"
#include <array>
#import <os/log.h>
#include <cmath>
#include <deque>
#include <fstream>
#include <algorithm>
#include <string>
#include <sstream>
#include <cstring>
#include <cstdlib>
#include <cstdio>
#include <cstdint>
#include <cinttypes>
#include <cerrno>
#include <cctype>
#import <objc/message.h>
#import <objc/runtime.h>
#import <WebKit/WebKit.h>

#pragma clang diagnostic ignored "-Wunguarded-availability-new"
#pragma clang diagnostic ignored "-Wavailability"

#import "Esp/CaptainHook.h"
#import "Esp/ImGuiDrawView.h"
#import "IMGUI/imgui.h"
#import "IMGUI/imgui_internal.h"
#import "IMGUI/imgui_impl_metal.h"
#import "IMGUI/zzz.h"
#include "oxorany/oxorany_include.h"
#import "Helper/Mem.h"
#include "font.h"
#import "Helper/Vector3.h"
#import "Helper/Vector2.h"
#import "Helper/Quaternion.h"
#import "Helper/Monostring.h"
#include "Helper/font.h"
#include "Helper/data.h"

ImFont* verdana_smol;
ImFont* pixel_big = {};
ImFont* pixel_smol = {};

#include "Helper/Obfuscate.h"
#import "Helper/Hooks.h"
#include <OpenGLES/ES2/gl.h>
#include <OpenGLES/ES2/glext.h>
#include <unistd.h>
#include "Other/dobby_defines.h"
#import "Other/H5hook.h"
#include "Other/Paste.h"

namespace _vstr {
    template <size_t N, uint32_t K>
    struct EncStr {
        char data[N];
        constexpr EncStr(const char (&s)[N]) : data{} {
            uint32_t k = K;
            for (size_t i = 0; i < N; ++i) {
                k = k * 1664525u + 1013904223u;
                uint8_t kb = (uint8_t)((k >> 16) ^ (k >> 8) ^ (i * 131u));
                data[i] = (char)((uint8_t)s[i] ^ kb);
            }
        }
        __attribute__((always_inline)) inline NSString* decode() const {
            char buf[N];
            uint32_t k = K;
            for (size_t i = 0; i < N; ++i) {
                k = k * 1664525u + 1013904223u;
                uint8_t kb = (uint8_t)((k >> 16) ^ (k >> 8) ^ (i * 131u));
                buf[i] = (char)((uint8_t)data[i] ^ kb);
            }
            buf[N-1] = '\0';
            return [NSString stringWithUTF8String:buf];
        }
    };
}
#define _VSTR_KEY ( ((uint32_t)__LINE__ * 2654435761u) ^ ((uint32_t)__COUNTER__ * 2246822519u) ^ 0xDEADBEEFu )
#define DSTR(s) ([]() -> NSString* { \
    constexpr uint32_t _k = _VSTR_KEY; \
    constexpr _vstr::EncStr<sizeof(s), _k> _e(s); \
    return _e.decode(); \
}())
static inline NSString* DSTR_(const char* s) {
    return [NSString stringWithUTF8String:s];
}

#include <sys/sysctl.h>

static inline bool _isBeingDebugged(void) {
    struct kinfo_proc info = {};
    size_t size = sizeof(info);
    int mib[4] = { CTL_KERN, KERN_PROC, KERN_PROC_PID, (int)getpid() };
    sysctl(mib, 4, &info, &size, NULL, 0);
    return (info.kp_proc.p_flag & P_TRACED) != 0;
}

static inline bool _checkTimingAnomaly(void) {
    struct timespec t1, t2;
    clock_gettime(CLOCK_MONOTONIC, &t1);
    volatile uint64_t x = 0;
    for (int i = 0; i < 1000; i++) x += i;
    clock_gettime(CLOCK_MONOTONIC, &t2);
    uint64_t elapsedNs = (t2.tv_sec - t1.tv_sec) * 1000000000ULL
                       + (t2.tv_nsec - t1.tv_nsec);
    return elapsedNs > 5000000ULL; 
}

static void checkAntiDebug(void) {
    static int _countdown = 120;
    if (--_countdown > 0) return;
    _countdown = 180;
    if (_isBeingDebugged() || _checkTimingAnomaly()) {
        Vars.Aimbot = false;
        Vars.Enable = false;
        SilentAim   = false;
        CheckWall1  = false;
        usleep((arc4random() % 500000) + 100000);
    }
}
#define Hook(x, y, z) \
{ \
    NSString* result_##y = StaticInlineHookPatch(("Frameworks/UnityFramework.framework/UnityFramework"), x, nullptr); \
    if (result_##y) { \
        void* result = StaticInlineHookFunction(("Frameworks/UnityFramework.framework/UnityFramework"), x, (void *) y); \
        *(void **) (&z) = (void*) result; \
    } \
}

static float fixLoginTimeout = 60.0f;
static _Atomic(bool) MenDeal = true;
static int   MenuColorTheme  = 0;
static BOOL  isDarkMode      = YES;
static float menuAlpha       = 1.0f;
static float menuScale       = 1.0f;
static int   menuCornerStyle = 0;
static BOOL  isStreamProof   = NO;
static float espLineHue     = 0.0f;   
static float espBoxHue      = 0.55f;  
static float espSkeletonHue = 0.33f;  
static float espFovHue      = 0.0f;   


#define kWidth  [UIScreen mainScreen].bounds.size.width
#define kHeight [UIScreen mainScreen].bounds.size.height
#define kScale  [UIScreen mainScreen].scale

static const CGFloat kSidebarWidth     = 62;
static const CGFloat kTabIconSize      = 44;
static const CGFloat kTabIconImageSize = 20;
static const CGFloat kTabSpacing       = 10;
static const CGFloat kPillHeight       = 40;
static const CGFloat kPillSpacing      = 6;
static const CGFloat kContentPadding   = 10;

typedef NS_ENUM(NSInteger, MenuTab) {
    MenuTabAimbot = 0, 
    MenuTabESP, 
    MenuTabMisc, 
    MenuTabSettings,
    MenuTabProfile,
    MenuTabSave
};

@interface ImGuiDrawView () <MTKViewDelegate, UIGestureRecognizerDelegate>

@property (nonatomic, strong) id <MTLDevice> device;
@property (nonatomic, strong) id <MTLCommandQueue> commandQueue;

@property (nonatomic, strong) UIView *floatingPanel;
@property (nonatomic, strong) UIScrollView *sidebarScrollView;
@property (nonatomic, strong) UIView *sidebarView;
@property (nonatomic, strong) UIView *sidebarBg; 
@property (nonatomic, strong) UIScrollView *contentScrollView;
@property (nonatomic, strong) UIView *contentContainer;
@property (nonatomic, assign) MenuTab currentTab;
@property (nonatomic, strong) NSMutableArray *tabButtons;
@property (nonatomic, strong) NSMutableDictionary *checkboxStates;
@property (nonatomic, strong) NSMutableDictionary *allCheckboxes;
@property (nonatomic, strong) UIButton *headerButton;
@property (nonatomic, strong) UIButton *themeToggle;
@property (nonatomic, strong) UIButton *closeButton;
@property (nonatomic, assign) CGFloat panelWidth;
@property (nonatomic, assign) CGFloat panelHeight;

// Key info — lưu sau khi verify thành công
@property (nonatomic, strong) NSString *keyExpiresAt;   // ISO string
@property (nonatomic, strong) NSDate   *keyExpiryDate;  // parsed date
@property (nonatomic, strong) NSTimer  *keyCountdownTimer;


- (CGFloat)addComboRow:(NSString *)title options:(NSArray *)options optionNames:(const char **)names selectedIdx:(int)sel tag:(NSInteger)tag atY:(CGFloat)y width:(CGFloat)w padding:(CGFloat)p;
- (CGFloat)addFeaturePill:(NSString *)title key:(NSString *)key value:(BOOL)val selector:(SEL)sel atY:(CGFloat)y width:(CGFloat)w padding:(CGFloat)p;
- (CGFloat)addSliderPill:(NSString *)title value:(CGFloat)val min:(CGFloat)min max:(CGFloat)max selector:(SEL)sel atY:(CGFloat)y width:(CGFloat)w padding:(CGFloat)p;
- (CGFloat)addHueSlider:(NSString *)title tag:(int)tag hue:(float)hue atY:(CGFloat)y width:(CGFloat)w padding:(CGFloat)p;
- (CGFloat)addSectionLabel:(NSString *)text atY:(CGFloat)y width:(CGFloat)w padding:(CGFloat)p;
- (CGFloat)addButtonPill:(NSString *)title selector:(SEL)sel atY:(CGFloat)y width:(CGFloat)w padding:(CGFloat)p;
- (CGFloat)addIconFeaturePill:(NSString *)title iconName:(NSString *)iconName key:(NSString *)key value:(BOOL)val selector:(SEL)sel atY:(CGFloat)y width:(CGFloat)w padding:(CGFloat)p;
- (void)comboOptionTapped:(UIButton *)sender;

@end

@implementation ImGuiDrawView

ImFont *_espFont;

#pragma mark - Theme & Colors

- (UIColor *)backgroundColor {
    return isDarkMode ? [UIColor colorWithRed:0.04 green:0.04 blue:0.04 alpha:1.0] : [UIColor colorWithRed:0.95 green:0.95 blue:0.95 alpha:1.0];
}

- (UIColor *)textColor { 
    return isDarkMode ? [UIColor whiteColor] : [UIColor blackColor]; 
}

- (UIColor *)secondaryTextColor { 
    return [UIColor colorWithWhite:0.5 alpha:1.0]; 
}

- (UIColor *)accentColor {
    if (MenuColorTheme == 0) return [UIColor colorWithRed:0.85 green:0.10 blue:0.15 alpha:1.0];
    if (MenuColorTheme == 1) return [UIColor colorWithRed:0.2 green:0.5 blue:1.0 alpha:1.0]; 
    if (MenuColorTheme == 2) return [UIColor colorWithRed:0.2 green:1.0 blue:0.2 alpha:1.0]; 
    return [UIColor colorWithRed:1.0 green:0.4 blue:0.8 alpha:1.0]; 
}

- (UIColor *)pillColor {
    return isDarkMode ? [UIColor colorWithRed:0.12 green:0.12 blue:0.12 alpha:1.0] : [UIColor colorWithWhite:0.92 alpha:1.0];
}

- (UIColor *)checkboxOffColor { 
    return isDarkMode ? [UIColor colorWithWhite:0.25 alpha:1.0] : [UIColor colorWithWhite:0.7 alpha:1.0]; 
}

- (UIColor *)glowColor {
    return [[self accentColor] colorWithAlphaComponent:0.7];
}

- (UIColor *)sidebarBackgroundColor {
    return isDarkMode ? [UIColor colorWithRed:0.06 green:0.06 blue:0.08 alpha:1.0] : [UIColor colorWithRed:0.90 green:0.90 blue:0.92 alpha:1.0];
}

- (UIColor *)sidebarButtonColor:(BOOL)selected {
    if (isDarkMode) {
        return selected ? [UIColor colorWithRed:0.18 green:0.14 blue:0.14 alpha:1.0] : [UIColor colorWithRed:0.14 green:0.14 blue:0.18 alpha:1.0];
    } else {
        return selected ? [[self accentColor] colorWithAlphaComponent:0.15] : [UIColor whiteColor];
    }
}

#pragma mark - Setup & Lifecycle

- (instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil {
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    
    _device = MTLCreateSystemDefaultDevice();
    _commandQueue = [_device newCommandQueue];
    if (!self.device) abort();

    IMGUI_CHECKVERSION();
    ImGui::CreateContext();
    ImGuiIO& io = ImGui::GetIO(); (void)io;
    io.IniFilename = nullptr; 

    static ImVector<ImWchar> gVietRanges;
    {
        ImFontGlyphRangesBuilder builder;
        builder.AddRanges(io.Fonts->GetGlyphRangesDefault());
        builder.AddRanges(io.Fonts->GetGlyphRangesVietnamese());
        builder.BuildRanges(&gVietRanges);
    }
    ImFontConfig cfg;
    cfg.OversampleH = 2; cfg.OversampleV = 2;
    ImFont* mainFont = io.Fonts->AddFontFromMemoryTTF((void*)NotoSansViet, (int)sizeof(NotoSansViet), 16.0f, &cfg, gVietRanges.Data);

    ImFont* bigFont = io.Fonts->AddFontFromMemoryTTF((void*)NotoSansViet, (int)sizeof(NotoSansViet), 32.0f, &cfg, gVietRanges.Data);

    verdana_smol = mainFont;
    pixel_big    = bigFont;
    pixel_smol   = mainFont;

    ImGui_ImplMetal_Init(_device);
    return self;
}

+ (void)showChange:(BOOL)open {
    MenDeal = open;
}

- (MTKView *)mtkView { return (MTKView *)self.view; }

- (void)loadView {
    CGFloat w = [UIApplication sharedApplication].windows[0].rootViewController.view.frame.size.width;
    CGFloat h = [UIApplication sharedApplication].windows[0].rootViewController.view.frame.size.height;
    self.view = [[MTKView alloc] initWithFrame:CGRectMake(0, 0, w, h)];
}

#pragma mark - Touch Forwarding to ImGui

- (void)updateIOWithTouchEvent:(UIEvent *)event {
    UITouch *anyTouch = event.allTouches.anyObject;
    CGPoint touchLocation = [anyTouch locationInView:self.view];
    ImGuiIO &io = ImGui::GetIO();
    io.MousePos = ImVec2(touchLocation.x, touchLocation.y);
    BOOL hasActiveTouch = NO;
    for (UITouch *touch in event.allTouches) {
        if (touch.phase != UITouchPhaseEnded && touch.phase != UITouchPhaseCancelled) {
            hasActiveTouch = YES;
            break;
        }
    }
    io.MouseDown[0] = hasActiveTouch;
}

- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event { [self updateIOWithTouchEvent:event]; }
- (void)touchesMoved:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event { [self updateIOWithTouchEvent:event]; }
- (void)touchesCancelled:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event { [self updateIOWithTouchEvent:event]; }
- (void)touchesEnded:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event { [self updateIOWithTouchEvent:event]; }

- (void)viewDidLoad {
    [super viewDidLoad];
    self.mtkView.device          = self.device;
    self.mtkView.delegate        = self;
    self.mtkView.clearColor      = MTLClearColorMake(0, 0, 0, 0);
    self.mtkView.backgroundColor = [UIColor clearColor];
    self.mtkView.clipsToBounds   = YES;
    
    initAutoFireHook();
    Hook(0x5C22FA8 , BLAGCMCGEJG1, old_BLAGCMCGEJG1);
    


    game_sdk->init();
    [self loadSavedSettings]; 

    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        pthread_t spinThread;
        pthread_create(&spinThread, NULL, SpinBotLoop, NULL);
        pthread_detach(spinThread); 
    });

    self.panelWidth  = 430; 
    self.panelHeight = 330; 
    self.currentTab = MenuTabAimbot;
    self.tabButtons = [NSMutableArray array];
    self.checkboxStates = [NSMutableDictionary dictionary];
    self.allCheckboxes = [NSMutableDictionary dictionary];
    
    [self setupFloatingPanel];
    [self setupSidebar];
    [self setupHeaderBar];
    [self setupContentArea];
    
    [self loadTabContent:self.currentTab];
    [self updateSidebarForTab:self.currentTab];
}


#pragma mark - UIKit Setup

- (void)setupFloatingPanel {
    self.floatingPanel = [[UIView alloc] initWithFrame:CGRectMake(40, 40, self.panelWidth, self.panelHeight)];
    self.floatingPanel.backgroundColor = [self backgroundColor];
    self.floatingPanel.clipsToBounds = YES;
    self.floatingPanel.layer.masksToBounds = NO;
    self.floatingPanel.layer.shadowOpacity = 0.0;
    self.floatingPanel.layer.borderWidth = 0.5;
    self.floatingPanel.layer.borderColor = [[self accentColor] colorWithAlphaComponent:0.25].CGColor;
    
    self.floatingPanel.alpha = menuAlpha;
    self.floatingPanel.transform = CGAffineTransformMakeScale(menuScale, menuScale);

    [self.view addSubview:self.floatingPanel];

    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handleDrag:)];
    [self.floatingPanel addGestureRecognizer:pan];
}

- (void)handleDrag:(UIPanGestureRecognizer *)g { 
    UIView *v = g.view; 
    CGPoint t = [g translationInView:v.superview]; 
    v.center = CGPointMake(v.center.x + t.x, v.center.y + t.y); 
    [g setTranslation:CGPointZero inView:v.superview]; 
}

- (void)setupSidebar {
    self.sidebarBg = [[UIView alloc] initWithFrame:CGRectMake(0, 0, kSidebarWidth, self.panelHeight)];
    self.sidebarBg.backgroundColor = [self sidebarBackgroundColor];
    [self.floatingPanel addSubview:self.sidebarBg];

    [self applyCornerStyle];

    UIView *sep = [[UIView alloc] initWithFrame:CGRectMake(kSidebarWidth-0.5, 16, 0.5, self.panelHeight-32)];
    sep.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.06];
    [self.floatingPanel addSubview:sep];

    NSArray *icons = @[@"scope", @"eye.fill", @"cube.box.fill", @"gearshape.fill", @"person.fill", @"square.and.arrow.down.fill"];
    NSInteger count = icons.count;

    CGFloat totalH = count * kTabIconSize + (count-1) * kTabSpacing;
    CGFloat startY = (self.panelHeight - totalH) / 2.0;
    if (startY < 16) startY = 16;

    self.sidebarView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, kSidebarWidth, self.panelHeight)];
    [self.sidebarBg addSubview:self.sidebarView];

    for (int i = 0; i < (int)count; i++) {
        CGFloat iconX = (kSidebarWidth - kTabIconSize) / 2.0;
        CGFloat iconY = startY + i * (kTabIconSize + kTabSpacing);

        UIButton *btn = [[UIButton alloc] initWithFrame:CGRectMake(iconX, iconY, kTabIconSize, kTabIconSize)];
        btn.backgroundColor = [self sidebarButtonColor:(i == self.currentTab)];
        btn.layer.cornerRadius = kTabIconSize / 2.0;
        btn.tag = i;

        NSString *iconName = icons[i];
        if ([iconName isEqualToString:@"eye.fill"]) iconName = @"eye";
        if ([iconName isEqualToString:@"cube.box.fill"]) iconName = @"cube";
        if ([iconName isEqualToString:@"gearshape.fill"]) iconName = @"gearshape";
        if ([iconName isEqualToString:@"person.fill"]) iconName = @"person";
        if ([iconName isEqualToString:@"square.and.arrow.down.fill"]) iconName = @"square.and.arrow.down";

        UIImageView *iv = [[UIImageView alloc] initWithFrame:CGRectMake(
            (kTabIconSize - kTabIconImageSize) / 2.0,
            (kTabIconSize - kTabIconImageSize) / 2.0,
            kTabIconImageSize, kTabIconImageSize)];
        iv.image = [[UIImage systemImageNamed:iconName]
            imageByApplyingSymbolConfiguration:
                [UIImageSymbolConfiguration configurationWithPointSize:16 weight:UIImageSymbolWeightMedium]];
        iv.tintColor = (i == self.currentTab) ? [self accentColor] : [UIColor colorWithWhite:0.55 alpha:1.0];
        iv.contentMode = UIViewContentModeScaleAspectFit;
        iv.tag = 100;
        [btn addSubview:iv];

        [btn addTarget:self action:@selector(tabButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
        [self.sidebarView addSubview:btn];
        [self.tabButtons addObject:btn];
    }
}

- (void)setupHeaderBar {
    CGFloat hdrH      = 54.0f;
    CGFloat btnSize   = 36.0f;
    CGFloat gap       = 8.0f;
    CGFloat pillH     = 38.0f;
    CGFloat pillY     = (hdrH - pillH) / 2.0f;

    CGFloat hdrX = kSidebarWidth + gap;
    CGFloat hdrW = self.panelWidth - hdrX - btnSize - gap - btnSize - gap - gap;

    self.headerButton = [[UIButton alloc] initWithFrame:CGRectMake(hdrX, pillY, hdrW, pillH)];
    self.headerButton.backgroundColor = [self pillColor];
    self.headerButton.layer.cornerRadius = pillH / 2.0f;
    self.headerButton.clipsToBounds = YES;
    [self.floatingPanel addSubview:self.headerButton];

    UIImageView *headerIcon = [[UIImageView alloc] initWithFrame:CGRectMake(12, (pillH-20)/2.0f, 20, 20)];
    headerIcon.image = [[UIImage systemImageNamed:@"scope"]
        imageByApplyingSymbolConfiguration:
            [UIImageSymbolConfiguration configurationWithPointSize:15 weight:UIImageSymbolWeightSemibold]];
    headerIcon.tintColor = [self accentColor];
    headerIcon.tag = 2001;
    [self.headerButton addSubview:headerIcon];

    UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(38, 0, hdrW - 48, pillH)];
    titleLabel.text = [self loc:DSTR("tab_aimbot")]; 
    titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightBold];
    titleLabel.textColor = [self accentColor];
    titleLabel.tag = 2002;
    [self.headerButton addSubview:titleLabel];

    CGFloat moonX = self.panelWidth - gap - btnSize - gap - btnSize;
    CGFloat btnY  = pillY;
    self.themeToggle = [UIButton buttonWithType:UIButtonTypeSystem];
    self.themeToggle.frame = CGRectMake(moonX, btnY, btnSize, btnSize);
    self.themeToggle.backgroundColor = [self pillColor];
    self.themeToggle.layer.cornerRadius = btnSize / 2.0f;
    [self.themeToggle setImage:
        [[UIImage systemImageNamed:isDarkMode ? @"moon.fill" : @"sun.max.fill"]
            imageByApplyingSymbolConfiguration:
                [UIImageSymbolConfiguration configurationWithPointSize:13 weight:UIImageSymbolWeightSemibold]]
        forState:UIControlStateNormal];
    self.themeToggle.tintColor = [self accentColor];
    [self.themeToggle addTarget:self action:@selector(toggleTheme) forControlEvents:UIControlEventTouchUpInside];
    [self.floatingPanel addSubview:self.themeToggle];

    CGFloat closeX = self.panelWidth - gap - btnSize;
    self.closeButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.closeButton.frame = CGRectMake(closeX, btnY, btnSize, btnSize);
    self.closeButton.backgroundColor = [self pillColor];
    self.closeButton.layer.cornerRadius = btnSize / 2.0f;
    [self.closeButton setImage:
        [[UIImage systemImageNamed:@"xmark"]
            imageByApplyingSymbolConfiguration:
                [UIImageSymbolConfiguration configurationWithPointSize:12 weight:UIImageSymbolWeightBold]]
        forState:UIControlStateNormal];
    self.closeButton.tintColor = [self accentColor];
    [self.closeButton addTarget:self action:@selector(animateClose) forControlEvents:UIControlEventTouchUpInside];
    [self.floatingPanel addSubview:self.closeButton];

    UIView *line = [[UIView alloc] initWithFrame:
        CGRectMake(kSidebarWidth + 8, 18 + hdrH - 0.5, self.panelWidth - kSidebarWidth - 16, 0.5)];
    line.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.06];
    [self.floatingPanel addSubview:line];
}

- (void)setupContentArea {
    CGFloat hdrH = 54.0f;
    CGFloat h = self.panelHeight - hdrH;
    CGFloat w = self.panelWidth - kSidebarWidth;

    self.contentScrollView = [[UIScrollView alloc] initWithFrame:CGRectMake(kSidebarWidth, hdrH, w, h)];
    self.contentScrollView.showsVerticalScrollIndicator = YES;
    self.contentScrollView.indicatorStyle = UIScrollViewIndicatorStyleWhite;
    self.contentScrollView.alwaysBounceVertical = YES;
    [self.floatingPanel addSubview:self.contentScrollView];

    self.contentContainer = [[UIView alloc] initWithFrame:CGRectMake(0, 0, w, h)];
    [self.contentScrollView addSubview:self.contentContainer];
}

#pragma mark - Tab Logic

- (void)tabButtonTapped:(UIButton *)sender {
    if (sender.tag == self.currentTab) return;
    self.currentTab = (MenuTab)sender.tag;
    
    [self updateSidebarForTab:self.currentTab];
    [self loadTabContent:self.currentTab];
}

- (void)updateSidebarForTab:(MenuTab)tab {
    NSArray *titles = @[[self loc:DSTR("tab_aimbot")], [self loc:DSTR("tab_esp")], [self loc:DSTR("tab_misc")], [self loc:DSTR("tab_settings")], [self loc:DSTR("tab_profile")], [self loc:DSTR("tab_save")]];
    NSArray *icons  = @[@"scope", @"eye", @"cube", @"gearshape", @"person", @"message"];

    for (UIButton *btn in self.tabButtons) {
        UIImageView *iv = [btn viewWithTag:100];
        BOOL sel = (btn.tag == tab);
        iv.tintColor = sel ? [self accentColor] : [UIColor colorWithWhite:0.55 alpha:1.0];
        btn.backgroundColor = [self sidebarButtonColor:sel];
    }

    UIImageView *headerIcon = [self.headerButton viewWithTag:2001];
    UILabel     *titleLabel = [self.headerButton viewWithTag:2002];
    headerIcon.image = [[UIImage systemImageNamed:icons[tab]]
        imageByApplyingSymbolConfiguration:
            [UIImageSymbolConfiguration configurationWithPointSize:16 weight:UIImageSymbolWeightSemibold]];
    NSMutableAttributedString *as = [[NSMutableAttributedString alloc] initWithString:titles[tab]];
    [as addAttribute:NSKernAttributeName value:@(1.2) range:NSMakeRange(0, as.length)];
    titleLabel.attributedText = as;
}

- (void)loadTabContent:(MenuTab)tab {
    for (UIView *v in self.contentContainer.subviews) [v removeFromSuperview];
    
    CGFloat y = 4;
    CGFloat w = self.contentScrollView.frame.size.width - 20;
    CGFloat p = 10;

    if (tab != MenuTabSave) {
        y = [self addCreditText:y width:w padding:p];
    }
    
    switch (tab) {
        case MenuTabAimbot:   y = [self buildAimbotUI:y width:w padding:p]; break;
        case MenuTabESP:      y = [self buildEspUI:y width:w padding:p]; break;
        case MenuTabMisc:     y = [self buildMiscUI:y width:w padding:p]; break;
        case MenuTabSettings: y = [self buildSettingsUI:y width:w padding:p]; break;
        case MenuTabProfile:  y = [self buildProfileUI:y width:w padding:p]; break;
        case MenuTabSave:     y = [self buildSaveUI:y width:w padding:p]; break;
    }
    
    self.contentContainer.frame = CGRectMake(0, 0, w+20, y+15);
    self.contentScrollView.contentSize = self.contentContainer.bounds.size;
}

- (void)loadSavedSettings {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    if (![ud objectForKey:@"sv_marker"]) return; // nothing saved yet

    Vars.Aimbot         = [ud boolForKey:@"sv_Aimbot"];
    SilentAim           = [ud boolForKey:@"sv_SilentAim"];
    CheckWall1          = [ud boolForKey:@"sv_CheckWall1"];
    Vars.VisibleCheck   = [ud boolForKey:@"sv_VisibleCheck"];
    Vars.IgnoreKnocked  = [ud boolForKey:@"sv_IgnoreKnocked"];
    Vars.AimFov         = [ud floatForKey:@"sv_AimFov"];
    Vars.AimSpeed       = [ud floatForKey:@"sv_AimSpeed"];
    Vars.AimHitbox      = (int)[ud integerForKey:@"sv_AimHitbox"];
    Vars.AimMode        = (int)[ud integerForKey:@"sv_AimMode"];
    Vars.AimWhen        = (int)[ud integerForKey:@"sv_AimWhen"];

    // ESP
    Vars.Enable          = [ud boolForKey:@"sv_Enable"];
    Vars.Box             = [ud boolForKey:@"sv_Box"];
    Vars.lines           = [ud boolForKey:@"sv_lines"];
    Vars.Health          = [ud boolForKey:@"sv_Health"];
    Vars.Name            = [ud boolForKey:@"sv_Name"];
    Vars.skeleton        = [ud boolForKey:@"sv_skeleton"];
    Vars.Distance        = [ud boolForKey:@"sv_Distance"];
    Vars.circlepos       = [ud boolForKey:@"sv_circlepos"];
    Vars.enemycount      = [ud boolForKey:@"sv_enemycount"];
    if ([ud objectForKey:@"sv_espDrawDistance"])
        Vars.espDrawDistance = [ud floatForKey:@"sv_espDrawDistance"];

    Vars.SpinBotEnabled = [ud boolForKey:@"sv_SpinBot"];
    Vars.SpinBotSpeed   = [ud floatForKey:@"sv_SpinSpeed"];
    Vars.AutoFire       = [ud boolForKey:@"sv_AutoFire"];
    if ([ud objectForKey:@"sv_AutoFireDelay"])
        Vars.AutoFireDelay = [ud floatForKey:@"sv_AutoFireDelay"];
    Vars.camxa          = [ud boolForKey:@"sv_camxa"];
    Vars.CamXaValue     = [ud floatForKey:@"sv_CamXaValue"];
    Vars.AIRPlayer      = [ud boolForKey:@"sv_AIRPlayer"];
    Vars.underkill      = [ud boolForKey:@"sv_underkill"];

    NSString *lang = [ud stringForKey:@"vntool_lang"] ?: @"vi";
    extern int g_espLang;
    NSString *espLang = [ud stringForKey:@"vntool_esp_lang"] ?: lang;
    g_espLang = [espLang isEqualToString:@"vi"] ? 1 : 0;
    // Aimbot Random
    Vars.AimRandomEnable = [ud boolForKey:@"sv_AimRandom"];
    if ([ud objectForKey:@"sv_AimRandomMode"]) Vars.AimRandomMode = (int)[ud integerForKey:@"sv_AimRandomMode"];
    Vars.noreload       = [ud boolForKey:@"sv_noreload"];
    Vars.vohandan       = [ud boolForKey:@"sv_vohandan"];
    Vars.fastfire       = [ud boolForKey:@"sv_fastfire"];
    if ([ud objectForKey:@"sv_fixLoginTimeout"])
        fixLoginTimeout = [ud floatForKey:@"sv_fixLoginTimeout"];

    // ESP / FOV hue colors
    if ([ud objectForKey:@"sv_espLineHue"])     espLineHue     = [ud floatForKey:@"sv_espLineHue"];
    if ([ud objectForKey:@"sv_espBoxHue"])      espBoxHue      = [ud floatForKey:@"sv_espBoxHue"];
    if ([ud objectForKey:@"sv_espSkeletonHue"]) espSkeletonHue = [ud floatForKey:@"sv_espSkeletonHue"];
    if ([ud objectForKey:@"sv_espFovHue"])      espFovHue      = [ud floatForKey:@"sv_espFovHue"];

    // Menu / appearance
    if ([ud objectForKey:@"sv_MenuColorTheme"])  MenuColorTheme  = (int)[ud integerForKey:@"sv_MenuColorTheme"];
    if ([ud objectForKey:@"sv_menuCornerStyle"]) menuCornerStyle = (int)[ud integerForKey:@"sv_menuCornerStyle"];
    if ([ud objectForKey:@"sv_isDarkMode"])      isDarkMode      = [ud boolForKey:@"sv_isDarkMode"];
    if ([ud objectForKey:@"sv_isStreamProof"])   isStreamProof   = [ud boolForKey:@"sv_isStreamProof"];
    if ([ud objectForKey:@"sv_menuAlpha"])       menuAlpha       = [ud floatForKey:@"sv_menuAlpha"];
    if ([ud objectForKey:@"sv_menuScale"])       menuScale       = [ud floatForKey:@"sv_menuScale"];
}

#pragma mark - Build Save UI (Lưu & Xóa Setting + Ngôn ngữ)

- (CGFloat)buildSaveUI:(CGFloat)y width:(CGFloat)w padding:(CGFloat)p {

    y = [self addSectionLabel:[self loc:DSTR("language_title")] atY:y width:w padding:p];

    NSArray *langNames  = [ImGuiDrawView supportedLangNames];
    NSArray *langCodes  = [ImGuiDrawView supportedLangCodes];
    NSString *curLang   = [[NSUserDefaults standardUserDefaults] stringForKey:@"vntool_lang"] ?: @"vi";
    NSInteger cols = 2;
    CGFloat gap = 8;
    CGFloat btnW = (w - gap * (cols - 1)) / (CGFloat)cols;
    CGFloat btnH = 40;
    for (NSInteger i = 0; i < (NSInteger)langCodes.count; i++) {
        NSInteger row = i / cols;
        NSInteger col = i % cols;
        BOOL selected = [curLang isEqualToString:langCodes[i]];
        UIButton *lb  = [[UIButton alloc] initWithFrame:
            CGRectMake(p + col*(btnW+gap), y + row*(btnH+gap), btnW, btnH)];
        lb.backgroundColor    = [self pillColor];
        lb.layer.cornerRadius = btnH/2.0f;
        lb.layer.borderWidth  = selected ? 1.0 : 0.5;
        lb.layer.borderColor  = selected
            ? [[self accentColor] colorWithAlphaComponent:0.55].CGColor
            : [UIColor colorWithWhite:1.0 alpha:0.06].CGColor;
        [lb setTitle:langNames[i] forState:UIControlStateNormal];
        lb.titleLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
        [lb setTitleColor:selected ? [self accentColor] : [self textColor]
                 forState:UIControlStateNormal];
        lb.tag = i;
        [lb addTarget:self action:@selector(langBtnTapped:)
             forControlEvents:UIControlEventTouchUpInside];
        [self.contentContainer addSubview:lb];
    }
    NSInteger rows = ((NSInteger)langCodes.count + cols - 1) / cols;
    y += rows * (btnH + gap) + 6;

    y = [self addSectionLabel:[self loc:DSTR("save_title")] atY:y width:w padding:p];

    UILabel *saveDesc = [[UILabel alloc] initWithFrame:CGRectMake(p, y, w, 0)];
    saveDesc.text          = [self loc:DSTR("save_desc")];
    saveDesc.font          = [UIFont systemFontOfSize:12 weight:UIFontWeightRegular];
    saveDesc.textColor     = [[self textColor] colorWithAlphaComponent:0.6];
    saveDesc.numberOfLines = 0;
    CGSize sz1 = [saveDesc sizeThatFits:CGSizeMake(w, MAXFLOAT)];
    saveDesc.frame = CGRectMake(p, y, w, sz1.height);
    [self.contentContainer addSubview:saveDesc];
    y += sz1.height + 10;

    UIButton *saveBtn = [[UIButton alloc] initWithFrame:CGRectMake(p, y, w, 44)];
    saveBtn.backgroundColor   = [self pillColor];
    saveBtn.layer.cornerRadius = 22;
    saveBtn.layer.borderWidth  = 0.5;
    saveBtn.layer.borderColor  = [UIColor colorWithWhite:1.0 alpha:0.06].CGColor;
    [saveBtn setTitle:[self loc:DSTR("save_btn")] forState:UIControlStateNormal];
    [saveBtn setTitleColor:[self accentColor] forState:UIControlStateNormal];
    saveBtn.titleLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightBold];
    [saveBtn addTarget:self action:@selector(saveSettings)
              forControlEvents:UIControlEventTouchUpInside];
    [self.contentContainer addSubview:saveBtn];
    y += 44 + 10;

    y = [self addSectionLabel:[self loc:DSTR("delete_title")] atY:y width:w padding:p];

    UILabel *delDesc = [[UILabel alloc] initWithFrame:CGRectMake(p, y, w, 0)];
    delDesc.text          = [self loc:DSTR("delete_desc")];
    delDesc.font          = [UIFont systemFontOfSize:12 weight:UIFontWeightRegular];
    delDesc.textColor     = [[self textColor] colorWithAlphaComponent:0.6];
    delDesc.numberOfLines = 0;
    CGSize sz2 = [delDesc sizeThatFits:CGSizeMake(w, MAXFLOAT)];
    delDesc.frame = CGRectMake(p, y, w, sz2.height);
    [self.contentContainer addSubview:delDesc];
    y += sz2.height + 10;

    UIButton *delBtn = [[UIButton alloc] initWithFrame:CGRectMake(p, y, w, 44)];
    delBtn.backgroundColor   = [self pillColor];
    delBtn.layer.cornerRadius = 22;
    delBtn.layer.borderWidth  = 0.5;
    delBtn.layer.borderColor  = [UIColor colorWithWhite:1.0 alpha:0.06].CGColor;
    [delBtn setTitle:[self loc:DSTR("delete_btn")] forState:UIControlStateNormal];
    [delBtn setTitleColor:[self accentColor] forState:UIControlStateNormal];
    delBtn.titleLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightBold];
    [delBtn addTarget:self action:@selector(deleteSettings)
             forControlEvents:UIControlEventTouchUpInside];
    [self.contentContainer addSubview:delBtn];
    y += 44 + 10;

    UILabel *statusLbl = [[UILabel alloc] initWithFrame:CGRectMake(p, y, w, 22)];
    statusLbl.textAlignment = NSTextAlignmentCenter;
    statusLbl.font          = [UIFont systemFontOfSize:12 weight:UIFontWeightMedium];
    statusLbl.textColor     = [[self accentColor] colorWithAlphaComponent:0.8];
    statusLbl.tag           = 9901;
    [self.contentContainer addSubview:statusLbl];
    y += 28;

    return y;
}

- (NSString *)loc:(NSString *)key {
    NSString *lang = [[NSUserDefaults standardUserDefaults] stringForKey:DSTR("vntool_lang")] ?: @"vi";
    static NSDictionary *all = nil;
    if (!all) {
    all = @{
    @"vi": @{
        @"tab_aimbot":DSTR("AIMBOT"), @"tab_esp":DSTR("HIỂN THỊ"), @"tab_misc":DSTR("KHÁC"),
        @"tab_settings":DSTR("CÀI ĐẶT"), @"tab_profile":DSTR("TÀI KHOẢN"), @"tab_save":DSTR("LƯU"),
        @"language_title":DSTR("Ngôn Ngữ"),
        @"save_title":DSTR("Lưu Setting"),
        @"save_desc":DSTR("Bật các chức năng bạn muốn rồi nhấn Lưu. Lần sau mở lại sẽ tự bật."),
        @"save_btn":DSTR("Lưu Setting Hiện Tại"),
        @"delete_title":DSTR("Xóa Setting"),
        @"delete_desc":DSTR("Xóa toàn bộ setting đã lưu, về mặc định ban đầu."),
        @"delete_btn":DSTR("Xóa Tất Cả Setting"),
        @"saved_ok":DSTR("✓ Đã lưu setting!"),
        @"deleted_ok":DSTR("✓ Đã xóa setting!"),
        // Aimbot
        @"ab_enable":DSTR("Bật Aimbot"), @"ab_silent":DSTR("Đạn Đuổi (SilentAim)"),
        @"ab_nowall":DSTR("Không Aim Sau Tường"), @"ab_visible":DSTR("Kiểm Tra Địch"),
        @"ab_ignoreknocked":DSTR("Bỏ qua địch gục"),
        @"ab_cfg":DSTR("Cấu hình ngắm"), @"ab_when":DSTR("Khi nào ngắm"),
        @"ab_hitbox":DSTR("Vị trí ngắm"), @"ab_mode":DSTR("Chế độ ngắm"),
        @"ab_fov":DSTR("Bán kính FOV"), @"ab_fovcolor":DSTR("Màu FOV"),
        @"ab_speed":DSTR("Tốc độ ngắm"), @"ab_aimspeed":DSTR("Aim Speed"),
        @"ab_random":DSTR("Aimbot Random"), @"ab_random_mode":DSTR("Tỉ lệ aim đầu"),
        // ESP
        @"esp_enable":DSTR("Bật ESP"), @"esp_dist_title":DSTR("Khoảng Cách ESP"),
        @"esp_dist":DSTR("Khoảng cách (m)"), @"esp_lines":DSTR("Esp Dây"), @"esp_linecolor":DSTR("Màu Dây"),
        @"esp_box":DSTR("Esp Hộp"), @"esp_boxcolor":DSTR("Màu Hộp"),
        @"esp_name":DSTR("Esp Tên"), @"esp_health":DSTR("Esp Máu"),
        @"esp_skel":DSTR("Esp Xương"), @"esp_skelcolor":DSTR("Màu Xương"),
        @"esp_distshow":DSTR("Esp Khoảng cách"), @"esp_circle":DSTR("Esp Vòng tròn 3D"),
        @"esp_count":DSTR("Esp Đếm địch"), @"esp_count_lang":DSTR("Ngôn ngữ đếm địch"),
        // Misc
        @"misc_other":DSTR("Chức năng khác"), @"misc_logindelay":DSTR("Độ trễ đăng nhập (s)"),
        @"misc_fixlogin":DSTR("Sửa lỗi đăng nhập"), @"misc_camxa":DSTR("Cam xa"), @"misc_camxa_on":DSTR("CamXa"),
        @"misc_camxa_w":DSTR("Độ Rộng Của Cam"),
        @"misc_spin":DSTR("Xoay Người Chơi"), @"misc_spinspeed":DSTR("Tốc độ xoay"),
        @"misc_air":DSTR("Kéo Địch"), @"misc_underkill":DSTR("Kéo Địch Xuống Đất"), @"misc_noreload":DSTR("Bất Tử Đạn"),
        @"misc_voanma":DSTR("Vô Hạn Đạn"), @"misc_speedbp":DSTR("Bắn Nhanh "),
        @"misc_autofire":DSTR("Auto Fire"), @"misc_autofire_on":DSTR("Tự Động Bắn"),
        @"misc_autofire_delay":DSTR("Delay bắn (ms)"),
        // Settings
        @"set_color":DSTR("MÀU CHỦ ĐẠO"),
        @"set_color_red":DSTR("Đỏ"), @"set_color_blue":DSTR("Xanh dương"),
        @"set_color_green":DSTR("Xanh lá"), @"set_color_pink":DSTR("Hồng"),
        @"set_style":DSTR("KIỂU DÁNG MENU"), @"set_style_round":DSTR("Bo tròn"), @"set_style_square":DSTR("Vuông góc"),
        @"set_ui":DSTR("TÙY CHỈNH GIAO DIỆN"), @"set_dark":DSTR("Chế độ tối"),
        @"set_stream":DSTR("Stream Mode"),
        @"set_alpha":DSTR("Độ trong suốt menu"), @"set_scale":DSTR("Kích thước menu"),
        @"set_sys":DSTR("HỆ THỐNG"), @"set_reset":DSTR("Khôi phục cài đặt gốc"),
        // Profile
        @"pf_title":DSTR("TÀI KHOẢN"), @"pf_feedback":DSTR("Phản hồi (Telegram)"), @"pf_logout":DSTR("Đăng xuất"),
        @"pf_plan":DSTR("Gói hiện tại của bạn là "), @"pf_plan_value":DSTR("Pro"),
        @"pf_dev":DSTR("t.me/qphungios"), @"pf_owner":DSTR("Owner @qphungios"),
        @"pf_for_game":DSTR(" dành cho phiên bản game "), @"pf_version":DSTR("FF TH."),
        @"pf_other_devs":DSTR("Một số dev khác "),
        @"credit_text":DSTR("Buy H4ck Safe Ib @qphungios"),
    },
    @"en": @{
        @"tab_aimbot":DSTR("AIMBOT"), @"tab_esp":DSTR("ESP"), @"tab_misc":DSTR("MISC"),
        @"tab_settings":DSTR("SETTINGS"), @"tab_profile":DSTR("ACCOUNT"), @"tab_save":DSTR("SAVE"),
        @"language_title":DSTR("Language"),
        @"save_title":DSTR("Save Settings"),
        @"save_desc":DSTR("Enable the features you want, then tap Save. They'll be on next time you open."),
        @"save_btn":DSTR("Save Current Settings"),
        @"delete_title":DSTR("Delete Settings"),
        @"delete_desc":DSTR("Delete all saved settings and reset to default."),
        @"delete_btn":DSTR("Delete All Settings"),
        @"saved_ok":DSTR("✓ Settings saved!"),
        @"deleted_ok":DSTR("✓ Settings deleted!"),
        @"ab_enable":DSTR("Enable Aimbot"), @"ab_silent":DSTR("Silent Aim"),
        @"ab_nowall":DSTR("No Aim Through Walls"), @"ab_visible":DSTR("Visibility Check"),
        @"ab_ignoreknocked":DSTR("Ignore Knocked"),
        @"ab_cfg":DSTR("Aim Config"), @"ab_when":DSTR("Aim When"),
        @"ab_hitbox":DSTR("Aim Hitbox"), @"ab_mode":DSTR("Aim Mode"),
        @"ab_fov":DSTR("FOV Radius"), @"ab_fovcolor":DSTR("FOV Color"),
        @"ab_speed":DSTR("Aim Speed"), @"ab_aimspeed":DSTR("Aim Speed"),
        
        @"ab_random":DSTR("Aimbot Random"), @"ab_random_mode":DSTR("Headshot Rate"),
        @"esp_enable":DSTR("Enable ESP"), @"esp_dist_title":DSTR("ESP Distance"),
        @"esp_dist":DSTR("Distance (m)"), @"esp_lines":DSTR("ESP Lines"), @"esp_linecolor":DSTR("Line Color"),
        @"esp_box":DSTR("ESP Box"), @"esp_boxcolor":DSTR("Box Color"),
        @"esp_name":DSTR("ESP Name"), @"esp_health":DSTR("ESP Health"),
        @"esp_skel":DSTR("ESP Skeleton"), @"esp_skelcolor":DSTR("Skeleton Color"),
        @"esp_distshow":DSTR("ESP Distance"), @"esp_circle":DSTR("3D Circle"),
        @"esp_count":DSTR("Enemy Count"), @"esp_count_lang":DSTR("Enemy Count Language"),
        @"misc_other":DSTR("Other"), @"misc_logindelay":DSTR("Login Delay (s)"),
        @"misc_fixlogin":DSTR("Fix Login"), @"misc_camxa":DSTR("Far Cam"), @"misc_camxa_on":DSTR("Far Cam"),
        @"misc_camxa_w":DSTR("Cam Width"),
        @"misc_spin":DSTR("Spin Player"), @"misc_spinspeed":DSTR("Spin Speed"),
        @"misc_air":DSTR("Pull Enemy"), @"misc_underkill":DSTR("Underkill"), @"misc_noreload":DSTR("No Reload"),
        @"misc_voanma":DSTR("Infinite Ammo"), @"misc_speedbp":DSTR("brutal "),
        @"misc_autofire":DSTR("Auto Fire"), @"misc_autofire_on":DSTR("Auto Fire"),
        @"misc_autofire_delay":DSTR("Fire Delay (ms)"),
        @"set_color":DSTR("PRIMARY COLOR"),
        @"set_color_red":DSTR("Red"), @"set_color_blue":DSTR("Blue"),
        @"set_color_green":DSTR("Green"), @"set_color_pink":DSTR("Pink"),
        @"set_style":DSTR("MENU STYLE"), @"set_style_round":DSTR("Rounded"), @"set_style_square":DSTR("Square"),
        @"set_ui":DSTR("UI CUSTOMIZATION"), @"set_dark":DSTR("Dark Mode"),
        @"set_stream":DSTR("Stream Mode"),
        @"set_alpha":DSTR("Menu Opacity"), @"set_scale":DSTR("Menu Size"),
        @"set_sys":DSTR("SYSTEM"), @"set_reset":DSTR("Restore Defaults"),
        @"pf_title":DSTR("ACCOUNT"), @"pf_feedback":DSTR("Feedback (Telegram)"), @"pf_logout":DSTR("Logout"),
        @"pf_plan":DSTR("Your current plan is "), @"pf_plan_value":DSTR("Pro"),
        @"pf_dev":DSTR("t.me/qphungios"), @"pf_owner":DSTR("Owner @qphungios"),
        @"pf_for_game":DSTR(" for game version "), @"pf_version":DSTR("FF TH."),
        @"pf_other_devs":DSTR("Other devs "),
        @"credit_text":DSTR("t.me/qphungios"),
    },
    };
    }
    NSDictionary *dict = all[lang] ?: all[@"vi"];
    return dict[key] ?: (all[@"vi"][key] ?: key);
}

+ (NSArray<NSString *> *)supportedLangCodes  { return @[@"vi",@"en"]; }
+ (NSArray<NSString *> *)supportedLangNames {
    return @[@"Tiếng Việt",@"English"];
}

- (void)langBtnTapped:(UIButton *)sender {
    NSArray *codes = [ImGuiDrawView supportedLangCodes];
    if (sender.tag < (NSInteger)codes.count) {
        [[NSUserDefaults standardUserDefaults] setObject:codes[sender.tag] forKey:@"vntool_lang"];
        [[NSUserDefaults standardUserDefaults] synchronize];
        [self updateSidebarForTab:self.currentTab];
        [self loadTabContent:self.currentTab];
    }
}

- (void)saveSettings {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    [ud setBool:YES forKey:@"sv_marker"];

    [ud setBool:Vars.Aimbot          forKey:@"sv_Aimbot"];
    [ud setBool:SilentAim            forKey:@"sv_SilentAim"];
    [ud setBool:CheckWall1           forKey:@"sv_CheckWall1"];
    [ud setBool:Vars.VisibleCheck    forKey:@"sv_VisibleCheck"];
    [ud setBool:Vars.IgnoreKnocked   forKey:@"sv_IgnoreKnocked"];
    [ud setFloat:Vars.AimFov         forKey:@"sv_AimFov"];
    [ud setFloat:Vars.AimSpeed       forKey:@"sv_AimSpeed"];
    [ud setInteger:Vars.AimHitbox    forKey:@"sv_AimHitbox"];
    [ud setInteger:Vars.AimMode      forKey:@"sv_AimMode"];
    [ud setInteger:Vars.AimWhen      forKey:@"sv_AimWhen"];
    [ud setBool:Vars.AimRandomEnable forKey:@"sv_AimRandom"];
    [ud setInteger:Vars.AimRandomMode forKey:@"sv_AimRandomMode"];

    [ud setBool:Vars.Enable          forKey:@"sv_Enable"];
    [ud setBool:Vars.Box             forKey:@"sv_Box"];
    [ud setBool:Vars.lines           forKey:@"sv_lines"];
    [ud setBool:Vars.Health          forKey:@"sv_Health"];
    [ud setBool:Vars.Name            forKey:@"sv_Name"];
    [ud setBool:Vars.skeleton        forKey:@"sv_skeleton"];
    [ud setBool:Vars.Distance        forKey:@"sv_Distance"];
    [ud setBool:Vars.circlepos       forKey:@"sv_circlepos"];
    [ud setBool:Vars.enemycount      forKey:@"sv_enemycount"];
    [ud setFloat:Vars.espDrawDistance forKey:@"sv_espDrawDistance"];

    [ud setBool:Vars.SpinBotEnabled  forKey:@"sv_SpinBot"];
    [ud setFloat:Vars.SpinBotSpeed   forKey:@"sv_SpinSpeed"];
    [ud setBool:Vars.AutoFire        forKey:@"sv_AutoFire"];
    [ud setFloat:Vars.AutoFireDelay  forKey:@"sv_AutoFireDelay"];
    [ud setBool:Vars.camxa           forKey:@"sv_camxa"];
    [ud setFloat:Vars.CamXaValue     forKey:@"sv_CamXaValue"];
    [ud setBool:Vars.AIRPlayer       forKey:@"sv_AIRPlayer"];
    [ud setBool:Vars.underkill       forKey:@"sv_underkill"];
    [ud setBool:Vars.noreload        forKey:@"sv_noreload"];
    [ud setBool:Vars.vohandan        forKey:@"sv_vohandan"];
    [ud setBool:Vars.fastfire        forKey:@"sv_fastfire"];
    [ud setFloat:fixLoginTimeout     forKey:@"sv_fixLoginTimeout"];

    [ud setFloat:espLineHue          forKey:@"sv_espLineHue"];
    [ud setFloat:espBoxHue           forKey:@"sv_espBoxHue"];
    [ud setFloat:espSkeletonHue      forKey:@"sv_espSkeletonHue"];
    [ud setFloat:espFovHue           forKey:@"sv_espFovHue"];

    [ud setInteger:MenuColorTheme    forKey:@"sv_MenuColorTheme"];
    [ud setInteger:menuCornerStyle   forKey:@"sv_menuCornerStyle"];
    [ud setBool:isDarkMode           forKey:@"sv_isDarkMode"];
    [ud setBool:isStreamProof        forKey:@"sv_isStreamProof"];
    [ud setFloat:menuAlpha           forKey:@"sv_menuAlpha"];
    [ud setFloat:menuScale           forKey:@"sv_menuScale"];
    [ud synchronize];

    NSString *espLang2 = [ud stringForKey:@"qphungios_esp_lang"]
                         ?: ([ud stringForKey:@"qphungios_lang"] ?: @"vi");
    extern int g_espLang;
    g_espLang = [espLang2 isEqualToString:@"vi"] ? 1 : 0;

    UILabel *lbl = (UILabel *)[self.contentContainer viewWithTag:9901];
    lbl.text = [self loc:DSTR("saved_ok")];
    [UIView animateWithDuration:2.0 delay:1.5 options:0 animations:^{
        lbl.alpha = 0;
    } completion:^(BOOL f){ lbl.alpha = 1; lbl.text = DSTR(""); }];
}

- (void)deleteSettings {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    NSArray *keys = @[@"sv_marker",
                      @"sv_Aimbot",@"sv_SilentAim",@"sv_CheckWall1",@"sv_VisibleCheck",
                      @"sv_IgnoreKnocked",@"sv_Enable",@"sv_Box",@"sv_lines",@"sv_Health",
                      @"sv_Name",@"sv_skeleton",@"sv_Distance",@"sv_circlepos",@"sv_enemycount",
                      @"sv_espDrawDistance",@"sv_SpinBot",@"sv_AutoFire",@"sv_AutoFireDelay",
                      @"sv_camxa",@"sv_AIRPlayer",@"sv_underkill",@"sv_noreload",@"sv_vohandan",@"sv_fastfire",
                      @"sv_fixLoginTimeout",
                      @"sv_AimFov",@"sv_AimSpeed",@"sv_SpinSpeed",@"sv_CamXaValue",
                      @"sv_AimHitbox",@"sv_AimMode",@"sv_AimWhen",@"sv_AimRandom",@"sv_AimRandomMode",
                      @"sv_espLineHue",@"sv_espBoxHue",@"sv_espSkeletonHue",@"sv_espFovHue",
                      @"sv_MenuColorTheme",@"sv_menuCornerStyle",@"sv_isDarkMode",
                      @"sv_isStreamProof",@"sv_menuAlpha",@"sv_menuScale"];
    for (NSString *k in keys) [ud removeObjectForKey:k];
    [ud synchronize];

    UILabel *lbl = (UILabel *)[self.contentContainer viewWithTag:9901];
    lbl.text = [self loc:DSTR("deleted_ok")];
    [UIView animateWithDuration:2.0 delay:1.5 options:0 animations:^{
        lbl.alpha = 0;
    } completion:^(BOOL f){ lbl.alpha = 1; lbl.text = DSTR(""); }];
}

- (void)setKeyExpiryDateFromISO:(NSString *)isoStr {
    if (!isoStr.length) return;
    self.keyExpiresAt = isoStr;
    NSISO8601DateFormatter *fmt = [NSISO8601DateFormatter new];
    fmt.formatOptions = NSISO8601DateFormatWithInternetDateTime | NSISO8601DateFormatWithFractionalSeconds;
    NSDate *d = [fmt dateFromString:isoStr];
    if (!d) {
        fmt.formatOptions = NSISO8601DateFormatWithInternetDateTime;
        d = [fmt dateFromString:isoStr];
    }
    self.keyExpiryDate = d;
}

- (NSString *)keyRemainingString {
    if (!self.keyExpiryDate) {
        return [NSString stringWithFormat:@"%@ / %@",
                [self loc:DSTR("pf_key_forever")], [self loc:DSTR("pf_key_unknown")]];
    }
    NSTimeInterval sec = [self.keyExpiryDate timeIntervalSinceNow];
    if (sec <= 0) return [self loc:DSTR("pf_key_expired")];
    long days  = (long)(sec / 86400);
    long hours = (long)((sec - days*86400) / 3600);
    long mins  = (long)((sec - days*86400 - hours*3600) / 60);
    long secs  = (long)(sec) % 60;
    if (days > 0)
        return [NSString stringWithFormat:@"%ld %@ %02ld:%02ld:%02ld",
                days, [self loc:DSTR("pf_key_days")], hours, mins, secs];
    return [NSString stringWithFormat:@"%02ld:%02ld:%02ld", hours, mins, secs];
}

- (void)startKeyCountdown {
    [self.keyCountdownTimer invalidate];
    self.keyCountdownTimer = [NSTimer scheduledTimerWithTimeInterval:1.0
        target:self selector:@selector(tickKeyCountdown) userInfo:nil repeats:YES];
}

- (void)tickKeyCountdown {
    if (self.currentTab != MenuTabProfile) return;
    UILabel *lbl = (UILabel *)[self.contentContainer viewWithTag:7001];
    if (lbl) lbl.text = [self keyRemainingString];
}

#pragma mark - Build Profile UI


- (CGFloat)addCreditText:(CGFloat)y width:(CGFloat)w padding:(CGFloat)p {
    UILabel *warn1 = [[UILabel alloc] initWithFrame:CGRectMake(p+4, y, w-8, 0)];
    warn1.text = [self loc:DSTR("credit_text")];
    warn1.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
    warn1.textColor = [self textColor];
    warn1.numberOfLines = 0;
    CGSize sz = [warn1 sizeThatFits:CGSizeMake(w-8, MAXFLOAT)];
    warn1.frame = CGRectMake(p+4, y, w-8, sz.height);
    [self.contentContainer addSubview:warn1];
    y += sz.height + 12;

    UIView *sep = [[UIView alloc] initWithFrame:CGRectMake(p, y, w, 0.5)];
    sep.backgroundColor = [[self accentColor] colorWithAlphaComponent:0.2];
    [self.contentContainer addSubview:sep];
    y += 10;
    return y;
}

- (CGFloat)buildAimbotUI:(CGFloat)y width:(CGFloat)w padding:(CGFloat)p {

    y = [self addFeaturePill:[self loc:DSTR("ab_enable")] key:@"Aimbot" value:Vars.Aimbot selector:@selector(toggleVar:) atY:y width:w padding:p];
    y = [self addFeaturePill:[self loc:DSTR("ab_silent")] key:@"SilentAim" value:SilentAim selector:@selector(toggleVar:) atY:y width:w padding:p];
    y = [self addFeaturePill:[self loc:DSTR("ab_nowall")] key:@"CheckWall1" value:CheckWall1 selector:@selector(toggleVar:) atY:y width:w padding:p];
    y = [self addFeaturePill:[self loc:DSTR("ab_visible")] key:@"VisibleCheck" value:Vars.VisibleCheck selector:@selector(toggleVar:) atY:y width:w padding:p];
    y = [self addFeaturePill:[self loc:DSTR("ab_ignoreknocked")] key:@"IgnoreKnocked" value:Vars.IgnoreKnocked selector:@selector(toggleVar:) atY:y width:w padding:p];

    y = [self addSectionLabel:[self loc:DSTR("ab_cfg")] atY:y width:w padding:p];
    y = [self addComboRow:[self loc:DSTR("ab_when")] options:@[@(0),@(1),@(2),@(3)] optionNames:Vars.dir selectedIdx:Vars.AimWhen tag:3001 atY:y width:w padding:p];
    y = [self addComboRow:[self loc:DSTR("ab_hitbox")] options:@[@(0),@(1),@(2)] optionNames:Vars.aimHitboxes selectedIdx:Vars.AimHitbox tag:3002 atY:y width:w padding:p];
    y = [self addComboRow:[self loc:DSTR("ab_mode")] options:@[@(0),@(1),@(2)] optionNames:Vars.aimModes selectedIdx:Vars.AimMode tag:3003 atY:y width:w padding:p];

    y = [self addFeaturePill:[self loc:DSTR("ab_random")] key:@"AimRandom" value:Vars.AimRandomEnable selector:@selector(toggleVar:) atY:y width:w padding:p];
    if (Vars.AimRandomEnable) {
        y = [self addComboRow:[self loc:DSTR("ab_random_mode")] options:@[@(0),@(1),@(2)] optionNames:Vars.aimRandomModes selectedIdx:Vars.AimRandomMode tag:3005 atY:y width:w padding:p];
    }

    y = [self addSectionLabel:[self loc:DSTR("ab_fov")] atY:y width:w padding:p];
    y = [self addSliderPill:DSTR("FOV") value:Vars.AimFov min:0 max:360 selector:@selector(sliderFovChanged:) atY:y width:w padding:p];
    y = [self addHueSlider:[self loc:DSTR("ab_fovcolor")] tag:8004 hue:espFovHue atY:y width:w padding:p];

    y = [self addSectionLabel:[self loc:DSTR("ab_speed")] atY:y width:w padding:p];
    y = [self addSliderPill:[self loc:DSTR("ab_aimspeed")] value:Vars.AimSpeed min:1 max:100 selector:@selector(sliderSpeedChanged:) atY:y width:w padding:p];

    return y;
}

- (CGFloat)buildEspUI:(CGFloat)y width:(CGFloat)w padding:(CGFloat)p {
    y = [self addFeaturePill:[self loc:DSTR("esp_enable")] key:@"Enable" value:Vars.Enable selector:@selector(toggleVar:) atY:y width:w padding:p];

    y = [self addSectionLabel:[self loc:DSTR("esp_dist_title")] atY:y width:w padding:p];
    y = [self addSliderPill:[self loc:DSTR("esp_dist")] value:Vars.espDrawDistance min:100 max:500 selector:@selector(sliderESPDistanceChanged:) atY:y width:w padding:p];

    y = [self addFeaturePill:[self loc:DSTR("esp_lines")] key:@"lines" value:Vars.lines selector:@selector(toggleVar:) atY:y width:w padding:p];
    if (Vars.lines)
        y = [self addHueSlider:[self loc:DSTR("esp_linecolor")] tag:8001 hue:espLineHue atY:y width:w padding:p];

    y = [self addFeaturePill:[self loc:DSTR("esp_box")] key:@"Box" value:Vars.Box selector:@selector(toggleVar:) atY:y width:w padding:p];
    if (Vars.Box)
        y = [self addHueSlider:[self loc:DSTR("esp_boxcolor")] tag:8002 hue:espBoxHue atY:y width:w padding:p];

    y = [self addFeaturePill:[self loc:DSTR("esp_name")] key:@"Name" value:Vars.Name selector:@selector(toggleVar:) atY:y width:w padding:p];
    y = [self addFeaturePill:[self loc:DSTR("esp_health")] key:@"Health" value:Vars.Health selector:@selector(toggleVar:) atY:y width:w padding:p];

    y = [self addFeaturePill:[self loc:DSTR("esp_skel")] key:@"skeleton" value:Vars.skeleton selector:@selector(toggleVar:) atY:y width:w padding:p];
    if (Vars.skeleton)
        y = [self addHueSlider:[self loc:DSTR("esp_skelcolor")] tag:8003 hue:espSkeletonHue atY:y width:w padding:p];

    y = [self addFeaturePill:[self loc:DSTR("esp_distshow")] key:@"Distance" value:Vars.Distance selector:@selector(toggleVar:) atY:y width:w padding:p];
    y = [self addFeaturePill:[self loc:DSTR("esp_count")] key:@"enemycount" value:Vars.enemycount selector:@selector(toggleVar:) atY:y width:w padding:p];
    if (Vars.enemycount) {
        static const char *espCountLangs[2] = {"Tiếng Việt", "English"};
        NSString *curEspLang = [[NSUserDefaults standardUserDefaults] stringForKey:@"qphungios_esp_lang"]
                               ?: ([[NSUserDefaults standardUserDefaults] stringForKey:@"qphungios_lang"] ?: @"vi");
        int sel = [curEspLang isEqualToString:@"vi"] ? 0 : 1;
        y = [self addComboRow:[self loc:DSTR("esp_count_lang")] options:@[@(0),@(1)] optionNames:espCountLangs selectedIdx:sel tag:3004 atY:y width:w padding:p];
    }

    return y;
}

- (CGFloat)buildMiscUI:(CGFloat)y width:(CGFloat)w padding:(CGFloat)p {
    y = [self addSectionLabel:[self loc:DSTR("misc_other")] atY:y width:w padding:p];

    y = [self addSliderPill:[self loc:DSTR("misc_logindelay")] value:fixLoginTimeout min:40 max:80 selector:@selector(sliderDelayChanged:) atY:y width:w padding:p];
    y = [self addButtonPill:[self loc:DSTR("misc_fixlogin")] selector:@selector(fixLoginTapped) atY:y width:w padding:p];

    y = [self addSectionLabel:[self loc:DSTR("misc_camxa")] atY:y width:w padding:p];
    y = [self addFeaturePill:[self loc:DSTR("misc_camxa_on")] key:@"CamXa" value:Vars.camxa selector:@selector(toggleVar:) atY:y width:w padding:p];
    if (Vars.camxa) {
        y = [self addSliderPill:[self loc:DSTR("misc_camxa_w")] value:Vars.CamXaValue min:10 max:180 selector:@selector(sliderCamXaChanged:) atY:y width:w padding:p];
    }

    y = [self addFeaturePill:[self loc:DSTR("misc_spin")] key:@"SpinBotEnabled" value:Vars.SpinBotEnabled selector:@selector(toggleVar:) atY:y width:w padding:p];
    if (Vars.SpinBotEnabled) {
        y = [self addSliderPill:[self loc:DSTR("misc_spinspeed")] value:Vars.SpinBotSpeed min:0.1 max:50 selector:@selector(sliderSpinBotSpeedChanged:) atY:y width:w padding:p];
    }

    y = [self addFeaturePill:[self loc:DSTR("misc_air")] key:@"AIRPlayer" value:Vars.AIRPlayer selector:@selector(toggleVar:) atY:y width:w padding:p];

    y = [self addFeaturePill:[self loc:DSTR("misc_underkill")] key:@"underkill" value:Vars.underkill selector:@selector(toggleVar:) atY:y width:w padding:p];

    y = [self addFeaturePill:[self loc:DSTR("misc_noreload")] key:@"noreload" value:Vars.noreload selector:@selector(toggleVar:) atY:y width:w padding:p];

    y = [self addFeaturePill:[self loc:DSTR("misc_voanma")] key:@"vohandan" value:Vars.vohandan selector:@selector(toggleVar:) atY:y width:w padding:p];

    y = [self addFeaturePill:[self loc:DSTR("misc_speedbp")] key:@"fastfire" value:Vars.fastfire selector:@selector(toggleVar:) atY:y width:w padding:p];

    y = [self addSectionLabel:[self loc:DSTR("misc_autofire")] atY:y width:w padding:p];

    y = [self addFeaturePill:[self loc:DSTR("misc_autofire_on")] key:@"AutoFire" value:Vars.AutoFire selector:@selector(toggleVar:) atY:y width:w padding:p];
    if (Vars.AutoFire) {
        y = [self addSliderPill:[self loc:DSTR("misc_autofire_delay")] value:Vars.AutoFireDelay * 1000.f min:1 max:300 selector:@selector(sliderAutoFireDelayChanged:) atY:y width:w padding:p];
    }

    return y;
}

- (CGFloat)buildSettingsUI:(CGFloat)y width:(CGFloat)w padding:(CGFloat)p {
    y = [self addSectionLabel:[self loc:DSTR("set_color")] atY:y width:w padding:p];
    
    NSArray *colors = @[[self loc:DSTR("set_color_red")], [self loc:DSTR("set_color_blue")], [self loc:DSTR("set_color_green")], [self loc:DSTR("set_color_pink")]];
    CGFloat btnW = (w - 8) / 4;
    UIView *container = [[UIView alloc] initWithFrame:CGRectMake(p, y, w, 38)];
    container.backgroundColor = [self pillColor];
    container.layer.cornerRadius = 19;
    [self.contentContainer addSubview:container];
    
    UIView *indicator = [[UIView alloc] initWithFrame:CGRectMake(4 + (btnW * MenuColorTheme), 4, btnW - 8, 30)];
    indicator.backgroundColor = [self accentColor];
    indicator.layer.cornerRadius = 15;
    indicator.layer.shadowColor = [self glowColor].CGColor;
    indicator.layer.shadowRadius = 6;
    indicator.layer.shadowOpacity = 0.5;
    [container addSubview:indicator];
    
    for (int i=0; i<4; i++) {
        UIButton *btn = [[UIButton alloc] initWithFrame:CGRectMake(4 + (btnW * i), 4, btnW - 8, 30)];
        btn.tag = 50000 + i;
        UILabel *lbl = [[UILabel alloc] initWithFrame:btn.bounds];
        lbl.text = colors[i];
        lbl.textAlignment = NSTextAlignmentCenter;
        lbl.font = [UIFont systemFontOfSize:11 weight:UIFontWeightBold];
        lbl.textColor = (i == MenuColorTheme) ? [UIColor whiteColor] : [self textColor];
        [btn addSubview:lbl];
        [btn addTarget:self action:@selector(changeMenuTheme:) forControlEvents:UIControlEventTouchUpInside];
        [container addSubview:btn];
    }
    y += 38 + 14; 

    y = [self addSectionLabel:[self loc:DSTR("set_style")] atY:y width:w padding:p];
    
    NSArray *styles = @[[self loc:DSTR("set_style_round")], [self loc:DSTR("set_style_square")]];
    CGFloat styleBtnW = (w - 8) / 2;
    UIView *styleContainer = [[UIView alloc] initWithFrame:CGRectMake(p, y, w, 38)];
    styleContainer.backgroundColor = [self pillColor];
    styleContainer.layer.cornerRadius = 19;
    [self.contentContainer addSubview:styleContainer];
    
    UIView *styleIndicator = [[UIView alloc] initWithFrame:CGRectMake(4 + (styleBtnW * menuCornerStyle), 4, styleBtnW - 8, 30)];
    styleIndicator.backgroundColor = [self accentColor];
    styleIndicator.layer.cornerRadius = 15;
    [styleContainer addSubview:styleIndicator];
    
    for (int i=0; i<2; i++) {
        UIButton *btn = [[UIButton alloc] initWithFrame:CGRectMake(4 + (styleBtnW * i), 4, styleBtnW - 8, 30)];
        btn.tag = 60000 + i;
        UILabel *lbl = [[UILabel alloc] initWithFrame:btn.bounds];
        lbl.text = styles[i];
        lbl.textAlignment = NSTextAlignmentCenter;
        lbl.font = [UIFont systemFontOfSize:11 weight:UIFontWeightBold];
        lbl.textColor = (i == menuCornerStyle) ? [UIColor whiteColor] : [self textColor];
        [btn addSubview:lbl];
        [btn addTarget:self action:@selector(changeCornerStyle:) forControlEvents:UIControlEventTouchUpInside];
        [styleContainer addSubview:btn];
    }
    y += 38 + 14;

    y = [self addSectionLabel:[self loc:DSTR("set_ui")] atY:y width:w padding:p];
    
    y = [self addFeaturePill:[self loc:DSTR("set_dark")] key:@"SettingsDarkMode" value:isDarkMode selector:@selector(settingsToggleTheme:) atY:y width:w padding:p];
    y = [self addIconFeaturePill:[self loc:DSTR("set_stream")] iconName:@"pip.remove" key:@"StreamProof" value:isStreamProof selector:@selector(toggleStreamProof:) atY:y width:w padding:p];
    
    y = [self addSliderPill:[self loc:DSTR("set_alpha")] value:menuAlpha * 100 min:40 max:100 selector:@selector(sliderAlphaChanged:) atY:y width:w padding:p];
    UIView *alphaPill = self.contentContainer.subviews.lastObject;
    for (UIView *sub in alphaPill.subviews) {
        if ([sub isKindOfClass:[UILabel class]] && sub.frame.origin.x > w - 80) {
            ((UILabel *)sub).text = [NSString stringWithFormat:DSTR("%.0f%%"), menuAlpha * 100];
        }
    }
    
    y = [self addSliderPill:[self loc:DSTR("set_scale")] value:menuScale min:0.8 max:1.2 selector:@selector(sliderScaleChanged:) atY:y width:w padding:p];
    UIView *scalePill = self.contentContainer.subviews.lastObject;
    for (UIView *sub in scalePill.subviews) {
        if ([sub isKindOfClass:[UILabel class]] && sub.frame.origin.x > w - 80) {
            ((UILabel *)sub).text = [NSString stringWithFormat:DSTR("%.1fx"), menuScale];
        }
    }

    y = [self addSectionLabel:[self loc:DSTR("set_sys")] atY:y width:w padding:p];
    y = [self addButtonPill:@"🔥 Hook AC" selector:@selector(runACBypass:) atY:y width:w padding:p];
    y = [self addButtonPill:[self loc:DSTR("set_reset")] selector:@selector(resetSettingsTapped) atY:y width:w padding:p];
    
    return y;
}

- (CGFloat)buildProfileUI:(CGFloat)y width:(CGFloat)w padding:(CGFloat)p {
    y = [self addSectionLabel:[self loc:DSTR("pf_title")] atY:y width:w padding:p];
    y += 6;


    NSMutableAttributedString *str1 = [[NSMutableAttributedString alloc] initWithString:[self loc:DSTR("pf_plan")] attributes:@{NSForegroundColorAttributeName: [self textColor]}];
    [str1 appendAttributedString:[[NSAttributedString alloc] initWithString:[self loc:DSTR("pf_plan_value")] attributes:@{NSForegroundColorAttributeName: [self accentColor], NSFontAttributeName: [UIFont systemFontOfSize:13 weight:UIFontWeightBold]}]];

    UILabel *lbl1 = [[UILabel alloc] initWithFrame:CGRectMake(p + 4, y, w - 8, 0)];
    lbl1.numberOfLines = 0;
    lbl1.attributedText = str1;
    lbl1.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
    CGSize size1 = [lbl1 sizeThatFits:CGSizeMake(w - 8, MAXFLOAT)];
    lbl1.frame = CGRectMake(p + 4, y, w - 8, size1.height);
    [self.contentContainer addSubview:lbl1];
    y += size1.height + 14;

    NSMutableAttributedString *str2 = [[NSMutableAttributedString alloc] initWithString:[self loc:DSTR("pf_dev")] attributes:@{NSForegroundColorAttributeName: [self textColor]}];
    [str2 appendAttributedString:[[NSAttributedString alloc] initWithString:[self loc:DSTR("pf_owner")] attributes:@{NSForegroundColorAttributeName: [self accentColor], NSFontAttributeName: [UIFont systemFontOfSize:13 weight:UIFontWeightBold]}]];
    [str2 appendAttributedString:[[NSAttributedString alloc] initWithString:[self loc:DSTR("pf_for_game")] attributes:@{NSForegroundColorAttributeName: [self textColor]}]];
    [str2 appendAttributedString:[[NSAttributedString alloc] initWithString:[self loc:DSTR("pf_version")] attributes:@{NSForegroundColorAttributeName: [self accentColor], NSFontAttributeName: [UIFont systemFontOfSize:13 weight:UIFontWeightBold]}]];

    UILabel *lbl2 = [[UILabel alloc] initWithFrame:CGRectMake(p + 4, y, w - 8, 0)];
    lbl2.numberOfLines = 0;
    lbl2.attributedText = str2;
    lbl2.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
    CGSize size2 = [lbl2 sizeThatFits:CGSizeMake(w - 8, MAXFLOAT)];
    lbl2.frame = CGRectMake(p + 4, y, w - 8, size2.height);
    [self.contentContainer addSubview:lbl2];
    y += size2.height + 14;

    NSMutableAttributedString *str3 = [[NSMutableAttributedString alloc] initWithString:[self loc:DSTR("pf_other_devs")] attributes:@{NSForegroundColorAttributeName: [self textColor]}];

    UILabel *lbl3 = [[UILabel alloc] initWithFrame:CGRectMake(p + 4, y, w - 8, 0)];
    lbl3.numberOfLines = 0;
    lbl3.attributedText = str3;
    lbl3.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
    CGSize size3 = [lbl3 sizeThatFits:CGSizeMake(w - 8, MAXFLOAT)];
    lbl3.frame = CGRectMake(p + 4, y, w - 8, size3.height);
    [self.contentContainer addSubview:lbl3];
    y += size3.height + 22; 

    UIButton *btnFeedback = [[UIButton alloc] initWithFrame:CGRectMake(p, y, w, 44)];
    btnFeedback.backgroundColor = [self pillColor];
    btnFeedback.layer.cornerRadius = 14;
    btnFeedback.layer.borderWidth = 0.5;
    btnFeedback.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.06].CGColor;

    UIImageView *imgLeft1 = [[UIImageView alloc] initWithFrame:CGRectMake(14, (44-20)/2.0f, 20, 20)];
    imgLeft1.image = [[UIImage systemImageNamed:@"heart"] imageByApplyingSymbolConfiguration:[UIImageSymbolConfiguration configurationWithPointSize:14 weight:UIImageSymbolWeightMedium]];
    imgLeft1.tintColor = [self accentColor];
    [btnFeedback addSubview:imgLeft1];

    UILabel *txtBtn1 = [[UILabel alloc] initWithFrame:CGRectMake(44, 0, w - 88, 44)];
    txtBtn1.text = [self loc:DSTR("pf_feedback")];
    txtBtn1.textColor = [self textColor];
    txtBtn1.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
    [btnFeedback addSubview:txtBtn1];
    
    UIImageView *imgRight1 = [[UIImageView alloc] initWithFrame:CGRectMake(w - 34, (44-18)/2.0f, 18, 18)];
    imgRight1.image = [[UIImage systemImageNamed:@"paperplane.fill"] imageByApplyingSymbolConfiguration:[UIImageSymbolConfiguration configurationWithPointSize:13 weight:UIImageSymbolWeightMedium]];
    imgRight1.tintColor = [self textColor];
    [btnFeedback addSubview:imgRight1];
    
    [btnFeedback addTarget:self action:@selector(feedbackTelegramTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.contentContainer addSubview:btnFeedback];
    y += 44 + 10; 

    UIButton *btnLogout = [[UIButton alloc] initWithFrame:CGRectMake(p, y, w, 44)];
    btnLogout.backgroundColor = [self pillColor];
    btnLogout.layer.cornerRadius = 14;
    btnLogout.layer.borderWidth = 0.5;
    btnLogout.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.06].CGColor;

    UIImageView *imgLeft2 = [[UIImageView alloc] initWithFrame:CGRectMake(14, (44-20)/2.0f, 20, 20)];
    imgLeft2.image = [[UIImage systemImageNamed:@"rectangle.portrait.and.arrow.forward"] imageByApplyingSymbolConfiguration:[UIImageSymbolConfiguration configurationWithPointSize:14 weight:UIImageSymbolWeightMedium]];
    imgLeft2.tintColor = [self textColor];
    [btnLogout addSubview:imgLeft2];

    UILabel *txtBtn2 = [[UILabel alloc] initWithFrame:CGRectMake(44, 0, w - 58, 44)];
    txtBtn2.text = [self loc:DSTR("pf_logout")];
    txtBtn2.textColor = [self textColor];
    txtBtn2.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
    [btnLogout addSubview:txtBtn2];
    
    [btnLogout addTarget:self action:@selector(logoutTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.contentContainer addSubview:btnLogout];
    y += 44;

    return y;
}

#pragma mark - UI Creators Helpers

- (CGFloat)addSectionLabel:(NSString *)text atY:(CGFloat)y width:(CGFloat)w padding:(CGFloat)p {
    UILabel *lbl = [[UILabel alloc] initWithFrame:CGRectMake(p + 4, y + 4, w, 18)];
    lbl.text = text;
    lbl.font = [UIFont systemFontOfSize:12 weight:UIFontWeightBold];
    lbl.textColor = [self secondaryTextColor];
    [self.contentContainer addSubview:lbl];
    return y + 26;
}

- (CGFloat)addFeaturePill:(NSString *)title key:(NSString *)key value:(BOOL)val selector:(SEL)sel atY:(CGFloat)y width:(CGFloat)w padding:(CGFloat)p {
    UIView *pill = [[UIView alloc] initWithFrame:CGRectMake(p, y, w, kPillHeight)];
    pill.backgroundColor = [self pillColor];
    pill.layer.cornerRadius = 12;
    pill.layer.borderWidth = 0.5;
    pill.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.06].CGColor;
    pill.clipsToBounds = NO;
    [self.contentContainer addSubview:pill];

    if (val) {
        pill.layer.borderColor = [[self accentColor] colorWithAlphaComponent:0.35].CGColor;
        pill.layer.borderWidth = 1.0;
    }

    UILabel *lbl = [[UILabel alloc] initWithFrame:CGRectMake(14, 0, w - 50, kPillHeight)];
    lbl.text = title;
    lbl.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
    lbl.textColor = [self textColor];
    [pill addSubview:lbl];

    const CGFloat cbSz = 24.0f;
    UIButton *cb = [[UIButton alloc] initWithFrame:
        CGRectMake(w - 14 - cbSz, (kPillHeight - cbSz) / 2.0f, cbSz, cbSz)];
    cb.backgroundColor = val ? [self accentColor] : [self checkboxOffColor];
    cb.layer.cornerRadius = cbSz / 2.0f;

    if (val) {
        UIImageView *check = [[UIImageView alloc] initWithFrame:
            CGRectMake((cbSz-10)/2.0f, (cbSz-10)/2.0f, 10, 10)];
        check.image = [[UIImage systemImageNamed:@"checkmark"]
            imageByApplyingSymbolConfiguration:
                [UIImageSymbolConfiguration configurationWithPointSize:9 weight:UIImageSymbolWeightBold]];
        check.tintColor = [UIColor whiteColor];
        check.tag = 500;
        [cb addSubview:check];
    }

    objc_setAssociatedObject(cb, "key",  key,  OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(cb, "pill", pill, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    [cb addTarget:self action:sel forControlEvents:UIControlEventTouchUpInside];
    [pill addSubview:cb];

    self.allCheckboxes[key]  = cb;
    self.checkboxStates[key] = @(val);

    return y + kPillHeight + kPillSpacing;
}

- (CGFloat)addIconFeaturePill:(NSString *)title iconName:(NSString *)iconName key:(NSString *)key value:(BOOL)val selector:(SEL)sel atY:(CGFloat)y width:(CGFloat)w padding:(CGFloat)p {
    UIView *pill = [[UIView alloc] initWithFrame:CGRectMake(p, y, w, kPillHeight)];
    pill.backgroundColor = [self pillColor];
    pill.layer.cornerRadius = 12;
    pill.layer.borderWidth = val ? 1.0 : 0.5;
    pill.layer.borderColor = val
        ? [[self accentColor] colorWithAlphaComponent:0.35].CGColor
        : [UIColor colorWithWhite:1.0 alpha:0.06].CGColor;
    pill.clipsToBounds = NO;
    [self.contentContainer addSubview:pill];

    const CGFloat iconSz = 22.0f;
    const CGFloat iconX  = 12.0f;
    UIImageView *iv = [[UIImageView alloc] initWithFrame:
        CGRectMake(iconX, (kPillHeight - iconSz) / 2.0f, iconSz, iconSz)];
    iv.image = [[UIImage systemImageNamed:iconName]
        imageByApplyingSymbolConfiguration:
            [UIImageSymbolConfiguration configurationWithPointSize:14
                                                           weight:UIImageSymbolWeightSemibold]];
    iv.tintColor = [self accentColor];
    iv.contentMode = UIViewContentModeScaleAspectFit;
    [pill addSubview:iv];

    UILabel *lbl = [[UILabel alloc] initWithFrame:
        CGRectMake(iconX + iconSz + 10, 0, w - iconX - iconSz - 10 - 50, kPillHeight)];
    lbl.text = title;
    lbl.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
    lbl.textColor = [self textColor];
    [pill addSubview:lbl];

    const CGFloat cbSz = 24.0f;
    UIButton *cb = [[UIButton alloc] initWithFrame:
        CGRectMake(w - 14 - cbSz, (kPillHeight - cbSz) / 2.0f, cbSz, cbSz)];
    cb.backgroundColor = val ? [self accentColor] : [self checkboxOffColor];
    cb.layer.cornerRadius = cbSz / 2.0f;

    if (val) {
        UIImageView *check = [[UIImageView alloc] initWithFrame:
            CGRectMake((cbSz-10)/2.0f, (cbSz-10)/2.0f, 10, 10)];
        check.image = [[UIImage systemImageNamed:@"checkmark"]
            imageByApplyingSymbolConfiguration:
                [UIImageSymbolConfiguration configurationWithPointSize:9 weight:UIImageSymbolWeightBold]];
        check.tintColor = [UIColor whiteColor];
        check.tag = 500;
        [cb addSubview:check];
    }

    objc_setAssociatedObject(cb, "key",  key,  OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(cb, "pill", pill, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    [cb addTarget:self action:sel forControlEvents:UIControlEventTouchUpInside];
    [pill addSubview:cb];

    self.allCheckboxes[key]  = cb;
    self.checkboxStates[key] = @(val);

    return y + kPillHeight + kPillSpacing;
}

- (CGFloat)addColorRow:(NSString *)title r:(float)r g:(float)g b:(float)b tag:(int)tag atY:(CGFloat)y width:(CGFloat)w padding:(CGFloat)p {
    const CGFloat PH = 52.0f;
    UIView *pill = [[UIView alloc] initWithFrame:CGRectMake(p, y, w, PH)];
    pill.backgroundColor = [self pillColor];
    pill.layer.cornerRadius = 14;
    pill.layer.borderWidth  = 0.5;
    pill.layer.borderColor  = [UIColor colorWithWhite:1.0 alpha:0.06].CGColor;
    [self.contentContainer addSubview:pill];

    UILabel *lbl = [[UILabel alloc] initWithFrame:CGRectMake(14, 0, w - 80, PH)];
    lbl.text      = title;
    lbl.font      = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
    lbl.textColor = [self textColor];
    [pill addSubview:lbl];

    const CGFloat swSz = 32.0f;
    UIButton *swatch = [[UIButton alloc] initWithFrame:
        CGRectMake(w - 14 - swSz, (PH - swSz) * 0.5f, swSz, swSz)];
    swatch.backgroundColor    = [UIColor colorWithRed:r green:g blue:b alpha:1.0];
    swatch.layer.cornerRadius = 8;
    swatch.layer.borderWidth  = 2;
    swatch.layer.borderColor  = [UIColor colorWithWhite:1.0 alpha:0.25].CGColor;
    swatch.tag = tag;
    [swatch addTarget:self action:@selector(colorSwatchTapped:)
     forControlEvents:UIControlEventTouchUpInside];
    [pill addSubview:swatch];

    return y + PH + 8.0f;
}

- (void)colorSwatchTapped:(UIButton *)sender {
    BOOL iOS14plus = [[NSProcessInfo processInfo] isOperatingSystemAtLeastVersion:(NSOperatingSystemVersion){14,0,0}];

    if (iOS14plus) {
        Class pickerClass = NSClassFromString(@"UIColorPickerViewController");
        if (pickerClass) {
            UIColorPickerViewController *picker = [[pickerClass alloc] init];
            picker.selectedColor = sender.backgroundColor ?: [UIColor whiteColor];
            picker.supportsAlpha = NO;
            objc_setAssociatedObject(picker, "swatchTag", @(sender.tag), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            objc_setAssociatedObject(picker, "swatchBtn", sender,        OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            picker.delegate = (id<UIColorPickerViewControllerDelegate>)self;
            UIViewController *root = [UIApplication sharedApplication].keyWindow.rootViewController;
            while (root.presentedViewController) root = root.presentedViewController;
            [root presentViewController:picker animated:YES completion:nil];
            return;
        }
    }

    UIAlertController *alert = [UIAlertController alertControllerWithTitle:DSTR("Nhập màu RGB (0-255)")
                                                                   message:nil
                                                       preferredStyle:UIAlertControllerStyleAlert];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *tf){
        tf.placeholder = DSTR("R (0-255)"); tf.keyboardType = UIKeyboardTypeNumberPad;
        CGFloat r2,g2,b2,a2; [sender.backgroundColor getRed:&r2 green:&g2 blue:&b2 alpha:&a2];
        tf.text = [NSString stringWithFormat:DSTR("%.0f"), r2*255];
    }];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *tf){
        tf.placeholder = DSTR("G (0-255)"); tf.keyboardType = UIKeyboardTypeNumberPad;
        CGFloat r2,g2,b2,a2; [sender.backgroundColor getRed:&r2 green:&g2 blue:&b2 alpha:&a2];
        tf.text = [NSString stringWithFormat:DSTR("%.0f"), g2*255];
    }];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *tf){
        tf.placeholder = DSTR("B (0-255)"); tf.keyboardType = UIKeyboardTypeNumberPad;
        CGFloat r2,g2,b2,a2; [sender.backgroundColor getRed:&r2 green:&g2 blue:&b2 alpha:&a2];
        tf.text = [NSString stringWithFormat:DSTR("%.0f"), b2*255];
    }];
    [alert addAction:[UIAlertAction actionWithTitle:DSTR("OK") style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
        float rv = [alert.textFields[0].text floatValue] / 255.f;
        float gv = [alert.textFields[1].text floatValue] / 255.f;
        float bv = [alert.textFields[2].text floatValue] / 255.f;
        [self applyColor:rv g:gv b:bv toTag:sender.tag swatch:sender];
    }]];
    [alert addAction:[UIAlertAction actionWithTitle:DSTR("Huỷ") style:UIAlertActionStyleCancel handler:nil]];
    UIViewController *root = [UIApplication sharedApplication].keyWindow.rootViewController;
    [root presentViewController:alert animated:YES completion:nil];
}

- (void)colorPickerViewControllerDidFinish:(UIColorPickerViewController *)viewController {
    int tag       = [objc_getAssociatedObject(viewController, "swatchTag") intValue];
    UIButton *btn = objc_getAssociatedObject(viewController, "swatchBtn");
    CGFloat r2,g2,b2,a2;
    [viewController.selectedColor getRed:&r2 green:&g2 blue:&b2 alpha:&a2];
    [self applyColor:r2 g:g2 b:b2 toTag:tag swatch:btn];
}

- (void)colorPickerViewController:(UIColorPickerViewController *)viewController
               didSelectColor:(UIColor *)color continuously:(BOOL)continuously {
    int tag       = [objc_getAssociatedObject(viewController, "swatchTag") intValue];
    UIButton *btn = objc_getAssociatedObject(viewController, "swatchBtn");
    CGFloat r2,g2,b2,a2;
    [color getRed:&r2 green:&g2 blue:&b2 alpha:&a2];
    [self applyColor:r2 g:g2 b:b2 toTag:tag swatch:btn];
}

- (void)applyColor:(float)r g:(float)g b:(float)b toTag:(int)tag swatch:(UIButton *)btn {
    btn.backgroundColor = [UIColor colorWithRed:r green:g blue:b alpha:1.0];

    switch (tag) {
        case 8001: 
            Vars.espLineColor[0]=r; Vars.espLineColor[1]=g; Vars.espLineColor[2]=b; break;
        case 8002: 
            Vars.espBoxColor[0]=r; Vars.espBoxColor[1]=g; Vars.espBoxColor[2]=b; break;
        case 8003: 
            Vars.espSkeletonColor[0]=r; Vars.espSkeletonColor[1]=g; Vars.espSkeletonColor[2]=b; break;
        case 8004: 
            Vars.fovLineColor[0]=r; Vars.fovLineColor[1]=g; Vars.fovLineColor[2]=b; break;
    }
}

static float clamp01(float v);
static NSString* nameForHue(float hue);

- (CGFloat)addHueSlider:(NSString *)title tag:(int)tag hue:(float)hue atY:(CGFloat)y width:(CGFloat)w padding:(CGFloat)p {
    const CGFloat PH  = 58.0f;
    const CGFloat TOP = 10.0f;

    UIView *pill = [[UIView alloc] initWithFrame:CGRectMake(p, y, w, PH)];
    pill.backgroundColor = [self pillColor];
    pill.layer.cornerRadius = 14;
    pill.layer.borderWidth  = 0.5;
    pill.layer.borderColor  = [UIColor colorWithWhite:1.0 alpha:0.06].CGColor;
    pill.clipsToBounds = YES;
    pill.tag = tag;
    [self.contentContainer addSubview:pill];

    UILabel *lbl = [[UILabel alloc] initWithFrame:CGRectMake(14, TOP - 2, 120, 18)];
    lbl.text      = title;
    lbl.font      = [UIFont systemFontOfSize:12 weight:UIFontWeightMedium];
    lbl.textColor = [self textColor];
    [pill addSubview:lbl];

    UILabel *colorName = [[UILabel alloc] initWithFrame:CGRectMake(w - 70, TOP - 2, 56, 18)];
    colorName.text          = nameForHue(hue);
    colorName.font          = [UIFont systemFontOfSize:12 weight:UIFontWeightBold];
    colorName.textAlignment = NSTextAlignmentRight;
    colorName.textColor     = [UIColor colorWithRed:1.0 green:0.15 blue:0.15 alpha:1.0];
    colorName.tag           = 8800;
    [pill addSubview:colorName];

    const CGFloat TRK_H = 6.0f;
    const CGFloat THR   = 28.0f;
    const CGFloat trkY  = TOP + 18 + 8;
    const CGFloat trkX  = 14.0f;
    const CGFloat trkW  = w - trkX * 2;

    UIView *trackBg = [[UIView alloc] initWithFrame:CGRectMake(trkX, trkY + (THR - TRK_H)*0.5f, trkW, TRK_H)];
    trackBg.backgroundColor    = [UIColor colorWithWhite:0.5 alpha:1];
    trackBg.layer.cornerRadius = TRK_H * 0.5f;
    [pill addSubview:trackBg];

    UIView *trackFill = [[UIView alloc] initWithFrame:CGRectMake(trkX, trkY + (THR - TRK_H)*0.5f, trkW * clamp01(hue), TRK_H)];
    trackFill.backgroundColor    = [UIColor colorWithRed:1.0 green:0.15 blue:0.15 alpha:1.0];
    trackFill.layer.cornerRadius = TRK_H * 0.5f;
    trackFill.tag = 8802;
    [pill addSubview:trackFill];

    float thumbX = trkX + trkW * clamp01(hue) - THR * 0.5f;
    UIView *thumb = [[UIView alloc] initWithFrame:CGRectMake(thumbX, trkY, THR, THR)];
    thumb.backgroundColor    = [UIColor whiteColor];
    thumb.layer.cornerRadius = THR * 0.5f;
    thumb.layer.shadowColor  = [UIColor blackColor].CGColor;
    thumb.layer.shadowOpacity = 0.25;
    thumb.layer.shadowRadius  = 3;
    thumb.tag = 8801;
    [pill addSubview:thumb];

    objc_setAssociatedObject(pill, "trkX",  @(trkX),  OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(pill, "trkW",  @(trkW),  OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(pill, "trkY",  @(trkY),  OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(pill, "THR",   @(THR),   OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(pill, "thumb", thumb,     OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(pill, "cname", colorName, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(pill, "fill",  trackFill, OBJC_ASSOCIATION_RETAIN_NONATOMIC);

    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc]
        initWithTarget:self action:@selector(hueSliderPanned:)];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]
        initWithTarget:self action:@selector(hueSliderTapped:)];
    [pill addGestureRecognizer:pan];
    [pill addGestureRecognizer:tap];

    return y + PH + 6.0f;
}

static float clamp01(float v) { return v < 0 ? 0 : v > 1 ? 1 : v; }

static NSString* nameForHue(float hue) {
    hue = clamp01(hue);
    float deg = hue * 360.0f;
    if (deg < 15 || deg >= 345)  return DSTR("Đỏ");
    if (deg < 45)                return DSTR("Cam");
    if (deg < 75)                return DSTR("Vàng");
    if (deg < 160)               return DSTR("Xanh lá");
    if (deg < 200)               return DSTR("Lam");
    if (deg < 255)               return DSTR("Xanh dương");
    if (deg < 290)               return DSTR("Tím");
    return DSTR("Hồng");
}

- (void)applyHue:(float)hue tag:(int)tag thumb:(UIView *)thumb colorName:(UILabel *)colorName fill:(UIView *)fill trackW:(float)trkW trackX:(float)trkX {
    hue = clamp01(hue);
    UIColor *col = [UIColor colorWithHue:hue saturation:1.0 brightness:1.0 alpha:1.0];
    colorName.text = nameForHue(hue);
    CGRect f = fill.frame;
    f.size.width = trkW * hue;
    fill.frame = f;

    CGFloat r,g,b,a; [col getRed:&r green:&g blue:&b alpha:&a];

    switch (tag) {
        case 8001: espLineHue=hue;     Vars.espLineColor[0]=r;    Vars.espLineColor[1]=g;    Vars.espLineColor[2]=b;    break;
        case 8002: espBoxHue=hue;      Vars.espBoxColor[0]=r;     Vars.espBoxColor[1]=g;     Vars.espBoxColor[2]=b;     break;
        case 8003: espSkeletonHue=hue; Vars.espSkeletonColor[0]=r;Vars.espSkeletonColor[1]=g;Vars.espSkeletonColor[2]=b;break;
        case 8004: espFovHue=hue;      Vars.fovLineColor[0]=r;    Vars.fovLineColor[1]=g;    Vars.fovLineColor[2]=b;    break;
    }
}

- (void)hueSliderPanned:(UIPanGestureRecognizer *)pan {
    UIView *pill  = pan.view;
    float trkX   = [objc_getAssociatedObject(pill, "trkX") floatValue];
    float trkW   = [objc_getAssociatedObject(pill, "trkW") floatValue];
    float trkY   = [objc_getAssociatedObject(pill, "trkY") floatValue];
    float THR    = [objc_getAssociatedObject(pill, "THR")  floatValue];
    UIView *thumb      = objc_getAssociatedObject(pill, "thumb");
    UILabel *colorName = objc_getAssociatedObject(pill, "cname");
    UIView *fill       = objc_getAssociatedObject(pill, "fill");

    CGPoint loc = [pan locationInView:pill];
    float hue   = clamp01((loc.x - trkX) / trkW);
    float thumbX = trkX + trkW * hue - THR * 0.5f;

    thumb.frame = CGRectMake(thumbX, trkY, THR, THR);
    [self applyHue:hue tag:(int)pill.tag thumb:thumb colorName:colorName fill:fill trackW:trkW trackX:trkX];
}

- (void)hueSliderTapped:(UITapGestureRecognizer *)tap {
    UIView *pill  = tap.view;
    float trkX   = [objc_getAssociatedObject(pill, "trkX") floatValue];
    float trkW   = [objc_getAssociatedObject(pill, "trkW") floatValue];
    float trkY   = [objc_getAssociatedObject(pill, "trkY") floatValue];
    float THR    = [objc_getAssociatedObject(pill, "THR")  floatValue];
    UIView *thumb      = objc_getAssociatedObject(pill, "thumb");
    UILabel *colorName = objc_getAssociatedObject(pill, "cname");
    UIView *fill       = objc_getAssociatedObject(pill, "fill");

    CGPoint loc = [tap locationInView:pill];
    float hue   = clamp01((loc.x - trkX) / trkW);
    float thumbX = trkX + trkW * hue - THR * 0.5f;

    thumb.frame = CGRectMake(thumbX, trkY, THR, THR);
    [self applyHue:hue tag:(int)pill.tag thumb:thumb colorName:colorName fill:fill trackW:trkW trackX:trkX];
}

- (CGFloat)addSliderPill:(NSString *)title value:(CGFloat)val min:(CGFloat)min max:(CGFloat)max selector:(SEL)sel atY:(CGFloat)y width:(CGFloat)w padding:(CGFloat)p {
    UIView *pill = [[UIView alloc] initWithFrame:CGRectMake(p, y, w, 58)];
    pill.backgroundColor = [self pillColor];
    pill.layer.cornerRadius = 14;
    [self.contentContainer addSubview:pill];
    
    UILabel *lbl = [[UILabel alloc] initWithFrame:CGRectMake(14, 6, w - 80, 18)];
    lbl.text = title;
    lbl.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
    lbl.textColor = [self textColor];
    [pill addSubview:lbl];
    
    UILabel *valL = [[UILabel alloc] initWithFrame:CGRectMake(w - 60, 6, 44, 18)];
    valL.text = [NSString stringWithFormat:DSTR("%.0f"), val];
    valL.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
    valL.textColor = [self accentColor];
    valL.textAlignment = NSTextAlignmentRight;
    [pill addSubview:valL];
    
    UISlider *sl = [[UISlider alloc] initWithFrame:CGRectMake(14, 28, w - 28, 24)];
    sl.minimumValue = min;
    sl.maximumValue = max;
    sl.value = val;
    sl.minimumTrackTintColor = [self accentColor];
    sl.maximumTrackTintColor = [UIColor colorWithWhite:0.5 alpha:1];
    
    objc_setAssociatedObject(sl, "valLabel", valL, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    [sl addTarget:self action:sel forControlEvents:UIControlEventValueChanged];
    [pill addSubview:sl];
    
    return y + 64;
}

- (CGFloat)addButtonPill:(NSString *)title selector:(SEL)sel atY:(CGFloat)y width:(CGFloat)w padding:(CGFloat)p {
    UIButton *btn = [[UIButton alloc] initWithFrame:CGRectMake(p, y, w, 36)];
    btn.backgroundColor = [self pillColor];
    btn.layer.cornerRadius = 18;
    [btn setTitle:title forState:UIControlStateNormal];
    [btn setTitleColor:[self accentColor] forState:UIControlStateNormal];
    btn.titleLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightBold];
    [btn addTarget:self action:sel forControlEvents:UIControlEventTouchUpInside];
    [self.contentContainer addSubview:btn];
    return y + 44;
}

#pragma mark - Actions & Logic Binding
- (void)toggleVar:(UIButton *)sender {
    NSString *key = objc_getAssociatedObject(sender, "key");
    UIView *pill = objc_getAssociatedObject(sender, "pill");
    
    BOOL newState = ![self.checkboxStates[key] boolValue];
    self.checkboxStates[key] = @(newState);
    
    sender.selected = newState; 
    
   if ([key isEqualToString:@"Aimbot"]) Vars.Aimbot = newState;
else if ([key isEqualToString:@"SilentAim"]) SilentAim = newState;
else if ([key isEqualToString:@"SpinBotEnabled"]) Vars.SpinBotEnabled = newState;
else if ([key isEqualToString:@"isAimFov"]) Vars.isAimFov = newState;
else if ([key isEqualToString:@"CheckWall1"]) CheckWall1 = newState;
else if ([key isEqualToString:@"VisibleCheck"]) Vars.VisibleCheck = newState;
else if ([key isEqualToString:@"IgnoreKnocked"]) Vars.IgnoreKnocked = newState;
else if ([key isEqualToString:@"Enable"]) Vars.Enable = newState;
else if ([key isEqualToString:@"lines"]) Vars.lines = newState;
else if ([key isEqualToString:@"Box"]) Vars.Box = newState;
else if ([key isEqualToString:@"Name"]) Vars.Name = newState;
else if ([key isEqualToString:@"Health"]) Vars.Health = newState;
else if ([key isEqualToString:@"skeleton"]) Vars.skeleton = newState;
else if ([key isEqualToString:@"Distance"]) Vars.Distance = newState;
else if ([key isEqualToString:@"circlepos"]) Vars.circlepos = newState;
else if ([key isEqualToString:@"enemycount"]) Vars.enemycount = newState;
else if ([key isEqualToString:@"CamXa"]) Vars.camxa = newState;
else if ([key isEqualToString:@"AutoFire"]) Vars.AutoFire = newState;
else if ([key isEqualToString:@"vohandan"]) Vars.vohandan = newState;
else if ([key isEqualToString:@"noreload"]) Vars.noreload = newState;
else if ([key isEqualToString:@"AIRPlayer"]) Vars.AIRPlayer = newState;
else if ([key isEqualToString:@"underkill"]) Vars.underkill = newState;
else if ([key isEqualToString:@"fastfire"]) Vars.fastfire = newState;
else if ([key isEqualToString:@"AimRandom"]) Vars.AimRandomEnable = newState;


    sender.backgroundColor = newState ? [self accentColor] : [self checkboxOffColor];
    if (newState) {
        UIImageView *check = [[UIImageView alloc] initWithFrame:CGRectMake(7, 7, 10, 10)];
        check.image = [[UIImage systemImageNamed:@"checkmark"] imageByApplyingSymbolConfiguration:[UIImageSymbolConfiguration configurationWithPointSize:9 weight:UIImageSymbolWeightBold]];
        check.tintColor = [UIColor whiteColor];
        check.tag = 500;
        [sender addSubview:check];
    } else {
        [[sender viewWithTag:500] removeFromSuperview];
    }

    NSSet *keysWithSlider = [NSSet setWithArray:@[ @"AutoFire", @"CamXa", @"lines", @"Box", @"skeleton", @"SpinBotEnabled", @"SilentAim", @"enemycount", @"AimRandom" ]];
    if ([keysWithSlider containsObject:key]) {
        [self loadTabContent:self.currentTab];
    }
}



- (CGFloat)addComboRow:(NSString *)title options:(NSArray *)options optionNames:(const char **)names selectedIdx:(int)sel tag:(NSInteger)tag atY:(CGFloat)y width:(CGFloat)w padding:(CGFloat)p {
    UILabel *lbl = [[UILabel alloc] initWithFrame:CGRectMake(p + 4, y + 4, w, 16)];
    lbl.text = title;
    lbl.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];
    lbl.textColor = [self secondaryTextColor];
    [self.contentContainer addSubview:lbl];
    y += 22;

    CGFloat btnH = 36.0;
    UIView *pill = [[UIView alloc] initWithFrame:CGRectMake(p, y, w, btnH)];
    pill.backgroundColor = [self pillColor];
    pill.layer.cornerRadius = btnH / 2;
    pill.clipsToBounds = YES;
    [self.contentContainer addSubview:pill];

    NSInteger count = options.count;
    CGFloat btnW = w / count;
    for (NSInteger i = 0; i < count; i++) {
        UIButton *btn = [[UIButton alloc] initWithFrame:CGRectMake(btnW * i, 0, btnW, btnH)];
        btn.tag = tag * 100 + i;

        if (i == sel) {
            UIView *bg = [[UIView alloc] initWithFrame:CGRectMake(3, 3, btnW - 6, btnH - 6)];
            bg.backgroundColor = [self accentColor];
            bg.layer.cornerRadius = (btnH - 6) / 2;
            [btn addSubview:bg];
        }

        UILabel *optLbl = [[UILabel alloc] initWithFrame:btn.bounds];
        optLbl.text = names ? [NSString stringWithUTF8String:names[i]] : [NSString stringWithFormat:DSTR("%ld"), (long)i];
        optLbl.textAlignment = NSTextAlignmentCenter;
        optLbl.font = [UIFont systemFontOfSize:10 weight:UIFontWeightSemibold];
        optLbl.textColor = (i == sel) ? [UIColor whiteColor] : [self secondaryTextColor];
        [btn addSubview:optLbl];

        [btn addTarget:self action:@selector(comboOptionTapped:) forControlEvents:UIControlEventTouchUpInside];
        [pill addSubview:btn];
    }

    return y + btnH + 8;
}

- (void)comboOptionTapped:(UIButton *)sender {
    NSInteger tag = sender.tag;
    NSInteger groupTag = tag / 100;
    NSInteger idx      = tag % 100;

    if (groupTag == 3001) Vars.AimWhen   = (int)idx;
    else if (groupTag == 3002) Vars.AimHitbox = (int)idx;
    else if (groupTag == 3003) Vars.AimMode   = (int)idx;
    else if (groupTag == 3004) {
        // Chỉ đổi ngôn ngữ ESP, không động vào menu
        NSString *code = (idx == 0) ? @"vi" : @"en";
        [[NSUserDefaults standardUserDefaults] setObject:code forKey:@"vntool_esp_lang"];
        [[NSUserDefaults standardUserDefaults] synchronize];
        extern int g_espLang;
        g_espLang = (idx == 0) ? 1 : 0;
        [self loadTabContent:self.currentTab]; 
        return;
    }
    else if (groupTag == 3005) {
        Vars.AimRandomMode = (int)idx;
    }

    [self loadTabContent:self.currentTab];
}

- (void)sliderESPDistanceChanged:(UISlider *)s {
    Vars.espDrawDistance = s.value;
    UILabel *vl = objc_getAssociatedObject(s, "valLabel");
    if (vl) vl.text = [NSString stringWithFormat:DSTR("%.0fm"), s.value];
}

- (void)sliderSpinBotSpeedChanged:(UISlider *)s {
    Vars.SpinBotSpeed = s.value;
    UILabel *vl = objc_getAssociatedObject(s, "valLabel");
    vl.text = [NSString stringWithFormat:DSTR("%.0f"), s.value];
}

- (void)sliderSpeedChanged:(UISlider *)s {
    Vars.AimSpeed = s.value;
    UILabel *vl = objc_getAssociatedObject(s, "valLabel");
    vl.text = [NSString stringWithFormat:DSTR("%.0f%%"), s.value];
}

- (void)sliderFovChanged:(UISlider *)s {
    Vars.AimFov = s.value;
    UILabel *vl = objc_getAssociatedObject(s, "valLabel");
    vl.text = [NSString stringWithFormat:DSTR("%.0f"), s.value];
}

- (void)sliderCamXaChanged:(UISlider *)s {
    Vars.CamXaValue = s.value;
    UILabel *vl = objc_getAssociatedObject(s, "valLabel");
    vl.text = [NSString stringWithFormat:DSTR("%.0f"), s.value];
}

- (void)sliderAutoFireDelayChanged:(UISlider *)s {
    Vars.AutoFireDelay = s.value / 1000.f; 
    UILabel *vl = objc_getAssociatedObject(s, "valLabel");
    vl.text = [NSString stringWithFormat:DSTR("%.0fms"), s.value];
}

- (void)sliderDelayChanged:(UISlider *)s {
    fixLoginTimeout = s.value;
    UILabel *vl = objc_getAssociatedObject(s, "valLabel");
    vl.text = [NSString stringWithFormat:DSTR("%.0f"), s.value];
}

- (void)fixLoginTapped {
    self.floatingPanel.hidden = YES;
    MenDeal = false;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(fixLoginTimeout * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        self.floatingPanel.hidden = NO;
        MenDeal = true;
    });
}

- (void)changeCornerStyle:(UIButton *)sender {
    menuCornerStyle = (int)(sender.tag - 60000);
    [self applyCornerStyle];
    [self loadTabContent:self.currentTab];
}

- (void)applyCornerStyle {
    CGFloat radius = (menuCornerStyle == 0) ? 24.0f : 0.0f;
    self.floatingPanel.layer.cornerRadius = radius;

    UIBezierPath *mask = [UIBezierPath bezierPathWithRoundedRect:self.sidebarBg.bounds
                                               byRoundingCorners:(UIRectCornerTopLeft|UIRectCornerBottomLeft)
                                                     cornerRadii:CGSizeMake(radius, radius)];
    CAShapeLayer *ml = [CAShapeLayer layer];
    ml.path = mask.CGPath;
    self.sidebarBg.layer.mask = ml;
}

- (void)feedbackTelegramTapped {
    NSString *urlStr = DSTR("https://t.me/vntool");
    NSURL *url = [NSURL URLWithString:urlStr];
    if ([[UIApplication sharedApplication] canOpenURL:url]) {
        [[UIApplication sharedApplication] openURL:url options:@{} completionHandler:nil];
    }
}


- (void)logoutTapped {
    NSLog(@"Người dùng đã bấm Đăng xuất!");
}

- (void)sliderAlphaChanged:(UISlider *)s {
    menuAlpha = s.value / 100.0f;
    self.floatingPanel.alpha = menuAlpha; 
    UILabel *vl = objc_getAssociatedObject(s, "valLabel");
    vl.text = [NSString stringWithFormat:DSTR("%.0f%%"), s.value];
}

- (void)sliderScaleChanged:(UISlider *)s {
    menuScale = s.value;
    self.floatingPanel.transform = CGAffineTransformMakeScale(menuScale, menuScale);
    UILabel *vl = objc_getAssociatedObject(s, "valLabel");
    vl.text = [NSString stringWithFormat:DSTR("%.1fx"), s.value];
}

- (void)toggleStreamProof:(UIButton *)sender {
    isStreamProof = !isStreamProof;
    [self handleStreamProof:isStreamProof];
    NSString *key = @"StreamProof";
    self.checkboxStates[key] = @(isStreamProof);
    sender.backgroundColor = isStreamProof ? [self accentColor] : [self checkboxOffColor];
    UIView *pill = objc_getAssociatedObject(sender, "pill");
    if (isStreamProof) {
        UIImageView *check = [[UIImageView alloc] initWithFrame:CGRectMake(7, 7, 10, 10)];
        check.image = [[UIImage systemImageNamed:@"checkmark"]
            imageByApplyingSymbolConfiguration:
                [UIImageSymbolConfiguration configurationWithPointSize:9 weight:UIImageSymbolWeightBold]];
        check.tintColor = [UIColor whiteColor];
        check.tag = 500;
        [sender addSubview:check];
    } else {
        [[sender viewWithTag:500] removeFromSuperview];
    }
}

- (void)settingsToggleTheme:(UIButton *)sender {
    [self toggleTheme];
}

- (void)resetSettingsTapped {
    menuAlpha = 1.0f;
    menuScale = 1.0f;
    MenuColorTheme = 0; 
    menuCornerStyle = 0; 
    isDarkMode = NO;    
    
    self.floatingPanel.alpha = menuAlpha;
    self.floatingPanel.transform = CGAffineTransformIdentity;
    [self applyCornerStyle]; 
    
    [self toggleTheme];
}

- (void)changeMenuTheme:(UIButton *)sender {
    MenuColorTheme = (int)(sender.tag - 50000);
    [self loadTabContent:self.currentTab]; 
    [self forceUpdateColors];
}

- (void)toggleTheme {
    isDarkMode = !isDarkMode;
    [self.themeToggle setImage:[UIImage systemImageNamed:isDarkMode ? @"moon.fill" : @"sun.max.fill"] forState:UIControlStateNormal];
    [self loadTabContent:self.currentTab];
    [self forceUpdateColors];
}

- (void)forceUpdateColors {
    self.floatingPanel.backgroundColor = [self backgroundColor];
    self.floatingPanel.layer.borderColor = [[self accentColor] colorWithAlphaComponent:0.3].CGColor;

    self.sidebarBg.backgroundColor = [self sidebarBackgroundColor];

    self.headerButton.backgroundColor = [self pillColor];
    self.themeToggle.backgroundColor  = [self pillColor];
    self.closeButton.backgroundColor  = [self pillColor];
    self.themeToggle.tintColor        = [self accentColor];

    for (UIView *sub in self.headerButton.subviews) {
        if ([sub isKindOfClass:[UILabel class]]) {
            ((UILabel *)sub).textColor = [self accentColor];
        }
        if ([sub isKindOfClass:[UIImageView class]]) {
            ((UIImageView *)sub).tintColor = [self accentColor];
        }
    }
    
    for (UIView *sub in self.closeButton.subviews) {
        if ([sub isKindOfClass:[UIImageView class]])
            ((UIImageView *)sub).tintColor = [self accentColor]; 
    }

    [self updateSidebarForTab:self.currentTab];
}

- (void)handleStreamProof:(BOOL)enabled {
    static UIView *secureContainer = nil;
    UIWindow *keyWindow = [UIApplication sharedApplication].keyWindow;
    if (!keyWindow) keyWindow = [UIApplication sharedApplication].windows.firstObject;

    if (enabled) {
        if (!secureContainer) {
            UITextField *tf = [[UITextField alloc] init];
            [tf setSecureTextEntry:YES];
            secureContainer = [tf.subviews firstObject];
            [secureContainer setUserInteractionEnabled:YES];
            secureContainer.frame = [UIScreen mainScreen].bounds;
        }
        if (self.view.superview != secureContainer) {
            [self.view removeFromSuperview];
            [secureContainer addSubview:self.view];
            [keyWindow addSubview:secureContainer];
        }
        if (self.floatingPanel.superview != secureContainer) {
            [self.floatingPanel removeFromSuperview];
            [secureContainer addSubview:self.floatingPanel];
        }
    } else {
        if (self.floatingPanel.superview && self.floatingPanel.superview != keyWindow) {
            [self.floatingPanel removeFromSuperview];
            [keyWindow addSubview:self.floatingPanel];
        }
        if (self.view.superview && self.view.superview != keyWindow) {
            [self.view removeFromSuperview];
            [keyWindow addSubview:self.view];
        }
        if (secureContainer) {
            [secureContainer removeFromSuperview];
            secureContainer = nil;
        }
    }
}

- (void)animateClose {
    MenDeal = false;
}

#pragma mark - VÒNG LẶP RENDER CHÍNH (DrawInMTKView)

- (void)drawInMTKView:(MTKView*)view {
    ImGuiIO& io = ImGui::GetIO();
    io.DisplaySize.x = view.bounds.size.width;
    io.DisplaySize.y = view.bounds.size.height;
    CGFloat fbScale  = view.window.screen.nativeScale ?: UIScreen.mainScreen.nativeScale;
    io.DisplayFramebufferScale = ImVec2(fbScale, fbScale);
    io.DeltaTime = 1.0f / float(view.preferredFramesPerSecond ?: 60);

    static BOOL lastMenDeal = YES;
    if ((BOOL)MenDeal != lastMenDeal) {
        lastMenDeal = (BOOL)MenDeal;
        dispatch_async(dispatch_get_main_queue(), ^{
            self.floatingPanel.hidden        = !MenDeal;
            self.view.userInteractionEnabled =  MenDeal;
        });
    }

    id<MTLCommandBuffer> cmdBuf = [self.commandQueue commandBuffer];
    MTLRenderPassDescriptor* rpd = view.currentRenderPassDescriptor;

    if (rpd != nil) {
        id<MTLRenderCommandEncoder> enc = [cmdBuf renderCommandEncoderWithDescriptor:rpd];
        [enc pushDebugGroup:@"ImGui_ESP"];

        ImGui_ImplMetal_NewFrame(rpd);
        ImGui::NewFrame();

        ImGui::GetBackgroundDrawList();
        checkAntiDebug(); 
        get_players();
        draw_watermark();
        aimbot();
        RunAIRPlayer();
        Rununderkill();

        Vars.isAimFov = (Vars.AimFov > 0);

        ImGui::Render();
        ImDrawData* dd = ImGui::GetDrawData();
        ImGui_ImplMetal_RenderDrawData(dd, cmdBuf, enc);

        [enc popDebugGroup];
        [enc endEncoding];
        [cmdBuf presentDrawable:view.currentDrawable];
    }
    [cmdBuf commit];
}

- (void)mtkView:(MTKView*)view drawableSizeWillChange:(CGSize)size {}

@end