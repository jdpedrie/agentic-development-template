# AGENTS.md

Guidance for an AI agent opened in this repository. `CLAUDE.md` is a symlink
to this file.

This repository is a template, not a project. It generates projects: an
agent interviews the person who wants one, then builds the project's
repository from `template/` with everything about that project written in
([README](README.md)). You are here for one of two reasons:

- **Someone wants to start a project**, or bring an existing one under this
  system. That is the bootstrap below, and it is the usual case. If the
  person has not said why they are here, assume this and ask what they are
  building.
- **Someone wants to change the template itself.** Skip to
  [Changing the template](#changing-the-template).

The files in `template/` describe how to work in a generated project.
`template/AGENTS.md` is that project's entry point, not yours.

## Bootstrapping a project

The person you are working with is the project's **owner**: the one whose
word gates production, spend and anything that cannot be undone.

The bootstrap gathers information and encodes it. Its product is a project
directory that holds the concept (who it is for, what it does, what it must
never do, what it is built from, the owner's rules, the first plan) so
completely that a later session can build from that directory alone. The
directory contains nothing of the bootstrap itself.

Three rules hold throughout:

- **No production code.** A request to "just start with the code" is
  answered by finishing the interview faster, not by skipping it.
- **Never fill a gap yourself.** What the owner did not say is recorded as
  an open question with a default, or as your choice under your name.
- **Nothing is generated until the owner has confirmed the brief.**

Tell the owner up front what will happen and how long it takes: about an
hour of their attention for the interview, a page to confirm, then a second
page with the plan.

### 1. Interview the owner

Follow [bootstrap/interview.md](bootstrap/interview.md). Ask for anything
already written and read it first, then take the topics in order, a few
questions at a time, saying back what you heard after each:

1. **The owner**: who they are, what they know, how they want to work.
2. **The project**: its name and where it lives, what it is, the problem,
   what exists now.
3. **Users and use cases**: who does what to get what, with examples, and
   which must work first.
4. **The edges**: what it does not do, and what it must never do.
5. **Goals**: what is demonstrably true at the first milestone, and after.
6. **Technology**: languages, frameworks, stores, hosts, conventions;
   decided, preferred or open; what is ruled out and why.
7. **Data and risk**: what it holds, whether money moves, where a wrong
   answer is silent and expensive.
8. **Rules and constraints**: how work is done, what needs their word, the
   spend threshold, and their keep, change or delete on the template's
   starting rules.

Draft the brief at `scratch/<project>/brief.md` as you go, in their words.

### 2. Get the brief confirmed

Give the owner the brief as a page they can open, not a file path. Record
their corrections and their confirmation, with the date.

### 3. Generate the project

Follow [bootstrap/generate.md](bootstrap/generate.md): copy the payload with
`adopt.py`, write every part of it that is about this project, bind the
checks to the language, and write the first plan. `make docs-check` in the
project fails until every part marked for filling has been written, so the
check, not your judgment, says when generation is complete.

### 4. Hand over

Give the owner one page: what was recorded as theirs, what you decided for
them and where that is listed, which questions are open and the default each
proceeds under, and the first workstream. Their approval of the plan is the
go to build, in the project, under its own `AGENTS.md`.

## Changing the template

The template follows its own rules ([README](README.md#changing-the-template)).
A new check starts with a test that breaks the rule; a rule a check could
hold gets the check in the same change and a row in
`template/docs/guardrails/enforcement.md`.

Before reporting a change as done:

```
python3 template/tools/repocheck/repocheck_test.py
bash tests/e2e.sh
```

- Nothing in `template/` may name a machine path or a particular project,
  or refer to `bootstrap/`, `adopt.py` or this file: a generated project
  stands alone. The end-to-end test fails if it does.
- Text between doubled braces is a placeholder. `adopt.py` fills `PROJECT`,
  `OWNER` and `DATE`. `FILL` marks a passage the generating agent must
  write; a new part of the payload that is about the project rather than
  the system gets one, and a row in the table in `bootstrap/generate.md`.
