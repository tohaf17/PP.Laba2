using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Text;

namespace laba2_cs
{
    public class Manager
    {
        private static readonly int count = 1_000_000_000;
        private int[] array;

        private int globalMin;
        private int globalMinIndex;
        private int threadCount;

        private readonly object lockerForMin = new object();
        private readonly object lockerForCount = new object();

        public void InputNegativeNumber()
        {
            Console.Write("Enter a negative number to find (like -777): ");
            int negativeNumber;
            while (!int.TryParse(Console.ReadLine(), out negativeNumber) || negativeNumber >= 0)
            {
                Console.Write("Please enter the valid negative number: ");
            }
            InitArray(negativeNumber);
            InitializeArrayThreads();

        }
        private void InitArray(int negativeValue)
        {
            Console.WriteLine("\nWait for the array to fill");
            array = new int[count];
            Random rand = new Random();

            for (int i = 0; i < count; i++)
            {
                array[i] = rand.Next(1, 100);
            }

            int randomIndex = rand.Next(0, count);
            array[randomIndex] = negativeValue;

            Console.WriteLine($"The array was generated. The index of the negative number is {randomIndex}");
        }
        private void InitializeArrayThreads()
        {
            int[] threadCounts = { 1,2, 4, 6, 8, 10,12 };

            Console.WriteLine(new string('-', 50));

            foreach (int threadCount in threadCounts)
            {
                RunParallelSearch(threadCount);
            }

            Console.WriteLine("The work has been finished. Press any key...");
            Console.ReadKey();
        }

        private void RunParallelSearch(int threadNum)
        {
            globalMin = int.MaxValue;
            globalMinIndex = -1;
            threadCount = 0;

            Thread[] threads = new Thread[threadNum];
            int subArrayCount = count / threadNum;

            Console.WriteLine($"\nLaunching search with {threadNum} threads");
            Stopwatch stopWatch = Stopwatch.StartNew();

            for (int i = 0; i < threadNum; i++)
            {
                int start = i * subArrayCount;
                int finish = (i == threadNum - 1) ? count : start + subArrayCount;

                threads[i] = new Thread(StarterThread);
                threads[i].Start(new Bound(start, finish));
            }

            lock (lockerForCount)
            {
                while (threadCount < threadNum)
                {
                    Monitor.Wait(lockerForCount);
                }
            }

            stopWatch.Stop();

            Console.WriteLine($"Minimum element: {globalMin}");
            Console.WriteLine($"Index of minimum element: {globalMinIndex}");
            Console.WriteLine($"Executing time: {(stopWatch.ElapsedMilliseconds) / 1000} с, {(stopWatch.ElapsedMilliseconds) % 1000} мс");
        }

        private void StarterThread(object param)
        {
            if (param is Bound bound)
            {
                int localMin = int.MaxValue;
                int localMinIndex = -1;

                for (int i = bound.StartIndex; i < bound.FinishIndex; i++)
                {
                    if (array[i] < localMin)
                    {
                        localMin = array[i];
                        localMinIndex = i;
                    }
                }

                lock (lockerForMin)
                {
                    if (localMin < globalMin)
                    {
                        globalMin = localMin;
                        globalMinIndex = localMinIndex;
                    }
                }

                IncrementThreadCount();
            }
        }

        private void IncrementThreadCount()
        {
            lock (lockerForCount)
            {
                threadCount++;
                Monitor.Pulse(lockerForCount);
            }
        }
    }
}
