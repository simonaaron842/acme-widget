require_relative "currency_formatter"

module ShopCore
  class ShoppingCart
    def initialize(product_store:, shipping_calculator:, promotions: [])
      @product_store = product_store
      @shipping_calculator = shipping_calculator
      @promotions = promotions
      @cart_items = Hash.new { |h, k| h[k] = { item: nil, quantity: 0 } }
    end

    def add_item(sku)
      product = @product_store.lookup(sku)
      slot = @cart_items[product.sku]
      slot[:item] ||= product
      slot[:quantity] += 1
      self
    end

    def calculate_total
      subtotal = @cart_items.values.sum { |entry| entry[:item].cost_cents * entry[:quantity] }
      discounts = @promotions.sum { |promo| promo.calculate_discount(@cart_items) }
      discounted_subtotal = subtotal - discounts
      shipping_fee = @shipping_calculator.calculate_fee(discounted_subtotal)
      discounted_subtotal + shipping_fee
    end

    def total_formatted
      ShopCore::CurrencyFormatter.format_cents(calculate_total)
    end
  end
end
