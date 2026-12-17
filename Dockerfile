FROM node:24-alpine AS build
WORKDIR /app

COPY package*.json ./
RUN npm ci --no-audit --no-fund

COPY . .
RUN npm run build

FROM node:24-alpine AS runtime
WORKDIR /app

ENV NODE_ENV=production
ENV HOST=0.0.0.0
ENV PORT=3000

COPY --from=build /app/package.json ./package.json
COPY --from=build /app/api ./api
COPY --from=build /app/server ./server
COPY --from=build /app/dist ./dist

USER node
EXPOSE 3000
CMD ["node", "server/local.mjs"]