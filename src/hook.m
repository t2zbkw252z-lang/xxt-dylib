// SSL pinning 绕过 dylib（非越狱注入版，fishhook 版）
// 作用：hook Security 框架的 SecTrustEvaluate / SecTrustEvaluateWithError，一律返回通过。
// 效果：Surge 的 MITM 证书不会被 App 拒绝（消除 MitM Failed），可以抓会员接口。

#import <Foundation/Foundation.h>
#import <Security/Security.h>
#import <dlfcn.h>
#import "fishhook.h"

static OSStatus (*orig_SecTrustEvaluate)(SecTrustRef, SecTrustResultType *);
static OSStatus hook_SecTrustEvaluate(SecTrustRef trust, SecTrustResultType *result) {
    if (result) *result = kSecTrustResultProceed;
    return errSecSuccess;
}

static bool (*orig_SecTrustEvaluateWithError)(SecTrustRef, CFErrorRef *);
static bool hook_SecTrustEvaluateWithError(SecTrustRef trust, CFErrorRef *error) {
    if (error) *error = NULL;
    return true;
}

static OSStatus (*orig_SecTrustGetTrustResult)(SecTrustRef, SecTrustResultType *);
static OSStatus hook_SecTrustGetTrustResult(SecTrustRef trust, SecTrustResultType *result) {
    if (result) *result = kSecTrustResultProceed;
    return errSecSuccess;
}

__attribute__((constructor))
static void SSLKillInit(void) {
    struct rebinding rebinds[] = {
        {"SecTrustEvaluate", hook_SecTrustEvaluate, (void **)&orig_SecTrustEvaluate},
        {"SecTrustEvaluateWithError", hook_SecTrustEvaluateWithError, (void **)&orig_SecTrustEvaluateWithError},
        {"SecTrustGetTrustResult", hook_SecTrustGetTrustResult, (void **)&orig_SecTrustGetTrustResult},
    };
    rebind_symbols(rebinds, sizeof(rebinds)/sizeof(rebinds[0]));
}
