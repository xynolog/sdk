#include "Rts.h"

#include <stdatomic.h>
#include <string.h>

static atomic_int counting;

void xynolog_test_count_begins(void) { ++counting; }

void xynolog_test_count_ends(void) { --counting; }

static int labelled(StgTSO *thread, const char *label) {
  size_t length = strlen(label);
  return thread->label && thread->label->bytes >= length && memcmp(thread->label->payload, label, length) == 0;
}

/* GHC's own two wait in the system for as long as the program lives. */
static int is_the_runtimes(StgTSO *thread) {
  return labelled(thread, "IOManager on cap ") || labelled(thread, "TimerManager");
}

static int in_a_system_call(StgTSO *thread) {
  return thread->why_blocked == BlockedOnCCall || thread->why_blocked == BlockedOnCCall_Interruptible;
}

static void count(void *running, StgTSO *thread) {
  if (thread->what_next == ThreadComplete || thread->what_next == ThreadKilled)
    return;
  if (thread->why_blocked == NotBlocked || (in_a_system_call(thread) && !is_the_runtimes(thread)))
    ++*(int *)running;
}

/* How many threads run, are ready to, or are in a system call, which they come
 * back from by themselves. They are counted at one moment: none takes a turn
 * meanwhile. Those that count, between the two calls above, are left out. */
int xynolog_test_running_threads(void) {
  int running = 0;
  PauseToken *paused = rts_pause();
  rts_listThreads(count, &running);
  running -= counting;
  rts_resume(paused);
  return running;
}
