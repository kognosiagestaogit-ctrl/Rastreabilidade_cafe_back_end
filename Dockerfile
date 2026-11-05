FROM oven/bun:1 AS base

# Definir o diretório de trabalho
WORKDIR /app

# Etapa de dependências
FROM base AS deps
COPY package.json bun.lock ./
RUN bun install --frozen-lockfile

# Etapa de desenvolvimento
FROM base AS dev
COPY --from=deps /app/node_modules ./node_modules
COPY . .
EXPOSE 5173
CMD ["bun", "run", "dev", "--host", "0.0.0.0"]

# Etapa de build para produção
FROM base AS builder
COPY --from=deps /app/node_modules ./node_modules
COPY . .
ENV NODE_ENV=production
ENV NITRO_PRESET=node-server
# A compilação gera o servidor standalone de produção via Nitro
RUN bun run build

# Etapa de produção
FROM base AS runner
WORKDIR /app

COPY --from=deps /app/node_modules ./node_modules
COPY --from=builder /app/.output ./.output
COPY --from=builder /app/package.json ./package.json

ENV NODE_ENV=production
ENV PORT=3000
ENV HOST=0.0.0.0

EXPOSE 3000

# Executa o servidor Nitro de produção standalone
CMD ["bun", "run", "start"]
