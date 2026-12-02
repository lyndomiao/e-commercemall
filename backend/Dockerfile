FROM node:20-alpine

WORKDIR /app
ENV NODE_ENV=production

ARG NPM_REGISTRY=https://registry.npmmirror.com
COPY package.json package-lock.json ./
RUN npm ci --omit=dev --registry=$NPM_REGISTRY && npm cache clean --force

COPY src ./src

EXPOSE 4000
CMD ["node", "src/index.js"]