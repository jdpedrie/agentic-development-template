# The interview

Every project built from this template begins the same way: an agent asks
the owner what they are building until it can write the answer down. The
project is then generated from the answers ([generate](generate.md)). Code
written before that is a guess about the project, and each later session
guesses differently.

The interview produces one document, the **project brief**, in the owner's
words. Draft it at `scratch/<project>/brief.md` in this repository
(git-ignored) as the interview goes; it becomes
`docs/plan/project-brief.md` in the generated project. Everything else the
project starts with (the specification, the rules, the decision register,
the first plan) is written from it, so a reader can tell what the owner
said from what an agent concluded.

Nothing is created in the project's directory during the interview, and no
code is written.

## Before asking anything

1. **Ask for what already exists**: notes, a pitch, a design document, an
   earlier repository, a product they want to resemble or avoid. Read all
   of it first. A question the material already answers is asked as a
   confirmation ("the notes say X; is that still right?"), not from scratch.
2. **If the project already has code**, read it: its README, its layout,
   its dependencies, its history. Much of the technology topic is then
   answered by the code, and the interview confirms it.
3. **Tell the owner what is about to happen**: the topics below, that it
   takes roughly thirty to sixty minutes of their attention, that they can
   answer "not decided" to anything, and that nothing is built until they
   have read the result.

## How to ask

- **One topic at a time, a few questions per turn.** A wall of twenty
  questions gets twenty thin answers.
- **Open questions first, options second.** Ask "who uses this?" before
  offering a list. Offer options when the owner is choosing between known
  alternatives (a language, a host), and say which you would pick and why.
- **Follow the answer.** The topics are a floor. When an answer mentions a
  partner, a deadline, a regulator or an old system, ask about it then.
- **Ask for an example** whenever an answer is abstract. "A user searches
  the archive" becomes a real person, a real query and what they see.
- **Say it back.** After each topic, restate what you heard in two or three
  sentences and let the owner correct it. Corrections here are the cheapest
  ones the project will ever get.
- **Never fill a gap yourself.** An unanswered question is recorded as open,
  with the default you recommend. It does not become a sentence in the
  brief that the owner never said.
- **Do not argue the design yet.** Note a concern, ask the question it
  raises, and move on. The interview gathers; the specification argues.
- **Match their depth.** An owner who writes code is asked about libraries;
  one who does not is asked what must be true, and the technology choices
  become recommendations for them to approve.

## The topics

Take them in this order. Each lists what must be known by the end, not a
script to read out. The brief has one section per topic.

### 1. The owner

- Who they are, the name the documents should use for them, and their role
  in this project.
- What they know well and what they want explained rather than assumed.
- Who else is involved: other people, other agents, anyone whose approval
  or review is needed.
- How they want to work: how often to be interrupted, what they want to
  approve themselves, how they prefer to review things.

### 2. The project

- Its name, and the directory it lives in or should be created in.
- What it is, in one sentence the owner would say to a stranger.
- The problem it solves, and for whom the problem is real today.
- What exists now: nothing, a prototype, a system being replaced.
- Why it is being built now.

### 3. Users and use cases

- Each kind of user, human or machine.
- Each use case as who does what to get what, with one concrete example.
- Which single use case must work first.
- What a user sees when it fails or has no answer.

### 4. The edges

- What it deliberately does not do, including the obvious things a reader
  would assume it does.
- What it must never do: lose this, expose that, charge twice, act without
  permission. These become the invariants.
- What is expected to change later, and what is fixed.

### 5. Goals

- What is demonstrably true at the first milestone, stated so that someone
  could watch it happen.
- What comes after that, in order.
- Any date that is real, and what makes it real.
- What would make the owner call the project a failure even if it ships.

### 6. Technology

- Languages, frameworks, data stores, queues, model providers: which are
  decided, which are preferences, which are open.
- What the owner has already ruled out, and why.
- Systems it must talk to, and who controls them.
- Where it runs, how a change reaches production, and who operates it.
- What the owner or their team already knows how to run.
- Conventions they already hold: naming, time fields, identifiers, money,
  logging, layout.

The language must be settled before the project is generated, because the
project's checks are bound to it. Everything else here may stay open.

### 7. Data and risk

- What data it holds, whose it is, and how sensitive.
- Whether money moves through it, and where.
- Legal, contractual or policy limits on what it may collect or do.
- Where a wrong answer would be silent and expensive. These become the
  code held at full coverage.

### 8. Rules and constraints

- Rules the owner already has for how work is done: commits, reviews,
  releases, secrets, writing.
- What an agent may do without asking, and what always needs their word.
- The spend that needs approval first (the template's default is about $5).
- Limits on the machines, accounts and budget available.

Then put the template's starting rules in front of them:
`template/docs/guardrails/standing-rules.md`, as a page, section by
section. For each rule: keep, change or delete. Rules they add go in their
words.

## When to stop

Stop when a fresh agent, given only the generated project, could write and
build the first workstream without asking the owner anything they have
already answered. Test it: for each topic, can you state what is known, and
is everything unknown recorded as open with a default? If the owner runs
out of time first, record at the top of the brief where the interview
stopped and which topics were not reached, and ask whether to generate now
or resume later.

## Confirming the brief

1. Write the brief as the interview goes, not from memory afterwards. Use
   the owner's words; mark anything you inferred as an inference; date it.
2. Give the owner the brief as a page they can open, not a file path, and
   ask for corrections.
3. Record their confirmation in the brief with the date. Generation does
   not start before it.

## Mistakes this prevents

- Asking about the stack first. The stack follows from the use cases, the
  data and what the owner can operate.
- Writing a specification from a one-line description and calling the gaps
  "assumptions".
- Recording an agent's recommendation as the owner's decision because they
  did not object.
- Stopping at what the system does and never asking what it must not do.
