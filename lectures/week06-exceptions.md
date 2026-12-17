---
title: "Week 6 lecture: Exceptions"
---
{% raw %}
<!-- Generated from the lecture deck by Lectures/build/publish.py. Don't edit this page: change the deck's build script and install it again. -->

# Week 6 lecture: Exceptions

The slide text of the Week 6 lecture deck, Exceptions. try, catch, finally, try-with-resources, throw and throws. Lecture: stack traces, try and catch, the call stack, checked and unchecked exceptions, throw and throws, custom exceptions, finally and try-with-resources.

The lab that goes with it: [week06-exceptions](../week06-exceptions/).

## Agenda

- **What an exception is**: An object that stops the normal flow, and the five you'll meet most

- **try and catch**: Catch it here, or in any method that called this one

- **Checked or unchecked**: Which exceptions the compiler makes you deal with

- **Throwing your own**: throw, and exception classes of your own

- **Cleaning up**: finally, and try-with-resources

By the end you can read a stack trace, catch an exception and carry on, throw your own, and close a file safely.

## An exception is how Java says a line can't finish

- **A line runs**: int avg = total / count; gives a value, then the next line runs.

- **Until one can't**: With no marks, count is 0, and there's no answer to give.

- **An exception**: So Java stops that line and reports what went wrong.

- **try**: wraps the line that might fail.

```java
try {
    int avg = total / count;
} catch (ArithmeticException e) {
    System.out.println("No marks yet");
}
```

- **catch (ArithmeticException e)**: runs only if that exception is thrown.

- **Inside the catch**: what to do instead. Then the program carries on.

Read it as: try the division. If it throws an ArithmeticException, print No marks yet instead.

With no catch, the program stops and prints a stack trace, which says what went wrong and where. Reading one comes next.

## An exception is an object Java throws

```
Exception in thread "main" java.lang.ArithmeticException: / by zero
    at ie.atu.exceptions.Report.average(Report.java:19)
    at ie.atu.exceptions.Report.printReport(Report.java:11)
    at ie.atu.exceptions.Report.main(Report.java:6)
```

- **What went wrong**: The type is ArithmeticException, a class in java.lang. The message is / by zero.

- **Where it happened**: The top at line: method average, line 19 of Report.java. Start reading here.

- **How it got there**: Each line below called the one above it: printReport, then main.

An exception is an object. When a line can't finish, Java makes an exception object, holding the type, the message and the call stack, and throws it. That method stops at once, and so does each method that called it, unless one of them catches it.

That's why Report done, the line after printReport(marks) in main, never printed.

## Five exceptions you'll meet again and again

String s = null;  s.length();

the variable points at no object

int[] a = new int[3];  a[3] = 1;

an array of 3 ends at index 2

ArrayIndexOutOfBoundsException

int avg = total / 0;

whole-number division by zero

Integer.parseInt("abc")

the text isn't a whole number

new FileReader("nope.txt")

there's no file of that name

Four come from mistakes in your code; the fifth comes from outside it, and Java treats it differently. More in section 3.

## Which method threw it?

**Question:** Your program printed this. Which method threw the exception?

```
Checking out
tea (3)
Exception in thread "main" java.lang.NullPointerException: Cannot invoke "String.length()" because "item" is null
    at ie.atu.exceptions.Shop.label(Shop.java:19)
    at ie.atu.exceptions.Shop.checkout(Shop.java:13)
    at ie.atu.exceptions.Shop.main(Shop.java:7)
```

- A. main, line 7

- B. checkout, line 13

- C. label, line 19

- D. The line that printed tea (3)

**Answer:** C. The top at line is where it was thrown: label, line 19, where item is null. The lines below are its callers. tea (3) is the last thing that worked, not the thing that failed.

## catch runs only if the try block throws

run("20")

```java
static void run(String typed) {
    try {
        int age = Integer.parseInt(typed);
        System.out.println("Next year: " + (age + 1));
    } catch (NumberFormatException e) {
        System.out.println("Not a number: " + typed);
    }
    System.out.println("Done");
}
```

```
Next year: 21
Done
```

run("abc")

```
Not a number: abc
Done
```

- **try**: The code that might throw. If a line throws, the rest of the try block is skipped.

- **catch (Type e)**: Runs only for that type. e is the exception object, and e.getMessage() gives its message.

- **Either way**: The program carries on after the catch, so Done always prints.

In a catch, e.printStackTrace() prints the full trace, and the program still carries on.

## The call stack: one frame per method call

- **average**: runs total / marks.length

```java
public static void main(String[] args) {
    int[] marks = {};                 // no marks yet
    try {
        printReport(marks);
    } catch (ArithmeticException e) {
        System.out.println("No report: " + e.getMessage());
    }
}

static void printReport(int[] marks) {
    System.out.println("Average: " + average(marks));
}

static int average(int[] marks) {
    int total = 0;
    for (int mark : marks) {
        total = total + mark;
    }
    return total / marks.length;
}
```

- **printReport**: waits at average(marks)

- **main**: waits at printReport(marks)

main calls printReport, which calls average. Each call puts a frame on the stack: the method, its variables and the line it's waiting on. The newest is on top.

## average divides by zero, and Java throws

- **average**: can't divide by 0

```java
public static void main(String[] args) {
    int[] marks = {};                 // no marks yet
    try {
        printReport(marks);
    } catch (ArithmeticException e) {
        System.out.println("No report: " + e.getMessage());
    }
}

static void printReport(int[] marks) {
    System.out.println("Average: " + average(marks));
}

static int average(int[] marks) {
    int total = 0;
    for (int mark : marks) {
        total = total + mark;
    }
    return total / marks.length;
}
```

- **printReport**: waits at average(marks)

- **main**: waits at printReport(marks)

The division can't finish, so Java creates an ArithmeticException object and throws it. average stops at that line, and Java looks for a catch that matches, starting in average.

## No catch in average, so Java removes its frame

- **average**: frame removed

```java
public static void main(String[] args) {
    int[] marks = {};                 // no marks yet
    try {
        printReport(marks);
    } catch (ArithmeticException e) {
        System.out.println("No report: " + e.getMessage());
    }
}

static void printReport(int[] marks) {
    System.out.println("Average: " + average(marks));
}

static int average(int[] marks) {
    int total = 0;
    for (int mark : marks) {
        total = total + mark;
    }
    return total / marks.length;
}
```

- **printReport**: has no catch either

- **main**: waits at printReport(marks)

average has no catch, so Java removes its frame. The exception arrives in printReport, at the line that called average. printReport has no catch either.

## main has a catch, so the exception stops there

- **average**: frame removed

```java
public static void main(String[] args) {
    int[] marks = {};                 // no marks yet
    try {
        printReport(marks);
    } catch (ArithmeticException e) {
        System.out.println("No report: " + e.getMessage());
    }
}

static void printReport(int[] marks) {
    System.out.println("Average: " + average(marks));
}

static int average(int[] marks) {
    int total = 0;
    for (int mark : marks) {
        total = total + mark;
    }
    return total / marks.length;
}
```

- **printReport**: frame removed

- **main**: its catch matches, and runs

```
No report: / by zero
```

main called printReport inside a try, so its catch runs and the program carries on. With no catch anywhere, the JVM prints a stack trace and stops.

## Where does the exception stop?

**Question:** main calls a(), whose body is on the left. What does the program print?

```java
// the body of a()                            static void b() {
try {                                             int x = 5 / 0;
    b();                                          System.out.println("end of b");
} catch (ArithmeticException e) {             }
    System.out.println("caught in a");
}
```

- A. caught in a only

- B. end of b, then caught in a

- C. caught in a, then end of b

- D. A stack trace: b has no catch

**Answer:** A. b stops at 5 / 0 and has no catch, so its frame is removed and the exception goes back to a, where the catch matches. Java never goes back into b.

## Every exception is a Throwable

- **Error: the JVM is in trouble**: Out of memory, or a call stack with no room left. Your program can't repair that, so don't catch it.

- **Exception: something to plan for**: Bad input, a missing file, a lost connection. Your program can deal with these, so these are the ones you catch.

```java
static int forever(int n) {
    return forever(n + 1);
}
```

Throwable is the class at the top. Only a Throwable can be thrown or caught, and both branches extend it.

## Checked or unchecked depends on the branch

its subclasses, for example

- **NullPointerException**: ArithmeticException ArrayIndexOutOfBoundsException NumberFormatException

Checked (amber): the compiler makes you catch or declare them. Usually trouble from outside: files, the network.

Unchecked (teal): RuntimeException, Error and everything under them. Usually bugs, so fix the code.

Checked doesn't mean it happens earlier. Every exception happens while the program runs. Checked means the compiler checks that you've dealt with it.

## A checked exception must be caught or declared

- **javac says:**: error: unreported exception FileNotFoundException; must be caught or declared to be thrown

```java
void open(String path) {
    FileReader reader = new FileReader(path);
}
```

Declare it: let the caller deal with it

```java
void open(String path) {
    try {
        FileReader reader = new FileReader(path);
    } catch (FileNotFoundException e) {
        System.out.println("No such file: " + path);
    }
}
```

```java
void open(String path) throws FileNotFoundException {
    FileReader reader = new FileReader(path);
}
```

The caller now has the same choice: catch it, or declare it too.

throws passes the job to the caller. Even main can say throws IOException: then the JVM gets it, prints the trace and stops. Fine for practice code.

## One catch can cover a whole branch

```java
try {
    FileReader reader = new FileReader(path);
    System.out.println((char) reader.read());   // read() gives the next character
    reader.close();
} catch (FileNotFoundException e) {
    System.out.println("No such file: " + path);
} catch (IOException e) {
    System.out.println("Could not read " + path);
}
```

- **Child before parent**: FileNotFoundException is an IOException, so its catch goes first. Swap them, and javac says it has already been caught.

- **Several types, one catch**: Same handling for both? List them with a bar: catch (NumberFormatException | ArithmeticException e).

- **Spot the bug**: If read() throws, close() never runs, and the file stays open. Section 5 fixes that.

catch (Exception e) catches nearly everything, bugs included. Catch the types you can deal with.

## Which line won't compile?

**Question:** All four lines can fail while the program runs. Which one does the compiler reject?

```java
// in a method with no try/catch and no throws
int n = Integer.parseInt(text);            // line 1
int avg = total / count;                   // line 2
String s = names[5];                       // line 3
FileReader in = new FileReader(path);      // line 4
```

- A. Line 1: parseInt may throw

- B. Line 2: count may be 0

- C. Line 3: index 5 may be too big

- D. Line 4: the file may not exist

**Answer:** D. Only line 4. new FileReader throws FileNotFoundException, which is checked, so the compiler wants a catch or a throws. The other three throw unchecked exceptions.

## throw hands an exception object to the caller

- **throw new ...**: makes an exception object, with your message, and throws it.

```java
public void book(int seats) {
    if (seats < 1) {
        throw new IllegalArgumentException("seats < 1");
    }
    seatsLeft = seatsLeft - seats;
}
```

- **The method stops there**: seatsLeft never changes. Java looks for a catch in the callers, as in section 2.

```java
try {
    concert.book(0);
} catch (IllegalArgumentException e) {
    System.out.println("Can't book: " + e.getMessage());
}
```

- **No throws needed**: IllegalArgumentException is unchecked. It means: you called me wrong.

Throw when something has really gone wrong, never as a quick way out of a loop.

## Your own exception is a class that extends Exception

```java
public void book(int seats) throws SoldOutException {
    if (seats < 1) {
        throw new IllegalArgumentException("seats < 1");
    }
    if (seats > seatsLeft) {
        throw new SoldOutException(seatsLeft + " left");
    }
    seatsLeft = seatsLeft - seats;
}
```

```java
public class SoldOutException extends Exception {
    public SoldOutException(String message) {
        super(message);
    }
}
```

- **extends Exception: checked**: So book must say throws SoldOutException, and every caller must catch or declare it. super(message) keeps the message for getMessage().

```java
try {
    concert.book(3);
} catch (SoldOutException e) {
    System.out.println("Sorry: " + e.getMessage());
}
```

- **Pick the parent on purpose**: Something the caller should plan for, like sold out or not enough money: extend Exception. A mistake by the caller: extend RuntimeException.

## Which parent makes callers handle it?

**Question:** You want the compiler to make every caller of setMark deal with a BadMarkException. Which class should BadMarkException extend?

- A. RuntimeException

- B. Exception

- C. Error

- D. IllegalArgumentException

**Answer:** B. Exception makes it checked: setMark must declare throws BadMarkException, and every caller must catch or declare it. The other three are unchecked, and Error is for the JVM's own problems.

## finally always runs, so cleanup goes there

```java
FileReader reader = null;
try {
    reader = new FileReader("marks.txt");
    System.out.println((char) reader.read());
} catch (IOException e) {
    System.out.println("Could not read: " + e.getMessage());
} finally {
    if (reader != null) {
        try {
            reader.close();
        } catch (IOException e) {
            System.out.println("Could not close");
        }
    }
}
```

- **finally always runs**: after try, or after catch: every time.

- **So close things there**: A file stays open, and locked, until you close it.

- **But it's long**: a null check, and a second try, because close() can throw too.

## try-with-resources closes it for you

```java
try (FileReader reader = new FileReader("marks.txt")) {
    System.out.println((char) reader.read());
} catch (IOException e) {
    System.out.println("Could not read: " + e.getMessage());
}
```

- **Scanner is AutoCloseable too.**: try (Scanner scanner = new Scanner(System.in)) needs no catch, because nothing checked is thrown there.

15 lines down to 5: no null check, no second try.

- **Open it in the brackets**: after try. The variable only lives inside the block.

- **Java calls close() for you**: when the block ends, whether it finished or threw.

- **Any AutoCloseable works**: FileReader, BufferedReader, or a class of your own.

## Anything AutoCloseable can go in the brackets

```java
public class Resource implements AutoCloseable {
    private final String name;

    public Resource(String name) {
        this.name = name;
        System.out.println("open " + name);
    }

    @Override
    public void close() {
        System.out.println("close " + name);
    }
}
```

```java
try (Resource a = new Resource("marks.txt");
     Resource b = new Resource("report.txt")) {
    System.out.println("working");
    throw new RuntimeException("disk full");
} catch (RuntimeException e) {
    System.out.println("caught: " + e.getMessage());
}
```

```
open marks.txt
open report.txt
working
close report.txt
close marks.txt
caught: disk full
```

reverse order, before the catch

AutoCloseable is an interface with one method, close(). try-with-resources calls it for you. Two resources? Separate them with a semicolon.

## When does the resource close?

**Question:** Resource is the class from the last slide. After open A, what does this print?

```java
try (Resource r = new Resource("A")) {        // prints open A
    System.out.println("work");
    throw new RuntimeException("oops");
} catch (RuntimeException e) {
    System.out.println("caught");
}
```

- A. work, caught, close A

- B. work, caught

- C. work, close A, caught

- D. close A, work, caught

**Answer:** C. close() runs as the try block ends, before the catch, and even though the block threw. That's the whole point of try-with-resources.

## Summary

An exception is an object Java throws when a line can't finish. The stack trace says what went wrong, where, and how it got there.

try and catch: Java unwinds the call stack, frame by frame, until a catch matches. No catch anywhere, and the program stops.

Checked exceptions (Exception, but not RuntimeException) must be caught or declared with throws. Unchecked ones are usually bugs. Errors: don't catch.

throw hands an exception to the caller. Your own exception extends Exception (checked) or RuntimeException (unchecked).

try-with-resources closes anything AutoCloseable, even when an exception is thrown. finally runs every time.

Try it yourself: catch the exception from Integer.parseInt("abc") and print its message; write a checked exception of your own and throw it; then open a file with try-with-resources.

{% endraw %}
