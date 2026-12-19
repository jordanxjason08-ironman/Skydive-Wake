// Exploratory macOS cumulative CPU measurement, includes reaped child CPU.
#include <libproc.h>
#include <sys/resource.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <unistd.h>
#include <mach/mach_time.h>
static double now(void){struct timespec t;clock_gettime(CLOCK_MONOTONIC,&t);return t.tv_sec+t.tv_nsec/1e9;}
int main(int argc,char**argv){if(argc!=3)return 2;pid_t pid=atoi(argv[1]);int seconds=atoi(argv[2]);if(seconds<1||seconds>60)return 2;struct rusage_info_v2 a={0},b={0};if(proc_pid_rusage(pid,RUSAGE_INFO_V2,(rusage_info_t*)&a))return 3;double start=now();sleep(seconds);double elapsed=now()-start;if(proc_pid_rusage(pid,RUSAGE_INFO_V2,(rusage_info_t*)&b))return 3;mach_timebase_info_data_t tb;mach_timebase_info(&tb);double factor=(double)tb.numer/tb.denom;double parent=(b.ri_user_time+b.ri_system_time-a.ri_user_time-a.ri_system_time)*factor/1e9;double children=(b.ri_child_user_time+b.ri_child_system_time-a.ri_child_user_time-a.ri_child_system_time)*factor/1e9;printf("{\"pid\":%d,\"seconds\":%.3f,\"parent_cpu_percent\":%.3f,\"reaped_children_cpu_percent\":%.3f,\"total_cpu_percent\":%.3f,\"memory_footprint_mib\":%.2f}\n",pid,elapsed,parent/elapsed*100,children/elapsed*100,(parent+children)/elapsed*100,b.ri_phys_footprint/1048576.);return 0;}
