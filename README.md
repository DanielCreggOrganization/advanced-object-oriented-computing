# Advanced Object Oriented Computing

Module 8977, Atlantic Technological University, January to April 2027.

This repository holds every lab for the module, one folder per week. Everything is here from day one, so you can read ahead or catch up at any time. Lecture slides, videos and announcements are on [Moodle](https://vlegalwaymayo.atu.ie/course/view.php?id=17180).

You don't copy this repository. You do your labs in your own **AOOC workspace** (see [Getting started](#getting-started)), and a read-only copy of this repository appears inside it, in a folder called `course`.

## Schedule

| Week | Dates | Topic | Lab | Assessment |
|:---:|---|---|---|---|
| 1 | 18 Jan - 24 Jan | Introduction | [Set up your workspace](#getting-started) | |
| 2 | 25 Jan - 31 Jan | Lambda Expressions | [Lambda Expressions lab](week02-lambda-expressions/) | |
| 3 | 01 Feb - 07 Feb | Collections | No lab (St. Brigid's Day) | |
| 4 | 08 Feb - 14 Feb | Collections | [Collections lab](week04-collections/) | |
| 5 | 15 Feb - 21 Feb | MCQ1 study guide | | MCQ1 (33.3%), in the lab slot |
| 6 | 22 Feb - 28 Feb | Exceptions | [Exceptions lab](week06-exceptions/) | |
| 7 | 01 Mar - 07 Mar | I/O | [I/O lab](week07-io/) | |
| 8 | 08 Mar - 14 Mar | Stream API | [Stream API lab](week08-streams/) | |
| 9 | 15 Mar - 21 Mar | MCQ2 study guide | | MCQ2 (33.3%), in the lab slot |
| | 22 Mar - 04 Apr | Easter break | | |
| 10 | 05 Apr - 11 Apr | Serialization | [Serialization lab](week10-serialization/) | |
| 11 | 12 Apr - 18 Apr | REST APIs and JSON | [REST APIs lab](week11-rest-apis/) ([slides](week11-rest-apis/L11_REST_APIs.pdf)) | |
| 12 | 19 Apr - 25 Apr | MCQ3 study guide | | MCQ3 (33.3%), in the lab slot |

Moodle has the definitive dates. If they ever differ from this table, Moodle is right.

## Getting started

You do every lab in one GitHub Codespace, your **AOOC workspace**. You set it up once, in Week 1, and use it all semester.

1. Open the [aooc-workspace template](https://github.com/DanielCreggOrganization/aooc-workspace).
2. Click **Use this template**, then **Create a new repository**.
   - **Owner:** your own GitHub account.
   - **Repository name:** `aooc-workspace`.
   - Choose **Private**, then click **Create repository**.
3. In your new repository, click **Code**, then **Codespaces**, then **Create codespace on main**.
4. Wait a minute or two while it sets up. If VS Code asks whether you trust the authors of the files, click **Trust**. When it's ready you'll see:
   - a `course` folder with every week's lab instructions (a read-only copy of this repository)
   - a `src` folder, where all your code goes
5. Open `src/ie/atu/testpackage/Main.java` and run it. You should see:

   ```
   Hello, AOOC!
   Java version: 25
   Gson is ready: {"ready":true}
   ```

   Your Java version may be different. Anything from 17 up is fine.

## Each week

1. Go to [github.com/codespaces](https://github.com/codespaces) and open your existing `aooc-workspace` codespace. Don't create a new one.
2. In the `course` folder, open that week's `README.md`. Right-click it and choose **Open Preview** to read it formatted.
3. Each lab names a package to create, such as `ie.atu.lambda` or `ie.atu.restapi`. Create it in `src` and put that lab's code there.
4. When you finish, save your work to GitHub: open **Source Control**, type a message, click **Commit**, then **Sync Changes**.

The `course` folder is refreshed every time your codespace starts, so you always see the latest version of each lab. To pick up a change straight away, run this in the terminal:

```bash
bash .devcontainer/get-course.sh
```

## Keep your work safe

GitHub deletes a codespace that hasn't been used for 30 days. Your code is safe as long as you've committed **and pushed** it (step 4 above). If your codespace is ever deleted, open your `aooc-workspace` repository, create a new codespace, and carry on where you left off.
