require_relative "../currency_formatter"

module ShopCore
  module Promotions
    class SecondItemDiscount
      def initialize(product_sku)
        @product_sku = product_sku
      end
      
      def calculate_discount(cart_items)
        entry = cart_items[@product_sku]
        return 0 unless entry && entry[:item] 

        quantity = entry[:quantity].to_i
        pairs = quantity / 2
        unit_price = entry[:item].cost_cents
        half_price = ShopCore::CurrencyFormatter.round_half_up(unit_price, 2)
        pairs * half_price
      end
    end
  end
end
