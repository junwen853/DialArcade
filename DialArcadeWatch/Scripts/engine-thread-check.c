#include "DialEngine.h"
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>

static void *perform_on_new_thread(void *opaque) {
    DialEngine *engine = opaque;
    const char *response = DialPerform(engine, "{\"type\":\"pause\"}");
    if (!response) {
        fprintf(stderr, "FAIL after thread change: %s\n", DialError(engine));
        return (void *)1;
    }
    if (!strstr(response, "paused")) return (void *)1;
    return NULL;
}

static void *create_on_new_thread(void *opaque) {
    (void)opaque;
    return DialCreate(
        "globalThis.DialWatch = { dispatch(request) { return { state: request.type === 'pause' ? 'paused' : 'playing' }; } };"
    );
}

int main(void) {
    const size_t stack_size = 2 * 1024 * 1024;
    void *first_stack = NULL;
    void *second_stack = NULL;
    if (posix_memalign(&first_stack, 16384, stack_size) ||
        posix_memalign(&second_stack, 16384, stack_size)) return 6;
    void *lower_stack = (uintptr_t)first_stack < (uintptr_t)second_stack ? first_stack : second_stack;
    void *higher_stack = (uintptr_t)first_stack < (uintptr_t)second_stack ? second_stack : first_stack;
    pthread_attr_t attributes;
    if (pthread_attr_init(&attributes)) return 7;
    if (pthread_attr_setstack(&attributes, higher_stack, stack_size)) return 8;
    pthread_t creator;
    DialEngine *engine = NULL;
    if (pthread_create(&creator, &attributes, create_on_new_thread, NULL)) return 3;
    if (pthread_join(creator, (void **)&engine)) return 4;
    if (!engine || DialError(engine)) return 2;
    for (int index = 0; index < 24; index++) {
        pthread_t thread;
        void *result = NULL;
        if (pthread_attr_setstack(&attributes, index % 2 ? higher_stack : lower_stack, stack_size)) return 8;
        if (pthread_create(&thread, &attributes, perform_on_new_thread, engine)) return 3;
        if (pthread_join(thread, &result)) return 4;
        if (result) { DialDestroy(engine); return 1; }
    }
    pthread_attr_destroy(&attributes);
    DialDestroy(engine);
    free(first_stack);
    free(second_stack);
    puts("PASS 24 sequential thread changes with pause/resume");
    return 0;
}
