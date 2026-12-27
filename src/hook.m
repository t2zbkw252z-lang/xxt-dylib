// 醒图 VIP 解锁 — 非越狱注入版 (不依赖 CydiaSubstrate)
// 原理: 直接 swizzle Objective-C 方法, 对 isVip/isVIP/isFormVip/isTemplateVip 返回 YES
// 适用于: lcsign / 小白签 注入 dylib 到砸壳后的醒图 IPA

#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <objc/message.h>
#import <UIKit/UIKit.h>

static BOOL rt_isVip(id self, SEL _cmd) { return YES; }
static BOOL rt_isVIP(id self, SEL _cmd) { return YES; }
static BOOL rt_isFormVip(id self, SEL _cmd) { return YES; }
static BOOL rt_isTemplateVip(id self, SEL _cmd) { return YES; }

static void swizzleToTrue(Class cls, SEL sel, IMP imp) {
    if (!cls) return;
    Method m = class_getInstanceMethod(cls, sel);
    if (!m) return;
    method_setImplementation(m, imp);
}

static void hookClass(Class cls) {
    if (!cls) return;
    swizzleToTrue(cls, sel_registerName("isVip"), (IMP)rt_isVip);
    swizzleToTrue(cls, sel_registerName("isVIP"), (IMP)rt_isVIP);
    swizzleToTrue(cls, sel_registerName("isFormVip"), (IMP)rt_isFormVip);
    swizzleToTrue(cls, sel_registerName("isTemplateVip"), (IMP)rt_isTemplateVip);
    swizzleToTrue(cls, sel_registerName("isVip"), (IMP)rt_isVip);
    // 类方法也覆盖
    Class meta = object_getClass(cls);
    swizzleToTrue(meta, sel_registerName("isVip"), (IMP)rt_isVip);
    swizzleToTrue(meta, sel_registerName("isVIP"), (IMP)rt_isVIP);
}

static void dumpAndHook(void) {
    int count = objc_getClassList(NULL, 0);
    if (count <= 0) return;
    Class *classes = (Class *)malloc(sizeof(Class) * count);
    if (!classes) return;
    objc_getClassList(classes, count);
    for (int i = 0; i < count; i++) {
        const char *name = class_getName(classes[i]);
        if (strstr(name, "XingTu") || strstr(name, "xingtu") || strstr(name, "Retouch") || strstr(name, "retouch")) {
            hookClass(classes[i]);
        }
    }
    free(classes);
}

__attribute__((constructor))
static void XingTuVipInit(void) {
    // 应用启动后 hook 一次, 再延时 hook 一次兜底
    dispatch_async(dispatch_get_main_queue(), ^{
        dumpAndHook();
    });
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        dumpAndHook();
    });
}
