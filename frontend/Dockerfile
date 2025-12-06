#############################################
##  Stage 1 — Builder (compila Next.js)
#############################################
FROM node:20-alpine AS builder

WORKDIR ./

# Instalar dependencias
COPY package*.json ./
RUN npm ci

# Copiar código
COPY . .

# Compilar NextJS
RUN npm run build


#############################################
## Stage 2 — Runner (imagen final)
#############################################
FROM node:20-alpine AS runner

WORKDIR /app

ENV NODE_ENV=production

# Solo copiar lo necesario
COPY --from=builder /app/package*.json ./
COPY --from=builder /app/.next ./.next
COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app/public ./public
COPY --from=builder /app/styles ./styles
COPY --from=builder /app/pages ./pages
COPY --from=builder /app/components ./components
COPY --from=builder /app/utils ./utils

EXPOSE 3000

CMD ["npm", "start"]