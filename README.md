<div align="center">

# Bash DBMS

**A lightweight database management system, written entirely in Bash.**

Databases are directories. Tables are plain text files. No server, no setup.

![Shell](https://img.shields.io/badge/shell-bash-1f2328?style=flat-square&logo=gnubash&logoColor=white)
![Storage](https://img.shields.io/badge/storage-plain%20text-6e7781?style=flat-square)
![Interface](https://img.shields.io/badge/interface-CLI-6e7781?style=flat-square)

[Features](#features) · [Getting Started](#getting-started) · [Usage](#usage) · [Storage](#storage-format) · [Authors](#authors)

</div>

---

## Features

| Scope | Operations |
| :--- | :--- |
| **Databases** | Create · List · Connect · Drop |
| **Tables** | Create · List · Drop |
| **Rows** | Insert · Select · Update · Delete |

- **Typed columns:** every column is either `INT` or `STRING`.
- **Primary keys:** the first column is the key, and it must be unique and non-empty.
- **Input validation:** names and values are checked as you enter them.
- **Safe drops:** dropping a database or table asks for confirmation.
- **Readable storage:** your data can be inspected with any text editor.

## Getting Started

### Requirements

- Bash 4.3 or later
- Standard Unix tools: `awk`, `cut`, `grep`, `sed`, `column`

> macOS ships with Bash 3.2, so install a newer version first (`brew install bash`).

### Installation

```bash
git clone https://github.com/ismail939/DBMS-BashScript-Project.git
cd DBMS-BashScript-Project
./dbms.sh
```

Run the script from the project root, because it loads its files using relative paths.

## Usage

### Main menu

```text
1) Create Database
2) List Databases
3) Connect Database
4) Drop Database
5) Exit
```

### Database menu

Connecting to a database opens its table operations:

```text
1) Create Table          5) Select from Table
2) List Tables           6) Delete from Table
3) Drop Table            7) Update Row
4) Insert into Table     8) Disconnect Database
```

### Validation rules

| Input | Rule |
| :--- | :--- |
| Database, table and column names | Start with a letter or `_`, followed by letters, digits or `_` (64 characters at most) |
| `INT` values | Whole numbers, optionally negative |
| `STRING` values | No commas, double quotes or backslashes |
| Primary key | First column of the table, unique and non-empty |

Rows are updated and deleted by their primary key.

## Storage Format

Each table is a pair of files inside its database directory.

```text
databases/
└── my_database/
    ├── users.meta      # schema
    └── users.data      # rows
```

<table>
<tr>
<th align="left"><code>users.meta</code></th>
<th align="left"><code>users.data</code></th>
</tr>
<tr>
<td>

```text
3
id:INT
name:STRING
age:INT
```

</td>
<td>

```text
1,Ismail,24
2,Ahmed,22
3,Omar,25
```

</td>
</tr>
</table>

The `.meta` file holds the column count, then one `name:type` pair per line. The `.data` file holds one comma-separated record per line.

## Project Structure

```text
.
├── dbms.sh            # Entry point and main menu
├── dbcrud.sh          # Database operations
├── lib/
│   ├── tables.sh      # Table and row operations, database menu
│   ├── validate.sh    # Name and value validation
│   ├── storage.sh     # Schema loading
│   └── helpers.sh     # Display helpers
└── databases/         # Stored data (includes a sample "Company" database)
```

## Authors

Built together by [**ismail939**](https://github.com/ismail939) and **Ahmed Elzamly**.
