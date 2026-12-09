# Prairie Peak Outfitters

Prairie Peak Outfitters is a fictional outdoor-equipment store built with Ruby
on Rails and PostgreSQL. Customers can browse products, create an account, save
an address, and check out with provincial taxes. Staff use an admin dashboard
to manage the catalogue, content, tax rates, and orders.

The application brings together catalogue management, customer accounts,
shopping carts, checkout, order history, payment integration, and automated
testing in one store.

## What the store does

- Displays products by category, with search, filters, pagination, and product
  details.
- Saves a shopping cart in the browser session and lets customers update or
  remove items.
- Provides customer accounts, saved Canadian addresses, and provincial taxes.
- Shows an invoice before redirecting the customer to Stripe Checkout.
- Saves order details, prices, tax rates, and amounts for future reference.
- Provides customer order history and staff controls for paid and shipped
  orders.
- Allows staff to edit products, categories, images, About and Contact pages,
  and provincial tax rates.
- Uses Active Storage for image uploads and resized product images.
- Uses model validations, reusable view partials, SCSS, and Bootstrap's
  responsive navigation and grid.
- Includes Rails tests, Cypress browser tests, RuboCop, and a GitHub Actions
  workflow.

## Before you start

For the direct setup below, install:

- Ruby 3.1.2 and Bundler
- PostgreSQL, including a database user allowed to create databases
- Node.js and npm
- libvips for product image resizing
- Git

You also need an internet connection to install packages. Each computer has
its own database and uploaded files: accounts, orders, and changes made on
one computer do not automatically appear on another.

### Installing the prerequisites

These instructions use a terminal. On Windows, first install
[WSL](https://learn.microsoft.com/windows/wsl/install) and run the commands
inside your Linux distribution. On macOS or Linux, use the normal terminal.

1. Install [Git](https://git-scm.com/install/) and
   [Node.js](https://nodejs.org/en/download/). Verify them with `git --version`,
   `node --version`, and `npm --version`.
2. Install [Ruby](https://www.ruby-lang.org/en/documentation/installation/) 3.1.2
   and Bundler. Verify the installations with `ruby --version` and
   `bundle --version`. If Bundler is missing, run `gem install bundler`.
3. Install [PostgreSQL](https://www.postgresql.org/download/) and start its
   server. Create a PostgreSQL user with permission to create databases and
   set a password for that user; use those details in `.env` below.
4. Install [libvips](https://www.libvips.org/install.html). For example, on
   Debian or Ubuntu, run `sudo apt-get install libvips-dev` after updating the
   package lists. The database and native Ruby gems may also require the
   PostgreSQL development libraries and a compiler for your platform.

## Set up the store

1. Download or clone this repository and open a terminal in the project folder.
2. Start PostgreSQL on your computer.
3. Create a file named `.env` in the project folder. Add these settings,
   replacing the database values with the credentials for your own PostgreSQL
   installation:

   ```text
   DB_HOST=localhost
   DB_USER=postgres
   DB_PASSWORD=your_postgresql_password
   STRIPE_SECRET_KEY=
   ```

   Keep `.env` private and never commit real passwords or keys.
4. Install the Ruby dependencies:

   ```sh
   bundle install
   ```

5. Create the development database and its tables, then load the starter
   catalogue:

   ```sh
   ruby bin/rails db:prepare
   ruby bin/rails db:seed
   ```

6. Start the store:

   ```sh
   ruby bin/rails server
   ```

7. Open <http://localhost:3000>. Leave the terminal running while you use the
   store. Press `Ctrl+C` in that terminal to stop it.

The starter staff account uses `admin@prairiepeak.example` and `password123`
unless different `ADMIN_EMAIL` and `ADMIN_PASSWORD` values were set before
seeding. Sign in at <http://localhost:3000/admin>. These example credentials
are for local development only and must not be used on a public store.

If you already have a database, back it up before applying changes or running
seeds. Use `ruby bin/rails db:migrate` to apply new migrations. Keep the same
database and `storage` folder to preserve local accounts, orders, and uploads.
Re-running the seed script can change starter records depending on the version
of the script you are using; back up staff edits first.

### Restart an existing store

Start the same PostgreSQL server used for your original setup, open a terminal
in the project folder, and run `ruby bin/rails server`. Stop Rails with
`Ctrl+C` when finished. Do not create a new database or run seeds just to
restart the store.

The prepared WSL demonstration on the project owner's computer uses a
separate PostgreSQL instance and the local helper `sh bin/local-demo`, when
that helper is present. It connects to that computer's existing demonstration
database; it does not transfer accounts or orders to another computer.

### Starter catalogue

The seed script supplies products and categories for a new installation. The
prepared local demonstration has a 100-product starter catalogue, plus any
products added by staff. A GitHub copy will only include changes that have
actually been committed and pushed, so the catalogue in a fresh installation
depends on the version of the seed script in that copy.

## Browse and place a test order

1. Open the store and use **Categories** or the search bar to find a product.
2. Select a product, choose a quantity, and click **Add to cart**.
3. Open the cart to update quantities or remove items.
4. Create an account or sign in, then add your address and province when asked.
5. Review the invoice, including product prices, provincial tax, and total.
6. Click **Pay with card** to continue to Stripe Checkout.

For the payment step, obtain a Stripe **test-mode secret key** from the
[Stripe dashboard](https://dashboard.stripe.com/test/apikeys), place it in
`STRIPE_SECRET_KEY` in your private `.env`, and restart the server. In Stripe
test mode, use card number `4242 4242 4242 4242`, a future expiry date, and
any CVC. Never use live payment keys for a test demonstration.

After Stripe confirms payment and returns to the store, **My orders** shows
the order, products, taxes, and total. A cancelled checkout keeps the cart.
An internet connection and working Stripe test credentials are required for
the hosted payment page.

## Staff dashboard

Sign in at `/admin` to:

- Add or edit products, upload images, and assign multiple categories.
- Maintain categories and edit the About and Contact pages.
- Review customer orders, payment references, and order totals.
- Mark a paid order as shipped.
- View and update GST, PST, and HST rates for provinces and territories.

Tax rates should be checked against current rules before use. If an existing
database was created before the tax-precision migration, check Quebec's PST
rate: the older column could round `0.09975` to `0.0998`. Staff can correct it
in **Admin > Provinces**. The migration does not overwrite existing rates.

## How orders and validations work

The checkout copies the customer's shipping address, product unit prices, and
provincial tax rates to the order. The invoice shows the subtotal, applicable
taxes, and grand total. Later changes to product prices or tax rates do not
rewrite saved order totals.

Stripe-confirmed payments update orders to paid and save a payment reference;
staff can mark paid orders shipped. Product, customer, order, and other model
validations check required fields and appropriate formats and ranges, such as
product prices, quantities, postal codes, and tax rates.

## Run the checks

With PostgreSQL running, use the Ruby style checker and Rails test suite:

```sh
bundle exec rubocop
ruby bin/rails test
```

For Cypress browser tests, install the JavaScript dependencies and run the
tests against a running store:

```sh
npm install
npm run cy:run
```

The browser tests cover account sign-up and login, plus cart and invoice
behaviour. They create test accounts in the running server's database, so use
a separate test database if you do not want them in your regular store.
Stripe's hosted payment page is not automated by these browser tests.

GitHub Actions runs the Ruby style and test checks when code is pushed or a
pull request is opened. Its Ubuntu 24.04 runner uses Ruby 3.1.2 and a separate
PostgreSQL service.

## Source control

The project uses Git and GitHub to track changes. The history and the changes
in a particular commit can be reviewed with:

```sh
git log --oneline --graph --all
git show <commit-id>
```

Feature branches can be merged into `main` and pushed to the GitHub remote.
Run `git status` before committing to check which files are included.

## Images and deployment

Product images use Rails Active Storage, with thumbnail and larger variants.
Local uploads are stored in the project's `storage` folder. Optional Amazon
S3 configuration is available for a deployment with a separately provisioned
bucket and credentials. Do not commit credentials; verify uploads in the
chosen hosting environment.

Image sources and licences are listed in
[db/seeds/images/README.md](./db/seeds/images/README.md). Docker configuration
is also included; a local Docker build and a public deployment should each be
tested in the intended environment before relying on them.
