---
name: literature-review
version: 2.0.0
description: >-
  Complete literature review skill covering both practical search (Semantic Scholar,
  OpenAlex, Crossref, PubMed via lit_search.py) and the full critical-review
  methodology based on Fernandez (2019). Walks through three stages — Assemble
  (identify & obtain), Arrange (organize & summarize), Assess (evaluate & discover
  gaps) — and helps turn a pile of papers into a properly structured, critically
  argued review. Use whenever the user is working on a literature review, "lit
  review," related-work section, thesis chapter, research proposal, survey paper, or
  annotated bibliography; whenever they ask how to search for / organize / summarize
  / critique academic papers; whenever they want to identify research gaps or
  research questions; or whenever they are reviewing, drafting, or revising any
  section that synthesizes prior academic work.
---

# Literature Review — Search + Critical Methodology

This skill combines **multi-engine academic search** with a **rigorous three-stage critical-review methodology**. It helps a researcher move from "a topic and zero papers" all the way to "a well-structured, critically argued review."

The methodology is based on Fernandez (2019), *Critically reviewing literature: A tutorial for new researchers* (Australasian Marketing Journal 27, 187–196). The core idea: a literature review is **not a list of article summaries**. It is an argument about a *body of work* — what it knows, what it gets wrong, what it has neglected — that positions the user's own research and justifies their research questions.

## The five outcomes a good review must deliver

Keep these in view at every stage. A finished review should:

1. **Demonstrate knowledge** — show familiarity with both classic and recent relevant work, cited accurately.
2. **Identify research gaps** — issues unexamined, mis-studied, or producing inconsistent findings.
3. **Generate specific research questions** — answerable questions for the proposed work, not just a vague purpose.
4. **Position the research** — make explicit which scholarly "conversation" the work joins and how it extends it.
5. **Develop theory** — feed hypotheses (quantitative paradigms) or interpretive frameworks (qualitative paradigms).

If a draft does not visibly do these things, it is a "catalogue," not a review.

## Before anything else: pin down the guiding question

A review must be driven by a **stated, specific question**. Before searching, organizing, or writing, make sure the user can state theirs. It shapes every later decision — what to search, what to include, what to exclude.

Ask the user, if it is not already clear:
- What is the topic, and what specifically about it do you want to understand?
- Is the review a section of an empirical paper/thesis, or a standalone integrative/conceptual review? (This changes how it is organized later — see `references/writing.md`.)
- How mature is the literature? A cohesive, well-studied topic is straightforward to review; an emerging topic with strands scattered across disciplines needs a far wider search.
- Is this a quick **scoping review** (assess the size and relevance of a literature) or a full **systematic/integrative review** (critique and synthesize it)?

## The three-stage method

A review is built in three sequential stages, each with two interrelated steps:

| Stage | Step 1 | Step 2 |
|-------|--------|--------|
| **1. Assemble** | Identify the literature | Obtain the literature |
| **2. Arrange** | Organize the literature | Summarize the literature |
| **3. Assess** | Evaluate the literature | Discover research opportunities |

The stages are presented linearly but the process loops: an article dismissed during Assemble can become important during Assess and need re-reading. Each stage has a dedicated reference file — read the relevant one when the user is working in that stage:

- Stage 1 → `references/assemble.md`
- Stage 2 → `references/arrange.md`
- Stage 3 → `references/assess.md`
- Writing it up → `references/writing.md`

**Do not dump all four reference files at once.** Read only what the current stage needs.

---

## Stage 1 — Assemble: Identify & obtain the literature

Goal: find and acquire the relevant prior research. The two steps are interrelated — an article, once found and read, points to other relevant articles, so identifying and obtaining loop back and forth.

### 1A. Multi-engine academic search (`scripts/lit_search.py`)

The primary tool for fast, broad literature discovery. It searches across four major academic databases with automatic DOI-based deduplication.

**Quick start — search all sources:**
```bash
python3 scripts/lit_search.py search "your topic keywords" --limit 10 --source all
```

**Source selection:**

| Source | Flag | Best for |
|--------|------|----------|
| Semantic Scholar | `s2` | High-quality citation data, TL;DR summaries |
| OpenAlex | `oa` | Fast, comprehensive, good abstracts |
| Crossref | `cr` | Precise DOI-based metadata |
| PubMed | `pm` | Biomedical & life sciences (gold standard) |
| S2 + OA | `both` | Broad coverage with deduplication |
| All four | `all` | Maximum coverage (default choice) |

**Targeted searches:**
```bash
# Biomedical topic — use PubMed
python3 scripts/lit_search.py search "prebiotic effects of liquorice" --source pm --limit 15

# Cross-disciplinary topic — use all sources
python3 scripts/lit_search.py search "consumer identity and social media" --source all --limit 20

# Get full details for a known DOI
python3 scripts/lit_search.py details "DOI:10.1016/j.foodchem.2023.136000"
```

**Search tips:**
- Use **key phrases** with Boolean logic for systematic reviews, e.g. `"self construal" AND (Pacific OR Tongan)`. Phrases generate a smaller, more on-target set than loose single words.
- For a scoping review, broad single keywords are fine.
- Record search terms, databases used, and date ranges — these must be reported in the final written review.
- Use `--limit` to control result count; start with 10–20 and expand as needed.

**Environment variables:**

| Variable | Purpose | Default |
|----------|---------|---------|
| `USER_EMAIL` | Email for polite API access (OpenAlex/Crossref) | `anonymous@example.org` |
| `SEMANTIC_SCHOLAR_API_KEY` | Optional S2 API key for higher rate limits | — |
| `OPENALEX_API_KEY` | Optional OpenAlex API key | — |

**Output format — each result includes:**
`id`, `doi`, `title`, `year`, `authors`, `abstract`, `venue`, `citationCount`, `source`

### 1B. Citation chasing

The search script gives a starting set. Then expand by:
- **Backward:** Check the reference lists of key papers (leads to prior work).
- **Forward:** Use "cited by" links (Google Scholar / Semantic Scholar) to find subsequent work that built on key articles. Pair this with backward chasing for full coverage.
- **Author trails:** Look up major authors to see what else they published on the topic, before and after. Use `web_search` for author profiles and personal pages — some list working/unpublished papers.

### 1C. Find prior reviews

Search the topic keywords together with "literature review" to find existing reviews. Many excellent reviews lack "review" in their title, so be thorough. Annual-review publications in adjacent disciplines (psychology, sociology, anthropology) are rich sources.

**Why look at older reviews:** (1) they give a fast overview of work up to their date; (2) if outdated, you can briefly summarize the prior review and limit your own to work published *after* it; (3) they often flag under-researched areas; (4) a "call for future research" that is still unanswered is gold — it justifies your own proposed work.

### 1D. Obtain the literature

- For articles not available through the institution's library: ask in academic communities, ask the supervisor, or **write to the author directly** — authors are often glad an aspiring researcher wants to read their work.
- **Always read the actual material being cited.** Second-hand citations propagate errors.

### 1E. Document the search (for systematic reviews)

If the review is itself the whole paper or chapter, report enough that someone else could repeat it: date ranges, journals, databases, search terms and combinations, inclusion/exclusion criteria, who carried out the search and when.

> **When this stage loops:** An article deemed unimportant here may become significant in the Assess stage. Do not treat Assemble as "finished" — keep the seed set open. For deeper guidance, read `references/assemble.md`.

---

## Stage 2 — Arrange: Organize & summarize the literature

Goal: turn the assembled pile into organized, summarized material. How the material is organized both reveals and shapes the sub-categories that get summarized.

### 2A. Manage references from the start

- Use a reference manager early.
- Capture the full citation as soon as an article is found.
- Record authors' **full first names**, not just initials — some journal style guides require them.

### 2B. Read and categorize as you go

- Skim each article's abstract first to determine which aspect of the topic it addresses — this gives an initial category.
- When a term has to be looked up, **write the meaning down next to it** in the article; the exact meaning will be forgotten within a week.
- Create folders (and sub-folders) for emerging categories. If a paper fits two categories, put a copy in each.
- Read each category roughly **chronologically** — later work usually builds on earlier work.

### 2C. The article summary matrix (critical tool)

Build a table *while reading*, where **each row is an idea, not an article**. This is what prevents the review from becoming a list of per-article summaries.

| Column | Purpose |
|--------|---------|
| Concept | The main category the idea belongs to |
| Sub-category | A finer division within the concept |
| Idea / Quote / Comment | The actual idea. Put **exact quotes in quotation marks** so they need a page number later. Put **your own thoughts in italics** so you know they are yours. |
| Reference + page | Where the idea was found |
| Section / story | (Fill later) which section of the paper the idea was used in |
| Used | (Fill later) whether the idea was used, in whole or part |

Then **sort the table by concept, then sub-category** so all remarks on one issue group together. The sorted table is diagnostic: if three pages of rows are all about "the definition of X," that is a strong signal that *defining X* is a key issue the review must treat. Highlight text once it has been used — this prevents repeating the same idea or quote twice.

Template: `assets/article-summary-matrix.csv`

### 2D. The category planning matrix

A second grid — categories (rows) × sub-themes (columns) — with article labels in the cells. It reveals:
- Which articles are **central** (a label recurring across many cells) and deserve extra attention.
- Where the literature is **thin or empty** (an empty cell may itself be a research gap).

Template: `assets/category-planning-matrix.csv`

### 2E. Summarize — write about groups, not individual articles

The aim is a middle path between two failure modes:
- **Too granular:** a string of mini-summaries, one per article.
- **Too coarse:** sweeping claims about *all* the articles at once.

Once articles are grouped into meaningful categories, **write about each category as a group**, then make broader comments about the whole set.

**Organizing principle:**
- **Empirical article or thesis** → organize by **concept**.
- **Standalone / integrative review** → organize by **issue** (definitional issues, measurement issues, etc.).
- Do **not** organize by author.

There is no single correct categorization — creative, well-judged categorization choices are themselves a contribution.

> For deeper guidance on organizing and summarizing, read `references/arrange.md`.

---

## Stage 3 — Assess: Evaluate & discover research opportunities

Goal: evaluate the arranged literature and discover opportunities to contribute. This is the **hardest stage** — most researchers manage to assemble and arrange a literature, but critically evaluating it is far more demanding.

### 3A. Evaluate the literature

**Establish each paper's paradigm first.** Before judging quality, ask: is it purely conceptual or empirical? If empirical, quantitative or qualitative? Quality must be judged by the standards of the paper's own paradigm — judging an interpretive study with 24 interviews as "too small a sample" reveals ignorance of qualitative norms, not a real weakness.

**Questions to ask across a sub-set of papers:**
- **Definitions:** Is the key concept defined clearly, completely, and consistently across papers? Inconsistent or absent definitions are a frequent, often-overlooked problem.
- **Measurement / manipulation (quantitative):** Are key concepts measured or manipulated appropriately and consistently?
- **Method rigor:** Was the method applied rigorously according to the paradigm the authors were working in?
- **Unresolved issues and inconsistencies:** Do important questions remain open? Do findings conflict?

**"Critical" includes the positive.** Report strengths, major contributions, mistakes, *and* neglected issues. A review that is all praise, or all attack, is not critical — it is unbalanced.

### 3B. Discover possibilities — sources of research opportunities

- **Inconsistencies and controversies.** If a sub-set of papers studying the same relationship reports mixed findings, there may be an opportunity to explain the difference — or resolve it empirically. *Caveat:* an inconsistency may persist because resolving it is genuinely too difficult; judge feasibility, not just novelty.
- **Single-context findings.** If prior work was all conducted in one cultural context, the context may have shaped the findings — opening room for cross-context research.
- **Transfer of knowledge.** Knowledge established in one area may be adaptable to another.
- **Extension to new contexts.** Existing work can be extended by examining contexts it has not yet covered.
- **Empty cells in the category planning matrix** — a sub-theme with little or no work is itself a candidate gap.
- **"Calls for future research"** noted during Assemble — an explicit, still-unanswered call is strong justification.

This stage is where outcomes 2–5 get delivered: gaps become research questions, evaluation becomes positioning, inconsistencies feed theory development.

> For deeper guidance on evaluation and gap discovery, read `references/assess.md`.

---

## Writing the review

Once assembled, arranged, and assessed, the review must be written up. Read `references/writing.md` for detailed guidance. Key points:

### The introduction must:
1. Open with something that makes the topic interesting.
2. **Define the key concept early** — give a working definition even if it will be discussed in depth later.
3. Explain why the topic matters (practical + theoretical).
4. Tell the reader what the review will cover, in order.
5. **Set the boundaries** — state explicitly what the review will *not* cover, and why.

### The body must:
- Organize into concept-based (empirical) or issue-based (standalone) categories, put into a logical sequence.
- Write about **groups of papers**, not individual articles, using **summary statements** — sentences that establish familiarity with a set of work at once, citing several papers together.
- Extended detail on a single article is only appropriate when that article (at most one or two) is absolutely crucial to the user's own work.
- Use evaluative signal words: **"unfortunately"** marks a weakness; **"providentially"** / "helpfully" marks a strength.
- A **table or figure** can efficiently convey additional references that the prose cannot carry — but every citation in any table/figure must also appear in the reference list.

### Research questions must be answerable:
A broad purpose (e.g. "reduce smoking") usually cannot be fully answered by one study. A specific question derived from a gap can be (e.g. how a particular factor influences a particular outcome in a defined comparison). Promise only what the proposed study can deliver.

---

## Critical-thinking principles (apply throughout)

- **"Critical" is not "negative."** Report strengths and major contributions as well as mistakes and neglected issues.
- **Judge work by the standards of its own paradigm.** Establish each paper's paradigm before evaluating it.
- **Read the original.** Never cite a paper based on what someone else said about it. If only a secondary source was used, say so explicitly.
- **An open mind is not an empty mind.** Even grounded-theory work requires knowing the prior literature before adding to it.

---

## Common pitfalls — use as a draft-review checklist

When reviewing a user's draft, check for these:

- [ ] **The catalogue** — paragraph-by-paragraph article summaries instead of synthesis across a body of work.
- [ ] **Organized by author** — sections named after authors. Organize by *concept* or by *issue* instead.
- [ ] **Over-detailing one article** — only the one or two papers absolutely central deserve extended treatment.
- [ ] **Describing, not evaluating** — no signal of judgment. Words like "unfortunately" / "providentially" mark something as a weakness / strength.
- [ ] **No definition in the introduction** — the key concept must get a working definition early.
- [ ] **No boundaries set** — the introduction must state what the review will *not* cover.
- [ ] **Missing classic or missing recent work** — both are required; recent work in the target journal especially so.
- [ ] **Repetition** — the same idea or quote used twice (the summary matrix's tracking columns prevent this).
- [ ] **Citations not in the reference list** — every citation in every figure/table must also appear in the references.

---

## How to use this skill — entry points

Figure out which stage the user is in and load the matching reference file:

- *"I have a topic but don't know where to start"* → pin down the guiding question, then run `scripts/lit_search.py` for initial search, then `references/assemble.md`.
- *"I need to find papers on X"* → run `scripts/lit_search.py search "X" --source all`, help the user evaluate results and expand via citation chasing.
- *"I have a pile of papers and don't know what to do with them"* → `references/arrange.md`, and offer the matrix templates in `assets/`.
- *"My review reads like a list / my supervisor says it's just a summary"* → `references/arrange.md` (categorization) and `references/writing.md` (summary statements).
- *"I need to find a research gap / research question"* → `references/assess.md`.
- *"Help me write/structure the review"* → `references/writing.md`.
- *"Review my draft"* → `references/writing.md` plus the pitfalls checklist above.

---

## Files in this skill

| File | Purpose |
|------|---------|
| `SKILL.md` | This file — overview, search tools, quick reference |
| `scripts/lit_search.py` | Multi-engine academic search (Semantic Scholar, OpenAlex, Crossref, PubMed) |
| `references/assemble.md` | Deep guide: identifying & obtaining literature |
| `references/arrange.md` | Deep guide: organizing & summarizing literature |
| `references/assess.md` | Deep guide: evaluating literature & discovering gaps |
| `references/writing.md` | Deep guide: writing the review |
| `assets/article-summary-matrix.csv` | Template: one row per idea (not per article) |
| `assets/category-planning-matrix.csv` | Template: categories × sub-themes grid |

## Source

Fernandez, K.V. (2019). Critically reviewing literature: A tutorial for new researchers. *Australasian Marketing Journal*, 27, 187–196.
