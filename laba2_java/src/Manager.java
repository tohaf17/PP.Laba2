import java.util.Random;
import java.util.Scanner;

public class Manager {
    private static final int COUNT = 1_000_000_000;
    private int[] array;

    private int globalMin;
    private int globalMinIndex;
    private int threadCount;

    private final Object lockerForMin = new Object();
    private final Object lockerForCount = new Object();

    public void InitData(){
        Scanner scanner = new Scanner(System.in);
        System.out.print("Enter a negative number to find (like -777): ");
        String input = scanner.nextLine();
        int negativeNumber = Integer.parseInt(input);

        initArr(negativeNumber);

        int[] threadCounts = { 1, 2, 4, 6, 8, 10,12 };

        System.out.println("-".repeat(50));
        for (int threadCount : threadCounts) {
            runParallelSearch(threadCount);
        }

        System.out.println("The work has been finished.");
    }

    private void initArr(int negativeValue) {
        System.out.println("\nWait for the array to fill...");
        array = new int[COUNT];
        Random rand = new Random();

        for (int i = 0; i < COUNT; i++) {
            array[i] = rand.nextInt(100)+1;
        }

        int randomIndex = rand.nextInt(COUNT);
        array[randomIndex] = negativeValue;
        System.out.println("The array was generated. The index of the negative number is " + randomIndex);
    }


    private void runParallelSearch(int threadNum) {
        globalMin = Integer.MAX_VALUE;
        globalMinIndex = -1;
        threadCount = 0;

        Thread[] threads = new Thread[threadNum];
        int subArrayCount = COUNT / threadNum;

        System.out.println("\nLaunching search with " + threadNum + " threads");

        long startTime = System.currentTimeMillis();

        for (int i = 0; i < threadNum; i++) {
            final int start = i * subArrayCount;
            final int finish = (i == threadNum - 1) ? COUNT : start + subArrayCount;
            threads[i] = new Thread(() -> starterThread(start, finish));
            threads[i].start();
        }

        synchronized (lockerForCount) {
            while (threadCount < threadNum) {
                try {
                    lockerForCount.wait();
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                }
            }
        }

        long elapsedMillis = System.currentTimeMillis() - startTime;

        System.out.println("Minimum element: " + globalMin);
        System.out.println("Index of minimum element: " + globalMinIndex);
        System.out.println("Executing time: " + (elapsedMillis / 1000) + " с, " + (elapsedMillis % 1000) + " мс");
    }

    private void starterThread(int startIndex, int finishIndex) {
        int localMin = Integer.MAX_VALUE;
        int localMinIndex = -1;

        for (int i = startIndex; i < finishIndex; i++) {
            if (array[i] < localMin) {
                localMin = array[i];
                localMinIndex = i;
            }
        }

        synchronized (lockerForMin) {
            if (localMin < globalMin) {
                globalMin = localMin;
                globalMinIndex = localMinIndex;
            }
        }

        incrementThreadCount();
    }

    private void incrementThreadCount() {
        synchronized (lockerForCount) {
            threadCount++;
            lockerForCount.notify();
        }
    }
}
