# SaaS Subscription & Billing System API

This is the backend for the SaaS Subscription & Billing System, built with Node.js and Express. It connects to an Oracle Database to execute pre-defined PL/SQL procedures, functions, and views for managing the business logic layer.

## Project Architecture

- **Node.js & Express**: Framework and application server
- **Oracle DB (`oracledb`)**: Driver used to connect to Oracle Database
- **SwaggerUI**: Interactive API documentation

## Setup Instructions

1. **Install Dependencies**
   ```bash
   npm install
   ```

2. **Environment Variables**
   Create a `.env` file based on `.env.example` (or configure your own):
   ```env
   DB_USER=MY_SCHEMA
   DB_PASSWORD=my_secret_password
   DB_CONNECTION_STRING=localhost:1521/XEPDB1
   PORT=3000
   ```

3. **Start the Development Server**
   ```bash
   npm run dev
   ```

4. **View API Documentation**
   Once started, the Swagger Docs will be available at `http://localhost:3000/api-docs`.

## Available Endpoints

- `POST /api/users` - Create user
- `PATCH /api/users/:id/status` - Update user status
- `POST /api/payment-methods` - Add payment method
- `POST /api/subscriptions` - Create subscription
- `GET /api/subscriptions/active` - Get active subscriptions
- `POST /api/subscriptions/:id/cancel` - Cancel subscription
- `POST /api/api/invoices/generate` - Generate invoice
- `GET /api/invoices/pending` - Get pending invoices
- `POST /api/payments/process` - Process payment
- `GET /api/dashboard` - Get dashboard statistics

## License
MIT
