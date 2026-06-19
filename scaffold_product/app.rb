require 'sinatra/base'
require_relative 'db/setup'
require_relative 'models/product'

class ProductApp < Sinatra::Base
  set :views, File.join(__dir__, 'views')
  set :public_folder, File.join(__dir__, 'public')

  # Uygulama başlarken veritabanını hazırla
  setup_database

  # ── GET /  →  /products'a yönlendir ──────────────────────────────────────
  get '/' do
    redirect '/products'
  end

  # ── INDEX: GET /products ──────────────────────────────────────────────────
  get '/products' do
    @products = Product.all
    erb :'products/index'
  end

  # ── NEW: GET /products/new ────────────────────────────────────────────────
  get '/products/new' do
    @product = Product.new
    erb :'products/new'
  end

  # ── CREATE: POST /products ────────────────────────────────────────────────
  post '/products' do
    @product = Product.create(
      name:  params[:name],
      price: params[:price],
      stock: params[:stock]
    )

    if @product.persisted?
      @notice = "\"#{@product.name}\" başarıyla eklendi."
      redirect "/products/#{@product.id}"
    else
      erb :'products/new'
    end
  end

  # ── SHOW: GET /products/:id ───────────────────────────────────────────────
  get '/products/:id' do
    @product = Product.find(params[:id])
    halt 404, "Ürün bulunamadı" unless @product
    erb :'products/show'
  end

  # ── EDIT: GET /products/:id/edit ─────────────────────────────────────────
  get '/products/:id/edit' do
    @product = Product.find(params[:id])
    halt 404, "Ürün bulunamadı" unless @product
    erb :'products/edit'
  end

  # ── UPDATE: POST /products/:id ────────────────────────────────────────────
  post '/products/:id' do
    @product = Product.find(params[:id])
    halt 404, "Ürün bulunamadı" unless @product

    @product.update(
      name:  params[:name],
      price: params[:price],
      stock: params[:stock]
    )

    if @product.errors.empty?
      @notice = "\"#{@product.name}\" başarıyla güncellendi."
      redirect "/products/#{@product.id}"
    else
      erb :'products/edit'
    end
  end

  # ── DELETE: POST /products/:id/delete ────────────────────────────────────
  post '/products/:id/delete' do
    product = Product.find(params[:id])
    halt 404, "Ürün bulunamadı" unless product

    name = product.name
    product.destroy

    @notice = "\"#{name}\" silindi."
    @products = Product.all
    erb :'products/index'
  end

  run! if app_file == $0
end
