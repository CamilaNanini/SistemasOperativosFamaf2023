#include "types.h"
#include "riscv.h"
#include "defs.h"
#include "param.h"
#include "memlayout.h"
#include "spinlock.h"
#include "proc.h"
#include "pstat.h"

uint64
sys_pstat()
{
    int pid_in_pstat;
    argint(0, &pid_in_pstat);
    if(pid_in_pstat<0 || pid_in_pstat>NPROC){
        panic("pid out of range");
    }
    return pstat(pid_in_pstat);
}
