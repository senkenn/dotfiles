#include <spawn.h>
#include <stddef.h>
#include <sys/wait.h>

extern char **environ;

// macOS holds this process, not the update it starts, responsible for the update's App Management
// access, so the update runs as a child instead of replacing this process.
int main(void) {
  char *argv[] = {"/run/current-system/sw/bin/dotfiles-update", NULL};
  pid_t pid;
  int status;
  if (posix_spawn(&pid, argv[0], NULL, NULL, argv, environ) != 0) return 1;
  if (waitpid(pid, &status, 0) < 0) return 1;
  return WIFEXITED(status) ? WEXITSTATUS(status) : 1;
}
