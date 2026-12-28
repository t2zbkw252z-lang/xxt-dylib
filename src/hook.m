// SSL pinning 绕过 v2 —— 系统 Security + boringssl + Network framework 三层一起
#import <Foundation/Foundation.h>
#import <Security/Security.h>
#import <dlfcn.h>
#import "fishhook.h"

// ---- 系统 Security ----
static OSStatus (*orig_SecTrustEvaluate)(SecTrustRef, SecTrustResultType *);
static OSStatus hook_SecTrustEvaluate(SecTrustRef trust, SecTrustResultType *r) {
    if (r) *r = kSecTrustResultProceed;
    return errSecSuccess;
}
static bool (*orig_SecTrustEvaluateWithError)(SecTrustRef, CFErrorRef *);
static bool hook_SecTrustEvaluateWithError(SecTrustRef t, CFErrorRef *e) {
    if (e) *e = NULL;
    return true;
}
static OSStatus (*orig_SecTrustGetTrustResult)(SecTrustRef, SecTrustResultType *);
static OSStatus hook_SecTrustGetTrustResult(SecTrustRef t, SecTrustResultType *r) {
    if (r) *r = kSecTrustResultProceed;
    return errSecSuccess;
}

// ---- boringssl ----
static int (*orig_SSL_set_verify)(void *ssl, int mode, void *cb);
static int hook_SSL_set_verify(void *ssl, int mode, void *cb) {
    return orig_SSL_set_verify ? orig_SSL_set_verify(ssl, 0, NULL) : 0;  // SSL_VERIFY_NONE
}
static void (*orig_SSL_CTX_set_custom_verify)(void *ctx, int mode, void *cb);
static void hook_SSL_CTX_set_custom_verify(void *ctx, int mode, void *cb) {
    if (orig_SSL_CTX_set_custom_verify) orig_SSL_CTX_set_custom_verify(ctx, 0, NULL);
}

__attribute__((constructor))
static void init2(void) {
    struct rebinding r[] = {
        {"SecTrustEvaluate", hook_SecTrustEvaluate, (void **)&orig_SecTrustEvaluate},
        {"SecTrustEvaluateWithError", hook_SecTrustEvaluateWithError, (void **)&orig_SecTrustEvaluateWithError},
        {"SecTrustGetTrustResult", hook_SecTrustGetTrustResult, (void **)&orig_SecTrustGetTrustResult},
        {"SSL_set_verify", hook_SSL_set_verify, (void **)&orig_SSL_set_verify},
        {"SSL_CTX_set_custom_verify", hook_SSL_CTX_set_custom_verify, (void **)&orig_SSL_CTX_set_custom_verify},
    };
    rebind_symbols(r, sizeof(r)/sizeof(r[0]));
}
