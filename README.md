# Ethio Mall — Simple E-Commerce App

A minimal e-commerce demo with a separate frontend and backend. The backend has no database — all product data is hardcoded in memory, so the app is easy to run and deploy on a Linux virtual machine.

Build and deploy are **separate steps** for both frontend and backend: a `build.sh` produces the artifact / installs dependencies, and a separate script publishes or starts it. This lets you build once and deploy to one or more target machines.

## Docker Compose (this branch)

This branch packages the frontend and backend as a `docker-compose` stack — no Nginx install or Node runtime needed on the host, only Docker.

```bash
# build images and start both services
docker compose up -d --build

# frontend: http://localhost:8080   (Nginx serves the SPA and proxies /api -> backend)
# backend : http://localhost:4000   (direct API access)

docker compose logs -f     # follow logs
docker compose down        # stop and remove containers
```

How it works:
- `backend/Dockerfile` — Node 20 (alpine), installs production deps, runs `node src/index.js` on port 4000.
- `frontend/Dockerfile` — multi-stage: builds the Vite SPA with Node 20, then serves `dist` with `nginx:alpine`.
- `frontend/nginx.docker.conf` — serves the SPA (history-mode fallback) and reverse-proxies `/api/` to `backend:4000`, so the browser uses same-origin `/api` (no `config.js` API URL needed).
- `docker-compose.yml` — maps frontend `8080:80` and backend `4000:4000`.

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
│   ├── build.sh                # Build step: install production deps (npm ci --omit=dev)
│   ├── start.sh                # Deploy step: start in background (nohup + PID), no install
│   └── stop.sh                 # Stop script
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
│   ├── build.sh                # Build step: npm ci + npm run build -> dist/
│   ├── deploy.sh               # Deploy step: publish dist (dir or archive) to Nginx
│   └── stop.sh                 # Disable-site script
└── README.md
```

## Prerequisites (VM)

- Node.js 20+ and npm
- Nginx (`sudo dnf install -y nginx` or `sudo yum install -y nginx`)
- `unzip` only if you deploy `.zip` archives

## Deploy on a Linux VM (CentOS/RHEL)

### Backend (default port `4000`)

```bash
cd backend
chmod +x build.sh start.sh stop.sh
./build.sh              # build step: install production deps (npm ci --omit=dev)
./start.sh              # deploy step: start in background (nohup + PID)
./stop.sh               # stop it again
# custom port: PORT=4100 ./start.sh
```

`start.sh` no longer installs dependencies — run `./build.sh` first.

### Frontend (built with Vite, served by Nginx on port `8080`)

Two steps — build, then deploy:

```bash
cd frontend
chmod +x build.sh deploy.sh stop.sh

# 1) Build step: produces ./dist
./build.sh

# 2) Deploy step: publish the artifact to Nginx
./deploy.sh                                   # deploy ./dist (default)
./deploy.sh --dist /path/to/dist              # deploy a copied build directory
./deploy.sh --dist /path/to/dist.tar.gz       # deploy an archive (.tar.gz/.tgz/.tar/.zip)
./stop.sh                                      # remove the Nginx site and reload
```

Because build and deploy are separate, you can build on a CI/build machine, transfer the
artifact (`dist/` directory or a `.tar.gz`), and run `deploy.sh --dist <artifact>` on the target VM.

Tell the browser where the backend API lives (required for remote access):

```bash
BACKEND_URL=http://<vm-ip>:4000 ./deploy.sh
```

Then open `http://<vm-ip>:8080/`.

- `build.sh` installs dependencies and runs `npm run build`, producing `frontend/dist/`.
  It does not touch Nginx or the web root.
- `deploy.sh` copies the build artifact to `/var/www/ecommerce-mall`, generates `config.js`
  with `window.__APP_CONFIG__.API_BASE_URL = "<BACKEND_URL>"`, installs
  `/etc/nginx/conf.d/ecommerce-mall.conf`, and reloads Nginx.
- `deploy.sh` accepts `--dist <dir|archive>`, or the env vars `DIST_DIR` / `DIST_ARCHIVE`.
  It validates the artifact by checking for `index.html`.
- If `BACKEND_URL` is omitted, the deploy script defaults to `http://<primary-vm-ip>:4000`.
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