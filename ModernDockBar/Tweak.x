#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <math.h>

// ===== Настройки внешнего вида =====
static const CGFloat kDockBottomLift = 28.0;   // На сколько поднять док вверх
static const CGFloat kDockSideInset  = 24.0;   // Отступ дока слева и справа
static const CGFloat kDockCorner     = 26.0;   // Радиус закругления дока

static const CGFloat kBarWidth       = 220.0;  // Ширина белой полосы
static const CGFloat kBarHeight      = 5.0;    // Толщина белой полосы
static const CGFloat kBarBottomGap   = 8.0;    // Отступ полосы от нижнего края
// ===================================

@interface SBRootFolderView : UIView
- (UIView *)dockView;
@end

@interface SBDockView : UIView
@end

@interface MDBHomeBarViewController : UIViewController
@property (nonatomic, strong) UIView *pillView;
@end

@implementation MDBHomeBarViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor clearColor];
    self.view.userInteractionEnabled = NO;

    self.pillView = [[UIView alloc] initWithFrame:CGRectZero];
    self.pillView.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.9];
    self.pillView.autoresizingMask = UIViewAutoresizingNone;
    self.pillView.layer.shadowColor = [UIColor blackColor].CGColor;
    self.pillView.layer.shadowOpacity = 0.28;
    self.pillView.layer.shadowRadius = 2.0;
    self.pillView.layer.shadowOffset = CGSizeMake(0.0, 1.0);
    [self.view addSubview:self.pillView];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGRect b = self.view.bounds;
    CGFloat w = MIN(kBarWidth, b.size.width * 0.45);
    self.pillView.frame = CGRectMake(
        (b.size.width - w) * 0.5,
        b.size.height - kBarBottomGap - kBarHeight,
        w,
        kBarHeight
    );
    self.pillView.layer.cornerRadius = kBarHeight * 0.5;
}

- (BOOL)shouldAutorotate {
    return YES;
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskAll;
}

@end

static UIWindow *gHomeBarWindow = nil;

static void MDBSetupHomeBar(void) {
    if (gHomeBarWindow) return;

    gHomeBarWindow = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    gHomeBarWindow.backgroundColor = [UIColor clearColor];
    gHomeBarWindow.userInteractionEnabled = NO;
    gHomeBarWindow.windowLevel = UIWindowLevelStatusBar + 10.0;
    gHomeBarWindow.rootViewController = [[MDBHomeBarViewController alloc] init];
    gHomeBarWindow.hidden = NO;
}

%hook SpringBoard

- (void)applicationDidFinishLaunching:(id)application {
    %orig;
    dispatch_async(dispatch_get_main_queue(), ^{
        MDBSetupHomeBar();
    });
}

%end

%hook SBRootFolderView

- (void)layoutSubviews {
    %orig;

    UIView *dock = nil;
    if ([self respondsToSelector:@selector(dockView)]) {
        dock = [self dockView];
    } else {
        @try {
            dock = [self valueForKey:@"_dockView"];
        } @catch (NSException *e) {
            dock = nil;
        }
    }

    if (!dock) return;

    CGRect df = dock.frame;
    CGFloat targetX = kDockSideInset;
    CGFloat targetW = self.bounds.size.width - (kDockSideInset * 2.0);
    CGFloat targetY = self.bounds.size.height - df.size.height - kDockBottomLift;

    if (fabs(df.origin.x - targetX) > 0.5 ||
        fabs(df.size.width - targetW) > 0.5 ||
        fabs(df.origin.y - targetY) > 0.5) {
        dock.frame = CGRectMake(targetX, targetY, targetW, df.size.height);
    }

    dock.layer.cornerRadius = kDockCorner;
    dock.clipsToBounds = YES;
    dock.layer.masksToBounds = YES;
}

%end

%hook SBDockView

- (void)layoutSubviews {
    %orig;

    self.layer.cornerRadius = kDockCorner;
    self.clipsToBounds = YES;
    self.layer.masksToBounds = YES;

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
