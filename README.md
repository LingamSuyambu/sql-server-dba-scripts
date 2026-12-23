# SQL Server DBA Scripts

29 short, read-only T-SQL scripts for the questions that come up most: what is slow, who is blocking, which indexes are wasted, are the backups there.

Each script answers one question, runs on its own, and links to a guide that explains how to read the result and what to do next.

## Quick start

1. Open a script in SSMS, VS Code, or run it with `sqlcmd`.
2. Read the header. It lists supported versions, the permission you need and anything to watch for.
3. Run it. Nothing here changes data or settings.

First time on a slow server? Go in this order: [`running-now.sql`](performance/running-now.sql), [`blocking-tree.sql`](blocking/blocking-tree.sql), [`top-waits.sql`](performance/top-waits.sql), [`top-queries-by-cpu.sql`](performance/top-queries-by-cpu.sql).

## Scripts

### Performance

| Script | What it shows | Guide |
|---|---|---|
| [`running-now.sql`](performance/running-now.sql) | Active user requests with wait, blocker, CPU and reads. Start here when users say "it is slow". | [Read](https://sqlcloudlab.blogspot.com/2026/10/how-to-find-slow-queries-in-sql-server.html) |
| [`top-queries-by-cpu.sql`](performance/top-queries-by-cpu.sql) | Most expensive statements by total CPU since they were cached. | [Read](https://sqlcloudlab.blogspot.com/2026/10/how-to-find-slow-queries-in-sql-server.html) |
| [`top-waits.sql`](performance/top-waits.sql) | What the server has been waiting on, with harmless background waits removed. | [Read](https://sqlcloudlab.blogspot.com/2026/11/sql-server-wait-statistics-explained.html) |
| [`memory-grants.sql`](performance/memory-grants.sql) | Queries holding or waiting for a memory grant, and how much of it they use. | [Read](https://sqlcloudlab.blogspot.com/2026/11/sql-server-memory-grants-and-tempdb.html) |
| [`tempdb-usage.sql`](performance/tempdb-usage.sql) | Overall tempdb breakdown, then the sessions that have the most space allocated. | [Read](https://sqlcloudlab.blogspot.com/2026/11/sql-server-tempdb-best-practices.html) |
| [`implicit-conversions.sql`](performance/implicit-conversions.sql) | Finds plans containing CONVERT_IMPLICIT, sorted by reads. | [Read](https://sqlcloudlab.blogspot.com/2026/11/implicit-conversions-in-sql-server.html) |

### Query Store

| Script | What it shows | Guide |
|---|---|---|
| [`slowest-last-24-hours.sql`](query-store/slowest-last-24-hours.sql) | Total and average duration per query from Query Store. | [Read](https://sqlcloudlab.blogspot.com/2026/10/how-to-find-slow-queries-in-sql-server.html) |
| [`queries-with-several-plans.sql`](query-store/queries-with-several-plans.sql) | Queries with more than one plan, with the best and worst average duration. Typical candidates for parameter sniffing. | [Read](https://sqlcloudlab.blogspot.com/2026/10/sql-server-query-store-practical.html) |
| [`non-sargable-candidates.sql`](query-store/non-sargable-candidates.sql) | Text search of Query Store for patterns that often block an index seek, sorted by reads. | [Read](https://sqlcloudlab.blogspot.com/2026/10/sargable-queries-in-sql-server-why.html) |

### Blocking and deadlocks

| Script | What it shows | Guide |
|---|---|---|
| [`blocking-tree.sql`](blocking/blocking-tree.sql) | Every blocked session under its head blocker, including idle sessions with an open transaction. | [Read](https://sqlcloudlab.blogspot.com/2026/10/sql-server-blocking-how-to-find-head.html) |
| [`recent-deadlocks.sql`](blocking/recent-deadlocks.sql) | Deadlock graphs already captured by the built-in system_health session. No setup needed. | [Read](https://sqlcloudlab.blogspot.com/2026/10/how-to-fix-sql-server-deadlocks-causes.html) |
| [`open-transactions.sql`](blocking/open-transactions.sql) | Sessions with an open transaction, oldest first. Useful for blocking and for a log that will not truncate. | [Read](https://sqlcloudlab.blogspot.com/2026/11/sql-server-transaction-log-full-causes.html) |

### Indexes and statistics

| Script | What it shows | Guide |
|---|---|---|
| [`unused-indexes.sql`](indexes/unused-indexes.sql) | Nonclustered indexes with no seeks, scans or lookups, but with write cost. | [Read](https://sqlcloudlab.blogspot.com/2026/11/how-to-find-unused-and-duplicate.html) |
| [`duplicate-indexes.sql`](indexes/duplicate-indexes.sql) | Pairs where one index repeats another, or where its keys are the start of a wider one. | [Read](https://sqlcloudlab.blogspot.com/2026/11/how-to-find-unused-and-duplicate.html) |
| [`missing-index-suggestions.sql`](indexes/missing-index-suggestions.sql) | Optimizer suggestions for the current database with a rough impact score. | [Read](https://sqlcloudlab.blogspot.com/2026/10/missing-index-dmvs-in-sql-server-use.html) |
| [`index-fragmentation.sql`](indexes/index-fragmentation.sql) | Indexes of 1,000 pages or more, with fragmentation and how full the pages are. | [Read](https://sqlcloudlab.blogspot.com/2026/11/sql-server-index-fragmentation-rebuild.html) |
| [`stale-statistics.sql`](indexes/stale-statistics.sql) | How many rows changed since each statistic was last updated. | [Read](https://sqlcloudlab.blogspot.com/2026/10/sql-server-statistics-explained-why.html) |

### Schema checks

| Script | What it shows | Guide |
|---|---|---|
| [`foreign-keys-without-index.sql`](schema/foreign-keys-without-index.sql) | Foreign keys where no index has all key columns as its leading columns, in the same order. | [Read](https://sqlcloudlab.blogspot.com/2026/10/why-foreign-key-columns-need-indexes-in.html) |
| [`untrusted-foreign-keys.sql`](schema/untrusted-foreign-keys.sql) | Lists foreign keys the optimizer cannot rely on and generates the re-check statement. | [Read](https://sqlcloudlab.blogspot.com/2026/10/why-foreign-key-columns-need-indexes-in.html) |
| [`identity-headroom.sql`](schema/identity-headroom.sql) | How much of the positive range each identity column has used. | [Read](https://sqlcloudlab.blogspot.com/2026/11/identity-vs-sequence-in-sql-server.html) |
| [`temporal-history-retention.sql`](schema/temporal-history-retention.sql) | Checks that history cleanup is configured and switched on. | [Read](https://sqlcloudlab.blogspot.com/2026/11/sql-server-temporal-tables-built-in.html) |

### Backups, Agent and maintenance

| Script | What it shows | Guide |
|---|---|---|
| [`backup-status.sql`](maintenance/backup-status.sql) | Last full, differential and log backup, with a flag for anything that looks wrong. | [Read](https://sqlcloudlab.blogspot.com/2026/11/sql-server-backup-types-and-recovery.html) |
| [`log-backup-chain.sql`](maintenance/log-backup-chain.sql) | Checks that each log backup starts where the previous one ended. | [Read](https://sqlcloudlab.blogspot.com/2026/11/how-to-do-point-in-time-restore-in-sql.html) |
| [`file-growth-events.sql`](maintenance/file-growth-events.sql) | Data and log file autogrowth from the default trace, with duration. | [Read](https://sqlcloudlab.blogspot.com/2026/11/sql-server-autogrowth-instant-file.html) |
| [`agent-hidden-step-failures.sql`](maintenance/agent-hidden-step-failures.sql) | Every failed job step in the last 7 days, including jobs that still ended as succeeded. | [Read](https://sqlcloudlab.blogspot.com/2026/10/how-to-monitor-sql-server-agent-job.html) |
| [`agent-jobs-running-long.sql`](maintenance/agent-jobs-running-long.sql) | Jobs that have run for more than 10 minutes and over 3 times their own average. | [Read](https://sqlcloudlab.blogspot.com/2026/10/how-to-monitor-sql-server-agent-job.html) |
| [`orphaned-users.sql`](maintenance/orphaned-users.sql) | Users whose server login no longer exists, common after restoring to another server. | [Read](https://sqlcloudlab.blogspot.com/2026/11/how-to-fix-orphaned-users-in-sql-server.html) |

### Azure SQL Database

| Script | What it shows | Guide |
|---|---|---|
| [`resource-usage-last-hour.sql`](azure-sql/resource-usage-last-hour.sql) | CPU, data IO, log and memory as a percentage of the service tier limit. | [Read](https://sqlcloudlab.blogspot.com/2026/11/how-to-monitor-azure-sql-database.html) |
| [`idle-databases.sql`](azure-sql/idle-databases.sql) | Databases whose CPU stayed under 5% for 14 days. Candidates for serverless, a pool or a smaller size. | [Read](https://sqlcloudlab.blogspot.com/2026/10/how-to-reduce-azure-sql-costs-practical.html) |

### Azure SQL prices

[`Get-AzureSqlPrice.ps1`](azure-sql/Get-AzureSqlPrice.ps1) reads current General Purpose, Business Critical and Hyperscale compute prices for one or more regions from the public Azure Retail Prices API. For a full monthly estimate, use the [Azure SQL Database pricing calculator](https://sqlcloudlab.blogspot.com/p/azure-sql-database-pricing-calculator.html).

## Before you run these in production

- Try them on a test server first, as with any script from the internet.
- Two scripts read a lot: `index-fragmentation.sql` and `implicit-conversions.sql`. Run those off-peak.
- `untrusted-foreign-keys.sql` prints `ALTER TABLE` statements. It does not run them.
- DMV counters reset when SQL Server restarts. An index is not unused because it looks unused on a Monday morning.

## Check them on your own server

`test/Test-Scripts.ps1` runs every script against a server you choose and reports pass or fail:

```powershell
./test/Test-Scripts.ps1 -ServerInstance localhost -Database SalesDb
```

## Tested on

- SQL Server 2025 (17.0.1000.7), Standard Developer Edition, December 2026: all 27 SQL Server scripts run without errors.
- Not tested yet: older versions and the two scripts in `azure-sql`. If you run them there, please open an issue with your version and the result, good or bad.

## About

Maintained by Linga, a .NET and SQL Server architect who writes [SQL & Cloud Lab](https://sqlcloudlab.blogspot.com/). The scripts come from the guides there, which are drafted with AI assistance and checked against Microsoft documentation. Found a mistake or a version where a script fails? Please open an issue with the version number and the error.

## License

[MIT](LICENSE)
