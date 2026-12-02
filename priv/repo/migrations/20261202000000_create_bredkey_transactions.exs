defmodule Tymeslot.Repo.Migrations.CreateBredkeyTransactions do
  use Ecto.Migration

  def change do
    create table(:bredkey_transactions, primary_key: false) do
      add :id, :string, primary_key: true
      add :transaction, :map, null: false
      add :expires_at, :utc_datetime, null: false
    end
    create index(:bredkey_transactions, [:expires_at])
  end
end
