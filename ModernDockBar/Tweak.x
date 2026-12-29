#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>

// ===== Настройки внешнего вида (можно менять под себя) =====
static const CGFloat kDockBottomLift = 28.0;   // На сколько поднять док вверх
static const CGFloat kDockSideInset  = 24.0;   // Отступ дока слева и справа
static const CGFloat kDockCorner     = 26.0;   // Радиус закругления дока

static const CGFloat kBarWidth       = 220.0;  // Ширина белой полосы
static const CGFloat kBarHeight      = 5.0;    // Толщина белой полосы
static const CGFloat kBarBottomGap   = 8.0;    // Отступ полосы от нижнего края
// ===========================================================

@interface SBDockView : UIView {
    UIView *_backgroundView;
}
@end

static UIWindow *gHomeBarWindow = nil;
static UIView *gHomeBarPill = nil;

static void MDBUpdateHomeBarFrame(void) {
    if (!gHomeBarWindow || !gHomeBarPill) return;
    CGRect screen = [UIScreen mainScreen].bounds;
    gHomeBarWindow.frame = screen;

    CGFloat w = MIN(kBarWidth, screen.size.width * 0.45);
    gHomeBarPill.frame = CGRectMake(
        (screen.size.width - w) * 0.5,
        screen.size.height - kBarBottomGap - kBarHeight,
        w,
        kBarHeight
    );
    gHomeBarPill.layer.cornerRadius = kBarHeight * 0.5;
}

static void MDBSetupHomeBar(void) {
    if (gHomeBarWindow) {
        MDBUpdateHomeBarFrame();
        return;
    }

    CGRect screen = [UIScreen mainScreen].bounds;
    gHomeBarWindow = [[UIWindow alloc] initWithFrame:screen];
    gHomeBarWindow.backgroundColor = [UIColor clearColor];
    gHomeBarWindow.userInteractionEnabled = NO;
    gHomeBarWindow.windowLevel = UIWindowLevelStatusBar + 10.0;
    gHomeBarWindow.hidden = NO;

    gHomeBarPill = [[UIView alloc] initWithFrame:CGRectZero];
    gHomeBarPill.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.9];
    gHomeBarPill.layer.shadowColor = [UIColor blackColor].CGColor;
    gHomeBarPill.layer.shadowOpacity = 0.28;
    gHomeBarPill.layer.shadowRadius = 2.0;
    gHomeBarPill.layer.shadowOffset = CGSizeMake(0.0, 1.0);
    gHomeBarPill.autoresizingMask =
        UIViewAutoresizingFlexibleLeftMargin |
        UIViewAutoresizingFlexibleRightMargin |
        UIViewAutoresizingFlexibleTopMargin;

    [gHomeBarWindow addSubview:gHomeBarPill];
    MDBUpdateHomeBarFrame();

    // Обновлять позицию полосы при повороте iPad
    [[NSNotificationCenter defaultCenter] addObserverForName:UIDeviceOrientationDidChangeNotification
                                                      object:nil
                                                       queue:[NSOperationQueue mainQueue]
                                                  usingBlock:^(NSNotification *note) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.15 * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{
            MDBUpdateHomeBarFrame();
        });
    }];
}

%hook SpringBoard

- (void)applicationDidFinishLaunching:(id)application {
    %orig;
    dispatch_async(dispatch_get_main_queue(), ^{
        MDBSetupHomeBar();
    });
}

%end

%hook SBDockView

- (void)setFrame:(CGRect)frame {
    // Сдвигаем только когда система ставит док у нижнего края, чтобы не улетал вверх
    CGFloat screenH = self.superview ? self.superview.bounds.size.height : [UIScreen mainScreen].bounds.size.height;
    CGFloat screenW = self.superview ? self.superview.bounds.size.width  : [UIScreen mainScreen].bounds.size.width;

    if (frame.size.width > screenW * 0.8 && CGRectGetMaxY(frame) >= screenH - 2.0) {
        frame.origin.x += kDockSideInset;
        frame.size.width -= kDockSideInset * 2.0;
        frame.origin.y -= kDockBottomLift;
    }

    %orig(frame);
}

- (void)layoutSubviews {
    %orig;

    self.layer.cornerRadius = kDockCorner;
    self.clipsToBounds = YES;

    // Закругляем сам фон дока (_backgroundView)
    UIView *bg = nil;
    @try {
        bg = [self valueForKey:@"_backgroundView"];
    } @catch (NSException *e) {
        bg = nil;
    }

    if (bg) {
        bg.frame = self.bounds;
        bg.layer.cornerRadius = kDockCorner;
        bg.clipsToBounds = YES;
        bg.layer.masksToBounds = YES;
    }
}

%end
