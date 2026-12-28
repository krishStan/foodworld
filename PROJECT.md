# FoodWorld

A food ordering system for learning Go, RabbitMQ, SQS, Redis and WebSockets.

This file is the single place for the plan, decisions and progress. When something changes, update the relevant section and add a line to the change log.

**Current step:** Problem 1, discussing the solution

## 1. What it does

- One restaurant, 10 dishes, 4 cooks.
- Each user starts with ₹1000 in a wallet. Ordering deducts money, cancelling refunds it.
- Each dish has 10 portions per 1-minute window, shared by all users. After that it shows "out of stock" until the next window.
- An order can be cancelled for 15 seconds. The frontend shows the countdown.
- Order status, portions left and the kitchen board update live.

Out of scope: real login, real payments, real emails.

## 2. Design

```
Browser --REST--> API --> Postgres (orders, wallet, portions, outbox)
   ^               |                       |
   |               +-> Redis               v
   |             (cache, rate limit)  Outbox relay
   |                                       v
   |                                   RabbitMQ
   |                                  +----+-----+
   |                                  v          v
   |                             Dispatcher   4 Cooks
   |                              |      |
   |                              v      v
   +-WebSocket- API <- Redis Pub/Sub    SQS -> Job worker
```

| Program | Job |
|---|---|
| `api` | REST for actions, WebSocket for live updates |
| `relay` | Publishes outbox events to RabbitMQ |
| `dispatcher` | Turns events into SQS jobs and live updates |
| `jobworker` | Confirms orders, creates invoices and emails |
| `kitchen` | 4 cooks, each cooking one portion at a time |

### Order statuses

```
PLACED --> CONFIRMED --> PREPARING --> READY
   |
   +--> CANCELLED
```

- `PLACED`: money deducted and portions reserved. The only status that can be cancelled.
- `CONFIRMED`: cancel window is over. One kitchen task is created per portion.
- `PREPARING`: the first portion has started cooking.
- `READY`: every portion is cooked.

### Planned tables

| Table | Holds |
|---|---|
| `users` | Name and wallet balance |
| `wallet_ledger` | Every debit and refund |
| `dishes` | Name and price |
| `dish_windows` | Portions sold per dish per 1-minute window |
| `orders` | Status, total, idempotency key, `cancel_until` |
| `order_items` | Dish, quantity, price at order time |
| `kitchen_tasks` | One row per portion to cook |
| `outbox` | Events waiting to be published |

## 3. Settings

These all live in config, not in the code.

| Setting | Value |
|---|---|
| Cancel window and SQS confirm delay | 15s |
| Cooking time per portion | 8s |
| Portion window | 1 min |
| Portions per dish per window | 10 |
| Cooks | 4 |
| Starting balance | ₹1000 |
| Outbox check | 500ms |
| SQS visibility timeout | 30s |
| SQS max attempts before DLQ | 3 |
| SQS long polling | 20s |
| Menu cache TTL (names and prices only) | 5 min |
| WebSocket ping | 30s |
| WebSocket reconnect | 1s, 2s, 4s... up to 30s |
| DB query timeout | 5s |
| Shutdown wait | 10s |

## 4. Decisions

| Decision | Why |
|---|---|
| Postgres is the source of truth | Money and stock need transactions. Redis must be safe to lose |
| Money is stored as integer paise | Avoids decimal rounding errors |
| Order, wallet, portions and outbox change in one transaction | All of it happens or none of it does |
| Events go through an outbox table | An event isn't lost if RabbitMQ is down |
| RabbitMQ for events, SQS for jobs | Learn when each one fits |
| One kitchen task per portion | Several cooks can share one order |
| Cancelled portions return to their original window | A new window never goes above 10 |
| REST and WebSocket together | REST for actions, WebSocket for pushing updates |
| ElasticMQ locally | SQS-compatible, no AWS account needed |

## 5. Progress

### Setup

- [x] 1. Create the Go module and Git repo
- [x] 2. Run Postgres with Docker Compose
- [x] 3. Create the first tables and seed data
- [x] 4. Start the API with config, a DB connection and `GET /health`
- [x] 5. Add `GET /dishes`

RabbitMQ, ElasticMQ, Redis and Redis Insight are added when a problem first needs them.

### Problems

For each one: discuss the solution, its effect on the design, how to optimise it, and which tests are missing.

- [ ] 1. Place an order with the wallet, without double spending
- [ ] 2. Enforce the 10-portion limit when many users order together
- [ ] 3. Stop duplicate orders (idempotency)
- [ ] 4. Publish events reliably (outbox, RabbitMQ)
- [ ] 5. Cancel and refund, including a cancel at the moment of confirmation (SQS)
- [ ] 6. Handle a cook crashing halfway through a portion
- [ ] 7. Handle failed jobs with the DLQ
- [ ] 8. Live updates, WebSocket disconnects and several API instances (Redis Pub/Sub)

Still to place: menu cache, rate limiting, frontend.

## 6. Problem notes

Copy this for each problem as we solve it:

```
### Problem N: title
- Solution:
- Effect on the design:
- Optimisation:
- Test cases:
- Still missing:
```

## 7. Open questions

- Fixed 1-minute window or rolling window for the portion limit? Using fixed for now, to be decided in problem 2.
- Plain HTML/JS or React for the frontend? React would need Node, which wasn't found on this machine.

## 8. Change log

| Date | Change |
|---|---|
| 2026-12-24 | Portion window changed from 10 min to 1 min |
| 2026-12-24 | Cancel window changed from 60s to 15s |
| 2026-12-24 | Kitchen changed from one cook per order to one task per portion |
| 2026-12-24 | WebSocket chosen instead of SSE |
| 2026-12-26 | Project file created |
| 2026-12-26 | Setup step 1 done: Go module, folders, Git and GitHub |
| 2026-12-26 | Setup step 2 done: Postgres 17 running in Docker Compose |
| 2026-12-26 | Setup step 3 done: six tables created, 10 dishes and 3 users seeded |
| 2026-12-28 | Paused during setup step 4: API code written, database password mismatch still to fix |
| 2026-12-28 | Setup step 4 done: API runs, `/health` returns 503 when Postgres is down and recovers |
| 2026-12-28 | Setup step 5 done: `GET /dishes` returns 10 dishes. Setup complete |
