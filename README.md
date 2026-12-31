### Database File Structure

- A database is represented by a directory inside `./databases`.
- Each table in a database consists of **two files** stored in its database directory:
  - `<table>.meta`
  - `<table>.data`

### 1. `<table>.meta` – Table Metadata

Stores the table's schema (structure).

**Format:**
1. The first line contains the number of columns.
2. The following `n` lines contain the column name and its data type, separated by a colon (`:`).

**Example (`users.meta`):**
```text
3
id:INT
name:STRING
age:INT
```

### 2. `<table>.data` – Table Data

Stores the actual table records in CSV format.

**Format:**
- Each row represents one record.
- Column values are separated by commas (`,`).
- Each record occupies a single line.
- Empty lines are not allowed between records.

**Example (`users.data`):**
```text
1,Ismail,24
2,Ahmed,22
3,Omar,25
```

### Directory Structure Example

```text
./databases/
    my_database/
        users.meta
        users.data
        employees.meta
        employees.data
```
