#include "utility.h"
#include <cuda_runtime.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/time.h>
#include "numgen.c"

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

__device__ int isTwinPrime(unsigned long int value)
{
  if (!isPrime(value))
  {
    return 0;
  }

  if (value > 2 && isPrime(value - 2))
  {
    return 1;
  }

  if (isPrime(value + 2))
  {
    return 1;
  }

  return 0;
}

__global__ void countTwinPrimesKernel(const unsigned long int *numbers,
                                      unsigned long long count,
                                      unsigned long long *result)
{
  unsigned long long index = blockIdx.x * blockDim.x + threadIdx.x;

  if (index < count && isTwinPrime(numbers[index]))
  {
    atomicAdd(result, 1);
  }
}

int main(int argc, char **argv)
{
  Args ins__args;
  parseArgs(&ins__args, &argc, argv);

  long inputArgument = ins__args.arg;
  unsigned long long count = (unsigned long long)inputArgument;
  unsigned long int *numbers = (unsigned long int *)malloc((size_t)count * sizeof(unsigned long int));

  numgen((unsigned int)count, numbers);

  int blocks = (int)((count + THREADS_PER_BLOCK - 1) / THREADS_PER_BLOCK);

  unsigned long int *deviceNumbers = NULL;
  unsigned long long *deviceResult = NULL;
  unsigned long long twinPrimeCount = 0;

  struct timeval ins__tstart, ins__tstop;
  gettimeofday(&ins__tstart, NULL);

  cudaMalloc((void **)&deviceNumbers, (size_t)count * sizeof(unsigned long int));
  cudaMalloc((void **)&deviceResult, sizeof(unsigned long long));
  cudaMemcpy(deviceNumbers, numbers, (size_t)count * sizeof(unsigned long int),
             cudaMemcpyHostToDevice);
  cudaMemset(deviceResult, 0, sizeof(unsigned long long));

  countTwinPrimesKernel<<<blocks, THREADS_PER_BLOCK>>>(deviceNumbers, count, deviceResult);
  cudaMemcpy(&twinPrimeCount, deviceResult, sizeof(unsigned long long),
             cudaMemcpyDeviceToHost);

  gettimeofday(&ins__tstop, NULL);

  printf("Twin prime numbers: %llu\n", twinPrimeCount);
  ins__printtime(&ins__tstart, &ins__tstop, ins__args.marker);

  cudaFree(deviceResult);
  cudaFree(deviceNumbers);
  free(numbers);

  return EXIT_SUCCESS;
}
