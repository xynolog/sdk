#include "Rts.h"

static void count(void *running, StgTSO *thread) {
  if (thread->what_next != ThreadComplete && thread->what_next != ThreadKilled && thread->why_blocked == NotBlocked)
    ++*(int *)running;
}

/* How many threads run or are ready to, at one moment: none takes a turn
 * while they are counted. The caller is in a foreign call, so it is not one
 * of them. */
int xynolog_test_running_threads(void) {
  int running = 0;
  PauseToken *paused = rts_pause();
  rts_listThreads(count, &running);
  rts_resume(paused);
  return running;
}
