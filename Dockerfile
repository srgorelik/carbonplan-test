# Use an official Node image
FROM node:22-alpine

# Create app directory
WORKDIR /app

# Install dependencies separately for better caching
COPY package*.json ./
RUN npm install

# Copy the rest of the app
COPY . .

# Build the Next.js app
RUN npm run build

# Cloud Run sets PORT; default to 8080 if not set
ENV PORT=8080

EXPOSE 8080

# Start the app
CMD ["npm", "start"]
