---
title: "Weeks 3 and 4 lecture: Collections"
---
{% raw %}
<!-- Generated from the lecture deck by Lectures/build/publish.py. Don't edit this page: change the deck's build script and install it again. -->

# Weeks 3 and 4 lecture: Collections

The slide text of the Weeks 3 and 4 lecture deck, Collections. Lists, generics, iterators, ArrayList and LinkedList. Lecture: the Collections Framework, arrays and lists, generics, List methods, iterators, ArrayList vs LinkedList, and lists of your own objects.

The lab that goes with it: [week04-collections](../week04-collections/).

## Agenda

- **Why collections**: An array is fixed; a collection grows. Meet the family

- **Lists and generics**: List<String>, autoboxing, and the methods you'll use most

- **Iterating safely**: Walk a list with an iterator, and remove as you go

- **ArrayList vs LinkedList**: Same methods, different insides

- **Lists of your own objects**: Store, find, remove and sort Students

By the end you can keep your own objects in a List, remove from it safely in a loop, sort it, and pick ArrayList or LinkedList.

## A collection is one object that holds many

- **A variable**: holds one value. String name has room for one name, and only one.

- **An array**: holds many, but how many is fixed. new String[30] is full at 30 names.

- **A collection**: holds many, and grows as you add. Name 31 just joins the end.

List<String> names = new ArrayList<>();

Read it as: names is a new, empty list that holds Strings.

A collection does the bookkeeping for you: a List grows as you add, closes the gap when you remove, and can sort itself.

## An array's size is fixed the moment you create it

names.length is 4, for good

Both hold four names. Where can Eve go?

<String> means the list holds Strings, and size() counts them. Section 2 covers both.

## An ArrayList grows when you add to it

names[4] = "Eve";

names.add("Eve");

```
ArrayIndexOutOfBoundsException:
Index 4 out of bounds for length 4
```

- **Size**: Array: fixed when it's made ArrayList: grows and shrinks

- **What it holds**: Array: primitives or objects ArrayList: objects only

- **How many**: Array: names.length ArrayList: names.size()

- **Methods**: Array: you write your own ArrayList: add, remove, contains, sort...

Inside, an ArrayList keeps an ordinary array. When that fills up, it copies everything into a bigger one, so you never have to.

## ArrayList belongs to a family: the Collections Framework

anything a for-each loop can walk

add, remove, size, contains, iterator

also in java.util, but not a Collection

- **List<E>**: keeps order, allows duplicates

- **Set<E>**: no duplicates

- **Queue<E>**: first in, first out

- **Map<K, V>**: pairs each key with a value

such as each word → how many times it appears

interface: what it can do

grey: in the family, not in this lecture

It all lives in java.util. Import each one you use, such as import java.util.ArrayList;

## Which one fits the sign-up list?

**Question:** Students sign up one at a time. You must keep sign-up order, allow two with the same name, and you don't know how many will come. Which fits?

- A. String[]

- B. Set<String>

- C. List<String>

- D. Map<String, String>

**Answer:** C. A List keeps order, allows duplicates and grows. An array can't grow, a Set won't keep two equal names, and in a Map a repeated key replaces the old value.

## The type in < > says what a list may hold

```java
List<String> names = new ArrayList<>();
```

- **List**: the interface: what you can do with it

- **<String>**: what it holds: Strings only

- **ArrayList**: the class: how it's stored

- **<>**: the diamond: Java fills in String

Mistakes are caught when you compile

Only objects go in, so Java boxes your ints

```java
names.add(42);                 // compile error
String first = names.get(0);   // no cast needed
```

```java
List<int> nums;          // compile error
List<Integer> marks = new ArrayList<>();
marks.add(72);           // boxed: int → Integer
int m = marks.get(0);    // unboxed: back to int
```

javac: incompatible types: int cannot be converted to String

Also double → Double, char → Character, boolean → Boolean

Put List on the left. Then switching to a LinkedList is one word: new LinkedList<>().

## A List keeps your order and counts from 0

the comments show names after each line

```java
List<String> names = new ArrayList<>();
names.add("Alice");                          // [Alice]
names.add("Bob");                            // [Alice, Bob]
names.add("Charlie");                        // [Alice, Bob, Charlie]
names.add(1, "Dara");                        // [Alice, Dara, Bob, Charlie]
names.set(0, "Aoife");                       // [Aoife, Dara, Bob, Charlie]
names.remove("Bob");                         // [Aoife, Dara, Charlie]
names.remove(0);                             // [Dara, Charlie]
System.out.println(names.get(1));            // Charlie
System.out.println(names.size());            // 2
System.out.println(names.contains("Bob"));   // false
```

- **add, get, set**: Indexes start at 0, as in an array. add(1, x) slides the rest along.

- **remove(i) or remove(x)**: An int removes that position; an object removes the first equal one.

- **size()**: How many it holds now. An array has length; a list has size().

Out of range: names.get(5) here throws IndexOutOfBoundsException: Index 5 out of bounds for length 2.

## Arrays.asList() wraps an array in a fixed-size list

```java
String[] fruits = {"apple", "banana", "cherry"};
List<String> fixed = Arrays.asList(fruits);
fixed.add("date");    // throws an exception
```

```java
List<String> list = new ArrayList<>(fixed);
list.add("date");
System.out.println(list);
```

UnsupportedOperationException

[apple, banana, cherry, date]

- **Arrays.asList(...) and List.of(...)**: Both give lists you can read but not grow or shrink: a quick way to write down a short list.

- **new ArrayList<>(...)**: Copies any collection into a new list that can grow and shrink.

To add to it, copy it first: new ArrayList<>(Arrays.asList(...)) gives a list that grows. Without the copy, add() throws.

## What does this print?

**Question:** The list holds Integers. What does this code print?

```java
List<Integer> nums = new ArrayList<>(Arrays.asList(1, 2, 3));
nums.remove(1);
System.out.println(nums);
```

- A. [2, 3]

- B. [1, 3]

- C. [1, 2, 3]

- D. It doesn't compile

**Answer:** B. [1, 3]. remove(1) matches remove(int index) exactly, so position 1 goes. To remove the value 1, write nums.remove(Integer.valueOf(1)).

## An iterator starts before the first element

```java
Iterator<String> it = names.iterator();
while (it.hasNext()) {
    String name = it.next();
    if (name.startsWith("B")) {
        it.remove();
    }
}
```

names.iterator() gives you a cursor that sits between elements, never on one. It starts before the first. hasNext() asks whether there's an element ahead. A for-each loop does this for you, out of sight.

## next() returns an element and steps past it

```java
Iterator<String> it = names.iterator();
while (it.hasNext()) {
    String name = it.next();
    if (name.startsWith("B")) {
        it.remove();
    }
}
```

Each next() returns the element ahead and moves the cursor past it. The first call gave Alice. This second call gives Bob, and Bob starts with B.

## remove() deletes what next() just returned

```java
Iterator<String> it = names.iterator();
while (it.hasNext()) {
    String name = it.next();
    if (name.startsWith("B")) {
        it.remove();
    }
}
```

it.remove() deletes Bob, the element next() just returned. Charlie and David close the gap and the cursor stays in step, so the loop runs on safely to [Alice, Charlie, David].

## Remove through the iterator, never behind its back

Through the iterator, as you just saw

```java
while (it.hasNext()) {
    if (it.next().startsWith("B")) {
        it.remove();
    }
}
```

```java
for (String name : names) {
    if (name.startsWith("B")) {
        names.remove(name);
    }
}
```

ConcurrentModificationException

One line: removeIf and a lambda

A for-each loop has a hidden iterator. Change the list behind its back and the iterator's next call fails.

```java
names.removeIf(name -> name.startsWith("B"));
```

The rule: while a loop walks a list, change the list only through its iterator, or let removeIf() do the whole job.

With only three names (Alice, Bob, Charlie), the for-each version throws nothing: it stops after Bob and never looks at Charlie, which is worse.

## A ListIterator also goes backwards, adds and replaces

the comments show the results

- **previous(), hasPrevious()**: Walks backwards: the mirror of next() and hasNext().

```java
List<String> colours =
        new ArrayList<>(Arrays.asList("red", "green", "blue"));
ListIterator<String> it = colours.listIterator();
it.next();                    // red
it.add("yellow");             // goes in before the cursor
it.next();                    // green
it.set("purple");             // replaces green
System.out.println(colours);  // [red, yellow, purple, blue]

while (it.hasNext()) {
    it.next();                // walk to the end
}
while (it.hasPrevious()) {
    System.out.println(it.previous());   // blue, purple, yellow, red
}
```

- **add(x)**: Inserts x just before the cursor.

- **set(x)**: Replaces what next() or previous() last returned.

Only Lists have one: colours.listIterator(). A plain Iterator works on any collection, but only forwards.

## Which line removes Bob safely?

**Question:** Which line, in place of the comment, removes Bob safely?

```java
Iterator<String> it = names.iterator();
while (it.hasNext()) {
    String name = it.next();
    if (name.startsWith("B")) {
        // which line goes here?
    }
}
```

- A. names.remove(name);

- B. it.remove(name);

- C. names.remove(it.next());

- D. it.remove();

**Answer:** D. it.remove() deletes what next() just returned. Removing through the list changes it behind the iterator's back, and Iterator's remove() takes no argument.

## ArrayList jumps to an index; LinkedList walks to it

List<String> a = new ArrayList<>();   List<String> b = new LinkedList<>();   the same methods, different insides

get(2): Ann → Ben → Cal, 2 links from the front

get(i): ArrayList works out where element i is and goes straight there. LinkedList starts at the nearer end and follows the links one by one.

## Inserting: ArrayList shifts, LinkedList relinks

Insert Xan at index 2 of both:   a.add(2, "Xan");    b.add(2, "Xan");

4 elements moved one place

Ben and Cal now point at Xan, after a 2-link walk to find Cal.

Use ArrayList by default. Relinking is quick, but finding the place is the slow part. LinkedList wins at the front of a list, or when you remove with an iterator.

On one laptop, LinkedList was about 15 times slower in the middle (10,000 inserts into 100,000 elements: about 850 ms against 50 ms) and far faster at the front. Time your own with System.nanoTime().

## Which is true of this LinkedList?

**Question:** names is a LinkedList holding 20,000 Strings. Which of these is true?

- A. add(5000, x) first walks about 5,000 links

- B. get(5000) jumps straight to element 5000

- C. add(5000, x) shifts every later element along

- D. It can't be stored in a List<String> variable

**Answer:** A. It walks. A LinkedList reaches index 5000 by following links from the nearer end, here the front, then relinks. Jumping and shifting are what an ArrayList does.

## A List can hold objects of your own class

name and age, plus toString()

```java
public class Student {
    private String name;
    private int age;

    public Student(String name, int age) {
        this.name = name;
        this.age = age;
    }

    // getName(), getAge(), setName() and setAge()

    @Override
    public String toString() {
        return "Student{name='" + name + "', age=" + age + "}";
    }
}
```

```java
List<Student> students = new ArrayList<>();
students.add(new Student("Alice", 21));
students.add(new Student("Bob", 19));
students.add(new Student("Charlie", 22));
```

toString() and equals() come from Object, the parent of every class. Object's toString() prints ie.atu.collections.Student@18b4aac2; yours prints the fields.

## remove() finds a match using your equals()

replaces Object's equals()

```java
@Override
public boolean equals(Object obj) {
    if (this == obj) {
        return true;
    }
    if (obj == null || getClass() != obj.getClass()) {
        return false;
    }
    Student other = (Student) obj;
    return age == other.age && name.equals(other.name);
}
```

```java
List<Student> students = new ArrayList<>();
students.add(new Student("Alice", 21));
students.add(new Student("Bob", 19));
students.add(new Student("Charlie", 22));
students.add(1, new Student("David", 20));
students.remove(new Student("Charlie", 22));
```

Object obj: it takes any object, as Object's own equals() does getClass() checks it's a Student before the cast (Student) obj Two Students are equal when their name and age match

Without equals(), Java compares references: a new Student is a different object, so remove() finds nothing and returns false.

Override hashCode() too whenever you override equals(): HashSet and HashMap use both.

## Sort a list with a Comparator lambda

- **Comparing Alice and Bob**: a is Alice (21), b is Bob (19) a.getAge() - b.getAge() is 21 - 19 = 2 Positive, so b goes first: Bob before Alice

```java
students.sort((a, b) -> a.getAge() - b.getAge());
students.forEach(s -> System.out.println(s));
```

- **The compare() rule**: compare(a, b) is negative if a goes first, 0 for a tie, and positive if b goes first.

- **By name instead**: (a, b) -> a.getName().compareTo(b.getName())

- **forEach takes a lambda**: and runs it once for each element, in order.

sort calls your lambda each time it compares two students. Change the lambda, and the order changes.

Subtraction is fine for small whole numbers such as ages. For doubles or very large numbers use Double.compare(x, y) or Integer.compare(x, y).

## What does remove() do here?

**Question:** This Student overrides toString() but not equals(). What does the last line do?

```java
List<Student> students = new ArrayList<>();
students.add(new Student("Aoife", 21));
students.remove(new Student("Aoife", 21));
```

- A. Removes Aoife and returns true

- B. Throws NoSuchElementException

- C. Removes nothing and returns false

- D. Doesn't compile: remove() needs an index

**Answer:** C. Nothing is removed. Without equals(), two objects match only if they are the same object, and the new Student is a different one. remove() returns false and Aoife stays.

## Summary

An array's size is fixed; a collection grows and shrinks. List, Set, Queue and Map make up the Collections Framework, in java.util.

List<String> holds only Strings, checked when you compile. Collections hold objects, so an int is autoboxed into an Integer.

To remove while looping, use the iterator's remove() or removeIf(). Changing the list inside a for-each loop throws.

ArrayList jumps to an index but shifts on insert; LinkedList relinks but must walk first. Pick ArrayList unless you have a reason.

Your own class needs toString() to print well and equals() for remove() and contains(). Sort with a Comparator lambda.

Try it yourself: remove every name that starts with B, first with an iterator, then with removeIf; time inserts into an ArrayList and a LinkedList; and sort your Students by name.

{% endraw %}
