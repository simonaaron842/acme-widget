module ShopCore
  Item = Struct.new(:sku, :title, :cost_cents, keyword_init: true)

  class ProductStore
    def initialize(inventory)
      @products = {}
      inventory.each do |data|
        item = data.is_a?(Item) ? data : Item.new(**data)
        @products[item.sku] = item
      end
      freeze
    end

    def lookup(sku)
      @products.fetch(sku) { raise KeyError, "Unknown product code: #{sku}" }
    end
  end
end
