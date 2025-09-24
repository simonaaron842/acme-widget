# frozen_string_literal: true

$LOAD_PATH.unshift(File.expand_path("../src", __dir__))
require "shopcore/product_store"
require "shopcore/shipping_calculator"
require "shopcore/promotions/second_item_discount"
require "shopcore/shopping_cart"

RSpec.describe ShopCore::ShoppingCart do
  let(:product_store) do
    ShopCore::ProductStore.new([
      { sku: "R01", title: "Red Widget",   cost_cents: 3295 },
      { sku: "G01", title: "Green Widget", cost_cents: 2495 },
      { sku: "B01", title: "Blue Widget",  cost_cents:  795 }
    ])
  end

  let(:shipping_calculator) do
    ShopCore::ShippingCalculator.new([
      { max_cents: 5000, cost_cents: 495 },
      { max_cents: 9000, cost_cents: 295 },
      { max_cents: Float::INFINITY, cost_cents: 0 }
    ])
  end

  let(:promotions) { [ShopCore::Promotions::SecondItemDiscount.new("R01")] }

  subject(:cart) { described_class.new(product_store: product_store, shipping_calculator: shipping_calculator, promotions: promotions) }

  it "B01, G01 => $37.85" do
    cart.add_item("B01").add_item("G01")
    expect(cart.total_formatted).to eq("$37.85")
  end

  it "R01, R01 => $54.37" do
    cart.add_item("R01").add_item("R01")
    expect(cart.total_formatted).to eq("$54.37")
  end

  it "R01, G01 => $60.85" do
    cart.add_item("R01").add_item("G01")
    expect(cart.total_formatted).to eq("$60.85")
  end

  it "B01, B01, R01, R01, R01 => $98.27" do
    cart.add_item("B01").add_item("B01").add_item("R01").add_item("R01").add_item("R01")
    expect(cart.total_formatted).to eq("$98.27")
  end
end
