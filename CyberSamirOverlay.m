#import <UIKit/UIKit.h>
#import <WebKit/WebKit.h>

@interface CyberSamirOverlay : NSObject
@property (nonatomic, strong) UIWindow *overlayWindow;
@property (nonatomic, strong) WKWebView *webView;
+ (instancetype)shared;
- (void)mount;
@end

@implementation CyberSamirOverlay

+ (instancetype)shared {
    static CyberSamirOverlay *inst = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        inst = [[CyberSamirOverlay alloc] init];
    });
    return inst;
}

- (void)mount {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (self.overlayWindow) return;

        UIWindowScene *activeScene = nil;
        for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
            if ([scene isKindOfClass:[UIWindowScene class]] &&
                (scene.activationState == UISceneActivationStateForegroundActive ||
                 scene.activationState == UISceneActivationStateForegroundInactive)) {
                activeScene = (UIWindowScene *)scene;
                break;
            }
        }

        UIWindow *win = activeScene
            ? [[UIWindow alloc] initWithWindowScene:activeScene]
            : [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];

        win.frame = [UIScreen mainScreen].bounds;
        win.windowLevel = UIWindowLevelAlert + 1;
        win.backgroundColor = [UIColor clearColor];
        win.userInteractionEnabled = YES;

        UIViewController *vc = [UIViewController new];
        vc.view.backgroundColor = [UIColor clearColor];

        WKWebViewConfiguration *cfg = [WKWebViewConfiguration new];
        WKWebView *wv = [[WKWebView alloc] initWithFrame:win.bounds configuration:cfg];
        wv.opaque = NO;
        wv.backgroundColor = [UIColor clearColor];
        wv.scrollView.backgroundColor = [UIColor clearColor];
        wv.scrollView.scrollEnabled = NO;
        wv.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;

        NSString *htmlPath = [[NSBundle mainBundle] pathForResource:@"overlay" ofType:@"html"];
        if (htmlPath) {
            NSURL *fileURL = [NSURL fileURLWithPath:htmlPath];
            [wv loadFileURL:fileURL allowingReadAccessToURL:[fileURL URLByDeletingLastPathComponent]];
        }

        [vc.view addSubview:wv];
        win.rootViewController = vc;
        [win makeKeyAndVisible];

        self.webView = wv;
        self.overlayWindow = win;
    });
}

@end

__attribute__((constructor))
static void CyberSamirInit(void) {
    [[CyberSamirOverlay shared] mount];
}
