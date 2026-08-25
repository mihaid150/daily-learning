# Review Queue

## Scheduled reviews

```dataview
TABLE status, review_1 AS "Day 1", review_2 AS "Day 7", review_3 AS "Day 30", score
FROM "01 Papers"
WHERE status != "queued"
SORT review_1 ASC
```

## Notes missing review dates

```dataview
TABLE status, date_studied
FROM "01 Papers"
WHERE status != "queued" AND (!review_1 OR !review_2 OR !review_3)
SORT id ASC
```
