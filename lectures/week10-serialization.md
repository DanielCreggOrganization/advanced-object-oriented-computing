---
title: "Week 10 lecture: Serialization"
---
{% raw %}
<!-- Generated from the lecture deck by Lectures/build/publish.py. Don't edit this page: change the deck's build script and install it again. -->

# Week 10 lecture: Serialization

The slide text of the Week 10 lecture deck, Serialization. Saving objects to a file, and loading them back. Lecture: what serialization is, Serializable and the object streams, saving a List, transient fields, serialVersionUID, the pitfalls, and JSON as a text format.

The lab that goes with it: [week10-serialization](../week10-serialization/).

## Agenda

- **What serialization is**: An object turned into bytes, and back again

- **Saving and loading**: Serializable, ObjectOutputStream and ObjectInputStream

- **Transient fields**: Leave a field out: it comes back as null, 0 or false

- **serialVersionUID**: The version number that decides if old files still load

- **Pitfalls, and JSON**: Loading skips the constructor; JSON does the same job as text

By the end you can save an object, or a whole List, to a file and load it back, and say what transient and serialVersionUID do.

## Serialization turns an object into bytes

- **An object**: lives in memory: a Book with a title, an author and a price. When the program ends, it's gone.

- **A file**: stays on disk when the program ends. A game's save file keeps your level for tomorrow.

- **Serialization**: writes the whole object to a file as bytes, in one call. A later run reads it back.

out.writeObject(book);

Read it as: write book out, as bytes.

Deserialization is the way back: readObject() reads the bytes and builds a new object with the same values. Java has both built in.

## One round trip: writeObject turns a Book into bytes

```java
Book book = new Book("The Hobbit",
        "J.R.R. Tolkien", 19.99);
out.writeObject(book);
```

Serializing turns an object into something you can store or send. Java's built-in way writes bytes: the class name, a version number, the field names, then the values.

## One round trip: the bytes outlive the program

- **Memory wiped**: the Book is gone

```
ac ed 00 05 73 72 00 19   ....sr..
69 65 2e 61 74 75 2e 73   ie.atu.s
65 72 69 61 6c 69 7a 61   erializa
74 69 6f 6e 2e 42 6f 6f   tion.Boo
6b c2 46 06 67 96 54 7f   k.F.g.T.
ad 02 00 03 44 00 05 70   ....D..p
```

The bytes sit in resources/book.ser, 135 of them. Run 1 ends and its Book is gone, but the file stays. You could just as well send the same bytes over a network.

## One round trip: readObject builds a new Book

```java
Book loaded = (Book) in.readObject();
System.out.println(loaded);
// prints Book{title='The Hobbit',
//   author='J.R.R. Tolkien', price=19.99}
```

Deserializing reads the bytes and builds a new Book with the same values. It's a copy: even in the same run, loaded == book is false.

## What does the second run get back?

**Question:** Run 1 saves a Book to book.ser and ends. Run 2 calls readObject() on that file. What does Run 2 get?

- A. The same Book object that Run 1 made

- B. A new Book with the same field values

- C. The file's bytes, as a byte[] to decode

- D. Nothing: the Book died with Run 1

**Answer:** B. A new Book. Run 1's object went with Run 1's memory. readObject() builds a fresh one from the class name and the values in the file.

## A class opts in with implements Serializable

- **A marker interface**: Serializable has no methods to write. It only marks the class: Java may save these objects.

```java
package ie.atu.serialization;

import java.io.Serializable;

public class Book implements Serializable {
    private String title;
    private String author;
    private double price;

    public Book(String title, String author, double price) {
        this.title = title;
        this.author = author;
        this.price = price;
    }

    @Override
    public String toString() {
        return "Book{title='" + title + "', author='" + author
                + "', price=" + price + "}";
    }
}
```

- **Fields come too**: Every field is saved, so its type must be savable too. Primitives such as double are always fine; String and ArrayList are Serializable already.

- **Forget it, and saving fails**: writeObject() throws NotSerializableException and names the class, e.g. a Book whose Author field isn't Serializable.

## ObjectOutputStream wraps a FileOutputStream

```java
Book book = new Book("The Hobbit", "J.R.R. Tolkien", 19.99);

try (ObjectOutputStream out = new ObjectOutputStream(
        new FileOutputStream("resources/book.ser"))) {
    out.writeObject(book);
} catch (IOException e) {
    System.out.println("Could not save: " + e.getMessage());
}
```

- **FileOutputStream**: writes bytes to a file. No resources folder: FileNotFoundException.

Or open them as two resources in one try. Same result

```java
try (FileOutputStream fileOut =
             new FileOutputStream("resources/book.ser");
     ObjectOutputStream out = new ObjectOutputStream(fileOut)) {
    out.writeObject(book);
}  // ...and the same catch
```

- **ObjectOutputStream**: wraps it, and turns each object you give writeObject() into bytes.

- **try ( ... )**: closes both streams for you. IOException is checked: catch it.

One stream wraps another, as a BufferedReader wraps a FileReader. Each stream does one job.

## ObjectInputStream reads it back, and you cast

```java
Book book = new Book("The Hobbit", "J.R.R. Tolkien", 19.99);

try (ObjectOutputStream out = new ObjectOutputStream(
        new FileOutputStream("resources/book.ser"))) {
    out.writeObject(book);
} catch (IOException e) {
    System.out.println("Could not save: " + e.getMessage());
}

try (ObjectInputStream in = new ObjectInputStream(
        new FileInputStream("resources/book.ser"))) {
    Book loaded = (Book) in.readObject();
    System.out.println(loaded);
} catch (IOException | ClassNotFoundException e) {
    System.out.println("Could not load: " + e.getMessage());
}
```

- **readObject()**: returns an Object, so you cast it: (Book). The file says which class it is.

- **ClassNotFoundException**: is checked too: Java must find the class the file names. One catch takes both, joined by |.

- **Two separate runs**: Save and load can be different programs, days apart. The file is all they share.

```java
Book{title='The Hobbit', author='J.R.R. Tolkien', price=19.99}
```

## A whole List goes in one writeObject call

- **(List<Book>)**: The compiler can't check the <Book> part of this cast, so it warns "unchecked cast". A warning, not an error: it runs.

```java
List<Book> books = new ArrayList<>();
books.add(new Book("The Hobbit", "J.R.R. Tolkien", 19.99));
books.add(new Book("1984", "George Orwell", 15.99));
books.add(new Book("Pride and Prejudice", "Jane Austen", 12.99));

// in the first try, as before
out.writeObject(books);

// in the second try
List<Book> loaded = (List<Book>) in.readObject();
loaded.forEach(System.out::println);
```

- **System.out::println**: Print each Book with its toString(). A method reference, short for: b -> System.out.println(b)

```java
Book{title='The Hobbit', author='J.R.R. Tolkien', price=19.99}
Book{title='1984', author='George Orwell', price=15.99}
Book{title='Pride and Prejudice', author='Jane Austen', price=12.99}
```

One call saves the list and every Book in it: ArrayList and Book are both Serializable.

NEXT   Leaving fields out

## Which catch does only loading need?

**Question:** catch (IOException e) is enough for writeObject(). Which other checked exception must you catch for readObject()?

- A. NotSerializableException

- B. FileNotFoundException

- C. ClassNotFoundException

- D. InvalidClassException

**Answer:** C. ClassNotFoundException. readObject() must find the class named in the file. The other three are all IOExceptions, so catch (IOException e) already covers them.

## transient keeps a field out of the file

```java
public class UserProfile implements Serializable {
    private String username;
    private transient String password;
    private transient int loginAttempts;
    private String email;

    // the constructor sets username, password and email

    public void failedLogin() {
        loginAttempts++;
    }
    // toString() uses String.format
}
```

Use transient for secrets such as passwords and PINs, and for values the program can work out again.

toString() uses String.format, which fills in a pattern: each %s is replaced by a String and each %d by a whole number, in order. printf works the same way, and prints the result.

## A transient field comes back as null, 0 or false

A field that wasn't written comes back as its type's default:

for objects, such as String password

for numbers, such as int loginAttempts

static fields aren't saved either. They belong to the class, not to one object.

```java
Before: UserProfile{username='johndoe', password='secret123', loginAttempts=2, email='john@example.com'}
After:  UserProfile{username='johndoe', password='null', loginAttempts=0, email='john@example.com'}
```

## What does the loaded Player print?

**Question:** A Player with name "Ana" and score 120 is saved, then loaded. What does the loaded Player print?

```java
public class Player implements Serializable {
    private String name;
    private transient int score;
    // constructor and toString() as you'd expect
}
```

- A. Player{name='Ana', score=120}

- B. Player{name='null', score=120}

- C. Player{name='Ana', score=null}

- D. Player{name='Ana', score=0}

**Answer:** D. score=0. A transient field isn't written, so it comes back as its type's default. An int can't be null, so it's 0.

## Every saved object carries a version number

```java
public class Product implements Serializable {
    private String name;
    private double price;

    // constructor and toString()
}
```

```java
Product{name='Laptop', price=999.99}
Product{name='Mouse', price=29.99}
```

Run 1 saves two Products. Product declares no serialVersionUID, so Java computes a version number from the class (its name, fields and methods) and writes it into the file. With the class unchanged, Run 2 loads them.

## Add a field, and the computed number changes

```java
public class Product implements Serializable {
    private String name;
    private double price;
    private String category;

    // constructor and toString()
}
```

```java
java.io.InvalidClassException:
  ie.atu.serialization.Product; local class incompatible:
  stream classdesc serialVersionUID = -455595383292081394,
  local class serialVersionUID = -2665057822846513035
```

Add one field, then run the load again. Java computes the number afresh from the changed class. It no longer matches the file, so every file saved before won't load.

Already have files saved like this? Declare the number they hold, serialVersionUID = -455595383292081394L, and they load again.

## Declare serialVersionUID, and you decide

```java
public class Product implements Serializable {
    private static final long serialVersionUID = 1L;
    private String name;
    private double price;
    private String category;

    // constructor and toString()
}
```

```java
1L kept:
Product{name='Laptop', price=999.99, category='null'}
Product{name='Mouse', price=29.99, category='null'}
2L:
java.io.InvalidClassException: ie.atu.serialization.Product;
  local class incompatible: stream classdesc
  serialVersionUID = 1, local class serialVersionUID = 2
```

Start again, with serialVersionUID = 1L from the first run. Run 1 saves: the file says 1. Add category and keep 1L: the class still says 1, so it loads. Change the number only when old files should stop loading.

A subclass of a Serializable class is Serializable too. Every Exception is, so an exception class you write can declare a serialVersionUID as well.

## Will the old file still load?

**Question:** Product declares no serialVersionUID. You save some products, then add one public method, getPrice(), and no new fields. What happens when you load the old file?

- A. It loads: the fields haven't changed

- B. It loads, but price comes back 0.0

- C. It throws InvalidClassException

- D. It throws ClassNotFoundException

**Answer:** C. InvalidClassException. The computed number covers the class's non-private methods as well as its fields, so a new public method changes it. Declaring serialVersionUID prevents this.

## Loading skips your constructor

private readObject()

- **Without readObject()**: A file edited so the price is -5.0 loads without a murmur:

```java
public SecureProduct(String name, double price) {
    validateInput(name, price);       // throws if price < 0
    this.name = name;
    this.price = price;
    this.secretKey = generateKey();   // a transient field
}

private void readObject(ObjectInputStream in)
        throws IOException, ClassNotFoundException {
    in.defaultReadObject();           // the saved fields, as usual
    this.secretKey = generateKey();   // refill the transient field
    validateInput(name, price);       // check them again
}
```

price=-5.0, secretKey='null'

- **With readObject()**: The same edited file is refused:

```
IllegalArgumentException:
Price cannot be negative
```

Loading never runs your constructor. Whatever it checks or sets up, readObject() must check or set up again.

Java finds readObject() by its exact name and parameters, and calls it for you even though it's private. A private writeObject(ObjectOutputStream) works the same way when saving.

## Java's own format is binary; JSON is text

book.ser   Java's own format

the first 40 of 135 bytes

```
ac ed 00 05 73 72 00 19   ....sr..
69 65 2e 61 74 75 2e 73   ie.atu.s
65 72 69 61 6c 69 7a 61   erializa
74 69 6f 6e 2e 42 6f 6f   tion.Boo
6b c2 46 06 67 96 54 7f   k.F.g.T.
```

```java
{
  "title": "The Hobbit",
  "author": "J.R.R. Tolkien",
  "price": 19.99
}
```

Only Java can read it. Other languages can't use the bytes.

Any language can read it, and so can you: open it in VS Code.

Fragile: change the class carelessly, and old files stop loading.

Forgiving: add a field, and old files still load.

Risky with untrusted files: the JDK's own docs call loading them "inherently dangerous".

Plain data: a library fills in only your class's fields.

JSON is text for data: names and values in braces. A library such as Gson serializes an object with toJson() and deserializes it with fromJson(), in a format any program can read.

## What does the edited file load as?

**Question:** SecureProduct's constructor throws if the price is negative, and the class has no readObject() method. Someone edits product.ser so the price is -5.0. What does readObject() give you?

- A. It loads with price -5.0

- B. It loads with price 0.0

- C. It throws IllegalArgumentException

- D. It throws InvalidClassException

**Answer:** A. price -5.0. Loading never calls the constructor, so its check never runs, and nothing checks the bytes. A private readObject() that validates would throw.

## Summary

Serialization turns an object into bytes you can save or send; deserialization builds a new object from them.

implements Serializable marks a class. ObjectOutputStream wraps a FileOutputStream and writeObject() saves; readObject() loads, and you cast.

transient fields aren't written, so they come back as null, 0 or false. static fields aren't saved either.

serialVersionUID is the class's version number. Declare it, and change it only when old files should stop loading.

Loading skips the constructor, and only Java can read the bytes. JSON does the same job as text, which any program can read.

Try it yourself: save a List of three Books and load it back; make one field transient and print what comes back; then add a field to a class and load an old file, with and without serialVersionUID.

{% endraw %}
