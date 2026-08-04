defmodule IncitaNotes.Repo do
  use Ecto.Repo,
    otp_app: :incita_notes,
    adapter: Ecto.Adapters.Postgres
end
