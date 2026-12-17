# Advanced Object Oriented Computing

This repository holds every lab for the module, one folder per week. Everything is here from day one, so you can read ahead or catch up at any time. Lecture slides, videos and announcements are on the module's Moodle page.

You don't copy this repository. You do every lab in a codespace opened on it (see [Getting started](#getting-started)).

## Weeks

| Week | Topic | Lab |
|:---:|---|---|
| 1 | Introduction | No lab |
| 2 | Lambda Expressions | [Lambda Expressions lab](week02-lambda-expressions/) |
| 3 | Collections | No lab |
| 4 | Collections | [Collections lab](week04-collections/) |
| 5 | Revision | |
| 6 | Exceptions | [Exceptions lab](week06-exceptions/) |
| 7 | I/O | [I/O lab](week07-io/) |
| 8 | Stream API | [Stream API lab](week08-streams/) |
| 9 | Revision | |
| 10 | Serialization | [Serialization lab](week10-serialization/) |
| 11 | REST APIs and JSON | [REST APIs lab](week11-rest-apis/) |
| 12 | Revision | |

## Getting started

You do every lab in your **AOOC codespace**: VS Code with Java ready, running in your browser, opened on this repository. There's nothing to install and nothing to copy. You need a GitHub account.

**Reading this inside your codespace?** Then it's already set up: go to step 3.

To open your codespace, click any **Lab** link on the module's Moodle page, or this button. They all open the same codespace.

[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/DanielCreggOrganization/advanced-object-oriented-computing?quickstart=1)

1. On the GitHub page that opens:
   - The first time, click **Create new codespace**.
   - After that, the same page offers to **Resume** the codespace you already have. Always resume it: don't create a new one.
2. The first time, wait a minute or two while it sets up. If VS Code asks whether you trust the authors of the files, click **Trust**.
3. Open `src/ie/atu/testpackage/Main.java` and run it. You should see:

   ```
   Hello, AOOC!
   Java version: 25
   Gson is ready: {"ready":true}
   ```

   Your Java version may be different. Anything from 17 up is fine.

## Each week

1. Open your codespace from any Lab link on Moodle (or the button above), and resume it.
2. Open that week's folder, such as `week02-lambda-expressions`, and its `README.md`. It opens formatted, diagrams included.
3. Each lab names a package to create, such as `ie.atu.lambda` or `ie.atu.restapi`. Create it in `src` and put that lab's code there.

The lab instructions bring themselves up to date every time your codespace starts, so you always see the latest version. Your own code is never changed. To pick up a change straight away, open the **Terminal** menu (under **☰** in the browser), choose **Run Task**, then **Update labs**.

GitHub Copilot Chat is there if you want to ask it something. Its suggestions as you type are switched off, so the code you write is your own.

## Your work

- Your work stays in your codespace. You don't need to commit or push anything, and you can't push to this repository. If VS Code offers to create a fork, you don't need one.
- A codespace stops by itself after 30 minutes without use, so it doesn't use up your free monthly hours.
- GitHub deletes a codespace that hasn't been opened for 30 days, along with the work in it. Open it at least once a month, and copy anything you want to keep for longer: right-click a file or folder and choose **Download**.
