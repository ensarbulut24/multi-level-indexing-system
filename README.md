# 🗂️ Multi-Level Indexing System: Country → City → Product

![C](https://img.shields.io/badge/language-C-blue?logo=c)
![No deps](https://img.shields.io/badge/dependencies-none-brightgreen)
![Course](https://img.shields.io/badge/topic-File%20Organization-orange)

A file-organization project written in pure C, with no external libraries. It loads a nested
JSON product catalog, writes every product as a **fixed-size binary record** to `records.dat`,
and builds an in-memory **3-level index** that reaches any record with a single `fseek`, without
scanning the whole file. The index levels are sorted with **Replacement Selection Sort** followed
by a **k-way heap merge**.

> Homework #2, Multi-Level Indexing · Ensar Bulut (2023510135)

---

## 🏗️ Index Architecture

```
CountryIdx[]                 CityIdx (linked list)          ProdIdx (linked list)           records.dat
┌──────────┐ fcity  ┌────────────┐ fprod  ┌─────────────────────┐ doff  ┌───────────────┐
│ Germany  │──────► │ Berlin     │──────► │ AirPods Pro         │─────► │ Record (bin)  │
│ ...      │        │  next ▼    │        │  next ▼             │       │ Record (bin)  │
└──────────┘        │ Bremen     │        │ Dell XPS 13         │─────► │ ...           │
                    └────────────┘        └─────────────────────┘       └───────────────┘
```

| Level | Structure | Points to |
|---|---|---|
| 1 · Country | Sorted array `CountryIdx` | First city (`fcity`) |
| 2 · City | Singly linked list `CityIdx` | First product (`fprod`) + next city |
| 3 · Product | Singly linked list `ProdIdx` | Byte offset in `records.dat` (`doff`) + next product |
| Data | Packed `Record` struct (`#pragma pack(1)`) | Fixed-size binary record |

Links use array indices, and `-1` acts as the sentinel (end of list).

## ✨ Features

| # | Menu Option | Description |
|---|---|---|
| 1 | **Search** | Walks Country → City → Product with a `[TRACE]` log of each step, then reads one record via `fseek` |
| 2 | **Display index levels** | Lists countries, cities, or products together with their index pointers |
| 3 | **Insert product** | Appends the record to `records.dat` and inserts it into the product list in sorted order |
| 4 | **Replacement Selection Sort demo** | Runs RSS (heap size 5) on the reversed country list and shows the generated runs |
| 5 | **Full index tree** | Prints the whole hierarchy |
| 6 | Exit | |

### Algorithms
- **Hand-written JSON parser**: recursive skipping of nested objects and arrays, plus `null` handling
- **Replacement Selection Sort**: min-heap of size `HEAP_SZ = 5` with "dead" (frozen) elements, used to generate runs
- **K-way merge**: heap-based merge of the sorted runs
- **Sorted insertion** into a linked list

## 📁 Project Structure

```
├── src/2023510135.c   # Full implementation
├── data.json          # Product catalog (countries → cities → products)
├── Makefile
└── README.md
```

> The program first looks for `Assignment -2.json` in the working directory. If that file does not exist, it falls back to `data.json`. Run the program from the project root.

## 🚀 Build & Run

Requires only GCC; there are no external dependencies.

```bash
make        # build
make run    # build & run
```

Manual build:
```bash
gcc -Wall -O2 -o 2023510135 src/2023510135.c
./2023510135
```

Windows (MinGW):
```powershell
gcc -o 2023510135.exe src/2023510135.c
.\2023510135.exe
```

## 🔎 Example Search

```
Enter country: Germany
[TRACE] Country[0] = "Germany" --> MATCH  (fcity=0)
Enter city: Berlin
[TRACE] CityIdx[0] = "Berlin"  fprod=3  next=1 --> MATCH
Enter product: AirPods Pro
[TRACE] ProdIdx[5] = "AirPods Pro"  doff=2105  next=3 --> MATCH
[TRACE] Opening "records.dat", seeking to byte offset=2105 ...
[TRACE] Record read successfully. No full-file scan performed.
```
*(Index and offset values above are illustrative.)*

## 📦 Record Layout

| Field | Type | Size |
|---|---|---|
| `pid`, `country`, `ccode`, `city` | `char[]` | 32 / 64 / 8 / 64 |
| `name`, `brand`, `category` | `char[]` | 64 / 32 / 32 |
| `price`, `stock` | `int` | 4 / 4 |
| `currency`, `warehouse`, `isbn`, `desc`, `extra` | `char[]` | 8 / 8 / 32 / 128 / 16 |
