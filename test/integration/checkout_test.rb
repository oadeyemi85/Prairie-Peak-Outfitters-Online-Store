require "test_helper"
require "minitest/mock"

class CheckoutTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @province = Province.create!(name: "Manitoba", code: "MB", gst_rate: 0.05, pst_rate: 0.07, hst_rate: 0)
    @user = User.create!(username: "checkout_user", email: "checkout@example.com", password: "password123",
                         first_name: "Pat", last_name: "Camper", address_line1: "1 Main St", city: "Winnipeg",
                         postal_code: "R3C 0A5", province: @province, stripe_customer_id: "cus_test")
    @product = Product.create!(name: "Test Tent", sku: "TEST-1", description: "A tent for testing checkout.",
                               price: 100, stock_quantity: 5)
    sign_in @user
    post cart_items_path(product_id: @product.id, quantity: 2)
  end

  test "checkout displays the address and provincial invoice" do
    get new_checkout_path

    assert_response :success
    assert_match "Winnipeg", response.body
    assert_match "GST", response.body
    assert_match "PST", response.body
    assert_match "$224.00", response.body
  end

  test "checkout asks for a complete address" do
    @user.update!(postal_code: nil)

    get new_checkout_path

    assert_redirected_to edit_account_path
    assert_match "complete your address", flash[:alert]
  end

  test "checkout creates an order with address, product and tax snapshots" do
    stripe_session = Struct.new(:url).new("https://checkout.stripe.com/test")

    Stripe::Checkout::Session.stub(:create, stripe_session) do
      assert_difference "Order.count", 1 do
        post checkout_path
      end
    end

    order = @user.orders.last
    assert_redirected_to stripe_session.url
    assert_equal "1 Main St", order.shipping_address
    assert_equal @province, order.province
    assert_equal 2, order.order_items.first.quantity
    assert_equal 224, order.total
    assert order.unpaid?
  end

  test "confirmed payment is recorded and repeated confirmation does not reduce stock twice" do
    order = Order.build_for(@user, [[@product, 2]])
    order.save!
    stripe_session = Struct.new(:metadata, :payment_status, :mode, :currency, :amount_total,
                                :payment_intent, :customer).new(
                                  { "order_id" => order.id.to_s }, "paid", "payment", "cad", 22_400,
                                  "pi_test", "cus_test"
                                )

    Stripe::Checkout::Session.stub(:retrieve, stripe_session) do
      get success_checkout_path(order_id: order.id, session_id: "cs_test")
      post cart_items_path(product_id: @product.id, quantity: 1)
      get success_checkout_path(order_id: order.id, session_id: "cs_test")
    end

    assert_redirected_to order_path(order)
    assert order.reload.paid?
    assert_equal "pi_test", order.stripe_payment_id
    assert_equal 3, @product.reload.stock_quantity
    get cart_path
    assert_match "Test Tent", response.body
  end

  test "payment for the wrong amount does not mark the order paid" do
    order = Order.build_for(@user, [[@product, 2]])
    order.save!
    stripe_session = Struct.new(:metadata, :payment_status, :mode, :currency, :amount_total,
                                :payment_intent).new({ "order_id" => order.id.to_s },
                                                     "paid", "payment", "cad", 1, "pi_test")

    Stripe::Checkout::Session.stub(:retrieve, stripe_session) do
      get success_checkout_path(order_id: order.id, session_id: "cs_test")
    end

    assert_redirected_to cart_path
    assert_match "could not confirm", flash[:alert]
    assert order.reload.unpaid?
    assert_equal 5, @product.reload.stock_quantity
  end

  test "cancelled payment leaves the cart intact" do
    get cancel_checkout_path

    assert_redirected_to cart_path
    get cart_path
    assert_match "Test Tent", response.body
  end
end
