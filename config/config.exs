
import Config

# Configuracao geral da aplicacao
config :elixir_todo_list,
  generators: [timestamp_type: :utc_datetime]

# Banco SQLite
config :elixir_todo_list, ElixirTodoList.Repo,
  database: "elixir_todo_list.db",
  priv: "priv/repo"

config :elixir_todo_list,
  ecto_repos: [ElixirTodoList.Repo]

# Endpoint Phoenix
config :elixir_todo_list, ElixirTodoListWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [
      html: ElixirTodoListWeb.ErrorHTML,
      json: ElixirTodoListWeb.ErrorJSON
    ],
    layout: false
  ],
  pubsub_server: ElixirTodoList.PubSub,
  live_view: [signing_salt: "8rV+oZSq"]

# LiveView
config :phoenix_live_view,
  root_tag_attribute: "phx-r"

# Email local
config :elixir_todo_list, ElixirTodoList.Mailer,
  adapter: Swoosh.Adapters.Local

# Esbuild
config :esbuild,
  version: "0.25.4",
  elixir_todo_list: [
    args:
      ~w(js/app.js --bundle --target=es2022 --outdir=../priv/static/assets/js --external:/fonts/* --external:/images/* --alias:@=.),
    cd: Path.expand("../assets", __DIR__),
    env: %{
      "NODE_PATH" => [
        Path.expand("../deps", __DIR__),
        Mix.Project.build_path()
      ]
    }
  ]

# Tailwind
config :tailwind,
  version: "4.3.3",
  elixir_todo_list: [
    args: ~w(
      --input=assets/css/app.css
      --output=priv/static/assets/css/app.css
    ),
    cd: Path.expand("..", __DIR__),
    env: %{
      "NODE_PATH" => [
        Path.expand("../deps", __DIR__),
        Mix.Project.build_path()
      ]
    }
  ]

# Logs
config :logger, :default_formatter,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

config :phoenix, :json_library, Jason

import_config "#{config_env()}.exs"
