defmodule IncitaNotes.GroupsFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `IncitaNotes.Groups` context.
  """

  @doc """
  Generate a group.
  """
  def group_fixture(scope, attrs \\ %{}) do
    attrs =
      Enum.into(attrs, %{
        name: "some name"
      })

    {:ok, group} = IncitaNotes.Groups.create_group(scope, attrs)
    group
  end
end
