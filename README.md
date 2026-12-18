# Sales pipeline analysis

> **Demo project.** This repository uses **synthetic data**, generated to test the portfolio layout. It is a placeholder and will be replaced by my own analysis of a real dataset.

**Question:** Which deals close, how fast, and what slows them down?

**Tools:** SQL (SQLite)  ·  [Back to portfolio](https://euisaq.github.io)

## The data

`deals.csv` holds 240 B2B deals opened between January 2025 and June 2026, one row per deal:

| Column | Meaning |
| --- | --- |
| `deal_id` | Deal identifier |
| `rep` | Sales rep who owned the deal |
| `region` | NA, EMEA or APAC |
| `created_date` / `closed_date` | When the deal was opened and closed (blank if still open) |
| `stage` | `won`, `lost` or `open` |
| `amount_usd` | Deal value in US dollars |

## What I found

1. **Just over 1 in 3 closed deals is won.** 86 of 231 closed deals were won, a 37.2% win rate, worth $2.70M.
2. **Region matters, but less than you'd think.** NA wins 42.5% of its deals, EMEA 37.2% and APAC 31.9%.
3. **The rep matters more.** Inside the same region the gap is wider: in NA, Dana wins 52.8% against Eli's 32.4%; in EMEA, Ana wins 45.7% against Bruno's 27.5%.
4. **Large deals are slower and harder.** Deals of $40k or more take 71 days to close on average against 43 for smaller ones, and are won far less often (28.9% vs 43.3%).

```mermaid
xychart-beta
    title "Win rate by rep (%)"
    x-axis [Dana, Ana, Chen, Eli, Fatima, Bruno]
    y-axis "Win rate (%)" 0 --> 60
    bar [52.8, 45.7, 34.2, 32.4, 29.4, 27.5]
```

## What I'd recommend

- Pair the lowest-converting reps with the top performer in their region on live deals: Eli with Dana, Bruno with Ana.
- Qualify large deals harder up front: they take two-thirds longer and are won much less often.

## Files

| File | What it is |
| --- | --- |
| [`analysis.sql`](analysis.sql) | The five queries behind the findings, commented |
| [`deals.csv`](deals.csv) | The synthetic dataset |

## Run it

```bash
sqlite3 pipeline.db
.import --csv deals.csv deals
.read analysis.sql
```

## Next, with more time

Add the stages between created and closed to see *where* large deals stall, and check whether the rep gap holds once deal size is controlled for.
