defmodule SutrauiDemoWeb.DemoInvoice do
  @moduledoc false
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key false
  embedded_schema do
    embeds_many :lines, Line, primary_key: false, on_replace: :delete do
      field :item, :string
      field :price, :integer
    end
  end

  def changeset(invoice, attrs) do
    invoice
    |> cast(attrs, [])
    |> cast_embed(:lines,
      with: &line_changeset/2,
      sort_param: :lines_sort,
      drop_param: :lines_drop
    )
  end

  defp line_changeset(line, attrs),
    do: line |> cast(attrs, [:item, :price]) |> validate_required([:item])
end
