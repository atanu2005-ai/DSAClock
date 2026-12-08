# Build Vite's optimized static production bundle.
FROM node:22-alpine AS build

WORKDIR /app

# Install the exact dependency tree from the committed lockfile.
COPY package.json package-lock.json ./
RUN npm ci

# Add the app sources and generate the production bundle in /app/dist.
COPY . .
RUN npm run build

# Serve static files and proxy API requests through Nginx.
FROM nginx:alpine AS runtime

# Replace the default site and publish only the built frontend assets.
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist/ /usr/share/nginx/html/

EXPOSE 80
