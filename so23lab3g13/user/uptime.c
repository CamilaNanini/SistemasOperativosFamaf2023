#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"
#include "kernel/fs.h"
#include "kernel/fcntl.h"
#include "kernel/syscall.h"
#include "kernel/param.h"
#include "kernel/memlayout.h"
#include "kernel/riscv.h"

int
main(int argc, char *argv[])
{
    int ticks_buscados;
    ticks_buscados=uptime();
    fprintf(1, "Será el valor que queríamos? %d\n", ticks_buscados);

    //Ver que la descripción de la syscall de uptime es:
    // return how many clock tick interrupts have occurred
    // since start.
    //Dato: Luego de que booteo y que tire un uptime dio 26

  exit(0);
}