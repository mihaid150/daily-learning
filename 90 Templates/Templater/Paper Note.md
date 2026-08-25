<%*
const titleParts = tp.file.title.split(" - ");
const paperId = titleParts[0] ?? "";
const paperTitle = titleParts.slice(1).join(" - ");
_%>
---
id: <% paperId %>
type: paper
kg_schema: 1
title: <% paperTitle %>
short_title:
authors: []
year:
venue:
status: lesson-created
date_studied: <% tp.date.now("YYYY-MM-DD") %>
difficulty:
score:
paper_type:
topics: []
zotero_key:
doi:
previous_paper:
next_paper:
requires: []
introduces: []
extends: []
addresses: []
uses: []
motivates: []
contrasts_with: []
related_to: []
diagram_status: pending
diagram_assets:
  - "99 Assets/Diagrams/<% paperId %>/<% paperId %>-fig01-primary.svg"
review_1: <% tp.date.now("YYYY-MM-DD", 1) %>
review_2: <% tp.date.now("YYYY-MM-DD", 7) %>
review_3: <% tp.date.now("YYYY-MM-DD", 30) %>
---

# Central idea

## 1) Paper identification and why it matters

- Paper:
- Authors:
- Venue and year:
- Primary sources:
- Central idea:
- Why it matters now:

# Context

## 2) Prerequisites and key concepts

## 3) Historical and technical context

# Problem

## 4) Problem addressed

# Challenges identified

## 5) Challenges identified

# Research gap

## 6) Related literature and what gap remained

# Proposed solution

## 7) Proposed solution

# Architecture

## 8) Architecture and system design

# Figures and Diagrams

## Primary figure

![[99 Assets/Diagrams/<% paperId %>/<% paperId %>-fig01-primary.svg]]

Caption:

Provenance: `original` | `cropped` | `reconstructed`

Why this figure matters:

# Core equations

## 9) Algorithms, equations, or mechanisms

# Experimental setup

## 10) Implementation and experimental setup

# Datasets, baselines, and evaluation metrics

## 11) Datasets, baselines, and evaluation metrics

# Results

## 12) Results and what they actually demonstrate

### Authors' reported results

### Tutor interpretation

# What the results demonstrate

# What the results do not demonstrate

# Assumptions

# Limitations

## 13) Limitations, failure modes, assumptions, and edge cases

# My understanding

Complete after assessment.

# Misconceptions corrected

Complete after assessment.

# Conclusions and practical implications

## 14) Conclusions and practical implications

# Connections

## 15) Connections to previous papers and how the area is evolving

# Compact glossary

## 16) Compact glossary

# Open questions

# Applied relevance

# Assessment

## 17) Five learning questions of increasing difficulty

1. Recall:
2. Explain:
3. Compare:
4. Diagnose:
5. Critically design or evaluate:

## 18) Applied design or reasoning exercise

## 19) Self-assessment rubric and answer-before-feedback prompt

| Dimension | 0 | 1 | 2 | 3 | 4 |
| --- | --- | --- | --- | --- | --- |
| Concepts |  |  |  |  |  |
| Mechanism |  |  |  |  |  |
| Evidence |  |  |  |  |  |
| Critical analysis |  |  |  |  |  |
| Applied reasoning |  |  |  |  |  |

> Answer the questions and exercise before requesting feedback. Do not include an answer key in the initial lesson.

# Flashcards

- Add only mature, atomic recall items after assessment using the `#card` syntax.

# Review schedule

- First review: `<% tp.date.now("YYYY-MM-DD", 1) %>`
- Second review: `<% tp.date.now("YYYY-MM-DD", 7) %>`
- Third review: `<% tp.date.now("YYYY-MM-DD", 30) %>`
