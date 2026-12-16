#include "DialEngine.h"
#include "quickjs.h"
#include <stdlib.h>
#include <string.h>
#include <time.h>

struct DialEngine {
    JSRuntime *runtime;
    JSContext *context;
    char *response;
    char *error;
    double deadline;
    unsigned calls;
};

static double monotonic_seconds(void) {
    struct timespec value;
    clock_gettime(CLOCK_MONOTONIC, &value);
    return value.tv_sec + value.tv_nsec / 1000000000.0;
}

static int interrupt_handler(JSRuntime *runtime, void *opaque) {
    (void)runtime;
    DialEngine *engine = opaque;
    return monotonic_seconds() > engine->deadline;
}

static void capture_exception(DialEngine *engine) {
    JSValue exception = JS_GetException(engine->context);
    const char *message = JS_ToCString(engine->context, exception);
    free(engine->error);
    engine->error = strdup(message ? message : "Game engine exception");
    JS_FreeCString(engine->context, message);
    JS_FreeValue(engine->context, exception);
}

DialEngine *DialCreate(const char *source) {
    if (!source) return NULL;
    DialEngine *engine = calloc(1, sizeof(*engine));
    if (!engine) return NULL;
    engine->runtime = JS_NewRuntime();
    if (!engine->runtime) { free(engine); return NULL; }
    JS_SetMemoryLimit(engine->runtime, 48 * 1024 * 1024);
    JS_SetMaxStackSize(engine->runtime, 1024 * 1024);
    JS_SetInterruptHandler(engine->runtime, interrupt_handler, engine);
    engine->context = JS_NewContext(engine->runtime);
    if (!engine->context) { DialDestroy(engine); return NULL; }
    engine->deadline = monotonic_seconds() + 3;
    JSValue result = JS_Eval(engine->context, source, strlen(source), "GameCore.js", JS_EVAL_TYPE_GLOBAL);
    if (JS_IsException(result)) capture_exception(engine);
    JS_FreeValue(engine->context, result);
    return engine;
}

const char *DialPerform(DialEngine *engine, const char *request) {
    if (!engine || !engine->context || !request) return NULL;
    /* A serial dispatch queue can move between worker threads. */
    JS_UpdateStackTop(engine->runtime);
    free(engine->response);
    engine->response = NULL;
    free(engine->error);
    engine->error = NULL;
    engine->deadline = monotonic_seconds() + 1.0;
    JSContext *context = engine->context;
    JSValue input = JS_ParseJSON(context, request, strlen(request), "input.json");
    if (JS_IsException(input)) { capture_exception(engine); return NULL; }
    JSValue global = JS_GetGlobalObject(context);
    JSValue bridge = JS_GetPropertyStr(context, global, "DialWatch");
    JSValue function = JS_GetPropertyStr(context, bridge, "dispatch");
    JSValue result = JS_Call(context, function, bridge, 1, &input);
    if (JS_IsException(result)) {
        capture_exception(engine);
    } else {
        JSValue json = JS_JSONStringify(context, result, JS_UNDEFINED, JS_UNDEFINED);
        if (JS_IsException(json)) {
            capture_exception(engine);
        } else {
            const char *text = JS_ToCString(context, json);
            if (text) engine->response = strdup(text);
            JS_FreeCString(context, text);
        }
        JS_FreeValue(context, json);
    }
    JS_FreeValue(context, result);
    JS_FreeValue(context, function);
    JS_FreeValue(context, bridge);
    JS_FreeValue(context, global);
    JS_FreeValue(context, input);
    if (++engine->calls % 120 == 0) JS_RunGC(engine->runtime);
    return engine->response;
}

const char *DialError(DialEngine *engine) {
    return engine ? engine->error : "Game engine unavailable";
}

void DialDestroy(DialEngine *engine) {
    if (!engine) return;
    if (engine->runtime) JS_UpdateStackTop(engine->runtime);
    if (engine->context) JS_FreeContext(engine->context);
    if (engine->runtime) JS_FreeRuntime(engine->runtime);
    free(engine->response);
    free(engine->error);
    free(engine);
}
