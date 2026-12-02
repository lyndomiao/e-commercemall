# Ethio Mall — Simple E-Commerce App

A minimal e-commerce demo with a separate frontend and backend. The backend has no database — all product data is hardcoded in memory, so the app is easy to run and deploy on a Linux virtual machine.

## Tech Stack

- **Frontend**: Vue 3 + Vite + Element Plus + Pinia + Vue Router (native `fetch`, no extra HTTP library)
- **Backend**: Node.js + Express (RESTful API, in-memory data, only `express` as a dependency)
- **Theme**: Ethio Telecom green inspired UI

## Project Structure

```
ecommerce-mall/
├── backend/
│   ├── src/
│   │   ├── index.js            # Express entrypoint
│   │   ├── data/products.js    # Hardcoded products & categories
│   │   ├── routes/             # products, categories, cart, orders, auth
│   │   └── utils/pricing.js    # Price / VAT / shipping calculation
│   ├── package.json
│   ├── start.sh                # VM start script (nohup + PID)
│   └── stop.sh                 # VM stop script
├── frontend/
│   ├── src/
│   │   ├── main.js
│   │   ├── router/
│   │   ├── stores/             # Pinia: cart & auth
│   │   ├── api/                # fetch-based API wrappers
│   │   ├── components/
│   │   ├── layouts/
│   │   ├── views/              # Home, Products, Detail, Cart, Checkout, Success, Login
│   │   └── styles/theme.css
│   ├── nginx.conf              # Nginx site config (serves dist, SPA fallback)
│   ├── package.json
│   ├── start.sh                # VM build + deploy script (Nginx)
│   └── stop.sh                 # VM disable-site script
└── README.md
```

## Prerequisites (VM)

- Node.js 20+ and npm
- Nginx (`sudo dnf install -y nginx` or `sudo yum install -y nginx`)

## Deploy on a Linux VM (CentOS/RHEL)

Backend (default port `4000`):

```bash
cd backend
chmod +x start.sh stop.sh
./start.sh              # install deps + start in background
./stop.sh               # stop it again
# custom port: PORT=4100 ./start.sh
```

Frontend (built and served by Nginx on port `8080`):

```bash
cd frontend
chmod +x start.sh stop.sh
./start.sh              # npm ci + build + deploy to /var/www/ecommerce-mall + reload Nginx
./stop.sh               # remove the Nginx site and reload

# Tell the browser where the backend API lives (required for remote access):
BACKEND_URL=http://<vm-ip>:4000 ./start.sh
```

Then open `http://<vm-ip>:8080/`.

- `start.sh` builds the SPA, copies `dist` to `/var/www/ecommerce-mall`, generates `config.js`
  with `window.__APP_CONFIG__.API_BASE_URL = "<BACKEND_URL>"`, installs
  `/etc/nginx/conf.d/ecommerce-mall.conf`, and reloads Nginx.
- If `BACKEND_URL` is omitted, the script defaults to `http://<primary-vm-ip>:4000`.
- The backend enables CORS (`*`), so the browser calls it directly.
- The frontend talks to the backend through `window.__APP_CONFIG__.API_BASE_URL`
  (read in `src/api/http.js`); leave it empty to use same-origin relative `/api` if you
  put a reverse proxy in front.

## Run Locally (development, without Nginx)

Backend (default port `4000`):

```bash
cd backend
npm install
npm start
```

Frontend (Vite dev server on `5173`, proxies `/api` to `http://localhost:4000`):

```bash
cd frontend
npm install
npm run dev
```

Then open http://localhost:5173

## API Endpoints

| Method | Path                  | Description                                   |
| ------ | --------------------- | --------------------------------------------- |
| GET    | `/api/health`         | Health check                                  |
| GET    | `/api/categories`     | List categories                               |
| GET    | `/api/products`       | List products (`category`, `q`, `sort`, `page`, `pageSize`) |
| GET    | `/api/products/:id`   | Product detail with related products          |
| POST   | `/api/cart/price`     | Price a set of items (subtotal, VAT, shipping)|
| POST   | `/api/orders`         | Create an order                               |
| GET    | `/api/orders/:id`     | Get an order by id                            |
| POST   | `/api/auth/login`     | Demo login (any email + 4+ char password)     |

## Notes

- Prices are in Ethiopian Birr (ETB). VAT is 15%; orders of ETB 5000+ ship free, otherwise ETB 100.
- Order and stock changes are kept in memory only and reset when the backend restarts.
- Payments are simulated (Cash on Delivery / Telebirr); no real payment processing.
- Product images are bundled in `frontend/public/img` (sourced from Wikimedia Commons for demo purposes), so they are served locally and need no external image host at runtime.