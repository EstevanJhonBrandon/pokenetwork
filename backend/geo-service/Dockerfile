FROM node:18-alpine

WORKDIR /src

COPY package*.json ./
RUN npm ci --only=production

COPY . .

EXPOSE 8003

CMD ["npm", "start"]