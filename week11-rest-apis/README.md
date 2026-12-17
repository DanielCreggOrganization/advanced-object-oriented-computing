# Consuming REST APIs in Java Lab

> **Week 11 lab.** Do this lab in your AOOC codespace ([how to open it](../README.md#getting-started)). Put your code in `src`, in the package `ie.atu.restapi`.

In this lab you'll write Java programs that talk to a real web API over the internet. You'll send HTTP requests with `HttpClient`, turn the JSON that comes back into Java objects with Gson, send your own data to the server, and handle the things that can go wrong.

Every request goes to the **Movies API**, a free practice API made for this module:

**https://serverless-movies-api.vercel.app**

Open that link in your browser. The page lists every endpoint and has a **Try it** box, so you can see what a request returns before you write any code. The API needs no key and has no rate limit. It's a practice API: POST, PUT, PATCH and DELETE requests get real responses, but nothing is saved, so you can't break it.

## Table of Contents

0. [Lab Setup](#lab-setup)
1. [Your First API Call](#1-your-first-api-call)
2. [Status Codes](#2-status-codes)
3. [Query Parameters](#3-query-parameters)
4. [From JSON to Java Objects with Gson](#4-from-json-to-java-objects-with-gson)
5. [Sending Data with POST](#5-sending-data-with-post)
6. [Changing and Deleting with PUT, PATCH and DELETE](#6-changing-and-deleting-with-put-patch-and-delete)
7. [When Things Go Wrong](#7-when-things-go-wrong)
8. [A Reusable MoviesClient Class](#8-a-reusable-moviesclient-class)
9. [Streams over API Data](#9-streams-over-api-data)
10. [Saving API Data to a File](#10-saving-api-data-to-a-file)
11. [Try This at Home: What's On in Irish Cinemas](#11-try-this-at-home-whats-on-in-irish-cinemas)
12. [Try This at Home: A GitHub User Inspector](#12-try-this-at-home-a-github-user-inspector)
13. [Summary](#summary)

## Lab Setup

This lab runs in your AOOC codespace, like your other labs. Your codespace already has **Gson**, the JSON library you'll use from Section 4, in a `lib` folder that the Explorer keeps hidden. VS Code puts every `.jar` in `lib` on the classpath, so `import com.google.gson.Gson;` works straight away.

### DIY Task: Check Your Setup

1. Open `src/ie/atu/testpackage/Main.java` and run it.
2. Create a package called `ie.atu.restapi`. Put every class from this lab in that package.

<details>
<summary>Click to see expected output</summary>

```
Hello, AOOC!
Java version: 25
Gson is ready: {"ready":true}
```
</details>

Your Java version may be different. Anything from 17 up is fine.

> **No `Gson is ready` line, or `Gson` underlined in red?** Then the codespace didn't download Gson. Run this command in the terminal, then reload the window (**Ctrl+Shift+P**, then **Developer: Reload Window**):
>
> ```bash
> mkdir -p lib && curl -fsSL -o lib/gson-2.13.2.jar https://repo1.maven.org/maven2/com/google/code/gson/gson/2.13.2/gson-2.13.2.jar
> ```

## 1. Your First API Call

### Learning Objective

Send a GET request from Java and read the three parts of the response: the status code, the headers and the body.

### Explanation

An API call is a conversation between two programs. Your program, the **client**, sends a **request**, and the **server** sends back a **response**.

- The request says what to do (the **method**, such as `GET`) and what to do it to (the **URL**).
- The response says how it went (the **status code**, such as `200`), describes itself in **headers**, and carries the data in its **body**.

```mermaid
sequenceDiagram
    participant C as Your Java program
    participant S as Movies API
    C->>S: GET /api/movies/1
    S-->>C: 200 OK, with the movie as JSON in the body
```

Java has a built-in HTTP client in the package `java.net.http`. Three classes do the work:

| Class | What it is |
|---|---|
| `HttpClient` | Sends requests for you. Make one and reuse it for every request |
| `HttpRequest` | One request: the method, the URL, any headers and a body. You build it with a builder |
| `HttpResponse<String>` | What came back: `statusCode()`, `headers()` and `body()` |

### Code Example

```java
// File: FirstRequest.java
package ie.atu.restapi;

import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.net.http.HttpResponse.BodyHandlers;

public class FirstRequest {
    public static void main(String[] args) throws IOException, InterruptedException {
        // 1. The client sends requests for you. Make one and reuse it
        HttpClient client = HttpClient.newHttpClient();

        // 2. Build the request: the method (GET) and the URL
        HttpRequest request = HttpRequest.newBuilder()
                .uri(URI.create("https://serverless-movies-api.vercel.app/api/movies/1"))
                .GET()
                .build();

        // 3. Send it and wait for the response. Ask for the body as a String
        HttpResponse<String> response = client.send(request, BodyHandlers.ofString());

        // 4. Look at the three parts of the response
        System.out.println("Status: " + response.statusCode());
        System.out.println("Content-Type: " + response.headers().firstValue("Content-Type").orElse("none"));
        System.out.println(response.body());
    }
}
```

`client.send(...)` waits until the whole response has arrived. It can throw two checked exceptions: `IOException` if the network fails, and `InterruptedException` if the thread is stopped while it waits. For now, `main` passes them on with `throws`. Section 7 handles them properly.

<details>
<summary>Click to see expected output</summary>

```
Status: 200
Content-Type: application/json; charset=utf-8
{
  "id": 1,
  "title": "The Shawshank Redemption",
  "year": 1994,
  "genres": [
    "Drama"
  ],
  "director": "Frank Darabont",
  "rating": 9.3,
  "description": "A banker serving a life sentence for a murder he did not commit forms a lasting friendship with a fellow prisoner while quietly planning his future."
}
```
</details>

The body is only a `String` of JSON text. Java doesn't know yet that it holds a movie. Gson will fix that in Section 4.

### DIY Exercise

1. Create a class `Diy1`. Send a GET request for movie 7, then another for the list of all genres at `/api/genres`.
2. For each response, print the URL, the status code and the length of the body.
3. Print the first character of each body. Why is one `{` and the other `[`?

<details>
<summary>Click to see expected output</summary>

```
https://serverless-movies-api.vercel.app/api/movies/7
Status: 200
Body length: 310 characters
Starts with: {
https://serverless-movies-api.vercel.app/api/genres
Status: 200
Body length: 1153 characters
Starts with: [
```
</details>

## 2. Status Codes

### Learning Objective

Use the status code to tell whether a request worked, and read the server's error message when it didn't.

### Explanation

Every response has a three-digit status code, and the first digit gives its family: **2**xx means it worked, **4**xx means the client (you) got something wrong, and **5**xx means the server broke. These are the ones you'll meet in this lab:

| Code | Meaning | You'll see it when |
|---|---|---|
| `200 OK` | It worked | You GET a movie that exists |
| `201 Created` | A new item was made | You POST a new movie (Section 5) |
| `400 Bad Request` | Your request was wrong | An ID isn't a number, or a field is missing |
| `404 Not Found` | There's nothing at that URL | You ask for movie 99 |
| `405 Method Not Allowed` | That URL doesn't accept that method | You DELETE the whole list (Section 6) |
| `415 Unsupported Media Type` | The server can't read your body | You forget the `Content-Type` header (Section 5) |
| `500 Internal Server Error` | The server broke | It's not your fault |

The most important point in this section: **an error status is not an exception.** When the server answers 404, `client.send(...)` returns normally and the 404 is in `statusCode()`. You must check it yourself.

The Movies API explains each error in a small JSON body, such as `{"error": "Movie 99 not found"}`.

### Code Example

```java
// File: StatusCodes.java
package ie.atu.restapi;

import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.net.http.HttpResponse.BodyHandlers;

public class StatusCodes {
    private static final String BASE_URL = "https://serverless-movies-api.vercel.app/api";
    private static final HttpClient client = HttpClient.newHttpClient();

    public static void main(String[] args) throws IOException, InterruptedException {
        show("/movies/1");     // a movie that exists
        show("/movies/99");    // there is no movie 99
        show("/movies/abc");   // abc is not a valid ID
    }

    // Sends a GET request and prints the status code, plus the body if something went wrong
    private static void show(String path) throws IOException, InterruptedException {
        HttpRequest request = HttpRequest.newBuilder(URI.create(BASE_URL + path)).build(); // GET is the default
        HttpResponse<String> response = client.send(request, BodyHandlers.ofString());
        System.out.println("GET " + path + " -> " + response.statusCode());
        if (response.statusCode() >= 400) {
            System.out.println(response.body());
        }
    }
}
```

`HttpRequest.newBuilder(URI)` is a shortcut that takes the URL straight away. When you don't name a method, the request is a GET.

<details>
<summary>Click to see expected output</summary>

```
GET /movies/1 -> 200
GET /movies/99 -> 404
{
  "error": "Movie 99 not found"
}
GET /movies/abc -> 400
{
  "error": "Movie ID must be a positive whole number, but got /"abc/""
}
```
</details>

### DIY Exercise

1. Create a class `Diy2` with a method `static String category(int status)`. It returns `"Success"` for 2xx, `"Redirect"` for 3xx, `"Client error"` for 4xx and `"Server error"` for 5xx.
   - **Hint**: `status / 100` gives the first digit, and a `switch` expression keeps the method short.
2. Send GET requests for these four paths. For each one, print the status code, its category and the `Content-Type` header: `/genres/3`, `/genres/42`, `/genres/0` and `/films`.
3. One of the four bodies isn't JSON. Which one, and why?

<details>
<summary>Click to see expected output</summary>

```
GET /genres/3 -> 200 Success (application/json; charset=utf-8)
GET /genres/42 -> 404 Client error (application/json; charset=utf-8)
GET /genres/0 -> 400 Client error (application/json; charset=utf-8)
GET /films -> 404 Client error (text/plain; charset=utf-8)
```
</details>

`/films` isn't part of the Movies API, so the hosting service (Vercel) answers before the API's code ever runs, with a plain-text page. Check the `Content-Type` header before you treat a body as JSON.

## 3. Query Parameters

### Learning Objective

Filter and sort on the server by adding query parameters to the URL, and encode text so it's safe to use in a URL.

### Explanation

A **query string** goes at the end of the URL, after a `?`. It holds `name=value` pairs separated by `&`:

```
/api/movies?genre=Drama&sortBy=year&order=desc
```

`/api/movies` understands these parameters:

| Parameter | Example | What it does |
|---|---|---|
| `genre` | `genre=Sci-Fi` | Only movies in this genre |
| `year` | `year=1994` | Only movies from this year |
| `minRating` | `minRating=8.9` | Only movies rated at least this |
| `search` | `search=prison` | Searches the title, director and description |
| `sortBy` | `sortBy=rating` | Sorts by `id`, `title`, `year`, `rating` or `director` |
| `order` | `order=desc` | `asc` (the default) or `desc` |

Some characters, such as spaces, aren't allowed in a URL. `URLEncoder.encode(text, StandardCharsets.UTF_8)` swaps them for safe codes, so `dark knight` becomes `dark+knight`.

### Code Example

```java
// File: QueryParams.java
package ie.atu.restapi;

import java.io.IOException;
import java.net.URI;
import java.net.URLEncoder;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.net.http.HttpResponse.BodyHandlers;
import java.nio.charset.StandardCharsets;

public class QueryParams {
    private static final String BASE_URL = "https://serverless-movies-api.vercel.app/api";
    private static final HttpClient client = HttpClient.newHttpClient();

    public static void main(String[] args) throws IOException, InterruptedException {
        showTitles("/movies?genre=Sci-Fi");
        showTitles("/movies?year=1994&sortBy=rating&order=desc");

        // A space is not allowed in a URL, so encode the text first: "dark knight" becomes "dark+knight"
        String search = URLEncoder.encode("dark knight", StandardCharsets.UTF_8);
        showTitles("/movies?search=" + search);
    }

    // Prints only the lines of the JSON text that contain a title
    private static void showTitles(String path) throws IOException, InterruptedException {
        HttpRequest request = HttpRequest.newBuilder(URI.create(BASE_URL + path)).build();
        HttpResponse<String> response = client.send(request, BodyHandlers.ofString());
        System.out.println("GET " + path + " -> " + response.statusCode());
        response.body().lines()
                .filter(line -> line.contains("\"title\""))
                .forEach(System.out::println);
    }
}
```

<details>
<summary>Click to see expected output</summary>

```
GET /movies?genre=Sci-Fi -> 200
    "title": "Inception",
    "title": "The Matrix",
    "title": "Interstellar",
GET /movies?year=1994&sortBy=rating&order=desc -> 200
    "title": "The Shawshank Redemption",
    "title": "Pulp Fiction",
    "title": "Forrest Gump",
GET /movies?search=dark+knight -> 200
    "title": "The Dark Knight",
```
</details>

`showTitles` finds the titles by looking for lines of text that contain `"title"`. That works here, but it would break as soon as a description contained the word "title", or if the server sent all its JSON on one line. Treating JSON as plain text is fragile. Section 4 does it properly.

### DIY Exercise

In a class `Diy3`, print the titles of:

1. The dramas, newest first
2. The movies rated 8.9 or higher
3. The movies that match the search `Christopher Nolan` (with the space), best rated first
4. The movies sorted by `budget`. What status code do you get, and what does the error message tell you?

<details>
<summary>Click to see expected output</summary>

```
GET /movies?genre=Drama&sortBy=year&order=desc -> 200
    "title": "Interstellar",
    "title": "The Dark Knight",
    "title": "The Lord of the Rings: The Return of the King",
    "title": "The Shawshank Redemption",
    "title": "Pulp Fiction",
    "title": "Forrest Gump",
    "title": "Goodfellas",
    "title": "The Godfather",
GET /movies?minRating=8.9 -> 200
    "title": "The Shawshank Redemption",
    "title": "The Godfather",
    "title": "The Dark Knight",
    "title": "Pulp Fiction",
    "title": "The Lord of the Rings: The Return of the King",
GET /movies?search=Christopher+Nolan&sortBy=rating&order=desc -> 200
    "title": "The Dark Knight",
    "title": "Inception",
    "title": "Interstellar",
GET /movies?sortBy=budget -> 400
{
  "error": "sortBy must be one of: id, title, year, rating, director"
}
```
</details>

## 4. From JSON to Java Objects with Gson

### Learning Objective

Use Gson to turn JSON text into Java records, for a single object and for an array.

### Explanation

Gson is Google's JSON library. It isn't part of Java, which is why your codespace downloaded `gson-2.13.2.jar` into `lib`. Its two main methods go in opposite directions:

- `gson.fromJson(json, Movie.class)` turns JSON text into a Java object. This is **deserialization**.
- `gson.toJson(object)` turns a Java object into JSON text. This is **serialization**.

```mermaid
graph TD
    A["JSON text from the server<br/>{ id: 6, title: Inception, ... }"] -->|"gson.fromJson(json, Movie.class)"| B["Movie object in your program<br/>movie.title() returns Inception"]
```

Gson matches JSON fields to Java fields **by name**. A record is the neatest way to describe the shape of the data, and each JSON type has a Java type to match:

| JSON | Java |
|---|---|
| `{ ... }` object | a record (or a class) |
| `[ ... ]` array | an array or a `List` |
| `"text"` | `String` |
| `1994`, `8.8` | `int`, `double` |
| `true`, `false` | `boolean` |
| `null` | `null` |

### Code Example

First, a record that matches the JSON from `/api/movies/1`:

```java
// File: Movie.java
package ie.atu.restapi;

import java.util.List;

// One movie from the Movies API. The component names match the JSON field names exactly
public record Movie(int id, String title, int year, List<String> genres,
                    String director, double rating, String description) {
}
```

```java
// File: GsonDemo.java
package ie.atu.restapi;

import com.google.gson.Gson;
import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse.BodyHandlers;
import java.util.List;

public class GsonDemo {
    private static final String BASE_URL = "https://serverless-movies-api.vercel.app/api";
    private static final HttpClient client = HttpClient.newHttpClient();

    public static void main(String[] args) throws IOException, InterruptedException {
        Gson gson = new Gson();

        // One JSON object becomes one Movie
        Movie movie = gson.fromJson(getBody("/movies/6"), Movie.class);
        System.out.println(movie.title() + " (" + movie.year() + "), directed by " + movie.director());
        System.out.println("Genres: " + movie.genres());
        System.out.println(movie);

        // A JSON array becomes a Movie[], which we wrap in a List
        Movie[] array = gson.fromJson(getBody("/movies?sortBy=year"), Movie[].class);
        List<Movie> movies = List.of(array);
        System.out.println(movies.size() + " movies, oldest first:");
        for (Movie m : movies) {
            System.out.println(m.year() + "  " + m.title());
        }
    }

    // Sends a GET request and returns the body
    private static String getBody(String path) throws IOException, InterruptedException {
        HttpRequest request = HttpRequest.newBuilder(URI.create(BASE_URL + path)).build();
        return client.send(request, BodyHandlers.ofString()).body();
    }
}
```

<details>
<summary>Click to see expected output</summary>

```
Inception (2010), directed by Christopher Nolan
Genres: [Action, Sci-Fi, Thriller]
Movie[id=6, title=Inception, year=2010, genres=[Action, Sci-Fi, Thriller], director=Christopher Nolan, rating=8.8, description=A thief who steals secrets from people's dreams is hired for the reverse job: planting an idea in someone's mind.]
10 movies, oldest first:
1972  The Godfather
1990  Goodfellas
1994  The Shawshank Redemption
1994  Pulp Fiction
1994  Forrest Gump
1999  The Matrix
2003  The Lord of the Rings: The Return of the King
2008  The Dark Knight
2010  Inception
2014  Interstellar
```
</details>

Things to notice:

- For a JSON array, ask Gson for `Movie[].class`, then wrap the array with `List.of(...)`. You can't write `List<Movie>.class`, because Java erases generic types when it compiles.
- A record gives you `toString()` for free. That's why `System.out.println(movie)` prints every field.
- Gson can read records from version 2.10. You have 2.13.2.

### DIY Exercise

1. Open https://serverless-movies-api.vercel.app/api/genres/1 in your browser. Create a record `Genre` that matches it.
2. In a class `Diy4`, get `/api/genres` as a `List<Genre>` and print each genre as `1. Action: Fast-paced films...`.
3. Get `/api/genres/4` as a single `Genre` and print its name.
4. The movies in this API have no `runtime` field. Make a small record with only `String title` and `int runtime`, and read `/api/movies/1` into it. What is `runtime`, and why is there no error?

<details>
<summary>Click to see expected output</summary>

```
1. Action: Fast-paced films built around fights, chases, stunts and explosions.
2. Drama: Character-driven stories about realistic people and emotional conflict.
3. Crime: Stories about criminals, detectives and the people caught between them.
4. Sci-Fi: Films that explore science, technology, space or possible futures.
5. Thriller: Suspenseful films that keep the audience on edge until the end.
6. Romance: Stories centred on love and relationships.
7. Adventure: Journeys, quests and expeditions, often to unfamiliar places.
8. Fantasy: Films set in imaginary worlds full of magic or mythical creatures.
9. Biography: Films based on the life of a real person.
Genre 4 is Sci-Fi
The Shawshank Redemption runtime: 0
```
</details>

Gson skips JSON fields that your record doesn't have, such as `genres` and `director`. A record field that has no match in the JSON keeps its default value: `0` for numbers, `false` for booleans and `null` for objects. There's no error, so a spelling mistake in a field name gives you a silent `0` or `null`. Check your names carefully.

## 5. Sending Data with POST

### Learning Objective

Create a new item by sending JSON in the body of a POST request, and see why the `Content-Type` header matters.

### Explanation

A POST request carries data in its **body**. To send a movie:

1. Build a Java object and turn it into JSON text with `gson.toJson(...)`.
2. Put the JSON in the request with `.POST(BodyPublishers.ofString(json))`.
3. Add the header `Content-Type: application/json`. It tells the server how to read the body.

When it works, the server answers `201 Created`. The body holds the new movie with the `id` the server chose, and the `Location` header gives the new movie's URL.

The movie we send has no `id`, because the server picks it. So we use a second record, `NewMovie`, for what we send.

```mermaid
sequenceDiagram
    participant C as Your Java program
    participant S as Movies API
    C->>S: POST /api/movies (no Content-Type header)
    S-->>C: 415 Unsupported Media Type
    C->>S: POST /api/movies with Content-Type: application/json
    S-->>C: 201 Created, Location: /api/movies/11
```

### Code Example

```java
// File: NewMovie.java
package ie.atu.restapi;

import java.util.List;

// The movie we send in a POST or PUT. No id: the server chooses that
public record NewMovie(String title, int year, List<String> genres,
                       String director, double rating, String description) {
}
```

```java
// File: PostDemo.java
package ie.atu.restapi;

import com.google.gson.Gson;
import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpRequest.BodyPublishers;
import java.net.http.HttpResponse;
import java.net.http.HttpResponse.BodyHandlers;
import java.util.List;

public class PostDemo {
    private static final String BASE_URL = "https://serverless-movies-api.vercel.app/api";
    private static final HttpClient client = HttpClient.newHttpClient();
    private static final Gson gson = new Gson();

    public static void main(String[] args) throws IOException, InterruptedException {
        // Java object -> JSON text
        NewMovie up = new NewMovie("Up", 2009, List.of("Animation", "Adventure"), "Pete Docter", 8.3,
                "A widower ties thousands of balloons to his house and flies off to South America.");
        String json = gson.toJson(up);
        System.out.println("Sending: " + json);

        // Try 1: no Content-Type header, so the server doesn't know the body is JSON
        HttpRequest withoutHeader = HttpRequest.newBuilder(URI.create(BASE_URL + "/movies"))
                .POST(BodyPublishers.ofString(json))
                .build();
        HttpResponse<String> first = client.send(withoutHeader, BodyHandlers.ofString());
        System.out.println("Try 1: " + first.statusCode() + " " + first.body());

        // Try 2: the same request, plus the header
        HttpRequest withHeader = HttpRequest.newBuilder(URI.create(BASE_URL + "/movies"))
                .header("Content-Type", "application/json")
                .POST(BodyPublishers.ofString(json))
                .build();
        HttpResponse<String> second = client.send(withHeader, BodyHandlers.ofString());
        System.out.println("Try 2: " + second.statusCode());
        System.out.println("Location: " + second.headers().firstValue("Location").orElse("none"));

        // JSON text -> Java object: the server sent back the new movie, with its id
        Movie created = gson.fromJson(second.body(), Movie.class);
        System.out.println("Created: " + created);
    }
}
```

<details>
<summary>Click to see expected output</summary>

```
Sending: {"title":"Up","year":2009,"genres":["Animation","Adventure"],"director":"Pete Docter","rating":8.3,"description":"A widower ties thousands of balloons to his house and flies off to South America."}
Try 1: 415 {
  "error": "Send the body as JSON with the header Content-Type: application/json"
}
Try 2: 201
Location: /api/movies/11
Created: Movie[id=11, title=Up, year=2009, genres=[Animation, Adventure], director=Pete Docter, rating=8.3, description=A widower ties thousands of balloons to his house and flies off to South America.]
```
</details>

This is a practice API, so the new movie isn't really saved: a GET for `/api/movies/11` gives `404`. A real API would store it.

### DIY Exercise

In a class `Diy5`:

1. POST a movie of your choice. Read the response into a `Movie`, then print its `id` and the `Location` header.
2. POST a movie with the year 1700 and the director set to `null`. Print the status code and the body. (Gson leaves out fields that are `null`, so the director isn't sent at all.)
3. POST the text `not json`, with the `Content-Type: application/json` header. What happens?

<details>
<summary>Click to see expected output</summary>

```
201: new id 11 at /api/movies/11
400: {
  "error": "year is required and must be a whole number from 1888 to 2100; director is required and must be text"
}
400: {
  "error": "The request body is not valid JSON"
}
```
</details>

## 6. Changing and Deleting with PUT, PATCH and DELETE

### Learning Objective

Update and delete items, and know when to use PUT and when to use PATCH.

### Explanation

| Request | Body | What it does |
|---|---|---|
| `PUT /api/movies/7` | the whole movie | Replaces movie 7. Every required field must be there |
| `PATCH /api/movies/7` | only the fields to change | Changes those fields and keeps the rest |
| `DELETE /api/movies/7` | none | Removes movie 7 |

`HttpRequest.Builder` has `.GET()`, `.POST(...)`, `.PUT(...)` and `.DELETE()`, but no `.PATCH(...)`. For PATCH, or any other method, use `.method("PATCH", body)`.

To send only a few fields you don't need a record: `gson.toJson(Map.of("rating", 9.1))` gives `{"rating":9.1}`.

### Code Example

```java
// File: UpdateDemo.java
package ie.atu.restapi;

import com.google.gson.Gson;
import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpRequest.BodyPublishers;
import java.net.http.HttpResponse;
import java.net.http.HttpResponse.BodyHandlers;
import java.util.List;
import java.util.Map;

public class UpdateDemo {
    private static final String BASE_URL = "https://serverless-movies-api.vercel.app/api";
    private static final HttpClient client = HttpClient.newHttpClient();
    private static final Gson gson = new Gson();

    public static void main(String[] args) throws IOException, InterruptedException {
        URI matrix = URI.create(BASE_URL + "/movies/7");

        // PUT replaces the whole movie, so send every field
        NewMovie replacement = new NewMovie("The Matrix", 1999, List.of("Action", "Sci-Fi"),
                "Lana Wachowski, Lilly Wachowski", 8.9, "A hacker finds out that his world is a computer simulation.");
        HttpRequest put = HttpRequest.newBuilder(matrix)
                .header("Content-Type", "application/json")
                .PUT(BodyPublishers.ofString(gson.toJson(replacement)))
                .build();
        send(put);

        // PATCH changes only the fields you send. There is no .PATCH() method, so use .method()
        String changes = gson.toJson(Map.of("rating", 9.1));
        HttpRequest patch = HttpRequest.newBuilder(matrix)
                .header("Content-Type", "application/json")
                .method("PATCH", BodyPublishers.ofString(changes))
                .build();
        send(patch);

        // DELETE has no body
        HttpRequest delete = HttpRequest.newBuilder(matrix).DELETE().build();
        send(delete);

        // Did any of that last? Ask for movie 7 again
        HttpRequest get = HttpRequest.newBuilder(matrix).build();
        Movie movie = gson.fromJson(client.send(get, BodyHandlers.ofString()).body(), Movie.class);
        System.out.println("Movie 7 is still " + movie.title() + ", rated " + movie.rating());
    }

    // Sends any request and prints the method, path, status code and body
    private static void send(HttpRequest request) throws IOException, InterruptedException {
        HttpResponse<String> response = client.send(request, BodyHandlers.ofString());
        System.out.println(request.method() + " " + request.uri().getPath() + " -> " + response.statusCode());
        System.out.println(response.body());
    }
}
```

<details>
<summary>Click to see expected output</summary>

```
PUT /api/movies/7 -> 200
{
  "id": 7,
  "title": "The Matrix",
  "year": 1999,
  "genres": [
    "Action",
    "Sci-Fi"
  ],
  "director": "Lana Wachowski, Lilly Wachowski",
  "rating": 8.9,
  "description": "A hacker finds out that his world is a computer simulation."
}
PATCH /api/movies/7 -> 200
{
  "id": 7,
  "title": "The Matrix",
  "year": 1999,
  "genres": [
    "Action",
    "Sci-Fi"
  ],
  "director": "Lana Wachowski, Lilly Wachowski",
  "rating": 9.1,
  "description": "A hacker discovers that the world he knows is a computer simulation and joins a rebellion against the machines that run it."
}
DELETE /api/movies/7 -> 200
{
  "message": "Movie 7 deleted"
}
Movie 7 is still The Matrix, rated 8.7
```
</details>

PUT replaced the whole movie, including the description. PATCH changed only the rating and kept the rest. The last GET shows the real movie 7, unchanged, because this practice API saves nothing.

### DIY Exercise

In a class `Diy6`:

1. PATCH movie 2 to change two fields: its genres and its description. Read the response into a `Movie` and print both fields.
2. PUT movie 3 with only a title, `{"title": "Batman"}`. Why is that a `400`, when the same body would be fine in a PATCH?
3. Send a DELETE to `/api/movies` (the whole list, not one movie). Print the status code and the `Allow` header. What does the header tell you?

<details>
<summary>Click to see expected output</summary>

```
200: [Crime, Drama, Classic] / A crime family's ageing head hands control to his reluctant son.
400: {
  "error": "year is required and must be a whole number from 1888 to 2100; director is required and must be text"
}
405: Allow = GET, POST, OPTIONS
```
</details>

The `Allow` header lists the methods that the URL accepts. You can delete one movie, but not the whole list.

## 7. When Things Go Wrong

### Learning Objective

Tell apart the two kinds of failure, an error response and no response at all, and handle each one.

### Explanation

| What happens | What Java does |
|---|---|
| The server answers with an error, such as `404` or `500` | Nothing special: `send` returns and you check `statusCode()` |
| The URL isn't valid, for example it has a space in it | `URI.create` throws `IllegalArgumentException` |
| The server can't be reached: no network, or no such host | `send` throws an `IOException`, often a `ConnectException` |
| The response takes longer than your time limit | `send` throws `HttpTimeoutException`, which is a kind of `IOException` |
| The thread is interrupted while it waits | `send` throws `InterruptedException` |

Without a time limit, `send` can wait a very long time for a slow server. Set one on the request with `.timeout(Duration.ofSeconds(10))`.

Two rules for the `catch` blocks:

- **Catch the more specific exception first.** `HttpTimeoutException` is a subclass of `IOException`, so its `catch` must come first. The other way round, the compiler rejects it as unreachable.
- **Don't swallow `InterruptedException`.** Call `Thread.currentThread().interrupt()`, so the code that stopped the thread can tell.

### Code Example

```java
// File: ErrorDemo.java
package ie.atu.restapi;

import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.net.http.HttpResponse.BodyHandlers;
import java.net.http.HttpTimeoutException;
import java.time.Duration;

public class ErrorDemo {
    private static final HttpClient client = HttpClient.newHttpClient();

    public static void main(String[] args) {
        String api = "https://serverless-movies-api.vercel.app/api";
        fetch(api + "/movies/1", Duration.ofSeconds(10));                // works
        fetch(api + "/movies/99", Duration.ofSeconds(10));               // a 404 is still a response
        fetch(api + "/movies?search=dark knight", Duration.ofSeconds(10)); // a space in the URL
        fetch("https://no-such-server.invalid/api", Duration.ofSeconds(10)); // the server doesn't exist
        fetch(api + "/movies", Duration.ofMillis(1));                     // far too short a time limit
    }

    private static void fetch(String url, Duration timeLimit) {
        try {
            HttpRequest request = HttpRequest.newBuilder(URI.create(url))
                    .timeout(timeLimit)
                    .build();
            HttpResponse<String> response = client.send(request, BodyHandlers.ofString());
            System.out.println("Got a response: " + response.statusCode());
        } catch (IllegalArgumentException e) {
            System.out.println("Bad URL: " + e.getMessage());
        } catch (HttpTimeoutException e) {      // a kind of IOException, so it must come first
            System.out.println("Too slow: " + e.getMessage());
        } catch (IOException e) {
            System.out.println("Network problem: " + e);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt(); // put the interrupt flag back for whoever stopped us
            System.out.println("Interrupted");
        }
    }
}
```

<details>
<summary>Click to see expected output</summary>

```
Got a response: 200
Got a response: 404
Bad URL: Illegal character in query at index 63: https://serverless-movies-api.vercel.app/api/movies?search=dark knight
Network problem: java.net.ConnectException
Too slow: HTTP connect timed out
```
</details>

The `.invalid` domain is reserved, so `no-such-server.invalid` can never exist. The timeout message may say `request timed out` instead, depending on how far the request got in 1 millisecond.

### DIY Exercise

In a class `Diy7`, write a method `static Optional<String> tryGet(String url)` that never throws:

- If the status code is 200, it returns the body inside an `Optional`.
- For any other status code, and for every exception, it returns `Optional.empty()`.
- It gives up after five seconds.

Test it with these four URLs. For each one, print the length of the body, or `nothing`:

- `https://serverless-movies-api.vercel.app/api/genres/2`
- `https://serverless-movies-api.vercel.app/api/genres/20`
- `https://serverless-movies-api.vercel.app/api/genres/two words`
- `https://no-such-server.invalid`

<details>
<summary>Click to see expected output</summary>

```
https://serverless-movies-api.vercel.app/api/genres/2 -> 124 characters
https://serverless-movies-api.vercel.app/api/genres/20 -> nothing
https://serverless-movies-api.vercel.app/api/genres/two words -> nothing
https://no-such-server.invalid -> nothing
```
</details>

## 8. A Reusable MoviesClient Class

### Learning Objective

Put all the HTTP and JSON code in one class, so that the rest of your program works with `Movie` objects and a single custom exception.

### Explanation

Every program so far has repeated the same steps: build a request, send it, check the status, parse the JSON and catch the exceptions. That code belongs in one place. A **client class** hides the HTTP behind ordinary Java methods:

```mermaid
sequenceDiagram
    participant P as Your program
    participant M as MoviesClient
    participant S as Movies API
    P->>M: getMovie(6)
    M->>S: GET /api/movies/6
    S-->>M: 200 OK, with JSON
    M-->>P: returns a Movie
    P->>M: getMovie(99)
    M->>S: GET /api/movies/99
    S-->>M: 404 Not Found, with an error message
    M-->>P: throws ApiException
```

This is encapsulation. Code that calls `getMovie(6)` doesn't know, or need to know, that HTTP and JSON are underneath. If the API changes, you fix one class.

`MoviesClient` has one private `send` method that turns every kind of failure into one checked exception, `ApiException`, which carries the status code. It reads the error body, `{"error": "..."}`, with a tiny record, `ApiError`.

### Code Example

```java
// File: ApiError.java
package ie.atu.restapi;

// The body the API sends with an error, e.g. {"error": "Movie 99 not found"}
public record ApiError(String error) {
}
```

```java
// File: ApiException.java
package ie.atu.restapi;

// Thrown by MoviesClient when a request fails
public class ApiException extends Exception {
    private static final long serialVersionUID = 1L;   // Exceptions are Serializable (Week 10)
    private final int status;

    // The server answered with an error status, e.g. 404
    public ApiException(int status, String message) {
        super(message);
        this.status = status;
    }

    // No response arrived at all, e.g. no network. The status is 0
    public ApiException(String message, Throwable cause) {
        super(message, cause);
        this.status = 0;
    }

    public int getStatus() {
        return status;
    }
}
```

```java
// File: MoviesClient.java
package ie.atu.restapi;

import com.google.gson.Gson;
import com.google.gson.JsonSyntaxException;
import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpRequest.BodyPublishers;
import java.net.http.HttpResponse;
import java.net.http.HttpResponse.BodyHandlers;
import java.time.Duration;
import java.util.List;

// Talks to the Movies API, so the rest of the program only sees Movie objects
public class MoviesClient {
    private static final String BASE_URL = "https://serverless-movies-api.vercel.app/api";

    private final HttpClient client = HttpClient.newHttpClient();
    private final Gson gson = new Gson();

    public Movie getMovie(int id) throws ApiException {
        String json = send(request("/movies/" + id).GET());
        return gson.fromJson(json, Movie.class);
    }

    public List<Movie> getMovies() throws ApiException {
        return getMovies("");
    }

    // query is a query string without the ?, e.g. "genre=Drama&sortBy=year"
    public List<Movie> getMovies(String query) throws ApiException {
        String path = query.isEmpty() ? "/movies" : "/movies?" + query;
        String json = send(request(path).GET());
        return List.of(gson.fromJson(json, Movie[].class));
    }

    public Movie createMovie(NewMovie movie) throws ApiException {
        String json = send(request("/movies")
                .header("Content-Type", "application/json")
                .POST(BodyPublishers.ofString(gson.toJson(movie))));
        return gson.fromJson(json, Movie.class);
    }

    // Starts a request for a path, with a time limit
    private HttpRequest.Builder request(String path) {
        return HttpRequest.newBuilder(URI.create(BASE_URL + path))
                .timeout(Duration.ofSeconds(10));
    }

    // Sends the request and returns the body, or throws ApiException if anything goes wrong
    private String send(HttpRequest.Builder builder) throws ApiException {
        try {
            HttpResponse<String> response = client.send(builder.build(), BodyHandlers.ofString());
            if (response.statusCode() >= 400) {
                throw new ApiException(response.statusCode(), errorMessage(response.body()));
            }
            return response.body();
        } catch (IOException e) {
            throw new ApiException("Network problem: " + e.getMessage(), e);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            throw new ApiException("Interrupted while waiting for the server", e);
        }
    }

    // The API puts its error message in {"error": "..."}; anything else, we use the body as it is
    private String errorMessage(String body) {
        try {
            ApiError error = gson.fromJson(body, ApiError.class);
            if (error != null && error.error() != null) {
                return error.error();
            }
        } catch (JsonSyntaxException e) {
            // not JSON, e.g. a plain-text page from the hosting service
        }
        return body;
    }
}
```

```java
// File: ClientDemo.java
package ie.atu.restapi;

import java.util.List;

public class ClientDemo {
    public static void main(String[] args) {
        MoviesClient movies = new MoviesClient();
        try {
            Movie inception = movies.getMovie(6);
            System.out.println("Movie 6: " + inception.title());

            List<Movie> crime = movies.getMovies("genre=Crime&sortBy=year");
            System.out.println("Crime films, oldest first:");
            for (Movie m : crime) {
                System.out.println("  " + m.year() + "  " + m.title());
            }

            Movie missing = movies.getMovie(99);   // throws ApiException
            System.out.println("You won't see this: " + missing);
        } catch (ApiException e) {
            System.out.println("Error " + e.getStatus() + ": " + e.getMessage());
        }
    }
}
```

<details>
<summary>Click to see expected output</summary>

```
Movie 6: Inception
Crime films, oldest first:
  1972  The Godfather
  1990  Goodfellas
  1994  Pulp Fiction
  2008  The Dark Knight
Error 404: Movie 99 not found
```
</details>

Things to notice:

- `getMovies()` and `getMovies(String query)` are overloaded. The first one calls the second with an empty query.
- `request(...)` returns an `HttpRequest.Builder`, so each public method can add its own method, headers and body before `send` builds the request.
- `ApiException` has a `serialVersionUID` because every `Exception` is `Serializable`, which you met in the serialization lab.

### DIY Exercise

1. Add three methods to `MoviesClient`:
   - `List<Genre> getGenres()`
   - `Movie updateRating(int id, double rating)`, which sends a PATCH
   - `String deleteMovie(int id)`, which returns the server's message, such as `Movie 4 deleted`. **Hint**: read the body into a small record with one field, `message`.
2. In a class `Diy8`, call each method and print what it returns.
3. `getMovie(0)` and `updateRating(1, 11)` should both throw an `ApiException` with status 400. Catch them and print the status and the message.

<details>
<summary>Click to see expected output</summary>

```
9 genres, the first is Action
Updated: 9.5
Movie 4 deleted
Error 400: Movie ID must be a positive whole number, but got "0"
Error 400: rating must be a number from 0 to 10
```
</details>

## 9. Streams over API Data

### Learning Objective

Use streams on a `List<Movie>` from the API, and decide when to filter on the server and when to filter in Java.

### Explanation

Once the JSON is a `List<Movie>`, it's ordinary Java data, and everything from the streams lab works on it.

There are two ways to get "the movies rated 8.9 or more, best first":

- **On the server**: `getMovies("minRating=8.9&sortBy=rating&order=desc")`. Less data crosses the network, which matters when a list has millions of items.
- **In Java**: download the list once, then use a stream. You can use any rule you like, not only the parameters the API offers, and each new question needs no new request.

### Code Example

```java
// File: StreamsDemo.java
package ie.atu.restapi;

import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;
import java.util.stream.Collectors;

public class StreamsDemo {
    public static void main(String[] args) {
        MoviesClient movies = new MoviesClient();
        try {
            // Client side: download everything once, then filter and sort in Java
            List<Movie> all = movies.getMovies();
            List<String> clientSide = all.stream()
                    .filter(m -> m.rating() >= 8.9)
                    .sorted(Comparator.comparingDouble(Movie::rating).reversed())
                    .map(Movie::title)
                    .toList();
            System.out.println("Filtered in Java:       " + clientSide);

            // Server side: ask the API to filter and sort for us
            List<String> serverSide = movies.getMovies("minRating=8.9&sortBy=rating&order=desc").stream()
                    .map(Movie::title)
                    .toList();
            System.out.println("Filtered by the server: " + serverSide);
            System.out.println("Same result? " + clientSide.equals(serverSide));

            // Things the API can't do for us
            double average = all.stream().mapToDouble(Movie::rating).average().orElse(0);
            System.out.printf("Average rating: %.2f%n", average);

            Map<String, Long> perGenre = all.stream()
                    .flatMap(m -> m.genres().stream())
                    .collect(Collectors.groupingBy(genre -> genre, TreeMap::new, Collectors.counting()));
            System.out.println("Movies per genre: " + perGenre);
        } catch (ApiException e) {
            System.out.println("Error " + e.getStatus() + ": " + e.getMessage());
        }
    }
}
```

<details>
<summary>Click to see expected output</summary>

```
Filtered in Java:       [The Shawshank Redemption, The Godfather, The Dark Knight, Pulp Fiction, The Lord of the Rings: The Return of the King]
Filtered by the server: [The Shawshank Redemption, The Godfather, The Dark Knight, Pulp Fiction, The Lord of the Rings: The Return of the King]
Same result? true
Average rating: 8.89
Movies per genre: {Action=3, Adventure=2, Biography=1, Crime=4, Drama=8, Fantasy=1, Romance=1, Sci-Fi=3, Thriller=1}
```
</details>

Both ways give the same list. The last two results can only be worked out in Java, because the API has no parameter for an average or a count per genre.

### DIY Exercise

In a class `Diy9`, download all the movies once, then use streams to find:

1. The average rating of the films from the 1990s
2. The director with the most films in the list, and how many. **Hint**: `Collectors.groupingBy(Movie::director, Collectors.counting())` gives you a `Map` from each director to their number of films. To find the biggest count, stream the map's `entrySet()` and use `.max(Map.Entry.comparingByValue())`: the entry it gives back has `getKey()` (the director) and `getValue()` (the count).
3. Every genre, once each, sorted and joined with commas
4. The oldest film

<details>
<summary>Click to see expected output</summary>

```
Average rating of 1990s films: 8.88
Director with the most films: Christopher Nolan (3)
Genres: Action, Adventure, Biography, Crime, Drama, Fantasy, Romance, Sci-Fi, Thriller
Oldest: The Godfather (1972)
```
</details>

## 10. Saving API Data to a File

### Learning Objective

Save API data as a JSON file, read it back, and compare JSON with Java's own serialization.

### Explanation

In the serialization lab you saved objects with `ObjectOutputStream`. That writes a binary format that only Java can read. JSON is text, so:

- you can open the file and read it yourself,
- programs in any language can read it,
- an old file still loads after you add a field to your record.

`gson.toJson(...)` gives you the text and `Files.writeString(...)` saves it. A `Gson` made with `new GsonBuilder().setPrettyPrinting().create()` adds line breaks and indents, so the file is easy to read.

```mermaid
graph TD
    A[Movies API] -->|JSON| B["List of Movie objects"]
    B -->|"gson.toJson, then Files.writeString"| C["resources/nolan.json"]
    C -->|"Files.readString, then gson.fromJson"| D["Movie[] again"]
```

### Code Example

```java
// File: SaveDemo.java
package ie.atu.restapi;

import com.google.gson.Gson;
import com.google.gson.GsonBuilder;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;

public class SaveDemo {
    public static void main(String[] args) {
        MoviesClient movies = new MoviesClient();
        Gson gson = new GsonBuilder().setPrettyPrinting().create();   // indented JSON is easier to read
        Path file = Path.of("resources", "nolan.json");

        try {
            // 1. Download some movies and save them as JSON text
            List<Movie> nolan = movies.getMovies("search=nolan&sortBy=year");
            Files.createDirectories(file.getParent());
            Files.writeString(file, gson.toJson(nolan));
            System.out.println("Saved " + nolan.size() + " movies to " + file);

            // 2. Read them back from the file: no network needed this time
            Movie[] fromFile = gson.fromJson(Files.readString(file), Movie[].class);
            for (Movie m : fromFile) {
                System.out.println("  " + m.year() + "  " + m.title());
            }
        } catch (ApiException | IOException e) {
            System.out.println("Something went wrong: " + e.getMessage());
        }
    }
}
```

<details>
<summary>Click to see expected output</summary>

```
Saved 3 movies to resources/nolan.json
  2008  The Dark Knight
  2010  Inception
  2014  Interstellar
```
</details>

Open `resources/nolan.json` in VS Code to see the file.

### DIY Exercise

Build a simple cache, so your program still works when the network doesn't. In a class `Diy10`:

1. Write a method `static List<Movie> loadMovies()`.
2. If the file `resources/movies.json` exists (use `Files.exists`), read the movies from it.
3. If it doesn't, download all the movies with a `MoviesClient`, save them to the file and return them.
4. Print which of the two happened. Run the program twice: the first run should download, and the second should read the file.

<details>
<summary>Click to see expected output</summary>

```
First run:
Downloading from the API and saving to resources/movies.json
10 movies, the first is The Shawshank Redemption

Second run:
Reading resources/movies.json
10 movies, the first is The Shawshank Redemption
```
</details>

## 11. Try This at Home: What's On in Irish Cinemas

### Learning Objective

Read nested JSON: an object that holds an array of objects.

### Explanation

`/api/boxoffice` lists the 10 most popular films showing in Irish cinemas this week. A scheduled job refreshes it from The Movie Database (TMDB) every Monday. Its shape is different from `/api/movies`, because the list sits *inside* an object:

```json
{
  "lastUpdated": "2026-12-15T16:42:51.479Z",
  "region": "Ireland",
  "source": "The Movie Database (TMDB)",
  "movies": [
    { "rank": 1, "title": "...", "runtime": 152, ... },
    { "rank": 2, "title": "...", "runtime": 159, ... }
  ]
}
```

To read it, nest your records the same way: a `BoxOffice` record that holds a `List<BoxOfficeMovie>`. Gson fills in the list for you, because a record component keeps its full generic type.

### Code Example

```java
// File: BoxOfficeMovie.java
package ie.atu.restapi;

import java.util.List;

// One film from /api/boxoffice. Gson skips the JSON fields we leave out, such as popularity
public record BoxOfficeMovie(int rank, String title, String releaseDate, List<String> genres,
                             String director, double rating, int runtime) {
}
```

```java
// File: BoxOffice.java
package ie.atu.restapi;

import java.util.List;

// The whole /api/boxoffice response: a JSON object that holds a JSON array of films
public record BoxOffice(String lastUpdated, String region, String source, List<BoxOfficeMovie> movies) {
}
```

```java
// File: BoxOfficeDemo.java
package ie.atu.restapi;

import com.google.gson.Gson;
import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse.BodyHandlers;

public class BoxOfficeDemo {
    public static void main(String[] args) throws IOException, InterruptedException {
        HttpClient client = HttpClient.newHttpClient();
        HttpRequest request = HttpRequest.newBuilder(
                URI.create("https://serverless-movies-api.vercel.app/api/boxoffice")).build();
        String json = client.send(request, BodyHandlers.ofString()).body();

        BoxOffice boxOffice = new Gson().fromJson(json, BoxOffice.class);
        System.out.println("In cinemas in " + boxOffice.region() + ", updated " + boxOffice.lastUpdated().substring(0, 10));
        for (BoxOfficeMovie m : boxOffice.movies()) {
            System.out.printf("%2d  %-42s %3d min  %s%n", m.rank(), m.title(), m.runtime(), m.genres());
        }
        System.out.println("Data from " + boxOffice.source());
    }
}
```

The list changes every week, so your films will be different from these:

<details>
<summary>Click to see expected output</summary>

```
In cinemas in Ireland, updated 2026-12-15
 1  Avengers: Doomsday                         152 min  [Science Fiction, Action, Adventure]
 2  The Hunger Games: Sunrise on the Reaping   159 min  [Science Fiction, Action, Adventure]
 3  How to Rob a Bank                          126 min  [Action, Crime, Thriller]
 4  Scene                                      149 min  [Comedy, Thriller]
 5  You Can See Everything                     175 min  [Documentary]
 6  Ghost Soldier                               90 min  [Action, Thriller]
 7  Ramayana: Rise of a Legend                 195 min  [Action, Adventure, Fantasy, Drama]
 8  Hexed                                      103 min  [Animation, Adventure, Fantasy, Family, Comedy]
 9  Godzilla Minus Zero                        135 min  [Science Fiction, Horror, Action]
10  Ebenezer                                   115 min  [Fantasy, Comedy]
Data from The Movie Database (TMDB)
```
</details>

This lab uses TMDB data but is not endorsed or certified by TMDB.

### DIY Exercise

1. Print the longest film and its runtime.
2. Print the films rated 7.5 or higher, best first.
3. `/api/boxoffice/1` returns only the number 1 film. Read it into a `BoxOfficeMovie`.
4. Add `posterUrl` to `BoxOfficeMovie`, print the poster link for the number 1 film and open it in your browser.

## 12. Try This at Home: A GitHub User Inspector

### Learning Objective

Call a real public API, and use `@SerializedName` when the JSON names don't match your Java names.

### Explanation

GitHub's API writes its JSON names in snake_case, such as `public_repos` and `created_at`, but Java names use camelCase. Gson matches names exactly, so a field called `publicRepos` would stay at `0`. The annotation `@SerializedName("public_repos")` tells Gson which JSON name to use for that field.

Without a token, GitHub allows 60 requests an hour from each IP address. The response header `x-ratelimit-remaining` tells you how many you have left. When they run out, you get `403` or `429`.

### Code Example

```java
// File: GitHubUser.java
package ie.atu.restapi;

import com.google.gson.annotations.SerializedName;

// A GitHub user. GitHub's JSON names use snake_case, so we map them to Java names
public record GitHubUser(String login,
                         String name,
                         @SerializedName("public_repos") int publicRepos,
                         int followers,
                         @SerializedName("created_at") String createdAt) {
}
```

```java
// File: GitHubInspector.java
package ie.atu.restapi;

import com.google.gson.Gson;
import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.net.http.HttpResponse.BodyHandlers;

public class GitHubInspector {
    public static void main(String[] args) throws IOException, InterruptedException {
        HttpClient client = HttpClient.newHttpClient();
        HttpRequest request = HttpRequest.newBuilder(URI.create("https://api.github.com/users/octocat"))
                .header("Accept", "application/vnd.github+json")
                .build();
        HttpResponse<String> response = client.send(request, BodyHandlers.ofString());

        System.out.println("Status: " + response.statusCode());
        System.out.println("Requests left this hour: "
                + response.headers().firstValue("x-ratelimit-remaining").orElse("unknown"));

        if (response.statusCode() == 200) {
            GitHubUser user = new Gson().fromJson(response.body(), GitHubUser.class);
            System.out.println(user.login() + " (" + user.name() + ")");
            System.out.println("Public repos: " + user.publicRepos());
            System.out.println("Followers: " + user.followers());
            System.out.println("Joined: " + user.createdAt().substring(0, 10));
        }
    }
}
```

GitHub's numbers change over time, so yours will be different:

<details>
<summary>Click to see expected output</summary>

```
Status: 200
Requests left this hour: 58
octocat (The Octocat)
Public repos: 8
Followers: 25620
Joined: 2011-01-25
```
</details>

### DIY Exercise

1. Ask for a username with a `Scanner` and inspect that user. Try your own username.
2. Handle a username that doesn't exist: GitHub answers `404`.
3. Add `location`, `bio` and `html_url` (as `htmlUrl`) to `GitHubUser`.
4. Remove the `@SerializedName` annotations. Instead, create Gson with `new GsonBuilder().setFieldNamingPolicy(FieldNamingPolicy.LOWER_CASE_WITH_UNDERSCORES).create()`. Does every field still work?

## Summary

- `HttpClient` sends an `HttpRequest` and returns an `HttpResponse` with a status code, headers and a body.
- The method says what to do: GET reads, POST creates, PUT replaces, PATCH changes part and DELETE removes. The status code says how it went.
- An error status is a normal response, so always check `statusCode()`. An exception means that no response arrived at all.
- Gson turns JSON into records with `fromJson`, and records into JSON with `toJson`. The names must match, or you use `@SerializedName`.
- A client class keeps the HTTP and JSON code in one place, so the rest of your program deals in objects and one exception.

End of Lab
---
