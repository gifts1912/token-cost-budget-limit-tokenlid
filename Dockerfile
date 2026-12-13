FROM node:24-alpine

WORKDIR /app

RUN npm install -g token-cost-budget-limit-tokenlid-mcp@latest

ENTRYPOINT ["tokenlid", "mcp"]
