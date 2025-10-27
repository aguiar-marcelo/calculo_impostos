defmodule CalculoImpostos do
  @moduledoc """
  Aplicação para o cálculo de impostos sobre vendas.
  """

  @basic_tax 0.10
  @import_tax 0.05
  @exempt_keywords ~w(livro chocolate comprimido)

  @input1 [
    %{quantity: 2, name: "livros", price: 12.49, imported: false},
    %{quantity: 1, name: "CD de música", price: 14.99, imported: false},
    %{quantity: 1, name: "barra de chocolate", price: 0.85, imported: false}
  ]

  @input2 [
    %{quantity: 1, name: "caixa importada de chocolates", price: 10.00, imported: true},
    %{quantity: 1, name: "frasco importado de perfume", price: 47.50, imported: true}
  ]

  @input3 [
    %{quantity: 1, name: "frasco importado de perfume", price: 27.99, imported: true},
    %{quantity: 1, name: "frasco de perfume", price: 18.99, imported: false},
    %{quantity: 1, name: "pacote de comprimidos para dor de cabeça", price: 9.75, imported: false},
    %{quantity: 3, name: "caixas importadas de chocolates", price: 11.25, imported: true}
  ]


  def start(_type, _args) do
    IO.puts("\n--- Saída 1 ----")
    generate_receipt(@input1)

    IO.puts("\n--- Saída 2 ----")
    generate_receipt(@input2)

    IO.puts("\n--- Saída 3 ----")
    generate_receipt(@input3)

    {:ok, self()}
  end

  defp generate_receipt(items) do
    items_with_taxes = Enum.map(items, &calculate_item_taxes/1)

    total_tax = Enum.reduce(items_with_taxes, 0, fn item, acc -> acc + item.tax end)
    grand_total = Enum.reduce(items_with_taxes, 0, fn item, acc -> acc + item.final_price end)

    print_receipt(items_with_taxes, total_tax, grand_total)

    %{
      items: items_with_taxes,
      total_tax: total_tax,
      grand_total: grand_total
    }
  end

  defp calculate_item_taxes(%{name: name, price: price, imported: imported, quantity: quantity} = item) do
    basic_tax = calculate_basic_tax(name)
    import_tax = if imported, do: @import_tax, else: 0

    total_rate = basic_tax + import_tax

    tax_per_unit = round_tax(price * total_rate)

    final_price_per_unit = price + tax_per_unit

    total_tax = tax_per_unit * quantity
    final_total_price = final_price_per_unit * quantity

    Map.merge(item, %{
      tax: total_tax,
      final_price: final_total_price
    })
  end

  defp calculate_basic_tax(name) do
    if is_exempt?(name), do: 0, else: @basic_tax
  end

  defp is_exempt?(name) do
    name_lower = String.downcase(name)
    Enum.any?(@exempt_keywords, &String.contains?(name_lower, &1))
  end

  defp round_tax(amount) do
    :math.ceil(amount * 20.0) / 20.0
  end


  defp print_receipt(items, total_tax, grand_total) do
    Enum.each(items, fn item ->
      formatted_price = format_price(item.final_price)
      IO.puts("#{item.quantity} #{item.name}: #{formatted_price}")
    end)

    IO.puts("Impostos sobre vendas: #{format_price(total_tax)}")
    IO.puts("Total: #{format_price(grand_total)}")
    IO.puts("-------------------------------------------")
  end

  defp format_price(value) do
    :io_lib.format("~.2f", [value]) |> List.to_string()
  end
end
