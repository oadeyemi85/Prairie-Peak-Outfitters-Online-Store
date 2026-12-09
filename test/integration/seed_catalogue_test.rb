require "test_helper"

class SeedCatalogueTest < ActiveSupport::TestCase
  test "seeds 100 products and preserves existing records on repeat" do
    Rails.application.load_seed

    assert_equal 100, Product.count
    assert_operator Category.count, :>=, 4
    assert(Product.all.all? { |product| product.categories.any? && product.image.attached? })

    product = Product.find_by!(sku: "TNT-001")
    product.update!(name: "Staff-edited tent", price: 250)
    Rails.root.join("db/seeds/images/sleeping-gear.jpg").open do |image|
      product.image.attach(io: image, filename: "staff-photo.jpg", content_type: "image/jpeg")
    end
    photo_id = product.image.blob.id
    province = Province.find_by!(code: "MB")
    province.update!(pst_rate: 0.06)
    user = User.create!(username: "seed_customer", email: "seed_customer@example.com", password: "password123")

    Rails.application.load_seed

    assert_equal 100, Product.count
    assert_equal "Staff-edited tent", product.reload.name
    assert_equal 250, product.price
    assert_equal photo_id, product.image.blob.id
    assert_equal BigDecimal("0.06"), province.reload.pst_rate
    assert User.exists?(user.id)
  end
end
