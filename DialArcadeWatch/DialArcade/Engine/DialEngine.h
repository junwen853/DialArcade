#ifndef DIAL_ENGINE_H
#define DIAL_ENGINE_H

typedef struct DialEngine DialEngine;

DialEngine *DialCreate(const char *source);
const char *DialPerform(DialEngine *engine, const char *request);
const char *DialError(DialEngine *engine);
void DialDestroy(DialEngine *engine);

#endif
