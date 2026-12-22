#import <UIKit/UIKit.h>
#import <CoreText/CoreText.h>

#define kPrefsSuite @"com.angadsingh.twoui"

@interface SBFLockScreenDateView : UIView
@property (nonatomic, strong) UIView *twoUIContainerView;
@property (nonatomic, strong) UILabel *twoUIHourLabel;
@property (nonatomic, strong) UILabel *twoUIMinuteLabel;
@property (nonatomic, strong) UILabel *twoUIDateLabel;
@property (nonatomic, strong) UIView *twoUIAnalogView;
@property (nonatomic, strong) UIView *twoUIHourHand;
@property (nonatomic, strong) UIView *twoUIMinuteHand;
@property (nonatomic, strong) NSTimer *twoUITimer;
@property (nonatomic, strong) NSLayoutConstraint *twoUITopConstraint;
@property (nonatomic, strong) NSLayoutConstraint *twoUICenterXConstraint;
@property (nonatomic, strong) NSLayoutConstraint *twoUIHourHeightConstraint;
@property (nonatomic, strong) NSLayoutConstraint *twoUIMinuteHeightConstraint;
@property (nonatomic, strong) NSLayoutConstraint *twoUISpacingConstraint;
@property (nonatomic, strong) NSLayoutConstraint *twoUIDateTopConstraint;
@property (nonatomic, strong) NSLayoutConstraint *twoUIDateCenterXConstraint;
- (void)setupTwoUIClock;
- (void)updateTwoUITime;
- (void)applyTwoUISettings;
- (void)hideStockClockElements;
- (void)openTwoUICustomizer;
@end

@interface CSProminentDisplayView : UIView
@end

@interface CSCoverSheetView : UIView
@end

@interface TwoUICustomizerView : UIView
@property (nonatomic, weak) SBFLockScreenDateView *targetClock;
@property (nonatomic, strong) NSArray<UIView *> *tabViews;
@property (nonatomic, strong) NSArray<UIButton *> *tabButtons;
- (instancetype)initWithClockView:(SBFLockScreenDateView *)clockView;
@end

@implementation TwoUICustomizerView

- (instancetype)initWithClockView:(SBFLockScreenDateView *)clockView {
    CGRect screenBounds = [UIScreen mainScreen].bounds;
    self = [super initWithFrame:screenBounds];
    if (self) {
        _targetClock = clockView;
        [[UIApplication sharedApplication] setIdleTimerDisabled:YES];
        self.backgroundColor = [UIColor colorWithWhite:0.0 alpha:0.2];

        UIButton *dismissBg = [UIButton buttonWithType:UIButtonTypeCustom];
        dismissBg.frame = screenBounds;
        [dismissBg addTarget:self action:@selector(dismissPanel) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:dismissBg];

        CGFloat panelHeight = 275.0;
        UIBlurEffect *blur = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterialDark];
        UIVisualEffectView *panel = [[UIVisualEffectView alloc] initWithEffect:blur];
        panel.frame = CGRectMake(14, screenBounds.size.height - panelHeight - 28, screenBounds.size.width - 28, panelHeight);
        panel.layer.cornerRadius = 26.0;
        panel.clipsToBounds = YES;
        panel.layer.borderWidth = 0.5;
        panel.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.2].CGColor;
        [self addSubview:panel];

        UIView *content = panel.contentView;
        CGFloat w = panel.frame.size.width;

        NSArray *titles = @[@"Colors", @"Size", @"Pos", @"Date", @"Style", @"Font"];
        NSMutableArray *btns = [NSMutableArray array];
        CGFloat tabW = (w - 28) / 6.0;

        for (NSInteger i = 0; i < titles.count; i++) {
            UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
            btn.frame = CGRectMake(14 + (i * tabW), 14, tabW - 3, 30);
            [btn setTitle:titles[i] forState:UIControlStateNormal];
            btn.titleLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];
            btn.layer.cornerRadius = 15.0;
            btn.tag = i;
            [btn addTarget:self action:@selector(tabSelected:) forControlEvents:UIControlEventTouchUpInside];
            [content addSubview:btn];
            [btns addObject:btn];
        }
        self.tabButtons = btns;

        UIButton *resetBtn = [UIButton buttonWithType:UIButtonTypeSystem];
        resetBtn.frame = CGRectMake((w / 2.0) - 106, panelHeight - 42, 98, 30);
        [resetBtn setTitle:@"Reset" forState:UIControlStateNormal];
        [resetBtn setTitleColor:[UIColor colorWithRed:1.0 green:0.45 blue:0.45 alpha:1.0] forState:UIControlStateNormal];
        resetBtn.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.15];
        resetBtn.titleLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightBold];
        resetBtn.layer.cornerRadius = 15.0;
        [resetBtn addTarget:self action:@selector(resetAllSettings) forControlEvents:UIControlEventTouchUpInside];
        [content addSubview:resetBtn];

        UIButton *doneBtn = [UIButton buttonWithType:UIButtonTypeSystem];
        doneBtn.frame = CGRectMake((w / 2.0) + 8, panelHeight - 42, 98, 30);
        [doneBtn setTitle:@"Done" forState:UIControlStateNormal];
        [doneBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        doneBtn.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.15];
        doneBtn.titleLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightBold];
        doneBtn.layer.cornerRadius = 15.0;
        [doneBtn addTarget:self action:@selector(dismissPanel) forControlEvents:UIControlEventTouchUpInside];
        [content addSubview:doneBtn];

        CGRect bf = CGRectMake(20, 56, w - 40, 165);
        self.tabViews = @[[self makeColorsTab:bf], [self makeSizeTab:bf], [self makePosTab:bf], [self makeDateTab:bf], [self makeStyleTab:bf], [self makeFontTab:bf]];
        for (UIView *v in self.tabViews) [content addSubview:v];

        [self selectTabIndex:0];
    }
    return self;
}

- (UISlider *)addSliderTo:(UIView *)v y:(CGFloat)y title:(NSString *)t min:(float)mn max:(float)mx val:(float)vl sel:(SEL)s {
    UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(0, y, v.frame.size.width, 16)];
    l.text = t;
    l.textColor = [UIColor lightGrayColor];
    l.font = [UIFont systemFontOfSize:11 weight:UIFontWeightMedium];
    [v addSubview:l];
    UISlider *sl = [[UISlider alloc] initWithFrame:CGRectMake(0, y + 17, v.frame.size.width, 28)];
    sl.minimumValue = mn; sl.maximumValue = mx; sl.value = vl;
    [sl addTarget:self action:s forControlEvents:UIControlEventValueChanged];
    [v addSubview:sl];
    return sl;
}

- (UIView *)makeColorsTab:(CGRect)f {
    UIView *v = [[UIView alloc] initWithFrame:f];
    NSUserDefaults *d = [[NSUserDefaults alloc] initWithSuiteName:kPrefsSuite];
    BOOL isDate = [d boolForKey:@"colorTargetDate"];
    NSString *curHex = [d stringForKey:(isDate ? @"dateColorHex" : @"clockColorHex")] ?: (isDate ? @"#FFFFFF" : @"#9EEDDB");

    UISegmentedControl *seg = [[UISegmentedControl alloc] initWithItems:@[@"Clock", @"Date"]];
    seg.frame = CGRectMake(0, 0, 118, 26);
    seg.selectedSegmentIndex = isDate ? 1 : 0;
    [seg addTarget:self action:@selector(colorTargetChanged:) forControlEvents:UIControlEventValueChanged];
    [v addSubview:seg];

    UIButton *hexBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    hexBtn.tag = 109;
    hexBtn.frame = CGRectMake(f.size.width - 78, 0, 78, 26);
    [hexBtn setTitle:curHex forState:UIControlStateNormal];
    [hexBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    hexBtn.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.2];
    hexBtn.titleLabel.font = [UIFont monospacedSystemFontOfSize:11 weight:UIFontWeightBold];
    hexBtn.layer.cornerRadius = 8.0;
    [hexBtn addTarget:self action:@selector(promptHexInput) forControlEvents:UIControlEventTouchUpInside];
    [v addSubview:hexBtn];

    NSArray *hex = @[@"#9EEDDB", @"#FF5E62", @"#7CC6FE", @"#D4A5FF", @"#FFD166", @"#FFFFFF"];
    CGFloat sz = 24.0, sp = (f.size.width - (sz * hex.count)) / (hex.count - 1);
    for (NSInteger i = 0; i < hex.count; i++) {
        UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
        b.frame = CGRectMake(i * (sz + sp), 32, sz, sz);
        b.layer.cornerRadius = sz / 2.0; b.layer.borderWidth = 1.5;
        b.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.4].CGColor;
        b.backgroundColor = [self colorFromHex:hex[i]]; b.accessibilityIdentifier = hex[i];
        [b addTarget:self action:@selector(swatchTap:) forControlEvents:UIControlEventTouchUpInside];
        [v addSubview:b];
    }

    CGFloat h = 0.46, s = 0.33, br = 0.93;
    UIColor *activeCol = isDate ? self.targetClock.twoUIDateLabel.textColor : self.targetClock.twoUIHourLabel.textColor;
    [activeCol getHue:&h saturation:&s brightness:&br alpha:nil];

    UISlider *hueSl = [[UISlider alloc] initWithFrame:CGRectMake(0, 62, f.size.width, 24)];
    hueSl.tag = 101; hueSl.minimumValue = 0.0; hueSl.maximumValue = 1.0; hueSl.value = h;
    [hueSl addTarget:self action:@selector(hsbSliderChanged:) forControlEvents:UIControlEventValueChanged];
    [v addSubview:hueSl];

    UISlider *satSl = [[UISlider alloc] initWithFrame:CGRectMake(0, 92, f.size.width, 24)];
    satSl.tag = 102; satSl.minimumValue = 0.0; satSl.maximumValue = 1.0; satSl.value = s;
    [satSl addTarget:self action:@selector(hsbSliderChanged:) forControlEvents:UIControlEventValueChanged];
    [v addSubview:satSl];

    UISlider *briSl = [[UISlider alloc] initWithFrame:CGRectMake(0, 122, f.size.width, 24)];
    briSl.tag = 103; briSl.minimumValue = 0.1; briSl.maximumValue = 1.0; briSl.value = br;
    [briSl addTarget:self action:@selector(hsbSliderChanged:) forControlEvents:UIControlEventValueChanged];
    [v addSubview:briSl];

    return v;
}

- (void)colorTargetChanged:(UISegmentedControl *)seg {
    NSUserDefaults *d = [[NSUserDefaults alloc] initWithSuiteName:kPrefsSuite];
    BOOL isDate = (seg.selectedSegmentIndex == 1);
    [d setBool:isDate forKey:@"colorTargetDate"];
    [d synchronize];
    NSString *curHex = [d stringForKey:(isDate ? @"dateColorHex" : @"clockColorHex")] ?: (isDate ? @"#FFFFFF" : @"#9EEDDB");
    UIButton *hexBtn = (UIButton *)[seg.superview viewWithTag:109];
    [hexBtn setTitle:curHex forState:UIControlStateNormal];
}

- (void)hsbSliderChanged:(UISlider *)sender {
    UIView *tab = sender.superview;
    UISlider *hSl = (UISlider *)[tab viewWithTag:101];
    UISlider *sSl = (UISlider *)[tab viewWithTag:102];
    UISlider *bSl = (UISlider *)[tab viewWithTag:103];
    UIColor *col = [UIColor colorWithHue:hSl.value saturation:sSl.value brightness:bSl.value alpha:1.0];
    CGFloat r = 0, g = 0, b = 0, a = 0;
    [col getRed:&r green:&g blue:&b alpha:&a];
    NSString *hex = [NSString stringWithFormat:@"#%02X%02X%02X", (int)round(r * 255), (int)round(g * 255), (int)round(b * 255)];
    UIButton *hexBtn = (UIButton *)[tab viewWithTag:109];
    [hexBtn setTitle:hex forState:UIControlStateNormal];
    NSUserDefaults *d = [[NSUserDefaults alloc] initWithSuiteName:kPrefsSuite];
    NSString *key = [d boolForKey:@"colorTargetDate"] ? @"dateColorHex" : @"clockColorHex";
    [d setObject:hex forKey:key]; [d synchronize];
    [self.targetClock applyTwoUISettings];
}

- (void)promptHexInput {
    NSUserDefaults *d = [[NSUserDefaults alloc] initWithSuiteName:kPrefsSuite];
    BOOL isDate = [d boolForKey:@"colorTargetDate"];
    NSString *key = isDate ? @"dateColorHex" : @"clockColorHex";
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:(isDate ? @"Date Hex Color" : @"Clock Hex Color") message:@"Enter 6-digit hex (e.g. #FF6B6B)" preferredStyle:UIAlertControllerStyleAlert];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *tf) {
        tf.text = [d stringForKey:key] ?: (isDate ? @"#FFFFFF" : @"#9EEDDB");
        tf.autocapitalizationType = UITextAutocapitalizationTypeAllCharacters;
    }];
    [alert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Apply" style:UIAlertActionStyleDefault handler:^(UIAlertAction *act) {
        NSString *raw = [alert.textFields.firstObject.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        if (![raw hasPrefix:@"#"]) raw = [@"#" stringByAppendingString:raw];
        if (raw.length == 7) {
            [d setObject:raw forKey:key]; [d synchronize];
            [self.targetClock applyTwoUISettings];
        }
    }]];
    UIViewController *vc = self.window.rootViewController;
    while (vc.presentedViewController) vc = vc.presentedViewController;
    [vc presentViewController:alert animated:YES completion:nil];
}

- (UIView *)makeSizeTab:(CGRect)f {
    UIView *v = [[UIView alloc] initWithFrame:f];
    NSUserDefaults *d = [[NSUserDefaults alloc] initWithSuiteName:kPrefsSuite];
    [self addSliderTo:v y:10 title:@"Clock Font Size" min:50 max:320 val:([d objectForKey:@"fontSize"] ? [d floatForKey:@"fontSize"] : 94) sel:@selector(szChanged:)];
    [self addSliderTo:v y:75 title:@"Vertical Line Spacing" min:-35 max:25 val:([d objectForKey:@"lineGap"] ? [d floatForKey:@"lineGap"] : -10) sel:@selector(gapChanged:)];
    return v;
}

- (UIView *)makePosTab:(CGRect)f {
    UIView *v = [[UIView alloc] initWithFrame:f];
    NSUserDefaults *d = [[NSUserDefaults alloc] initWithSuiteName:kPrefsSuite];
    [self addSliderTo:v y:10 title:@"Clock Vertical (Y)" min:-20 max:340 val:([d objectForKey:@"offsetY"] ? [d floatForKey:@"offsetY"] : 70) sel:@selector(yChanged:)];
    [self addSliderTo:v y:75 title:@"Clock Horizontal (X)" min:-140 max:140 val:([d objectForKey:@"offsetX"] ? [d floatForKey:@"offsetX"] : 0) sel:@selector(xChanged:)];
    return v;
}

- (UIView *)makeDateTab:(CGRect)f {
    UIView *v = [[UIView alloc] initWithFrame:f];
    NSUserDefaults *d = [[NSUserDefaults alloc] initWithSuiteName:kPrefsSuite];
    [self addSliderTo:v y:0 title:@"Date Size" min:10 max:32 val:([d objectForKey:@"dateSize"] ? [d floatForKey:@"dateSize"] : 15) sel:@selector(dSzChanged:)];
    [self addSliderTo:v y:48 title:@"Date Vertical (Y)" min:-10 max:420 val:([d objectForKey:@"dateY"] ? [d floatForKey:@"dateY"] : 48) sel:@selector(dYChanged:)];
    [self addSliderTo:v y:96 title:@"Date Horizontal (X)" min:-140 max:140 val:([d objectForKey:@"dateX"] ? [d floatForKey:@"dateX"] : 0) sel:@selector(dXChanged:)];
    return v;
}


- (UIView *)makeStyleTab:(CGRect)f {
    UIView *v = [[UIView alloc] initWithFrame:f];
    NSArray *modes = @[@"Stacked", @"1-Line", @"Analog", @"Glass", @"3D Shadow"];
    CGFloat bw = (f.size.width - 16) / 3.0;
    for (NSInteger i = 0; i < modes.count; i++) {
        UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
        b.frame = CGRectMake((i % 3) * (bw + 8), 16 + (i / 3) * 52, bw, 42);
        [b setTitle:modes[i] forState:UIControlStateNormal]; [b setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        b.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.18]; b.titleLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];
        b.layer.cornerRadius = 11.0; b.tag = i;
        [b addTarget:self action:@selector(clockModeTap:) forControlEvents:UIControlEventTouchUpInside];
        [v addSubview:b];
    }
    return v;
}

- (void)clockModeTap:(UIButton *)s {
    NSUserDefaults *d = [[NSUserDefaults alloc] initWithSuiteName:kPrefsSuite];
    [d setInteger:s.tag forKey:@"clockMode"]; [d synchronize];
    [self.targetClock applyTwoUISettings]; [self.targetClock updateTwoUITime];
}

- (UIView *)makeFontTab:(CGRect)f {
    UIView *v = [[UIView alloc] initWithFrame:f];
    NSUserDefaults *d = [[NSUserDefaults alloc] initWithSuiteName:kPrefsSuite];
    UISegmentedControl *seg = [[UISegmentedControl alloc] initWithItems:@[@"Clock Font", @"Date Font"]];
    seg.frame = CGRectMake(0, 0, f.size.width, 24);
    seg.selectedSegmentIndex = [d boolForKey:@"fontTargetDate"] ? 1 : 0;
    [seg addTarget:self action:@selector(fontTargetChanged:) forControlEvents:UIControlEventValueChanged];
    [v addSubview:seg];

    NSArray *st = @[@"Heavy", @"Condensed", @"Rounded", @"Serif", @"Mono", @"Didot", @"Futura", @"Bubbly", @"Brush", @"UltraThin"];
    CGFloat bw = (f.size.width - 24) / 5.0;
    for (NSInteger i = 0; i < st.count; i++) {
        UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
        b.frame = CGRectMake((i % 5) * (bw + 6), 30 + (i / 5) * 34, bw, 30);
        [b setTitle:st[i] forState:UIControlStateNormal]; [b setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        b.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.15]; b.titleLabel.font = [UIFont systemFontOfSize:10 weight:UIFontWeightSemibold];
        b.layer.cornerRadius = 8.0; b.tag = i;
        [b addTarget:self action:@selector(fontTap:) forControlEvents:UIControlEventTouchUpInside];
        [v addSubview:b];
    }
    CGFloat halfW = (f.size.width - 8) / 2.0;
    UIButton *fmt = [UIButton buttonWithType:UIButtonTypeSystem];
    fmt.frame = CGRectMake(0, 102, halfW, 30);
    [fmt setTitle:@"12h / 24h Format" forState:UIControlStateNormal]; [fmt setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    fmt.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.15]; fmt.titleLabel.font = [UIFont systemFontOfSize:11 weight:UIFontWeightSemibold];
    fmt.layer.cornerRadius = 9.0; [fmt addTarget:self action:@selector(fmtTap) forControlEvents:UIControlEventTouchUpInside];
    [v addSubview:fmt];

    UIButton *hd = [UIButton buttonWithType:UIButtonTypeSystem];
    hd.frame = CGRectMake(halfW + 8, 102, halfW, 30);
    [hd setTitle:@"Show / Hide Date" forState:UIControlStateNormal]; [hd setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    hd.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.15]; hd.titleLabel.font = [UIFont systemFontOfSize:11 weight:UIFontWeightSemibold];
    hd.layer.cornerRadius = 9.0; [hd addTarget:self action:@selector(hideDateTap) forControlEvents:UIControlEventTouchUpInside];
    [v addSubview:hd];
    return v;
}

- (void)fontTargetChanged:(UISegmentedControl *)seg {
    NSUserDefaults *d = [[NSUserDefaults alloc] initWithSuiteName:kPrefsSuite];
    [d setBool:(seg.selectedSegmentIndex == 1) forKey:@"fontTargetDate"];
    [d synchronize];
}

- (void)tabSelected:(UIButton *)s { [self selectTabIndex:s.tag]; }
- (void)selectTabIndex:(NSInteger)idx {
    for (NSInteger i = 0; i < self.tabViews.count; i++) self.tabViews[i].hidden = (i != idx);
    for (UIButton *b in self.tabButtons) {
        b.backgroundColor = (b.tag == idx) ? [UIColor colorWithRed:0.35 green:0.55 blue:0.85 alpha:0.85] : [UIColor clearColor];
        [b setTitleColor:(b.tag == idx ? [UIColor whiteColor] : [UIColor lightGrayColor]) forState:UIControlStateNormal];
    }
}

- (void)saveFloat:(float)val key:(NSString *)k {
    NSUserDefaults *d = [[NSUserDefaults alloc] initWithSuiteName:kPrefsSuite];
    [d setFloat:val forKey:k]; [d synchronize]; [self.targetClock applyTwoUISettings];
}
- (void)swatchTap:(UIButton *)s {
    NSUserDefaults *d = [[NSUserDefaults alloc] initWithSuiteName:kPrefsSuite];
    NSString *key = [d boolForKey:@"colorTargetDate"] ? @"dateColorHex" : @"clockColorHex"; [d setObject:s.accessibilityIdentifier forKey:key]; [d synchronize]; [self.targetClock applyTwoUISettings];
}
- (void)szChanged:(UISlider *)s { [self saveFloat:s.value key:@"fontSize"]; }
- (void)gapChanged:(UISlider *)s { [self saveFloat:s.value key:@"lineGap"]; }
- (void)yChanged:(UISlider *)s { [self saveFloat:s.value key:@"offsetY"]; }
- (void)xChanged:(UISlider *)s { [self saveFloat:s.value key:@"offsetX"]; }
- (void)dSzChanged:(UISlider *)s { [self saveFloat:s.value key:@"dateSize"]; }
- (void)dYChanged:(UISlider *)s { [self saveFloat:s.value key:@"dateY"]; }
- (void)dXChanged:(UISlider *)s { [self saveFloat:s.value key:@"dateX"]; }
- (void)fontTap:(UIButton *)s {
    NSUserDefaults *d = [[NSUserDefaults alloc] initWithSuiteName:kPrefsSuite];
    NSString *key = [d boolForKey:@"fontTargetDate"] ? @"dateFontStyle" : @"fontStyle"; [d setInteger:s.tag forKey:key]; [d synchronize]; [self.targetClock applyTwoUISettings];
}
- (void)fmtTap {
    NSUserDefaults *d = [[NSUserDefaults alloc] initWithSuiteName:kPrefsSuite];
    [d setBool:![d boolForKey:@"use12Hour"] forKey:@"use12Hour"]; [d synchronize]; [self.targetClock updateTwoUITime];
}
- (void)hideDateTap {
    NSUserDefaults *d = [[NSUserDefaults alloc] initWithSuiteName:kPrefsSuite];
    [d setBool:![d boolForKey:@"hideDate"] forKey:@"hideDate"]; [d synchronize]; [self.targetClock applyTwoUISettings];
}

- (UIColor *)colorFromHex:(NSString *)h {
    unsigned rgb = 0; NSScanner *sc = [NSScanner scannerWithString:h];
    if ([h hasPrefix:@"#"]) [sc setScanLocation:1]; [sc scanHexInt:&rgb];
    return [UIColor colorWithRed:((rgb & 0xFF0000) >> 16)/255.0 green:((rgb & 0xFF00) >> 8)/255.0 blue:(rgb & 0xFF)/255.0 alpha:1.0];
}

- (void)resetAllSettings {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Reset TwoUI?"
                                                                   message:@"This will delete your saved settings and respring your device. Are you sure?"
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Reset & Respring" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *action) {
        NSUserDefaults *d = [[NSUserDefaults alloc] initWithSuiteName:kPrefsSuite];
        [d removePersistentDomainForName:kPrefsSuite];
        [d synchronize];
        [[NSFileManager defaultManager] removeItemAtPath:@"/var/mobile/Library/Preferences/com.angadsingh.twoui.plist" error:nil];
        [[NSFileManager defaultManager] removeItemAtPath:@"/var/jb/var/mobile/Library/Preferences/com.angadsingh.twoui.plist" error:nil];
        exit(0);
    }]];
    UIViewController *vc = self.window.rootViewController;
    while (vc.presentedViewController) vc = vc.presentedViewController;
    [vc presentViewController:alert animated:YES completion:nil];
}

- (void)dismissPanel {
    [[UIApplication sharedApplication] setIdleTimerDisabled:NO];
    [UIView animateWithDuration:0.2 animations:^{ self.alpha = 0.0; } completion:^(BOOL f) { [self removeFromSuperview]; }];
}
@end

static __weak SBFLockScreenDateView *activeTwoUIClock = nil;

%hook SBFLockScreenDateView
%property (nonatomic, strong) UIView *twoUIContainerView;
%property (nonatomic, strong) UILabel *twoUIHourLabel;
%property (nonatomic, strong) UILabel *twoUIMinuteLabel;
%property (nonatomic, strong) UILabel *twoUIDateLabel;
%property (nonatomic, strong) UIView *twoUIAnalogView;
%property (nonatomic, strong) UIView *twoUIHourHand;
%property (nonatomic, strong) UIView *twoUIMinuteHand;
%property (nonatomic, strong) NSTimer *twoUITimer;
%property (nonatomic, strong) NSLayoutConstraint *twoUITopConstraint;
%property (nonatomic, strong) NSLayoutConstraint *twoUICenterXConstraint;
%property (nonatomic, strong) NSLayoutConstraint *twoUIHourHeightConstraint;
%property (nonatomic, strong) NSLayoutConstraint *twoUIMinuteHeightConstraint;
%property (nonatomic, strong) NSLayoutConstraint *twoUISpacingConstraint;
%property (nonatomic, strong) NSLayoutConstraint *twoUIDateTopConstraint;
%property (nonatomic, strong) NSLayoutConstraint *twoUIDateCenterXConstraint;

- (void)didMoveToWindow {
    %orig;
    if (self.window) {
        activeTwoUIClock = self;
        if (!self.twoUIContainerView) [self setupTwoUIClock];
    } else if (self.twoUITimer) {
        [self.twoUITimer invalidate]; self.twoUITimer = nil;
    }
}

- (void)layoutSubviews { %orig; [self hideStockClockElements]; }

%new
- (void)hideStockClockElements {
    for (UIView *s in self.subviews) {
        if (s == self.twoUIContainerView || s == self.twoUIDateLabel) continue;
        NSString *c = NSStringFromClass([s class]);
        if ([c containsString:@"Widget"] || [c containsString:@"Complication"]) continue;
        s.alpha = 0.0;
    }
}

%new
- (void)setupTwoUIClock {
    self.clipsToBounds = NO;
    self.twoUIContainerView = [[UIView alloc] init];
    self.twoUIContainerView.translatesAutoresizingMaskIntoConstraints = NO;
    self.twoUIContainerView.layer.zPosition = 999;
    [self addSubview:self.twoUIContainerView];

    self.twoUIDateLabel = [[UILabel alloc] init];
    self.twoUIDateLabel.textColor = [UIColor whiteColor];
    self.twoUIDateLabel.textAlignment = NSTextAlignmentCenter;
    self.twoUIDateLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.twoUIDateLabel.layer.zPosition = 1000;
    [self addSubview:self.twoUIDateLabel];

    self.twoUIHourLabel = [[UILabel alloc] init];
    self.twoUIHourLabel.textAlignment = NSTextAlignmentCenter;
    self.twoUIHourLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self.twoUIContainerView addSubview:self.twoUIHourLabel];

    self.twoUIMinuteLabel = [[UILabel alloc] init];
    self.twoUIMinuteLabel.textAlignment = NSTextAlignmentCenter;
    self.twoUIMinuteLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self.twoUIContainerView addSubview:self.twoUIMinuteLabel];

    self.twoUITopConstraint = [self.twoUIContainerView.topAnchor constraintEqualToAnchor:self.topAnchor constant:70.0];
    self.twoUICenterXConstraint = [self.twoUIContainerView.centerXAnchor constraintEqualToAnchor:self.centerXAnchor constant:0.0];
    self.twoUIHourHeightConstraint = [self.twoUIHourLabel.heightAnchor constraintEqualToConstant:88.0];
    self.twoUIMinuteHeightConstraint = [self.twoUIMinuteLabel.heightAnchor constraintEqualToConstant:88.0];
    self.twoUISpacingConstraint = [self.twoUIMinuteLabel.topAnchor constraintEqualToAnchor:self.twoUIHourLabel.bottomAnchor constant:-10.0];
    self.twoUIDateTopConstraint = [self.twoUIDateLabel.topAnchor constraintEqualToAnchor:self.topAnchor constant:48.0];
    self.twoUIDateCenterXConstraint = [self.twoUIDateLabel.centerXAnchor constraintEqualToAnchor:self.centerXAnchor constant:0.0];

    [NSLayoutConstraint activateConstraints:@[
        self.twoUITopConstraint, self.twoUICenterXConstraint,
        [self.twoUIContainerView.widthAnchor constraintEqualToConstant:360.0],
        self.twoUIDateTopConstraint, self.twoUIDateCenterXConstraint,
        [self.twoUIHourLabel.topAnchor constraintEqualToAnchor:self.twoUIContainerView.topAnchor],
        [self.twoUIHourLabel.centerXAnchor constraintEqualToAnchor:self.twoUIContainerView.centerXAnchor],
        self.twoUIHourHeightConstraint, self.twoUISpacingConstraint,
        [self.twoUIMinuteLabel.centerXAnchor constraintEqualToAnchor:self.twoUIContainerView.centerXAnchor],
        self.twoUIMinuteHeightConstraint,
        [self.twoUIMinuteLabel.bottomAnchor constraintEqualToAnchor:self.twoUIContainerView.bottomAnchor]
    ]];

    self.twoUIAnalogView = [[UIView alloc] initWithFrame:CGRectMake(70, 0, 220, 220)];
    self.twoUIAnalogView.hidden = YES;
    [self.twoUIContainerView addSubview:self.twoUIAnalogView];
    NSArray *nums = @[@"12", @"3", @"6", @"9"];
    CGPoint pts[4] = { CGPointMake(110, 26), CGPointMake(194, 110), CGPointMake(110, 194), CGPointMake(26, 110) };
    for (NSInteger i = 0; i < 4; i++) {
        UILabel *nl = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, 60, 44)];
        nl.center = pts[i]; nl.text = nums[i]; nl.textAlignment = NSTextAlignmentCenter;
        nl.font = [UIFont systemFontOfSize:36 weight:UIFontWeightBlack];
        nl.tag = 500 + i; [self.twoUIAnalogView addSubview:nl];
    }
    self.twoUIHourHand = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 7, 52)];
    self.twoUIHourHand.layer.cornerRadius = 3.5; self.twoUIHourHand.layer.anchorPoint = CGPointMake(0.5, 0.85);
    self.twoUIHourHand.center = CGPointMake(110, 110); [self.twoUIAnalogView addSubview:self.twoUIHourHand];
    self.twoUIMinuteHand = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 5, 74)];
    self.twoUIMinuteHand.layer.cornerRadius = 2.5; self.twoUIMinuteHand.layer.anchorPoint = CGPointMake(0.5, 0.88);
    self.twoUIMinuteHand.center = CGPointMake(110, 110); [self.twoUIAnalogView addSubview:self.twoUIMinuteHand];
    [self applyTwoUISettings];
    [self updateTwoUITime];
    self.twoUITimer = [NSTimer scheduledTimerWithTimeInterval:1.0 target:self selector:@selector(updateTwoUITime) userInfo:nil repeats:YES];
}

%new
- (void)applyTwoUISettings {
    NSUserDefaults *d = [[NSUserDefaults alloc] initWithSuiteName:kPrefsSuite];
    NSString *hex = [d stringForKey:@"clockColorHex"] ?: @"#9EEDDB";
    unsigned rgb = 0; NSScanner *sc = [NSScanner scannerWithString:hex];
    if ([hex hasPrefix:@"#"]) [sc setScanLocation:1]; [sc scanHexInt:&rgb];
    UIColor *col = [UIColor colorWithRed:((rgb & 0xFF0000) >> 16)/255.0 green:((rgb & 0xFF00) >> 8)/255.0 blue:(rgb & 0xFF)/255.0 alpha:1.0];
    self.twoUIHourLabel.textColor = col; self.twoUIMinuteLabel.textColor = col;

    float sz = [d objectForKey:@"fontSize"] ? [d floatForKey:@"fontSize"] : 94.0;
    self.twoUIHourHeightConstraint.constant = sz * 0.92;
    self.twoUIMinuteHeightConstraint.constant = sz * 0.92;
    self.twoUISpacingConstraint.constant = [d objectForKey:@"lineGap"] ? [d floatForKey:@"lineGap"] : -10.0;
    self.twoUITopConstraint.constant = [d objectForKey:@"offsetY"] ? [d floatForKey:@"offsetY"] : 70.0;
    self.twoUICenterXConstraint.constant = [d objectForKey:@"offsetX"] ? [d floatForKey:@"offsetX"] : 0.0;

    NSString *dHex = [d stringForKey:@"dateColorHex"] ?: @"#FFFFFF";
    unsigned dRgb = 0; NSScanner *dSc = [NSScanner scannerWithString:dHex];
    if ([dHex hasPrefix:@"#"]) [dSc setScanLocation:1]; [dSc scanHexInt:&dRgb];
    self.twoUIDateLabel.textColor = [UIColor colorWithRed:((dRgb & 0xFF0000) >> 16)/255.0 green:((dRgb & 0xFF00) >> 8)/255.0 blue:(dRgb & 0xFF)/255.0 alpha:1.0];

    float dSz = [d objectForKey:@"dateSize"] ? [d floatForKey:@"dateSize"] : 15.0;
    UIFont *dff = [UIFont systemFontOfSize:dSz weight:UIFontWeightSemibold];
    if ([d objectForKey:@"dateFontStyle"]) {
        NSInteger dst = [d integerForKey:@"dateFontStyle"];
        if (dst == 0) dff = [UIFont systemFontOfSize:dSz weight:UIFontWeightBlack];
        else if (dst == 1) dff = [UIFont fontWithName:@"AvenirNextCondensed-Bold" size:dSz] ?: dff;
        else if (dst == 2) { UIFontDescriptor *desc = [[UIFont systemFontOfSize:dSz weight:UIFontWeightBold].fontDescriptor fontDescriptorWithDesign:UIFontDescriptorSystemDesignRounded]; if (desc) dff = [UIFont fontWithDescriptor:desc size:dSz]; }
        else if (dst == 3) { UIFontDescriptor *desc = [[UIFont systemFontOfSize:dSz weight:UIFontWeightBold].fontDescriptor fontDescriptorWithDesign:UIFontDescriptorSystemDesignSerif]; if (desc) dff = [UIFont fontWithDescriptor:desc size:dSz]; }
        else if (dst == 4) { UIFontDescriptor *desc = [[UIFont systemFontOfSize:dSz weight:UIFontWeightBold].fontDescriptor fontDescriptorWithDesign:UIFontDescriptorSystemDesignMonospaced]; if (desc) dff = [UIFont fontWithDescriptor:desc size:dSz]; }
        else if (dst == 5) dff = [UIFont fontWithName:@"Didot-Bold" size:dSz] ?: dff;
        else if (dst == 6) dff = [UIFont fontWithName:@"Futura-CondensedExtraBold" size:dSz] ?: dff;
        else if (dst == 7) dff = [UIFont fontWithName:@"ArialRoundedMTBold" size:dSz] ?: dff;
        else if (dst == 8) dff = [UIFont fontWithName:@"SnellRoundhand-Black" size:dSz] ?: dff;
        else if (dst == 9) dff = [UIFont fontWithName:@"HelveticaNeue-UltraLight" size:dSz] ?: dff;
    }
    self.twoUIDateLabel.font = dff;
    self.twoUIDateTopConstraint.constant = [d objectForKey:@"dateY"] ? [d floatForKey:@"dateY"] : 48.0;
    self.twoUIDateCenterXConstraint.constant = [d objectForKey:@"dateX"] ? [d floatForKey:@"dateX"] : 0.0;
    self.twoUIDateLabel.hidden = [d boolForKey:@"hideDate"];

    NSInteger st = [d integerForKey:@"fontStyle"];
    UIFont *ff = [UIFont systemFontOfSize:sz weight:UIFontWeightBlack];
    if (st == 1) ff = [UIFont fontWithName:@"AvenirNextCondensed-Bold" size:sz] ?: [UIFont systemFontOfSize:sz weight:UIFontWeightBold];
    else if (st == 2) { UIFontDescriptor *desc = [[UIFont systemFontOfSize:sz weight:UIFontWeightBold].fontDescriptor fontDescriptorWithDesign:UIFontDescriptorSystemDesignRounded]; if (desc) ff = [UIFont fontWithDescriptor:desc size:sz]; }
    else if (st == 3) { UIFontDescriptor *desc = [[UIFont systemFontOfSize:sz weight:UIFontWeightBold].fontDescriptor fontDescriptorWithDesign:UIFontDescriptorSystemDesignSerif]; if (desc) ff = [UIFont fontWithDescriptor:desc size:sz]; }
    else if (st == 4) { UIFontDescriptor *desc = [[UIFont systemFontOfSize:sz weight:UIFontWeightBold].fontDescriptor fontDescriptorWithDesign:UIFontDescriptorSystemDesignMonospaced]; if (desc) ff = [UIFont fontWithDescriptor:desc size:sz]; }
    else if (st == 5) ff = [UIFont fontWithName:@"Didot-Bold" size:sz] ?: ff;
    else if (st == 6) ff = [UIFont fontWithName:@"Futura-CondensedExtraBold" size:sz] ?: ff;
    else if (st == 7) ff = [UIFont fontWithName:@"ArialRoundedMTBold" size:sz] ?: [UIFont systemFontOfSize:sz weight:UIFontWeightHeavy];
    else if (st == 8) ff = [UIFont fontWithName:@"SnellRoundhand-Black" size:sz] ?: ([UIFont fontWithName:@"MarkerFelt-Wide" size:sz] ?: ff);
    else if (st == 9) ff = [UIFont fontWithName:@"HelveticaNeue-UltraLight" size:sz] ?: [UIFont systemFontOfSize:sz weight:UIFontWeightUltraLight];
    UIFontDescriptor *tabularDesc = [ff.fontDescriptor fontDescriptorByAddingAttributes:@{
        UIFontDescriptorFeatureSettingsAttribute: @[
            @{
                UIFontFeatureTypeIdentifierKey: @(kNumberSpacingType),
                UIFontFeatureSelectorIdentifierKey: @(kMonospacedNumbersSelector)
            }
        ]
    }];
    UIFont *finalFont = tabularDesc ? [UIFont fontWithDescriptor:tabularDesc size:sz] : ff;
    self.twoUIHourLabel.font = finalFont; self.twoUIMinuteLabel.font = finalFont;

    NSInteger mode = [d integerForKey:@"clockMode"];
    self.twoUIHourLabel.hidden = (mode == 2);
    self.twoUIMinuteLabel.hidden = (mode == 1 || mode == 2);
    self.twoUIAnalogView.hidden = (mode != 2);
        self.twoUIHourLabel.alpha = 1.0; self.twoUIMinuteLabel.alpha = 1.0; self.twoUIHourLabel.layer.shadowOpacity = 0.0; self.twoUIMinuteLabel.layer.shadowOpacity = 0.0;

    if (mode == 2) {
        CGFloat scA = MAX(0.5, MIN(1.6, sz / 94.0));
        self.twoUIAnalogView.transform = CGAffineTransformMakeScale(scA, scA);
        UIFont *analogFont = [ff fontWithSize:36.0];
        for (NSInteger i = 0; i < 4; i++) {
            UILabel *nl = (UILabel *)[self.twoUIAnalogView viewWithTag:500 + i];
            if (nl) { nl.textColor = col; nl.font = analogFont; }
        }
        self.twoUIHourHand.backgroundColor = col; self.twoUIMinuteHand.backgroundColor = [UIColor whiteColor];
    } else if (mode == 3) {
        self.twoUIHourLabel.alpha = 0.45; self.twoUIMinuteLabel.alpha = 0.45;
    } else if (mode == 4) {
        self.twoUIHourLabel.layer.shadowColor = [UIColor blackColor].CGColor; self.twoUIHourLabel.layer.shadowOffset = CGSizeMake(5, 5);
        self.twoUIHourLabel.layer.shadowRadius = 0.0; self.twoUIHourLabel.layer.shadowOpacity = 0.75;
        self.twoUIMinuteLabel.layer.shadowColor = [UIColor blackColor].CGColor; self.twoUIMinuteLabel.layer.shadowOffset = CGSizeMake(5, 5);
        self.twoUIMinuteLabel.layer.shadowRadius = 0.0; self.twoUIMinuteLabel.layer.shadowOpacity = 0.75;
    }
}

%new
- (void)updateTwoUITime {
    NSUserDefaults *d = [[NSUserDefaults alloc] initWithSuiteName:kPrefsSuite];
    NSDate *now = [NSDate date]; NSDateFormatter *f = [[NSDateFormatter alloc] init];
    NSInteger mode = [d integerForKey:@"clockMode"];
    [f setDateFormat:([d boolForKey:@"use12Hour"] ? @"hh" : @"HH")]; NSString *hStr = [f stringFromDate:now] ?: @"12";
    [f setDateFormat:@"mm"]; NSString *mStr = [f stringFromDate:now] ?: @"00";
    if (mode == 1) {
        [f setDateFormat:([d boolForKey:@"use12Hour"] ? @"hh:mm" : @"HH:mm")];
        self.twoUIHourLabel.text = [f stringFromDate:now];
    } else if (mode == 3) {
        self.twoUIHourLabel.text = hStr;
        self.twoUIMinuteLabel.text = mStr;
    } else {
        self.twoUIHourLabel.text = hStr;
        self.twoUIMinuteLabel.text = mStr;
    }
    [f setDateFormat:@"EEE, d MMM"]; self.twoUIDateLabel.text = [[f stringFromDate:now] uppercaseString];
    if (mode == 2 && self.twoUIHourHand && self.twoUIMinuteHand) {
        NSCalendar *cal = [NSCalendar currentCalendar];
        NSDateComponents *comps = [cal components:(NSCalendarUnitHour | NSCalendarUnitMinute) fromDate:now];
        self.twoUIMinuteHand.transform = CGAffineTransformMakeRotation((comps.minute / 60.0) * (2.0 * M_PI));
        self.twoUIHourHand.transform = CGAffineTransformMakeRotation((((comps.hour % 12) + comps.minute / 60.0) / 12.0) * (2.0 * M_PI));
    }
}

%new
- (void)openTwoUICustomizer {
    UIWindow *w = self.window; if (!w) return;
    for (UIView *v in w.subviews) if ([v isKindOfClass:[TwoUICustomizerView class]]) return;
    TwoUICustomizerView *c = [[TwoUICustomizerView alloc] initWithClockView:self];
    c.alpha = 0.0; c.layer.zPosition = 9999; [w addSubview:c];
    [UIView animateWithDuration:0.25 animations:^{ c.alpha = 1.0; }];
}
%end

%hook CSCoverSheetView
- (void)didMoveToWindow {
    %orig;
    if (self.window) {
        for (UIGestureRecognizer *gr in self.gestureRecognizers) {
            if ([gr isKindOfClass:[UITapGestureRecognizer class]] && ((UITapGestureRecognizer *)gr).numberOfTapsRequired == 2 && ![gr.name isEqualToString:@"TwoUIDoubleTap"]) {
                gr.enabled = NO;
            }
        }
        BOOL has = NO;
        for (UIGestureRecognizer *gr in self.gestureRecognizers) if ([gr.name isEqualToString:@"TwoUIDoubleTap"]) has = YES;
        if (!has) {
            UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleTwoUIDoubleTap:)];
            tap.numberOfTapsRequired = 2; tap.name = @"TwoUIDoubleTap"; tap.cancelsTouchesInView = NO;
            [self addGestureRecognizer:tap];
        }
    }
}
%new
- (void)handleTwoUIDoubleTap:(UITapGestureRecognizer *)sender {
    if (!activeTwoUIClock || !activeTwoUIClock.twoUIContainerView) return;
    CGPoint loc = [sender locationInView:activeTwoUIClock.twoUIContainerView];
    if (CGRectContainsPoint(CGRectInset(activeTwoUIClock.twoUIContainerView.bounds, -40, -40), loc)) [activeTwoUIClock openTwoUICustomizer];
}
%end

%hook CSProminentDisplayView
- (void)layoutSubviews {
    %orig;
    for (UIView *s in self.subviews) {
        NSString *c = NSStringFromClass([s class]);
        if ([c containsString:@"Time"] || [c containsString:@"Date"] || [c containsString:@"Subtitle"]) s.alpha = 0.0;
    }
}
%end
