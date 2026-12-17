---
title: "Week 8 lecture: Stream API"
---
{% raw %}
<!-- Generated from the lecture deck by Lectures/build/publish.py. Don't edit this page: change the deck's build script and install it again. -->

# Week 8 lecture: Stream API

The slide text of the Week 8 lecture deck, Stream API. filter, map, sort and collect: data through a pipeline. Lecture: Streams vs I/O streams, filter, map and collect, laziness, method references, Comparators, reduce and Collectors, Files.lines, pitfalls.

The lab that goes with it: [week08-streams](../week08-streams/).

## Agenda

- **From loop to pipeline**: Why streams, and one pipeline step by step

- **Operations and laziness**: The operations that matter, and when they run

- **Method references**: The :: shorthand for a lambda that calls one method

- **Sorting and summing**: Comparators, reduce and average, joining and grouping

- **Files and pitfalls**: Files.lines(), and three mistakes to avoid

By the end you can turn a loop into a stream pipeline, sort objects with a Comparator, and read a file as a stream.

## A stream passes a list's items through steps

- **A list**: marks holds five numbers, [72, 35, 81, 28, 72], and keeps them in order.

- **A loop**: visits the items one by one. You write each step yourself: the if, the counter.

- **A stream**: passes the items through steps you name, such as filter, and gives back a result.

marks.stream().filter(m -> m >= 40).count()

Read it as: take the marks, keep the ones of 40 or more, and count them. It gives 3.

Not a file stream. The streams in java.io move bytes between a file and your program. A Stream works on data that's already in your program, such as a List.

## A loop says how; a stream says what you want

```java
List<String> passed = new ArrayList<>();
for (Student s : students) {
    if (s.getMark() >= 40) {
        passed.add(s.getName());
    }
}
```

```java
List<String> passed = students.stream()
        .filter(s -> s.getMark() >= 40)
        .map(s -> s.getName())
        .collect(Collectors.toList());
```

- **filter**: keeps the students who passed: the loop's if

- **map**: turns each Student into a name: the loop's s.getName()

- **collect**: gathers the names in a List: the loop's new ArrayList and add()

Both give [Eoin, Aoife, Ciara]. The loop mixes three jobs in one block; the stream gives each job its own line, and leaves students as it was.

students is a List of Student objects, each with a name and a mark: getName() and getMark().

## One pipeline, step by step: the source

```java
List<String> passed = students.stream()
        .filter(s -> s.getMark() >= 40)
        .map(s -> s.getName())
        .collect(Collectors.toList());
```

The source. Every collection has stream(). A stream stores nothing of its own: it hands the list's items on, one by one, and the list never changes.

## One pipeline: filter keeps what passes the test

```java
List<String> passed = students.stream()
        .filter(s -> s.getMark() >= 40)
        .map(s -> s.getName())
        .collect(Collectors.toList());
```

filter keeps the items whose test is true. The lambda is a Predicate: a Student in, a boolean out. Brian and Dara fail, so they drop out. (Drawn one stage at a time to keep it clear. Slide 11 shows what Java really does.)

## One pipeline: map turns each item into another

```java
List<String> passed = students.stream()
        .filter(s -> s.getMark() >= 40)
        .map(s -> s.getName())
        .collect(Collectors.toList());
```

map replaces each item with something new. The lambda is a Function: a Student in, its name out. The Stream of Students is now a Stream of Strings.

## One pipeline: collect gathers the result

```java
List<String> passed = students.stream()
        .filter(s -> s.getMark() >= 40)
        .map(s -> s.getName())
        .collect(Collectors.toList());
```

collect gathers what's left into a new List: [Eoin, Aoife, Ciara]. It's the terminal operation: it runs the pipeline and ends the stream. Since Java 16, .toList() does the same in fewer words.

## What ends up in result?

**Question:** What is in result after this runs?

```java
List<Integer> result = Arrays.asList("kiwi", "fig", "banana", "plum").stream()
        .filter(w -> w.length() > 3)
        .map(w -> w.length())
        .toList();
```

- A. [kiwi, banana, plum]

- B. [4, 6, 4]

- C. [3]

- D. [4, 3, 6, 4]

**Answer:** B. filter keeps the words longer than 3 (kiwi, banana, plum), then map replaces each with its length. fig fails the test, so it never reaches map.

## Intermediate operations chain, terminal ones end

Every example starts from Stream.of(5, 3, 8, 3, 1). Stream.of makes a stream from the values you list.

returns a Stream, so you keep chaining

runs the pipeline and ends the stream

```
filter(n -> n > 2)
```

```
toList()
```

```
map(n -> n * 10)
```

```
count()
```

```
sorted()
```

```
forEach(n -> System.out.println(n))
```

```
distinct()
```

reduce, sum, average and more: section 4

```
limit(2)
```

A pipeline: one source, any number of intermediate operations, then exactly one terminal operation.

toList() (Java 16+) is short for collect(Collectors.toList()), but the list it gives you can't be changed.

## Nothing runs until the terminal operation

```java
Stream<String> names = students.stream()
        .filter(s -> {
            System.out.println("filter " + s.getName());
            return s.getMark() >= 40;
        })
        .map(s -> {
            System.out.println("map    " + s.getName());
            return s.getName();
        });
System.out.println("Nothing printed yet");
```

```
Nothing printed yet
```

before toList()

```
filter Eoin
map    Eoin
filter Brian
filter Aoife
map    Aoife
filter Dara
filter Ciara
map    Ciara
```

List<String> passed = names.toList();

Lazy: filter and map only describe the work. The terminal operation runs it, one item at a time: each student goes all the way through before the next starts, and Brian never reaches map.

Because items go through one at a time, limit(5) can stop a stream after five items, even one that would never end (slide 23).

## What does a pipeline with no end print?

**Question:** What does this print?

```java
Stream.of("Eoin", "Brian", "Aoife")
      .filter(n -> {
          System.out.println("checking " + n);
          return n.length() > 4;
      })
      .sorted();
System.out.println("done");
```

- A. checking three times, then done

- B. checking twice, then done

- C. done, then checking three times

- D. done and nothing else

**Answer:** D. No terminal operation, so nothing runs. filter and sorted only describe the work. Add .toList() and you'd see checking three times, then done.

## Some lambdas just call one method

Each lambda only hands its item to one method. Java lets you name that method instead, with ::.

## A method reference names that method with ::

:: names a method without calling it; the stream calls it for each item: .map(Student::getName), .forEach(System.out::println). A lambda that does more, such as s -> s.getMark() >= 40, stays a lambda.

A List has forEach of its own, without stream(): names.forEach(System.out::println) prints every name.

## Which lambda has to stay a lambda?

**Question:** Three of these can become method references. Which one can't?

- A. s -> s.trim()

- B. n -> Math.sqrt(n)

- C. s -> s.getMark() >= 40

- D. x -> System.out.println(x)

**Answer:** C. It does more than call one method: it compares the result with 40. The others become String::trim, Math::sqrt and System.out::println.

## To sort objects, sorted() needs a Comparator

```java
List<Student> ranked = students.stream()
        .sorted((a, b) -> a.getMark() - b.getMark())
        .toList();
```

sorted() on its own throws a ClassCastException here: numbers and Strings have a natural order, but a Student doesn't. So pass it a Comparator: this lambda compares two students by mark, so the lowest mark comes first.

Comparator.comparing(Student::getMark) builds that Comparator for you: next slide. The compare() rule: compare(a, b) is negative when a goes first, 0 for a tie, positive when b goes first.

## comparing() sorts by mark; reversed() flips it

```java
List<Student> ranked = students.stream()
        .sorted(Comparator.comparing(Student::getMark)
                          .reversed())
        .toList();
```

comparing(Student::getMark) sorts by mark, lowest first; reversed() turns that round, highest first. Eoin and Ciara tie on 72, so sorted() leaves them in list order.

comparingInt and comparingDouble work the same way. For a double such as a rating, comparingDouble(...).reversed() puts the highest first.

## thenComparing() decides the ties

```java
List<Student> ranked = students.stream()
        .sorted(Comparator.comparing(Student::getMark)
                          .reversed()
                          .thenComparing(Student::getName))
        .toList();
```

thenComparing(Student::getName) is only asked when the marks are equal, so Ciara now comes before Eoin. Put reversed() before it: at the end, it would flip the names too.

Use method references here: comparing(s -> s.getMark()).reversed() doesn't compile, because Java can't tell that s is a Student.

## reduce, sum, average and max give one value

mapToInt, then sum()

```
Stream.of(3, 5, 2)
    .reduce(0, (a, b) -> a + b)
```

```
students.stream()
    .mapToInt(Student::getMark).sum()
```

Starts at 0, then adds one item at a time: 3, 8, 10.

An IntStream holds plain ints, and has sum() built in.

average()

max(...) and min(...)

```
students.stream()
    .mapToInt(Student::getMark).average()
```

```
students.stream()
    .max(Comparator.comparing(Student::getMark))
```

An empty stream has no average, so this is an Optional.

Both take a Comparator. min(...) gives Optional[Dara 28].

average(), min() and max() may have no answer, so they return an Optional: a box that may be empty. orElse(x) opens it, and gives x if it's empty: average().orElse(0) is 57.6.

mapToDouble works the same way for doubles: mapToDouble(...).average().orElse(0) averages prices or ratings.

## Collectors can join and group; flatMap flattens

```java
String names = students.stream()
        .map(Student::getName).sorted()
        .collect(Collectors.joining(", "));
// Aoife, Brian, Ciara, Dara, Eoin
```

joining(", ") glues a stream of Strings into one String, with ", " between them.

```java
Map<Integer, Long> perMark = students.stream()
        .collect(Collectors.groupingBy(Student::getMark,
                 Collectors.counting()));
// {81=1, 35=1, 72=2, 28=1}
```

A Map<Integer, Long>: how many students got each mark. A HashMap has no order; TreeMap::new, passed second, sorts the keys.

```java
List<String> words = Stream.of("to be", "or not to be")
        .flatMap(line -> Arrays.stream(line.split(" ")))
        .toList();
// [to, be, or, not, to, be]
```

map gives one item for each item; flatMap gives several, joined into one stream. split(" ") cuts a line into an array; Arrays.stream streams it.

To print a Map, give forEach a lambda with two parameters, the key and the value: perMark.forEach((mark, n) -> System.out.println(mark + ": " + n));

## In what order do they print?

**Question:** In what order are the three names printed?

```java
List<Student> list = Arrays.asList(new Student("Sean", 64),
        new Student("Maeve", 90), new Student("Liam", 64));
list.stream()
    .sorted(Comparator.comparing(Student::getMark).reversed()
                      .thenComparing(Student::getName))
    .forEach(s -> System.out.print(s.getName() + " "));
```

- A. Maeve, Liam, Sean

- B. Maeve, Sean, Liam

- C. Liam, Sean, Maeve

- D. Liam, Maeve, Sean

**Answer:** A. reversed() puts the highest mark first; thenComparing only breaks the tie between Liam and Sean, A to Z. A later comparator never overrides an earlier one.

## Files.lines() reads a file as a stream of lines

```
Java was released in 1995.
Python is popular too.
Streams arrived in Java 8.
Kotlin also runs on the JVM.
```

```java
Path path = Paths.get("resources", "input.txt");
try (Stream<String> lines = Files.lines(path)) {
    lines.filter(line -> line.contains("Java"))
         .map(String::toUpperCase)
         .forEach(System.out::println);
} catch (IOException e) {
    System.err.println("Error: " + e.getMessage());
}
```

```
JAVA WAS RELEASED IN 1995.
STREAMS ARRIVED IN JAVA 8.
```

- **Files.lines(path)**: a Stream of Strings, one per line, read as it goes. Paths.get is Path.of's older spelling.

- **try ( ... )**: the stream holds the file open; try-with-resources closes it.

- **IOException**: a missing file throws one, and it's checked, so you must catch it.

Files.readString(path) gives the whole file as one String instead. A String has lines() too: text.lines() streams its lines.

## Three mistakes to avoid with streams

An endless stream needs a limit

A lambda can't change a local variable

```java
Stream<String> s =
        names.stream();
s.count();
s.count();   // throws
```

```java
Stream.iterate(1, n -> n * 2)
      .limit(5)
      .toList();
```

```java
int count = 0;
names.forEach(n -> count++);
```

The second count() throws IllegalStateException: stream has already been operated upon or closed. Call names.stream() again.

iterate makes 1, 2, 4, 8, ... for ever. limit(5) stops it after five: [1, 2, 4, 8, 16].

Compile error: local variables referenced from a lambda expression must be final or effectively final, that is, never changed after they're set. Use count().

When is a loop better? When you change the list as you go, need the index, or stop on a tricky condition. A stream reads its source; it never changes it.

parallelStream() shares the work across CPU cores. It only pays off for big jobs, and makes small ones slower.

## Can you use a stream twice?

**Question:** What happens when this runs?

```java
Stream<String> words = Stream.of("to", "be", "or");
System.out.println(words.count());
System.out.println(words.count());
```

- A. 3, then 3

- B. 3, then 0

- C. 3, then an IllegalStateException

- D. A compile error on the second count()

**Answer:** C. A stream works once. The first count() ends it, so the second throws IllegalStateException: stream has already been operated upon or closed. Make a new stream for each pipeline.

## Summary

A Stream carries items from a source through steps to a result. It stores nothing, never changes its source, and isn't an I/O stream.

Intermediate operations (filter, map, sorted, distinct, limit) return a stream and are lazy; one terminal operation (toList, collect, count, forEach) runs it.

A method reference names the one method a lambda would call: Student::getName, Math::abs, System.out::println, ArrayList::new.

Comparator.comparing(...).reversed().thenComparing(...) sorts objects; reduce, sum, average, max and the Collectors sum a stream up.

Files.lines(path) streams a file's lines, inside try-with-resources. A stream works once: make a new one for each pipeline.

Try it yourself: turn the passed-students loop into a stream; rank the students by mark, then by name; and print the lines of a text file that contain "Java".

{% endraw %}
