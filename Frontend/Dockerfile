FROM node:18

WORKDIR /app

# Copy package files first for better caching
COPY package*.json ./
RUN npm install

# Copy source code
COPY . .

# Run in development mode with Vite
EXPOSE 5173
CMD ["npm", "run", "dev"]