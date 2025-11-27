#include "types.h"
#include "riscv.h"
#include "defs.h"
#include "param.h"
#include "memlayout.h"
#include "spinlock.h"
#include "proc.h"
#include "pstat.h"

extern struct proc proc[NPROC];

int pstat(int index_pid) {
    for (int i = 0; i < NPROC; i++) {
        if (proc[i].pid == index_pid) {
            printf("Prioridad: %d, Veces elegido: %d, Ultima vez ejecutado:%d \n", proc[i].procpriority, proc[i].procchosen,proc[i].time);
        }
    }
    return 0;
}