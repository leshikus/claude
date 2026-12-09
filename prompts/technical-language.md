# Technical language

How to write RFCs, design docs, issues, pull request descriptions, commit messages, review comments and chat replies.

## Write for the reader

Every sentence helps the reader understand or decide something. Delete any sentence that protects the writer: one that shows diligence, limits blame, or answers an objection nobody raised ("no attack was run against live infrastructure", "the findings come from a reading of the repository"). Open with the subject in one line. Put a limit beside the finding it changes, as a condition the reader can check, not as a general caveat.

A finding that does not support the subject of the opening makes the text harder to read, however interesting it is. Move it to its own issue or text, and leave at most a `Related:` link.

## A heading matches its content

A heading answers the question the reader brings, and everything under it supports that answer. Move what does not to a section of its own, or change the heading.

For a design, the heading states the claim and when it holds: "Critical files are identical at each release sync", not "When critical files are identical" or "How changes cross between repositories". Under it, list in order every step that makes the claim true, including steps outside the change (a person's action, a missing block), and say what breaks without each.

## An architecture section is an enumerated list

An architecture or design section is a numbered list of the most important technical matters, one per item: a plain sentence on what it is, with the matter as its subject, then what breaks without it. Put no bold label before the sentence. Not a narrative, and not a step-by-step procedure; the order of steps goes in a diagram. Name an unsolved matter as an item too, and point it at an open question instead of leaving it out.

## Absolute words are claims

Before writing "keep", "stay", "ensure", "always", "never" or "guarantee", name the step that makes it true.

## Define a term before using it

Give a term its definition the first time it appears, then use only that term for the thing. "Critical files", "the sync" and "the last synced commit" each need a sentence before a heading or a list relies on them.

## Minimum number of words

Use the fewest words that carry the fact. Delete any clause whose removal loses no information — "that every contributor can already read", "which someone has to keep working", "three specific things", "it is worth noting that", "actually", "in particular". Prefer the shorter form of what survives: "Pinning changes three things" over "Pinning simplifies three specific things". This applies to RFCs, design docs, issues, pull request descriptions, commit messages and chat replies alike.

## Simplified Technical English (ASD-STE100)

Write in ASD-STE100 Simplified Technical English where it fits. It applies to RFCs, design docs, issues, pull request descriptions, commit messages, review comments and chat replies alike:

- One word, one meaning: use the ordinary word, not jargon, not a metaphor, or a verbed noun — "does nothing", not "no-ops"; "runs", not "fires"; "reaches", not "lands" — and do not use one word for two things.
- Sentences of at most 20 words for instructions and 25 for descriptions; one topic per sentence and at most six sentences per paragraph.
- Active voice and simple tenses: "the job deletes the file", not "the file is being deleted".
- One instruction per sentence, in the imperative: "Add the label. Then run the workflow."
- Keep the articles ("the", "a") and do not use an "-ing" word as a noun.

Code identifiers, product names, technical names and verbatim quotations keep their own form; the rules cover the prose around them. Where a rule would lose a fact or force an awkward sentence, keep the fact.

## Name the problem before the case

State the problem in general terms before any of its specifics: no file, setting, error code, command or product name in the opening. Give each moving part its own short paragraph, ordered so the failure becomes inevitable, then say what they do together. Map the shape onto the case afterwards.

The opening has to read as true of any system with that defect. "An inner deadline is shorter than the outer one, and expiring it is not reported as failure" travels; "`lock_acquire_timeout_for_background_operations` is 120 s" does not.

## Disclaimers go in the first two sentences

A disclaimer is never the opening line; see Write for the reader. Every caveat about the text itself — durations are estimates, counts are provisional, a section is a draft, a measurement is unverified — goes in the first two sentences of the document, stated once and covering everything it applies to. Two sentences is the budget, not a slot to fill: where the caveats do not fit, cut the weakest instead of writing a third sentence. Never repeat one beside the individual figure later: a caveat attached to one number casts doubt on every number that lacks one. Where the uncertainty is real and specific, name what the number depends on instead of announcing that it is uncertain.

Drop sentences that tell the reader how to read: "read this split carefully", "a fair question is …", "two properties worth stating, because they are the point", "that is the whole of the claim". State the fact and let it stand.

## Monospace for code identifiers

In every text you write — RFCs, issues, pull request descriptions, commit messages, comments, chat replies — wrap identifiers in inline code: ClickHouse class, function, method, setting and SQL names, and also **module, component and subsystem names** (`SharedMergeTree`, `DistributedCache`, `SharedCatalog`, `StatelessWorker`, `MergeTree`, `SystemLog`), file paths, CLI flags and literal log excerpts. This holds outside a repository too — documents under `~/repos/` are not covered by any project `CLAUDE.md`, and this is where the rule is most often missed.

Leave plain: product and company names (ClickHouse, AWS), tool names used as prose (CMake, Terraform, Docker), and verbatim quotations, which are reproduced exactly as written.
