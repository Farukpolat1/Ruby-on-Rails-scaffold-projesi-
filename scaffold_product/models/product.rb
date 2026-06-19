require 'sqlite3'

class Product
  attr_accessor :id, :name, :price, :stock, :created_at

  DB_PATH = File.join(__dir__, '../db/products.db')

  def initialize(attrs = {})
    @id         = attrs['id']   || attrs[:id]
    @name       = attrs['name'] || attrs[:name]
    @price      = (attrs['price'] || attrs[:price]).to_f
    @stock      = (attrs['stock'] || attrs[:stock]).to_i
    @created_at = attrs['created_at'] || attrs[:created_at]
  end

  # ── Veritabanı bağlantısı ──────────────────────────────────────────────────
  def self.db
    db = SQLite3::Database.new(DB_PATH)
    db.results_as_hash = true
    db
  end

  # ── READ ───────────────────────────────────────────────────────────────────
  def self.all
    db.execute("SELECT * FROM products ORDER BY id DESC").map { |row| new(row) }
  end

  def self.find(id)
    row = db.execute("SELECT * FROM products WHERE id = ?", id.to_i).first
    row ? new(row) : nil
  end

  # ── CREATE ─────────────────────────────────────────────────────────────────
  def self.create(attrs)
    product = new(attrs)
    return product unless product.valid?

    conn = db
    conn.execute(
      "INSERT INTO products (name, price, stock) VALUES (?, ?, ?)",
      product.name, product.price, product.stock
    )
    product.id = conn.last_insert_row_id
    product
  end

  # ── UPDATE ─────────────────────────────────────────────────────────────────
  def update(attrs)
    @name  = attrs[:name]  || attrs['name']  || @name
    @price = (attrs[:price] || attrs['price'] || @price).to_f
    @stock = (attrs[:stock] || attrs['stock'] || @stock).to_i
    return self unless valid?

    self.class.db.execute(
      "UPDATE products SET name = ?, price = ?, stock = ? WHERE id = ?",
      @name, @price, @stock, @id
    )
    self
  end

  # ── DELETE ─────────────────────────────────────────────────────────────────
  def destroy
    self.class.db.execute("DELETE FROM products WHERE id = ?", @id)
  end

  # ── Validasyon ─────────────────────────────────────────────────────────────
  def valid?
    @errors = []
    @errors << "İsim boş olamaz"      if name.to_s.strip.empty?
    @errors << "Fiyat 0'dan büyük olmalı" if price.to_f <= 0
    @errors << "Stok negatif olamaz"   if stock.to_i < 0
    @errors.empty?
  end

  def errors
    @errors || []
  end

  # ── Yardımcı ───────────────────────────────────────────────────────────────
  def persisted?
    !@id.nil?
  end

  def price_formatted
    "%.2f ₺" % @price
  end
end
