// 醒图 VIP 解锁 v4 —— 用解密版 16.3.0 真实方法名 hook
// 名字来自 __objc_methname：isVip/isVIP/isSvip/isSVIP/isMember/hasPrivilege/hasPrivilegeStatus
// 做法：遍历全部类，命中这些方法就替换成返回 true

#import <Foundation/Foundation.h>
#import <objc/runtime.h>

static BOOL retYes(id self, SEL _cmd) { return YES; }

static const char *kYesSels[] = {
    "isVip", "isVIP", "isSvip", "isSVIP", "isMember",
    "hasPrivilege", "hasPrivilegeStatus",
    "hasVipData", "hasVipPrivilegeInfo", "isVipUser", "isVipTimeFree",
    "isFormVip", "isSubscribed", "isCurrentUserVip", "isAnyVIP",
    "hasSVIPEffects", "isPrimarySVIP", "isPrimaryVIP"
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
            if (cm) method_setImplementation(cm, (IMP)retYes);
        }
    }
    free(classes);
}

__attribute__((constructor))
static void init(void) {
    dispatch_async(dispatch_get_main_queue(), ^{ hookAll(); });
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ hookAll(); });
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ hookAll(); });
}
