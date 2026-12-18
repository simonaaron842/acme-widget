# Shopping Cart Implementation

A clean, extensible checkout engine built with Ruby that models **products**, **promotions**, and **shipping rules** using dependency injection and strategy patterns for maximum flexibility.

---

## How it works

### Design

- **ProductStore**: immutable product inventory (`sku`, `title`, `cost_cents`).
- **ShoppingCart**: accepts dependencies (product_store, shipping_calculator, promotions). It exposes `add_item(sku)` and `calculate_total`.
- **Promotions (Strategy Pattern)**: each promotion responds to `calculate_discount(cart_items)` and returns the **discount** (in cents) it applies.
  - Initial promotion implemented: **Buy one R01, get the second half price**.
- **ShippingCalculator**: a tiered calculator that maps **subtotal after discounts** to a shipping fee.

All money is handled in **integer cents** to avoid floating-point errors. Where half cents occur (e.g. 50% of $32.95), we round **half up** to the nearest cent (e.g. $16.475 → $16.48).

### Assumptions

//assumptions added for readability
- Currency is USD. No tax/VAT.
- Shipping fee depends on the **discounted subtotal**.
- Promotions are additive and applied on top of each other (if more were added later). Order doesn't matter as they compute **discounts**, not mutated prices.
- Unknown product SKUs raise an error.

### Example

Given products:

- R01 (Red) — $32.95
- G01 (Green) — $24.95
- B01 (Blue) — $7.95

Shipping rules:

- subtotal **under $50** → **$4.95**
- subtotal **under $90** → **$2.95**
- subtotal **$90 or more** → **free**

Promotion:

- **Buy one R01, get the second half price**

### Expected totals

| Items                   | Expected |
| ----------------------- | -------: |
| B01, G01                |   $37.85 |
| R01, R01                |   $54.37 |
| R01, G01                |   $60.85 |
| B01, B01, R01, R01, R01 |   $98.27 |

---

## Run it

```bash
# Ruby 3.x is fine
bundle install
bin/checkout B01 G01
bin/checkout R01 R01
bin/checkout R01 G01
bin/checkout B01 B01 R01 R01 R01
```

Or run tests:

```bash
bundle exec rspec
```

---

## Project structure

```
.
├── Gemfile
├── bin/
│   └── checkout       
├── src/
│   └── shopcore/
│       ├── shopping_cart.rb
│       ├── product_store.rb
│       ├── shipping_calculator.rb
│       ├── currency_formatter.rb
│       └── promotions/
│           └── second_item_discount.rb
└── spec/
    ├── shopping_cart_spec.rb
    └── spec_helper.rb
```

---

## Notes on extensibility

- Add new promotion types by creating more classes in `src/shopcore/promotions/` that implement `calculate_discount(cart_items)`.
- Swap shipping logic by passing a different object that responds to `calculate_fee(subtotal_cents)`.
- `ShoppingCart` has a **tiny interface** and uses **dependency injection** to keep it testable and open for extension.

---
