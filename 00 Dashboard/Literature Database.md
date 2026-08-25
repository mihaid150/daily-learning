# Literature Database

## Canonical papers

```dataview
TABLE id, year, status, paper_type, diagram_status, review_1, review_2, review_3, zotero_key
FROM "01 Papers"
SORT id ASC
```

## Queued papers

```dataview
TABLE id, title, previous_paper, next_paper, topics
FROM "01 Papers"
WHERE status = "queued"
SORT id ASC
```

## Zotero import inbox

```dataview
TABLE file.link, citekey, status
FROM "09 Inbox/Zotero Literature Notes"
SORT file.name ASC
```

## Readwise inbox

```dataview
TABLE file.link, file.mtime AS "Last Sync"
FROM "09 Inbox/Readwise"
SORT file.mtime DESC
```
