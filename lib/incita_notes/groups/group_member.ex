defmodule IncitaNotes.Groups.GroupMember do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "group_members" do
    field :admin, :boolean, default: false
    field :group_id, :binary_id
    field :user_id, :id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(group_member, attrs, user_scope) do
    group_member
    |> cast(attrs, [:admin, :group_id])
    |> validate_required([:admin, :group_id])
    |> put_change(:user_id, user_scope.user.id)
  end
end
