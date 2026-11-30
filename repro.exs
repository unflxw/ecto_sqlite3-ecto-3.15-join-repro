# Turns a query with a join into SQL with ecto_sqlite3 0.26.0.
#
#     elixir repro.exs                      # Ecto 3.15.0: FunctionClauseError
#     ECTO_VERSION=3.14.3 elixir repro.exs  # Ecto 3.14.3: prints the SQL

ecto_version = System.get_env("ECTO_VERSION", "3.15.0")

Mix.install([
  {:ecto, ecto_version},
  {:ecto_sql, "~> 3.13"},
  {:ecto_sqlite3, "0.26.0"}
])

defmodule Repro.Repo do
  use Ecto.Repo, otp_app: :repro, adapter: Ecto.Adapters.SQLite3
end

defmodule Repro do
  import Ecto.Query

  def run do
    {:ok, _} = Repro.Repo.start_link(database: ":memory:", pool_size: 1)

    IO.puts(
      "Ecto #{Application.spec(:ecto, :vsn)}, " <>
        "ecto_sqlite3 #{Application.spec(:ecto_sqlite3, :vsn)}"
    )

    query =
      from m in "movies",
        join: a in "actors",
        on: a.movie_id == m.id,
        select: {m.id, a.id}

    {sql, _params} = Ecto.Adapters.SQL.to_sql(:all, Repro.Repo, query)
    IO.puts(sql)
  end
end

Repro.run()
