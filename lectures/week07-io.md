---
title: "Week 7 lecture: I/O"
---
{% raw %}
<!-- Generated from the lecture deck by Lectures/build/publish.py. Don't edit this page: change the deck's build script and install it again. -->

# Week 7 lecture: I/O

The slide text of the Week 7 lecture deck, I/O. Paths, byte and character streams, buffering and the Files class. Lecture: files and paths, byte streams, readers and writers, buffering and wrapping, and the Files class.

The lab that goes with it: [week07-io](../week07-io/).

## Agenda

- **Files and paths**: A Path names a file; relative paths start in your project folder

- **Byte streams**: InputStream and OutputStream move bytes, one read() at a time

- **Character streams**: Readers and Writers turn bytes into text

- **Buffering and wrapping**: Wrap a stream to add a buffer; close() to flush it

- **The Files class**: Whole files in one call, and which tool to pick

By the end you can find a file, read and write it with streams, readers and writers, buffer it and close it safely, and use Files for whole-file jobs.

## I/O is a program reading and writing files

- **Variables live in memory**: They hold your data while the program runs. Then they're gone.

- **Files live on the disk**: A file is still there after the program ends, and after a restart.

- **I/O copies between the two**: Output writes data from memory to a file. Input reads it back in.

String text = Files.readString(path);

Read it as: copy the file at path from the disk into the String text.

Input brings data into your program; output sends it out. The keyboard and the screen are I/O too. Here it's files: first the streams underneath, then one-line shortcuts like this.

## A Path names a file; it doesn't open it

java.nio.file: Path, Paths, Files

```java
Path projectRoot = Paths.get(System.getProperty("user.dir"));
Path inputFilePath = projectRoot.resolve("resources").resolve("input.txt");

if (Files.exists(inputFilePath)) {
    System.out.println("input.txt found at: " + inputFilePath.toAbsolutePath());
} else {
    System.out.println("input.txt not found at: " + inputFilePath.toAbsolutePath());
}
```

- **Paths.get(...)**: makes a Path from names. Path.of(...) is the newer spelling of the same thing (Java 11).

- **resolve(...)**: adds the next folder or file name, with the right separator for Windows, Mac or Linux.

- **Files.exists(...)**: the first call that looks at the disk. Files holds the static methods that do the work.

A Path is only a name. Making one never creates, opens or checks the file.

Path and Files are in java.nio.file (Java 7). Streams, readers and writers are in java.io, which is as old as Java itself.

## A relative path starts where your program runs

- **Working directory**: The folder your program runs in: your project folder. System.getProperty("user.dir") gives it.

- **Relative path**: Paths.get("resources", "input.txt") starts from there, not from the folder Main.java is in.

- **Absolute path**: Starts at the top of the disk. In a codespace, for example, the project folder is /workspaces/my-project

Put resources next to src, not inside it. Inside src, this path finds nothing, and opening the file throws FileNotFoundException.

## Which file does this path name?

**Question:** Main.java is in src/ie/atu/files, and the program runs in the project folder, my-project. Where is the file that Paths.get("resources", "input.txt") names?

- A. resources/input.txt in the project folder

- B. resources/input.txt inside src

- C. resources/input.txt next to Main.java

- D. resources/input.txt at the top of the disk

**Answer:** A. A relative path starts from the working directory, the folder the program runs in, not from the folder Main.java is in.

## An input stream carries a file's bytes to your program

```java
FileInputStream fis = new FileInputStream(file);
int data;
while ((data = fis.read()) != -1) {
    System.out.print((char) data);
}
```

Opening the stream connects your program to the file. Nothing has been read yet. The bytes wait in order, and a stream only goes forward.

## Each read() returns the next byte, as a number

```java
FileInputStream fis = new FileInputStream(file);
int data;
while ((data = fis.read()) != -1) {
    System.out.print((char) data);
}
```

Each read() returns the next byte as an int from 0 to 255: H is 72, e is 101. (char) data turns the number back into a letter.

## When the bytes run out, read() returns -1

```java
FileInputStream fis = new FileInputStream(file);
int data;
while ((data = fis.read()) != -1) {
    System.out.print((char) data);
}
```

At the end, read() returns -1. No byte is ever -1, so the loop stops. That's why read() returns an int, not a byte: it needs 257 different answers.

## FileInputStream reads a file, one byte at a time

```java
Path inputPath = Paths.get("resources", "input.txt");
int data;

try (FileInputStream fis = new FileInputStream(inputPath.toFile())) {
    while ((data = fis.read()) != -1) {
        System.out.print((char) data);      // Hello, Java I/O!
    }
} catch (IOException e) {
    System.err.println("Error reading file: " + e.getMessage());
}
```

- **inputPath.toFile()**: FileInputStream is older than Path, so it takes a File. toFile() converts one to the other.

- **try ( ... )**: try-with-resources: closes fis when the block ends, even if read() throws.

- **catch (IOException e)**: FileNotFoundException is an IOException. System.err prints to the error output.

Not the Stream API. An I/O stream moves bytes into or out of your program. Java also has an unrelated Stream API, which works through the items in a collection. Same word, different job.

## An output stream carries bytes the other way

```java
Path inputPath = Paths.get("resources", "input.txt");
Path outputPath = Paths.get("resources", "output.txt");
int data;

try (FileInputStream fis = new FileInputStream(inputPath.toFile());
     FileOutputStream fos = new FileOutputStream(outputPath.toFile())) {
    while ((data = fis.read()) != -1) {
        fos.write(Character.toUpperCase((char) data));
    }
} catch (IOException e) {
    System.err.println("Error copying file: " + e.getMessage());
}
```

- **InputStream**: reads bytes from a source: a file, or the keyboard (System.in is one).

- **OutputStream**: writes bytes to a destination: a file, or the screen (System.out is one).

- **new FileOutputStream(...)**: replaces what was in the file. Pass true as a second argument to add to the end instead.

Run it, and output.txt holds HELLO, JAVA I/O!

NEXT   When a byte isn't a character

## Why does read() return an int?

**Question:** FileInputStream's read() gives you one byte, but its return type is int, not byte. Why?

- A. An int is quicker for the disk to read than a byte

- B. It needs a 257th answer, -1, for the end of the file

- C. One int holds two bytes, so each call reads two

- D. So the same method can also return a whole character

**Answer:** B. A byte can be any of 256 values, 0 to 255 as read() returns them. -1 is outside that range, so it can only mean "no more bytes".

## One character can take more than one byte

```
FileInputStream:  cafÃ©   (5 reads)
FileReader:       café    (4 reads)
```

5 BYTES IN THE FILE (UTF-8)

each byte cast to a char: é falls apart into Ã and ©

decodes the two bytes into one é

UTF-8, the usual way to save text, uses one byte for an English letter and two to four for others: é takes 2, € takes 3. Casting each byte to a char splits them up.

FileReader reads UTF-8 unless you tell it otherwise: Java's default since Java 18.

## Readers and Writers move characters, not bytes

- **Bytes**: any file: images, sound, text

- **InputStream**: files: FileInputStream

- **OutputStream**: files: FileOutputStream

- **Characters**: text only

- **Reader**: files: FileReader

- **Writer**: files: FileWriter

names ending in Stream work in bytes;  Reader and Writer work in characters

```java
int character;
try (FileReader reader = new FileReader(inputPath.toFile());
     FileWriter writer = new FileWriter(outputPath.toFile())) {
    while ((character = reader.read()) != -1) {
        writer.write(character);
    }
}   // then catch IOException, as before
```

Same loop as the byte copy: read() still returns an int, and -1 at the end. But now each int is a whole character.

## How many reads does Zoë take?

**Question:** zoe.txt holds the name Zoë, saved as UTF-8. Each loop counts the values read() returns before -1. What are the two counts?

- A. FileInputStream 3, FileReader 3

- B. FileInputStream 4, FileReader 3

- C. FileInputStream 3, FileReader 4

- D. FileInputStream 6, FileReader 3

**Answer:** B. ë is two bytes in UTF-8, so the file holds 4 bytes. FileInputStream returns each byte; FileReader decodes the last two into one character.

## On its own, each read() asks the system for one byte

```java
FileInputStream in =
    new FileInputStream(file);
int b = in.read();     // one byte, one request
```

The operating system (Windows, Linux) is what reads the disk, and every request to it takes time. On its own, FileInputStream makes one request for every single byte.

## Wrapped in a buffer, one request fetches 8,192 bytes

```java
BufferedInputStream in =
    new BufferedInputStream(new FileInputStream(file));
int b = in.read();     // one byte, from the buffer
```

Wrapping: a BufferedInputStream goes round the FileInputStream. It asks for 8,192 bytes at once, keeps them in memory, and hands them out one read() at a time.

## BufferedReader wraps a FileReader and adds readLine()

Writing wraps the same way: new BufferedWriter(new FileWriter(file)).

```java
BufferedReader reader =
    new BufferedReader(new FileReader(file));
String line;
while ((line = reader.readLine()) != null) {
    System.out.println(line);
}
```

Text works the same way. BufferedReader wraps FileReader and adds readLine(): the next whole line, or null at the end. Close only the outer one: it closes the one inside.

## A BufferedWriter keeps what you write in memory

```java
writer.write("apples");
writer.newLine();
writer.write("bread");
writer.newLine();
writer.write("milk");
writer.newLine();
```

write() puts the text in the buffer, not in the file. After these six calls, Files.size(path) still says the file holds 0 bytes.

## close() flushes the buffer into the file in one go

```java
writer.write("apples");
writer.newLine();
writer.write("bread");
writer.newLine();
writer.write("milk");
writer.newLine();
writer.close();        // flush, then close
```

close() flushes the buffer into the file, then closes it. The buffer also empties when it's full (8,192 characters) or on flush(). Nothing else empties it: if the program ends first, the text is lost.

## What ends up in log.txt?

**Question:** main() declares throws IOException and ends straight after these four lines. What is in log.txt?

```java
BufferedWriter out = new BufferedWriter(new FileWriter("log.txt"));
out.write("first line");
out.newLine();
out.write("second line");     // main() ends here: no flush(), no close()
```

- A. Both lines

- B. Only the first line

- C. Nothing: log.txt is there, but empty

- D. An IOException, because out was never closed

**Answer:** C. Empty. Both lines are still in the buffer, and nothing flushes it when main() ends. close(), or try-with-resources, would have written them.

## Files reads or writes a whole file in one call

- **Files.exists(path)**: true if the file is there

```java
Path path = Path.of("resources", "nio_example.txt");
String readContent = "";

try {
    Files.writeString(path, "Hello, NIO!");
    readContent = Files.readString(path);
} catch (IOException e) {
    System.err.println("An error occurred: " + e.getMessage());
}
System.out.println(readContent);      // Hello, NIO!
```

- **Files.readString(path)**: the whole file, as one String

- **Files.writeString(path, text)**: creates the file, or replaces what's in it

- **Files.readAllLines(path)**: a List<String>, one item per line

- **Files.write(path, lines)**: writes a list of lines

Files opens, buffers and closes the file for you, but its methods still throw IOException. It reads the whole file into memory, so keep it for small files.

This code makes its Path with Path.of, the newer spelling of Paths.get: the same Path either way.

## Pick the tool that fits the job

Check that a file is there

Files.exists(path)

A small text file, all at once

Files.readString / writeString

A small file's lines, as a List

Files.readAllLines / Files.write

A big text file, a line at a time

BufferedReader / BufferedWriter

Bytes: an image, a sound, anything not text

FileInputStream / FileOutputStream, buffered

Text or not? Text goes through a Reader, a Writer or Files; anything else through a byte stream. Buffer your streams, and close them with try-with-resources.

## Which way reads a 3 GB log?

**Question:** You need to print the lines of a 3 GB log file that contain ERROR. Which is the better way to read it?

- A. Files.readString(path)

- B. Files.readAllLines(path)

- C. fis.read() in a loop

- D. reader.readLine() in a loop

**Answer:** D. A BufferedReader holds one line at a time, so the file's size doesn't matter. readString and readAllLines load the whole file into memory.

## Summary

A Path names a file and doesn't open it. Relative paths start where the program runs, so resources goes next to src.

Byte streams, InputStream and OutputStream, move bytes one way, one at a time. read() returns -1 at the end.

Readers and Writers move characters. One character can be several bytes, so use them for text.

Wrap a stream to add to it: a buffer, or readLine(). close() flushes the buffer, and try-with-resources calls it.

Files does a whole small file in one call: readString, writeString, readAllLines.

Try it yourself: copy a file in capitals with two byte streams; count the bytes and the characters in a file that holds café; and write three lines with a BufferedWriter, then read them back with Files.readAllLines.

{% endraw %}
