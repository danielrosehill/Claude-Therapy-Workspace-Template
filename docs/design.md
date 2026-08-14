# Design notes

Why this template is shaped the way it is. Written for whoever — person or agent — picks it up
cold and wants to change something without breaking the reason it works.

## One workspace, one issue

The alternative — one repo for "my mental health" — fails in a specific way. It accumulates
indefinitely, so opening it becomes a chore; it mixes material that shouldn't be mixed (a work
grievance and a bereavement in the same thread index); and it can never be finished, so it never
gets the retrospective that is often the most useful document in the whole exercise.

Bounding by issue gives you: a frame that can be checked, a scope that can be declined ("that's
a different workspace"), a review that fits in one sitting, and an ending.

The cost is repetition of background. That cost is paid once, in the context layer.

## Three tiers of memory, deliberately separated

| Tier | Lives in | Lifetime | Read by |
| --- | --- | --- | --- |
| Session | `sessions/` | The issue | This workspace |
| Issue | `context/`, `threads/`, `artefacts/` | The issue | This workspace |
| Background | The context store, outside any repo | The person's life | Every workspace |

Material moves upward only, only at close or on explicit request, and only with confirmation.
Nothing moves downward: the store never absorbs an incident, and a workspace never edits the
store's history.

The failure this prevents is the general-purpose personal assistant that knows everything about
you and surfaces the wrong part of it at the wrong moment — the divorce material appearing in
the career workspace because both were in the same undifferentiated memory pool. Scopes and
sensitivity levels are the mechanism; they're only worth anything if reads are actually filtered,
which is why `start-session` names what it loaded.

## Why not the built-in memory feature

Three reasons, in order of weight:

1. **Portability.** A file store can be moved to another model, another tool, another decade. It
   can be read with `cat`. Provider-side memory can be neither exported meaningfully nor
   inspected in place.
2. **Legibility.** The person can see exactly what is known about them, edit a sentence they
   disagree with, and delete an entry. That is a different relationship to a system than "it
   remembers things about you".
3. **Scoping.** Model-managed memory has one pool and no scope filter. This design's central
   safety property — that a workspace loads only its slice — cannot be expressed in it.

This is why `CLAUDE.md` states the prohibition as a rule rather than a preference, and why every
skill that touches durable state repeats it. Negative instructions of this kind decay when
they're stated once, at the top, in a long file.

## Documents over conversation

Everything of value here ends as a file: a session note, a timeline, a thread, a brief. The
conversation is the means. This is not a stylistic preference — it's what makes the work
reviewable by the person later, checkable against itself, and usable by a professional. It's also
the only form in which any of this survives a change of tool.

`for-therapist/` is the point of the arrow. The premise of the whole template is that the
constraint on mental health support is access, that organising your own account is both useful
in itself and cheap, and that the highest-value output of an AI in this domain is a person
walking into a real appointment prepared.

## Register

The skills are written to resist two failure modes that both feel like helpfulness:

- **The counsellor voice** — reflective murmuring, "that sounds really hard", "and how did that
  make you feel". It is a poor imitation of something the tool isn't, and it displaces the thing
  it can actually do.
- **The consultant voice** — action items, frameworks, three options with pros and cons for an
  emotional question.

What's left is: listen properly, write it down accurately, ask the next question, notice what
recurs, and produce documents. That's a narrow role and it's genuinely useful.

## Extending

- New skill: add `.claude/skills/<name>/SKILL.md`, and a row in the CLAUDE.md skills table. Keep
  the *Rules* section — it's where the register lives, and a skill without one drifts.
- New backend for the store: implement the schema in the contract. Nothing in the workspace
  changes.
- Do **not** add: assessment instruments, screening questionnaires, severity scoring, or anything
  that produces a number describing the person. They look rigorous, they are not valid outside
  clinical use, and a number in a handover document distorts the appointment it's carried into.
