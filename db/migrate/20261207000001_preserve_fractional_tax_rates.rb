class PreserveFractionalTaxRates < ActiveRecord::Migration[7.1]
  def up
    %i[gst_rate pst_rate hst_rate].each do |rate|
      change_column :provinces, rate, :decimal, precision: 6, scale: 5, default: 0, null: false
      change_column :orders, rate, :decimal, precision: 6, scale: 5, default: 0, null: false
    end
  end

  def down
    raise ActiveRecord::IrreversibleMigration, "Reducing tax precision would lose saved rate data"
  end
end
