"""Static validation of the schema archive; no DB/network access."""
import csv
import re
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent

def read(name):
    with (ROOT / name).open(encoding="utf-8", newline="") as file:
        return list(csv.DictReader(file))

def require(condition, message):
    if not condition:
        raise ValueError(message)

def groups(rows, fields):
    result = defaultdict(list)
    for row in rows:
        result[tuple(row[f] for f in fields)].append(row)
    return result

def main():
    tables, columns = read("tables.csv"), read("columns.csv")
    pks, uqs, fks = read("primary_keys.csv"), read("unique_constraints.csv"), read("foreign_keys.csv")
    indexes, index_columns = read("indexes.csv"), read("index_columns.csv")
    ddl = (ROOT / "schema.reference.sql").read_text(encoding="utf-8")
    objects = {(r["schema"], r["object_name"]): r for r in tables}
    physical = {k for k, v in objects.items() if v["object_type"] == "BASE TABLE"}
    require(len(objects) == len(tables) == 113 and len(physical) == 112, "objects")
    colkeys = {(r["schema"], r["object_name"], r["column_name"]) for r in columns}
    require(len(colkeys) == len(columns) == 1025, "columns")
    counts = Counter((r["schema"], r["object_name"]) for r in columns)
    require(set(counts) == set(objects), "column ownership")
    require(all(counts[k] == int(v["column_count"]) for k, v in objects.items()), "column count")
    require(sum(counts[k] for k in physical) == 1016, "physical columns")
    for key, rows in groups(columns, ("schema", "object_name")).items():
        require(sorted(int(r["ordinal"]) for r in rows) == list(range(1, len(rows)+1)), f"ordinal {key}")
    require(sum(r["identity"] == "1" for r in columns) == 3, "identity")
    require(sum(bool(r["default_expression"]) for r in columns) == 18, "defaults")
    require(all(r["default_expression"] in {"", "(0)", "((0))", "(1)", "(getdate())"} for r in columns), "default whitelist")
    ix = {(r["schema"], r["table"], r["index_id"]): r for r in indexes}
    require(len(ix) == len(indexes) == 155, "index entries")
    require(all(k[:2] in physical for k in ix), "index table")
    require(sum(r["type"] == "HEAP" for r in indexes) == 16, "heaps")
    require(len(index_columns) == 297, "index columns")
    require(sum(r["included"] == "1" for r in index_columns) == 21, "includes")
    for r in index_columns:
        require((r["schema"], r["table"], r["index_id"]) in ix and
                (r["schema"], r["table"], r["column"]) in colkeys, "index column reference")
    index_groups = groups(index_columns, ("schema", "table", "index_id"))
    for k, row in ix.items():
        rs = index_groups.get(k, [])
        ordinals = sorted(int(r["key_ordinal"]) for r in rs if int(r["key_ordinal"]) > 0)
        require((row["type"] == "HEAP" and not rs) or
                (row["type"] != "HEAP" and ordinals == list(range(1, len(ordinals)+1)) and bool(ordinals)), "index ordinals")
    named = {(r["schema"], r["table"], r["index_name"]): r for r in indexes if r["index_name"]}
    for rows, expected, flag in ((pks, 96, "primary_key"), (uqs, 3, "unique_constraint")):
        grouped = groups(rows, ("schema", "table", "constraint"))
        require(len(grouped) == expected, flag)
        for k, rs in grouped.items():
            require(k in named and named[k][flag] == "1", f"constraint index {k}")
            source_cols = [r["column"] for r in sorted(rs, key=lambda r: int(r["key_ordinal"]))]
            ix_cols = [r["column"] for r in sorted(index_groups[k[:2]+(named[k]["index_id"],)], key=lambda r: int(r["key_ordinal"])) if int(r["key_ordinal"]) > 0]
            require(source_cols == ix_cols, f"constraint column order {k}")
    fg = groups(fks, ("schema", "table", "constraint"))
    require(len(fg) == 59 and len(fks) == 77, "FK counts")
    for k, rs in fg.items():
        rs.sort(key=lambda r: int(r["pair_ordinal"]))
        require([int(r["pair_ordinal"]) for r in rs] == list(range(1, len(rs)+1)), f"FK ordinal {k}")
        for r in rs:
            require((r["schema"], r["table"], r["column"]) in colkeys and
                    (r["referenced_schema"], r["referenced_table"], r["referenced_column"]) in colkeys, f"FK columns {k}")
            require(r["disabled"] == r["not_trusted"] == r["not_for_replication"] == "0", f"FK status {k}")
        targets = {(r["referenced_schema"], r["referenced_table"], r["referenced_unique_index"]) for r in rs}
        require(len(targets) == 1, f"FK target {k}")
        target = next(iter(targets))
        require(target in named and named[target]["unique"] == "1", f"FK unique target {k}")
        target_cols = [r["column"] for r in index_groups[target[:2]+(named[target]["index_id"],)] if int(r["key_ordinal"]) > 0]
        require(Counter(r["referenced_column"] for r in rs) == Counter(target_cols), f"FK target cols {k}")
    require(len(re.findall(r"^CREATE TABLE ", ddl, re.M)) == 112, "DDL tables")
    require(len(re.findall(r"^ALTER TABLE .* ADD CONSTRAINT .* PRIMARY KEY ", ddl, re.M)) == 96, "DDL PKs")
    require(len(re.findall(r"^ALTER TABLE .* ADD CONSTRAINT .* UNIQUE ", ddl, re.M)) == 3, "DDL unique")
    require(len(re.findall(r"^CREATE (?:UNIQUE )?(?:NONCLUSTERED|CLUSTERED) INDEX ", ddl, re.M)) == 40, "DDL additional indexes")
    require(len(re.findall(r"^ALTER TABLE .* FOREIGN KEY ", ddl, re.M)) == 59, "DDL FK")
    require(len(re.findall(r" IDENTITY\(", ddl)) == 3, "DDL identity")
    require("IF DB_NAME() <> N'SISKEUDES_REFERENCE_2026'" in ddl, "DDL database guard")
    require(not re.search(r"^\s*(?:DROP|DELETE|INSERT|UPDATE|EXEC|TRUNCATE)\b", ddl, re.M | re.I), "DDL unexpected operation")
    require(not re.search(r"^\s*CREATE\s+(?:PROCEDURE|FUNCTION|VIEW|TRIGGER|USER|LOGIN)\b", ddl, re.M | re.I), "DDL unavailable object")
    print("PASS: 113 objects, 1025 columns, 96 PK, 3 UNIQUE, 59 FK/77 pairs, 155 index entries/139 indexes, 3 IDENTITY; static only")

if __name__ == "__main__":
    main()
