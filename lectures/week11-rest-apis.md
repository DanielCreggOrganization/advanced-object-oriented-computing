---
title: "Week 11 lecture: REST APIs and JSON"
---
{% raw %}
<!-- Generated from the lecture deck by Lectures/build/publish.py. Don't edit this page: change the deck's build script and install it again. -->

# Week 11 lecture: REST APIs and JSON

The slide text of the Week 11 lecture deck, REST APIs and JSON. HTTP, JSON, HttpClient and Gson. Lecture: what an API is and where REST comes from, HTTP methods and status codes, JSON, HttpClient, Gson, and what to do when a call fails.

The lab that goes with it: [week11-rest-apis](../week11-rest-apis/).

## Agenda

- **APIs and REST**: What REST stands for, where it comes from, and its rules

- **HTTP**: Methods say what to do; status codes say how it went

- **JSON**: The text format almost every API sends

- **Calling an API from Java**: HttpClient: GET and POST

- **From JSON to Java objects**: Records hold the data; Gson fills them in

- **When things go wrong**: No answer at all, or an error answer

By the end you can call a REST API from Java, check how it went, and turn its JSON into Java objects.

## An API lets one program ask another for data

- **A weather app**: on your phone shows today's rain, but it has no rain sensor of its own.

- **asks a weather service**: another program, running on a server, over the internet.

- **and gets data back**: {"rain": true, "mm": 4}: data for the app to show, not a web page.

An API is a contract, like a Java interface: it says what you can ask for and what comes back, but not how the work is done.

## What does REST stand for?

REST is the style most web APIs follow, the Movies API and GitHub's included.

It isn't a library or a product: it's a set of design rules, and its name is an acronym.

Guess first: what could R, E, S and T stand for?

## REST stands for REpresentational State Transfer

- **REpresentational**: You never get the movie itself, only a representation of it: usually JSON text.

- **Movie 1, stored on the server**: the resource

- **State**: The data as it is right now, such as movie 1's title, year and rating.

```java
{
  "id": 1,
  "title": "The Shawshank Redemption",
  "year": 1994
}
```

- **Transfer**: That representation is sent across the network, over HTTP.

a representation of it: JSON text

Put together: the server transfers a representation of the current state of a thing. Asking for movie 1 gets you its data as JSON, never the movie itself.

## REST comes from Roy Fielding's PhD thesis, in 2000

- **The first website**: goes online, at CERN

- **HTTP is written down**: Fielding co-writes HTTP/1.0 and HTTP/1.1

- **Fielding's PhD thesis**: names REST and explains it

- **Most web APIs**: GitHub, Spotify, the Movies API

- **What he did**: Fielding asked why the Web worked so well, for millions of people at once, and wrote the answer down as a short list of rules. He called that set of rules REST.

- **The thesis**: Architectural Styles and the Design of Network-based Software Architectures. University of California, Irvine, 2000. REST is chapter 5.

Why it matters to you: REST APIs follow the same rules, so once you can use one REST API, you can use most of them.

Sources: R. T. Fielding, PhD dissertation, UC Irvine, 2000; HTTP/1.0 is RFC 1945 (1996) and HTTP/1.1 is RFC 2616 (1999), both with Fielding as an author.

## A REST API follows a few simple rules

- **Every thing has its own URL**: One movie is /api/movies/1; the whole list is /api/movies. The thing a URL names is called a resource.

- **A few standard methods**: GET, POST, PUT, PATCH and DELETE mean the same on every REST API, so you already know what each one does.

- **Stateless**: The server keeps the data, but no memory of you. Each request carries everything needed to answer it.

- **Data travels as text**: Usually JSON, which any language can read: Java, Python or JavaScript.

REST is a style, not a library or a standard. An API that follows these rules is called RESTful.

NEXT   One API call, step by step

## One API call: your program sends a request

- **movies.json**: 1  The Shawshank Redemption 2  The Godfather 3  The Dark Knight

```
GET /api/movies/1 HTTP/1.1
Host: serverless-movies-api.vercel.app
Accept: application/json
```

Your program builds a request. It has a method (GET means read), a URL (which movie) and headers: extra details, such as Accept, the format you want back.

## One API call: the server finds movie 1

- **movies.json**: 1  The Shawshank Redemption 2  The Godfather 3  The Dark Knight

```
GET /api/movies/1 HTTP/1.1
Host: serverless-movies-api.vercel.app
Accept: application/json
```

The request crosses the internet over HTTPS, which is HTTP with encryption. The server reads the method and the URL, and looks up movie 1 in its data.

## One API call: the server sends a response

- **movies.json**: 1  The Shawshank Redemption 2  The Godfather 3  The Dark Knight

```java
HTTP/1.1 200 OK
Content-Type: application/json

{"id": 1, "title": "The Shawshank Redemption",
 "year": 1994, "rating": 9.3, ...}
```

The server sends back a response. It has a status code (200 means it worked), headers (Content-Type says the body is JSON) and the body: the data itself.

## One API call: Gson turns the JSON into an object

- **movies.json**: 1  The Shawshank Redemption 2  The Godfather 3  The Dark Knight

```java
String body = response.body();       // JSON text
Movie movie = gson.fromJson(body, Movie.class);
movie.title();    // "The Shawshank Redemption"
```

To Java, the body is just a String of text. Gson reads that JSON and builds a Movie object, so you can call movie.title() instead of searching the text.

## The method says what to do

Add a new movie; the server picks its id

Replace movie 1: send every field

Change some fields of movie 1

CRUD is Create, Read, Update and Delete: the four things you do to stored data. The URL names the thing; the method says which of the four to do.

## The status code says how it went

- **200 OK: here is what you asked for**: 201 Created: the Location header holds the new movie's URL

- **400 Bad Request: wrong or missing data**: 404 Not Found: no movie with that id 415 Unsupported Media Type: the body isn't marked as JSON

- **500 Internal Server Error: a bug or a crash on the server**: Not your fault: try again later, or tell whoever runs the API

Read the first digit first. 2 means success, 4 means fix your request, 5 means the server has a problem.

Others you will meet: 405 Method Not Allowed, 401 and 403 (you are not allowed), 429 Too Many Requests.

## Which request changes only the rating?

**Question:** You want to change only the rating of movie 7, and leave every other field as it is. Which request do you send?

- A. GET /api/movies/7

- B. PUT /api/movies/7

- C. PATCH /api/movies/7

- D. POST /api/movies/7

**Answer:** C. PATCH changes part of a movie. PUT replaces the whole movie, so you would have to send every field.

## JSON is the text format APIs send

An object becomes a Java object, such as a Movie

```java
{
  "id": 1,
  "title": "The Shawshank Redemption",
  "year": 1994,
  "genres": ["Drama"],
  "rating": 9.3
}
```

An array becomes a List, such as List<String>

Text in quotes becomes a String

A number becomes an int or a double

true or false becomes a boolean

JSON stands for JavaScript Object Notation, but every language reads it. It's only text until a library such as Gson parses it.

## Which Java type fits genres?

**Question:** Which Java type fits the genres field best?

```java
{"title": "Up", "genres": ["Animation", "Family"]}
```

- A. String

- B. List<String>

- C. Map<String, String>

- D. char[]

**Answer:** B. Square brackets mean an array, here an array of strings, so List<String> (or String[]).

## HttpClient sends a request in three steps

```java
HttpClient client = HttpClient.newHttpClient();

HttpRequest request = HttpRequest.newBuilder()
        .uri(URI.create("https://serverless-movies-api.vercel.app/api/movies/1"))
        .build();

HttpResponse<String> response =
        client.send(request, HttpResponse.BodyHandlers.ofString());

System.out.println(response.statusCode());   // 200
System.out.println(response.body());         // the JSON, as a String
```

- **HttpClient**: sends requests for you. Make one and reuse it.

- **HttpRequest**: holds the URL, the method (GET unless you say otherwise) and headers.

- **send()**: waits for the response; BodyHandlers.ofString() gives you the body as a String.

## To send data, add a body and a Content-Type

```java
String json = """
        {"title": "Brooklyn", "year": 2015, "director": "John Crowley"}
        """;

HttpRequest request = HttpRequest.newBuilder()
        .uri(URI.create("https://serverless-movies-api.vercel.app/api/movies"))
        .header("Content-Type", "application/json")
        .POST(HttpRequest.BodyPublishers.ofString(json))
        .build();

HttpResponse<String> response =
        client.send(request, HttpResponse.BodyHandlers.ofString());
```

- **.header(...)**: tells the server the body is JSON. Leave it out: 415.

- **.POST(...)**: sets the method and the body. Bad or missing fields: 400.

- **It worked**: 201 Created, and a Location header with the new movie's URL.

## What does a successful POST send back?

**Question:** Your POST to /api/movies adds the movie. What does a REST API usually send back?

- A. 200 OK, and nothing else

- B. 201 Created, with a Location header

- C. 204 No Content

- D. 302 Found, redirecting to the list

**Answer:** B. 201 Created says a new movie now exists, and the Location header gives its URL, such as /api/movies/11.

## A record is a class that just holds data

Movie.java, as a plain class

```java
public class Movie {
    private final int id;
    private final String title;
    private final int year;
    private final double rating;

    public Movie(int id, String title, int year, double rating) {
        this.id = id;
        this.title = title;
        this.year = year;
        this.rating = rating;
    }

    public int getId() {
        return id;
    }

    // ...three more getters, then equals(),
    // hashCode() and toString()
}
```

```java
record Movie(int id, String title,
             int year, double rating) {}
```

From that one line, Java writes:

- **a constructor: new Movie(2, "The Godfather", 1972, 9.2)**: a getter for each field: movie.title() equals(), hashCode() and toString() final fields: the data can't change once it's made

Why API code uses records: a response is data you read, not change. Write one record per JSON shape, and Gson fills it in for you.

## Gson turns JSON text into Java objects

```java
{"id": 1,
 "title": "The Shawshank Redemption",
 "year": 1994,
 "rating": 9.3}
```

```java
record Movie(int id, String title,
             int year, double rating) {}
```

```java
Gson gson = new Gson();
Movie movie = gson.fromJson(response.body(), Movie.class);      // one movie
Movie[] movies = gson.fromJson(listJson, Movie[].class);        // a JSON array
```

Gson matches by name: the JSON field "title" fills the record's title. A JSON field with no match is skipped, with no error.

Records need Gson 2.10 or later. A field missing from the JSON gets Java's default: 0, false or null.

## What does Gson put in year?

**Question:** The API sends the JSON in the comment. After gson.fromJson(json, Movie.class), what is year?

```java
// the API sends:  {"title": "Up", "releaseYear": 2009}
record Movie(String title, int year) {}
```

- A. 0

- B. 2009

- C. It throws JsonSyntaxException

- D. It doesn't compile

**Answer:** A. 0. Gson matches by name, and no JSON field is called year, so it keeps Java's default. @SerializedName("releaseYear") on the field would link the two names.

## Two kinds of failure, handled two ways

- **No response at all**: No network, a wrong host name, or too slow: send() throws an exception, an IOException.

- **An error response**: 404, 500 and the rest are real answers: no exception. Check statusCode() yourself.

```java
try {
    HttpResponse<String> response = client.send(request, BodyHandlers.ofString());
    if (response.statusCode() == 200) {
        Movie movie = gson.fromJson(response.body(), Movie.class);
    } else {
        System.out.println("The server said " + response.statusCode());
    }
} catch (IOException | InterruptedException e) {
    System.out.println("No response: " + e.getMessage());
}
```

an error response lands here

A slow server can keep you waiting: add .timeout(Duration.ofSeconds(5)) to the request to give up after 5 seconds.

## Which one makes send() throw?

**Question:** Which of these makes client.send(...) throw an exception?

- A. The server answers 404 Not Found

- B. The server answers 500 Internal Server Error

- C. The Wi-Fi is off, so no answer arrives

- D. The server answers 401 Unauthorized

**Answer:** C. No answer means an exception, here a ConnectException, which is an IOException. A 404 or a 500 is still an answer, so send() returns it and you check statusCode().

## Summary

An API lets one program ask another for data. REST (REpresentational State Transfer, Roy Fielding, 2000) is the style most web APIs follow.

The method says what to do: GET, POST, PUT, PATCH, DELETE. The status code says how it went: 2xx worked, 4xx your mistake, 5xx the server's.

JSON is text: objects { } become Java objects, usually records, and arrays [ ] become Lists.

HttpClient sends the request; Gson turns the body into objects, matching field names.

No response throws an exception; an error response is a normal response with a 4xx or 5xx status code.

Try it yourself: GET movie 1 from serverless-movies-api.vercel.app (no key needed) and print its status code and body; turn the body into a Movie record with Gson; then ask for movie 999 and handle the 404.

{% endraw %}
