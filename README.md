# ecto_sqlite3 0.26.0 fails on any join with Ecto 3.15.0

`repro.exs` turns a query with a join into SQL with `ecto_sqlite3` 0.26.0,
against an in-memory database. No tables are needed.

```sh
elixir repro.exs                      # Ecto 3.15.0
ECTO_VERSION=3.14.3 elixir repro.exs  # Ecto 3.14.3
```

With Ecto 3.14.3 it prints:

```
Ecto 3.14.3, ecto_sqlite3 0.26.0
SELECT m0."id", a1."id" FROM "movies" AS m0 INNER JOIN "actors" AS a1 ON a1."movie_id" = m0."id"
```

With Ecto 3.15.0 it raises:

```
Ecto 3.15.0, ecto_sqlite3 0.26.0
** (FunctionClauseError) no function clause matching in anonymous fn/1 in Ecto.Adapters.SQLite3.Connection.join/2

    The following arguments were given to anonymous fn/1 in Ecto.Adapters.SQLite3.Connection.join/2:

        # 1
        %Ecto.Query.JoinExpr{qual: :inner, source: {"actors", nil}, on: %Ecto.Query.BooleanExpr{op: :and, expr: {:==, [], [{{:., [], [{:&, [], [1]}, :movie_id]}, [], []}, {{:., [], [{:&, [], [0]}, :id]}, [], []}]}, file: "repro.exs", line: 30, params: nil, subqueries: []}, file: "repro.exs", line: 30, assoc: nil, as: nil, ix: 1, prefix: nil, params: nil, hints: []}

    (ecto_sqlite3 0.26.0) anonymous fn/1 in Ecto.Adapters.SQLite3.Connection.join/2
    (ecto_sqlite3 0.26.0) lib/ecto/adapters/sqlite3/connection.ex:180: Ecto.Adapters.SQLite3.Connection.all/2
```

Ecto 3.15.0 changed the representation of `JoinExpr.on` to an
`Ecto.Query.BooleanExpr`, as noted in its
[changelog](https://github.com/elixir-ecto/ecto/blob/v3.15.0/CHANGELOG.md):
"Fix subqueries in interpolated join filters (this changes the
representation of `JoinExpr.on` fields to a `BooleanExpr`)".
`Connection.join/2` does not match the new shape, so every query with a
join fails, including association preloads.
