module ShopCore
  module CurrencyFormatter
    module_function
    def format_cents(cents)
      sign = cents < 0 ? "-" : ""
      abs = cents.abs
      dollars = abs / 100
      remainder = abs % 100
      format_str = "%s$%d.%02d"
      Kernel.format(format_str, sign, dollars, remainder)  
    end

    def round_half_up(value, denominator)
      (value + denominator / 2) / denominator
    end
  end
end
