#include "utility.h"
#include <cuda_runtime.h>
#include <stdio.h>
#include <sys/time.h>

#define THREADS_PER_BLOCK 256

__device__ int isPrime(unsigned long int value)
{
  if (value < 2)
  {
    return 0;
  }
  if (value == 2 || value == 3)
  {
    return 1;
  }
  if ((value % 2) == 0 || (value % 3) == 0)
  {
    return 0;
  }

  for (unsigned long int divisor = 5; divisor <= value / divisor; divisor += 6)
  {
    if ((value % divisor) == 0 || (value % (divisor + 2)) == 0)
    {
      return 0;
    }
  }

  return 1;
}

__global__ void countTwinPrimesKernel(unsigned long int limit,
                                      unsigned long long *result)
{
  unsigned long int value = blockIdx.x * blockDim.x + threadIdx.x + 1;

  if (value + 2 <= limit && isPrime(value) && isPrime(value + 2))
  {
    atomicAdd(result, 1);
  }
}

int main(int argc, char **argv)
{
  Args ins__args;
  parseArgs(&ins__args, &argc, argv);

  long inputArgument = ins__args.arg;
  unsigned long int limit = (unsigned long int)inputArgument;
  int blocks = (int)((limit + THREADS_PER_BLOCK - 1) / THREADS_PER_BLOCK);

  unsigned long long *deviceResult = NULL;
  unsigned long long twinPrimeCount = 0;

  struct timeval ins__tstart, ins__tstop;
  gettimeofday(&ins__tstart, NULL);

  cudaMalloc((void **)&deviceResult, sizeof(unsigned long long));
  cudaMemset(deviceResult, 0, sizeof(unsigned long long));

  countTwinPrimesKernel<<<blocks, THREADS_PER_BLOCK>>>(limit, deviceResult);
  cudaMemcpy(&twinPrimeCount, deviceResult, sizeof(unsigned long long),
             cudaMemcpyDeviceToHost);

  gettimeofday(&ins__tstop, NULL);

  printf("Twin prime pairs: %llu\n", twinPrimeCount);
  ins__printtime(&ins__tstart, &ins__tstop, ins__args.marker);

  cudaFree(deviceResult);

  return 0;
}
