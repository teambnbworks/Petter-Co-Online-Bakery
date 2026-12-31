FROM node:22-alpine
WORKDIR /app
COPY server.js index.html admin.html ./
EXPOSE 8080
ENV PORT=8080
CMD ["node","server.js"]
