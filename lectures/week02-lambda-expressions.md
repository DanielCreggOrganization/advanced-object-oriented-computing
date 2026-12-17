---
title: "Week 2 lecture: Lambda Expressions"
---
{% raw %}
<!-- Generated from the lecture deck by Lectures/build/publish.py. Don't edit this page: change the deck's build script and install it again. -->

# Week 2 lecture: Lambda Expressions

The slide text of the Week 2 lecture deck, Lambda Expressions. Passing code to a method: interfaces, lambdas and functional interfaces. Lecture: interfaces, from a class to a lambda, lambda syntax, functional interfaces, anonymous classes, Comparator, Predicate, Function, Consumer and Supplier, and andThen.

The lab that goes with it: [week02-lambda-expressions](../week02-lambda-expressions/).

## Agenda

- **Interfaces**: An interface says what; a class says how

- **Lambda expressions**: The same job in one line, and the one rule it needs

- **The benefits of lambdas**: No more anonymous classes: Runnable and Comparator

- **Built-in functional interfaces**: Predicate, Function, Consumer and Supplier

- **Putting it all together**: Chaining with andThen, and lambdas on lists

By the end you can write a lambda, pick the right built-in interface for it, and sort a list your own way.

## A lambda is a method with no name

- **A value**: 5 and "kiwi" are values. You pass them to methods: Math.max(5, 3).

- **A method**: has a name, takes inputs and does some work. It lives inside a class.

- **A lambda**: is a method's inputs and work, with no name. You pass it like a value.

Read it as: given a and b, give back a + b.

You pass a lambda like a value: store it in a variable, or hand it straight to a method. Java has had them since Java 8, in 2014.

## An interface says what to do; a class says how

- **«interface»**: MathOperation + int operate(int a, int b)

```java
interface MathOperation {
    int operate(int a, int b);   // no body
}
```

- **Addition**: + int operate(int a, int b)

```java
class Addition implements MathOperation {
    public int operate(int a, int b) {
        return a + b;
    }
}
```

Read the arrow as: Addition keeps the promise.

An interface is a promise. Any class that implements MathOperation must have an operate method that takes two ints and returns an int.

Interface methods are public and abstract even when you don't say so, so Addition's operate must be public.

## Each new operation needs a whole new class

```java
MathOperation addition = new Addition();
System.out.println("Addition: " + addition.operate(5, 3));
```

```java
class Addition implements MathOperation {
    public int operate(int a, int b) {
        return a + b;
    }
}
```

```
Addition: 8
```

```java
class Subtraction implements MathOperation {
    public int operate(int a, int b) {
        return a - b;
    }
}
```

The variable's type is the interface, so it can hold any class that implements it: an Addition today, a Subtraction tomorrow.

Five lines of class for one line of real work. That one line is all a lambda keeps.

```java
class Multiplication implements MathOperation {
    public int operate(int a, int b) {
        return a * b;
    }
}
```

## Which method keeps the promise?

**Question:** Subtraction implements MathOperation. Which method header lets it compile?

```java
class Subtraction implements MathOperation {
    __________________ {
        return a - b;
    }
}
```

- A. int operate(int a, int b)

- B. public int operate(int a)

- C. public double operate(int a, int b)

- D. public int operate(int a, int b)

**Answer:** D. D. It must match the interface's method exactly: same name, parameters and return type. And public: interface methods are public, so A, with no public, won't compile.

## Java can work out most of the Addition class

```java
class Addition implements MathOperation {
    public int operate(int a, int b) {
        return a + b;
    }
}

MathOperation addition = new Addition();
```

What stays bright is all you write: the inputs (a, b) and the work a + b.

- **Java knows the interface**: from the variable's type: MathOperation addition = ...

- **Java knows the method**: MathOperation has only one, operate, returning an int: its name, braces and return can go.

- **Java knows the types**: operate takes two ints, so a and b are ints.

## A lambda keeps the inputs and the work

```java
MathOperation addition = (a, b) -> a + b;

System.out.println("Addition: " + addition.operate(5, 3));   // Addition: 8
```

addition is still an object, a MathOperation, so you call addition.operate(5, 3) exactly as before. Only the way you made it has changed.

No Addition class and no new: the lambda is the object.

- **Parameters: (a, b)**: the inputs to operate. Java knows they're ints.

- **The arrow: ->**: separates the inputs from the work.

- **The body: a + b**: one expression, so its value is returned. No return needed.

## A lambda is parameters, an arrow and a body

No parameters: empty brackets, as for Runnable's run()

```
() -> System.out.println("Hi")
```

```java
MathOperation addition = (a, b) -> {
    int sum = a + b;
    return sum;
};
```

One parameter: the brackets are optional

```
s -> s.toUpperCase()
```

Two or more: brackets, and commas between

Braces make a block: write return yourself, as in a method. Without braces, the one expression's value is returned.

```
(a, b) -> a + b
```

Types are optional: give all of them or none

```
(int a, int b) -> a + b
```

Every form is the same idea: the inputs go on the left of ->, the work on the right.

Why lambda? Alonzo Church used the Greek letter λ for nameless functions in his lambda calculus, in the 1930s.

## A lambda needs an interface with one abstract method

MathOperation.java, with a second method

```java
@FunctionalInterface
interface MathOperation {
    int operate(int a, int b);
}
```

```java
@FunctionalInterface
interface MathOperation {
    int operate(int a, int b);
    int undo(int a, int b);
}
```

one abstract method: it compiles

```
error: Unexpected @FunctionalInterface annotation
  MathOperation is not a functional interface
    multiple non-overriding abstract methods found in interface MathOperation
```

- **Why exactly one?**: The lambda is the body of one method. With two, Java can't tell which.

- **@FunctionalInterface**: Optional. It asks the compiler to check the rule, as here.

- **Default methods don't count**: They have bodies already. Runnable, Comparator and Function all qualify.

A lambda's type comes from where it goes: in MathOperation addition = (a, b) -> a + b, it becomes a MathOperation.

## Which lambda is a Greeting?

**Question:** Which lambda can you assign to a Greeting variable?

```java
public interface Greeting {
    String greet(String name);
}
```

- A. () -> "Hello, " + name

- B. name -> "Hello, " + name

- C. (name, day) -> "Hello, " + name

- D. name -> { "Hello, " + name; }

**Answer:** B. B. greet takes one String and returns a String: one parameter, a String result. A takes no parameter, C takes two, and D would need return inside its braces.

## Before lambdas, Java used anonymous classes

- **new Runnable() { ... }**: writes a class with no name that implements Runnable, and makes one object of it.

```java
Runnable task = new Runnable() {
    public void run() {
        System.out.println("Thread is running");
    }
};

Thread thread = new Thread(task);
thread.start();
```

- **Runnable's one method: run()**: no parameters, and nothing returned.

- **thread.start()**: runs the task's run() alongside main.

the same task, as a lambda

```java
Runnable task = () -> System.out.println("Thread is running");
```

(): run() takes no parameters

Before Java 8 (2014), an anonymous class was the shortest way to pass code. A lambda replaces it for any functional interface.

Both versions print Thread is running.

## Shortest first: an anonymous Comparator

```java
String[] words = {"banana", "kiwi", "apple", "fig"};

Comparator<String> byLength = new Comparator<String>() {
    @Override
    public int compare(String a, String b) {
        return a.length() - b.length();
    }
};
```

- **compare(a, b) returns**: a negative number: a goes first 0: a tie a positive number: b goes first compare("fig", "kiwi") = 3 - 4 = -1: fig first

Comparator<String> compares two Strings. The angle brackets name the type it works on. Its one method, compare, says which of two words goes first.

## Shortest first: drop what Java already knows

```java
String[] words = {"banana", "kiwi", "apple", "fig"};

Comparator<String> byLength = (String a, String b) -> {
    return a.length() - b.length();
};
```

- **compare(a, b) returns**: a negative number: a goes first 0: a tie a positive number: b goes first compare("fig", "kiwi") = 3 - 4 = -1: fig first

Comparator has one method, so the class, @Override and the method name can go. Keep the parameters, add ->, keep the body.

## Shortest first: one expression, one line

```java
String[] words = {"banana", "kiwi", "apple", "fig"};

Comparator<String> byLength = (a, b) -> a.length() - b.length();
```

- **compare(a, b) returns**: a negative number: a goes first 0: a tie a positive number: b goes first compare("fig", "kiwi") = 3 - 4 = -1: fig first

a and b must be Strings, because it's a Comparator<String>, so the types go. One expression returns its own value, so the braces and return go too.

## Shortest first: Arrays.sort calls your lambda

```java
String[] words = {"banana", "kiwi", "apple", "fig"};

Comparator<String> byLength = (a, b) -> a.length() - b.length();
Arrays.sort(words, byLength);

// or, with no variable at all:
Arrays.sort(words, (a, b) -> a.length() - b.length());
```

- **compare(a, b) returns**: a negative number: a goes first 0: a tie a positive number: b goes first compare("fig", "kiwi") = 3 - 4 = -1: fig first

Arrays.sort calls your lambda each time it compares two words, and moves them by its answer. Seven lines became one.

## Which lambda sorts longest first?

**Question:** You want the words longest first. Which lambda goes in the gap?

```java
String[] words = {"banana", "kiwi", "apple", "fig"};
Arrays.sort(words, ______);   // want: [banana, apple, kiwi, fig]
```

- A. (a, b) -> b.length() - a.length()

- B. (a, b) -> a.length() - b.length()

- C. (a, b) -> a.length() > b.length()

- D. a -> a.length()

**Answer:** A. A. compare must be negative when a should go first. b.length() - a.length() is negative when a is longer. C returns a boolean, not an int, and D takes one word, not two.

## Java already has the interfaces you need

T and R stand for types you fill in: Predicate<String>, Function<String, Integer>. They take classes, so write Integer, not int.

All four are in java.util.function. Comparator<T>, with int compare(T a, T b), is the fifth you'll use all the time; it's in java.util.

## Write the lambda, then call the interface's method

```java
Predicate<String> isShort = s -> s.length() <= 4;
System.out.println(isShort.test("kiwi"));   // true
```

```java
Function<String, Integer> length = s -> s.length();
System.out.println(length.apply("banana"));   // 6
```

```java
Consumer<String> print = s -> System.out.println(s);
print.accept("lambda");   // lambda
```

```java
Supplier<String> greeting = () -> "Hello, Java";
System.out.println(greeting.get());   // Hello, Java
```

Each interface names its own method: test, apply, accept, get. The lambda you write is that method's body.

## Only one of these compiles. Which?

**Question:** Only one of these lines compiles. Which one?

- A. Predicate<String> p = s -> s.length();

- B. Supplier<String> s = x -> "hi";

- C. Function<String, Integer> f = s -> s.length();

- D. Consumer<String> c = () -> System.out.println("hi");

**Answer:** C. C. apply takes a String and returns an Integer. test must return a boolean, get takes no parameter, and accept takes exactly one.

## andThen joins two Functions into one

```java
Function<String, String> reverse = s -> new StringBuilder(s).reverse().toString();
Function<String, String> toUpperCase = s -> s.toUpperCase();

Function<String, String> combinedOperation = reverse.andThen(toUpperCase);
System.out.println("Result: " + combinedOperation.apply("Lambda"));   // Result: ADBMAL
```

StringBuilder: a String you can change

reverse.andThen(toUpperCase) runs reverse first, then hands its result to toUpperCase: one Function made of two.

andThen is a default method of Function: an interface can carry ready-made methods and still have one abstract method.

## Lists take lambdas too: removeIf, sort and forEach

```java
List<String> words = new ArrayList<>();
words.add("banana");
words.add("kiwi");
words.add("apple");
words.add("fig");

words.removeIf(w -> w.length() < 4);
words.sort((a, b) -> a.length() - b.length());
words.forEach(w -> System.out.println(w));
```

```
kiwi
apple
banana
```

A List is like an array that can grow. add puts each word on the end.

- **removeIf takes a Predicate**: and removes every word the test says yes to: fig.

- **sort takes a Comparator**: the same lambda you gave Arrays.sort.

- **forEach takes a Consumer**: and runs it once for each word, in order.

You'll meet these again: every list method above takes a lambda, and so does every stream step: filter a Predicate, map a Function, forEach a Consumer.

## A lambda can read a local variable, not change it

```java
int limit = 4;
words.removeIf(w -> w.length() < limit);
```

```java
int count = 0;
words.forEach(w -> count++);
```

```java
error: local variables referenced from a lambda expression must be final or effectively final
        words.forEach(w -> count++);
                           ^
```

- **Reading is fine**: The lambda uses limit's value. Nothing changes limit, so it compiles.

- **Changing is not**: count++ changes count. So would limit = 5; anywhere after the lambda.

- **To count, use a loop**: A for-each loop can change count, because no lambda is involved.

Effectively final means set once and never changed, even without the word final. Every local variable a lambda uses must be.

## What does this print?

**Question:** addOne and doubleIt are Functions. What does the last line print?

```java
Function<Integer, Integer> addOne = n -> n + 1;
Function<Integer, Integer> doubleIt = n -> n * 2;
System.out.println(addOne.andThen(doubleIt).apply(5));
```

- A. 12

- B. 11

- C. 10

- D. 6

**Answer:** A. 12. andThen runs addOne first (5 + 1 = 6), then passes 6 to doubleIt (6 × 2 = 12). 11 is what you get if doubleIt runs first.

## Summary

An interface says what a class must do. A variable of the interface type holds any class that implements it.

A lambda is the body of an interface's one method and nothing else, (a, b) -> a + b. Java works out the rest.

Lambdas replace anonymous classes for any functional interface (one abstract method), such as Runnable and Comparator.

java.util.function has the common shapes: Predicate (test), Function (apply), Consumer (accept), Supplier (get).

andThen chains Functions. Lists take lambdas in removeIf, sort and forEach, and so will streams.

Try it yourself: write MathOperation as a class, then as a lambda; sort words by length with a Comparator; and chain two Functions with andThen.

{% endraw %}
