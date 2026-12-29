FROM node:22-alpine
WORKDIR /app
COPY package*.json ./
COPY tsconfig.json ./
RUN npm ci --no-audit --no-fund
COPY prisma ./prisma
COPY prisma.config.mjs ./
RUN DATABASE_URL=postgresql://build:build@localhost:5432/build npx prisma generate --config prisma.config.mjs
COPY src ./src
COPY assets ./assets
RUN npm run build
CMD ["sh","-c","npm run db:migrate && npm run db:seed && npm start"]
