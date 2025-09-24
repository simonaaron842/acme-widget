module ShopCore
  class ShippingCalculator
    Tier = Struct.new(:max_cents, :cost_cents, keyword_init: true)

    def initialize(tiers)
      @tiers = tiers.map { |t| t.is_a?(Tier) ? t : Tier.new(**t) }
    end

    def calculate_fee(subtotal_cents)
      tier = @tiers.find { |t| subtotal_cents < t.max_cents }
      tier ? tier.cost_cents : 0
    end
  end
end
