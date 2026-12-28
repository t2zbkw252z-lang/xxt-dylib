// 醒图 VIP 探测 v5 —— 自己找类、自己上报，不用人截图
// 做法：启动后遍历所有类，找有会员相关方法的类，把"类名 + 方法名"发到服务器

#import <Foundation/Foundation.h>
#import <objc/runtime.h>

static const char *kSels[] = {
    "isVip","isVIP","isSvip","isSVIP","isMember","isSubscribed","isVipUser",
    "hasPrivilege","hasPrivilegeStatus","hasVipData","hasVipPrivilegeInfo",
    "isFormVip","isCurrentUserVip","isAnyVIP","vipStatus","vipState",
    "currentVipLevel","curVipLevel","privilegeStatus","hasVip"
};

static void scanAndReport(void) {
    NSMutableArray *found = [NSMutableArray array];
    int count = objc_getClassList(NULL, 0);
    if (count <= 0) return;
    Class *classes = (Class *)malloc(sizeof(Class) * count);
    if (!classes) return;
    objc_getClassList(classes, count);

    for (int i = 0; i < count; i++) {
        Class cls = classes[i];
        for (size_t j = 0; j < sizeof(kSels)/sizeof(kSels[0]); j++) {
            SEL sel = sel_registerName(kSels[j]);
            Method m = class_getInstanceMethod(cls, sel);
            Method cm = class_getClassMethod(cls, sel);
            if (m || cm) {
                const char *name = class_getName(cls);
                NSString *line = [NSString stringWithFormat:@"%s:%s%s", name, kSels[j], cm ? "(class)" : ""];
                [found addObject:line];
                break;
            }
        }
    }
    free(classes);

    NSString *body = [found componentsJoinedByString:@"\n"];
    NSData *data = [body dataUsingEncoding:NSUTF8StringEncoding];
    NSMutableURLRequest *req = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:@"https://dl.yuwan2026.online/xxt/report?name=scan.txt"]];
    req.HTTPMethod = @"POST";
    req.HTTPBody = data;
    req.timeoutInterval = 15;
    [[NSURLSession sharedSession] dataTaskWithRequest:req completionHandler:^(NSData *d, NSURLResponse *r, NSError *e) {}];

    // 同时存本地 txt
    NSString *path = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) firstObject];
    [body writeToFile:[path stringByAppendingPathComponent:@"xingtu_scan.txt"] atomically:YES encoding:NSUTF8StringEncoding error:nil];
}

__attribute__((constructor))
static void init(void) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ scanAndReport(); });
}
