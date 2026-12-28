// 醒图 VIP 解锁 v2 — 全类遍历版（不按类名过滤）
// 依据 16.3.0 解密版的 __objc_methname：isVip/isVIP/isSubscribed/getIsMemberShip 等都存在
// 做法：objc_getClassList 遍历所有类，谁实现了这些方法就 method_setImplementation 成返回 YES

#import <Foundation/Foundation.h>
#import <objc/runtime.h>

static BOOL retYes(id self, SEL _cmd) { return YES; }
static BOOL retYesC(id self, SEL _cmd) { return YES; }
static BOOL retNO(id self, SEL _cmd) { return NO; }

static const char *kYesSels[] = {
    "isVip", "isVIP", "isVipUser", "isVipTimeFree", "isFormVip",
    "isSubscribed", "isCurrentUserVip", "isAnyVIP", "hasVipPrivilegeInfo",
    "hasUserVipInfo", "hasVipData", "isVipUser",
    "hasSVIPEffects", "isPrimarySVIP", "isPrimaryVIP", "isArtistVip",
    "isGroupVip", "isInVipCategory", "isAdRewardedVip", "isMarkVip",
    "shouldShowSubscribeVIPEntrance", "p_enableSubscribeVIP"
};

static void hookAll(void) {
    int count = objc_getClassList(NULL, 0);
    if (count <= 0) return;
    Class *classes = (Class *)malloc(sizeof(Class) * count);
    if (!classes) return;
    objc_getClassList(classes, count);

    for (int i = 0; i < count; i++) {
        Class cls = classes[i];
        for (size_t j = 0; j < sizeof(kYesSels)/sizeof(kYesSels[0]); j++) {
            SEL sel = sel_registerName(kYesSels[j]);
            Method m = class_getInstanceMethod(cls, sel);
            if (m) method_setImplementation(m, (IMP)retYes);
            Method cm = class_getClassMethod(cls, sel);
            if (cm) method_setImplementation(cm, (IMP)retYesC);
        }
    }
    free(classes);
}

__attribute__((constructor))
static void XingTuVip2Init(void) {
    dispatch_async(dispatch_get_main_queue(), ^{ hookAll(); });
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ hookAll(); });
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(6 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ hookAll(); });
}
