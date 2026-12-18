<p align="center">
  <a href="https://www.watchlog.dev"><img src="images/banner.png" alt="Watch Price Alerts API by Watchlog" width="100%"></a>
</p>

# Watch Price Alerts API

[![Get API key](https://img.shields.io/badge/Watchlog-Get%20an%20API%20key-111827)](https://www.watchlog.dev/signup) [![API docs](https://img.shields.io/badge/Docs-API%20reference-0EA5E9)](https://www.watchlog.dev/docs) [![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

The **Watchlog Watch Price Alerts API** adds a watch with a target price and changes its alerts later. Watchlog emails the account owner when the price drops, reaches the target or the watch is back on the market.

- **Track a Watch with a Target Price** — Adds a watch to your watchlist: a model by its reference number (126610LN), priced at the lowest asking price among the current listings that match its filters, with how many there are as stock; or one listing by its id (id49860660) or its link, priced at its asking price until it's sold.
- **Change Alerts** — Target price, drop alerts, check interval, or pause.

Use it to buy a reference at the right price, to watch a grail come back on the market or to add alerts to your own product.

| Endpoint | Request | Cost |
|---|---|---|
| [Track a Watch with a Target Price](#track-a-watch-with-a-target-price) | `POST /products` | 1 credit per price check |
| [Change Alerts](#change-alerts) | `PATCH /products/{id}` | No credit |

## Table of contents

- [How it works](#how-it-works)
- [Track a Watch with a Target Price](#track-a-watch-with-a-target-price)
- [Change Alerts](#change-alerts)
- [Code examples in other languages](#code-examples-in-other-languages)
- [Use cases](#use-cases)
- [Why Watchlog?](#why-watchlog)
- [FAQ](#faq)
- [Official SDKs](#official-sdks)
- [Related repositories](#related-repositories)
- [Support](#support)

## How it works

1. **[Create a Watchlog account](https://www.watchlog.dev/signup)** and copy your API key from [your account](https://www.watchlog.dev/app#api).
2. **Call `https://www.watchlog.dev/api/v1`** with the header `Authorization: Bearer YOUR_API_KEY`.
3. **Use the result** in your app, or let Watchlog email you when a price moves.

```bash
export WATCHLOG_API_KEY="your-api-key"
pip install requests        # Python
# TypeScript: Node.js 18+ (native fetch), run with `npx tsx file.ts`
```

## Track a Watch with a Target Price

Adds a watch to your watchlist: a model by its reference number (126610LN), priced at the lowest asking price among the current listings that match its filters, with how many there are as stock; or one listing by its id (id49860660) or its link, priced at its asking price until it's sold. A model can be narrowed to a condition (new: new or unworn; used: pre-owned) and to where its sellers are (a region: europe, north-america, asia-pacific, middle-east; or one country: us, de, it, uk, fr, ch, es, nl, be, at, pl, jp, hk, sg, ae, ca, au), written after its reference with colons, condition first: 126610LN:new, 126610LN:used:europe, 5711/1A-010:de. Prices differ between new and pre-owned watches, and between regions (taxes, import duties, shipping), so a filtered model compares like with like. Each combination is its own watch, with its own price and history; a listing takes no filters. The first check runs in the background within seconds (checking is true until then): poll GET /products/{id}, or send wait: true to get the answer once it's done (up to 45 seconds). Each price check of a tracked product costs 1 credit; a product checked daily uses about 30 credits a month. Each alert email costs 60 credits on the free plan, 20 with credit packs, 10 on Starter, 3 on Pro, 1 on Business; without enough credits, the alert isn't sent. Without credits the product is added and its first check waits. What the watch market answers shows on the product (last_error), never as an error here. Adding a product you already track returns it unchanged, with status 200.

`POST https://www.watchlog.dev/api/v1/products` · **1 credit per price check** · [API reference](https://www.watchlog.dev/docs)

### Request parameters

| Parameter | In | Type | Required | Description |
|---|---|---|---|---|
| `product` | body | string | ✅ | Reference number (126610LN), with its filters if any (126610LN:used:europe), listing id (id49860660) or listing link |
| `marketplace` | body | string (`com`, `eu`, `co.uk`) | — | Currency of the prices: com (USD), eu (EUR), co.uk (GBP) |
| `target_price` | body | number | — | Email the owner when the price goes at or below this amount (on the free plan, for the first 5 products with an alert). null removes it. |
| `interval_minutes` | body | integer (`5`, `30`, `60`, `360`, `720`, `1440`) | — | Minutes between two checks (1440 = daily). Checks faster than daily need a plan or a credit pack: every 60 minutes with a pack or Starter, 30 with Pro, 5 with Business. |
| `wait` | body | boolean | — | Answer once the first check is done (up to 45 seconds). Counts as a history read (600 per hour). |

### Python example

```python
import os

import requests

API_KEY = os.environ["WATCHLOG_API_KEY"]
HEADERS = {"Authorization": f"Bearer {API_KEY}"}

response = requests.post(
    "https://www.watchlog.dev/api/v1/products",
    headers=HEADERS,
    json={'product': '126610LN', 'marketplace': 'com', 'target_price': 13500},
    timeout=120,
)
response.raise_for_status()

data = response.json()
print(data)
```

### TypeScript example

```typescript
type TrackAWatchWithATargetPrice = {
  product_id?: string;
  watch_id?: string;
  marketplace?: string;
  url?: string;
  title?: string;
  image?: string;
  brand?: string;
  currency?: string;
  price?: number;
  first_price?: number;
  lowest_price?: number;
  highest_price?: number;
  in_stock?: boolean;
  stock?: string;
  coupon?: string;
  seller?: string;
  best_sellers_rank?: string;
  target_price?: number;
  alert_on_drop?: boolean;
  alerts_paused?: boolean;
  interval_minutes?: number;
  status?: string;
  pause_reason?: string;
  last_error?: string;
  found_on?: string[];
  [key: string]: unknown;
};

const headers = { Authorization: `Bearer ${process.env.WATCHLOG_API_KEY!}`, "Content-Type": "application/json" };

const response = await fetch("https://www.watchlog.dev/api/v1/products", {
  method: "POST",
  headers,
  body: JSON.stringify({
  "product": "126610LN",
  "marketplace": "com",
  "target_price": 13500
}),
});
if (!response.ok) throw new Error(`HTTP ${response.status}: ${await response.text()}`);

const data = (await response.json()) as TrackAWatchWithATargetPrice;
console.log(data);
```

### Output example

Example response from the API reference, abridged.

```json
{
  "product_id": "8f0b3c7e-2a4d-4e51-9c1a-6d2f1b9e7a30",
  "watch_id": "126610LN",
  "marketplace": "com",
  "url": "https://www.watchlog.dev/go/126610LN",
  "title": "Rolex Submariner Date 126610LN",
  "image": "https://www.watchlog.dev/api/images/0123456789abcdef0123456789abcdef.jpg",
  "brand": "Rolex",
  "currency": "USD",
  "price": 14100,
  "first_price": 14950,
  "lowest_price": 13900,
  "highest_price": 14950,
  "in_stock": true,
  "stock": "42 listings",
  "coupon": null,
  "seller": "example",
  "best_sellers_rank": null,
  "target_price": 13500,
  "alert_on_drop": true,
  "alerts_paused": false,
  "interval_minutes": 1440,
  "status": "active",
  "pause_reason": null,
  "last_error": null,
  "found_on": []
}
```

### Response fields

| Field | Type | Description |
|---|---|---|
| `product_id` | string | Id of this watchlist entry |
| `watch_id` | string | A watch model's reference number (126610LN), optionally followed by a condition (:new, :used) and where its sellers are (:europe, :north-america, :asia-pacific, |
| `marketplace` | string | Currency: com (USD), eu (EUR), co.uk (GBP) |
| `url` | string | Link to the watch's listings (a model) or to the listing |
| `title` | string | null until the first check |
| `image` | string | Main product image |
| `brand` | string | Watch brand |
| `currency` | string | ISO code, e.g. USD, EUR, GBP. A listing keeps its seller's currency |
| `price` | number | Latest price: a model's lowest asking price among the listings matching its filters, or the listing's; null when none has a price |
| `first_price` | number | Price at the first check. It starts over, like lowest_price and highest_price, if the price's currency changes. A price the store converted to another currency  |
| `lowest_price` | number | Lowest price seen |
| `highest_price` | number | Highest price seen |
| `in_stock` | boolean | null until the first check |
| `stock` | string | How many listings match a model ("42 listings"), or "For sale" / "Sold" for a listing |
| `coupon` | string | Always null: listings have no coupons |
| `seller` | string | Country code of the seller (US, DE, UK…): of the cheapest matching listing for a model, of the listing's seller for a listing |
| `best_sellers_rank` | string | Always null for watches |
| `target_price` | number | Alert threshold |
| `alert_on_drop` | boolean | Email when the price drops or the product is back on the market (on the free plan, for the first 5 products with an alert) |
| `alerts_paused` | boolean | true when the product has an alert set (alert_on_drop or target_price) but no email goes: past the free plan's 5 products with an alert. A plan or a credit pack |
| `interval_minutes` | integer | Minutes between two checks |
| `status` | string | Paused products aren't checked |
| `pause_reason` | string | Who paused it: user (you, resumed with paused: false) or team (our team: only we resume it, write to us; paused: false answers paused_by_team). null while activ |
| `last_error` | string | Why the last check didn't go through, if it didn't |
| `found_on` | string[] | Always empty: there is no other marketplace to find it on |

## Change Alerts

Target price, drop alerts, check interval, or pause. Send only what changes. On the free plan, alerts (price drop, back on the market, target price) email for the first 5 products added among the active ones with an alert set; the others stay tracked, without emails (alerts_paused: true), until one of those has its alert turned off or is paused. A plan or a credit pack alerts on every product. alert_on_drop and target_price can be set on any product either way.

`PATCH https://www.watchlog.dev/api/v1/products/{id}` · **No credit** · [API reference](https://www.watchlog.dev/docs)

### Request parameters

| Parameter | In | Type | Required | Description |
|---|---|---|---|---|
| `id` | path | string | ✅ | product_id returned when the product was added |
| `target_price` | body | number | — | Email the owner when the price goes at or below this amount (on the free plan, for the first 5 products with an alert). null removes it. |
| `interval_minutes` | body | integer (`5`, `30`, `60`, `360`, `720`, `1440`) | — | Minutes between two checks (1440 = daily). Checks faster than daily need a plan or a credit pack: every 60 minutes with a pack or Starter, 30 with Pro, 5 with Business. |
| `alert_on_drop` | body | boolean | — | Email when the price drops or the product is back on the market (on the free plan, for the first 5 products with an alert) |
| `paused` | body | boolean | — | Stop checking (and charging) for now; false resumes, unless our team paused it (paused_by_team) |

### Python example

```python
import os

import requests

API_KEY = os.environ["WATCHLOG_API_KEY"]
HEADERS = {"Authorization": f"Bearer {API_KEY}"}

response = requests.patch(
    "https://www.watchlog.dev/api/v1/products/8f0b3c7e-2a4d-4e51-9c1a-6d2f1b9e7a30",
    headers=HEADERS,
    json={'target_price': 13000, 'alert_on_drop': True},
    timeout=120,
)
response.raise_for_status()

data = response.json()
print(data)
```

### TypeScript example

```typescript
type ChangeAlerts = {
  product_id?: string;
  watch_id?: string;
  marketplace?: string;
  url?: string;
  title?: string;
  image?: string;
  brand?: string;
  currency?: string;
  price?: number;
  first_price?: number;
  lowest_price?: number;
  highest_price?: number;
  in_stock?: boolean;
  stock?: string;
  coupon?: string;
  seller?: string;
  best_sellers_rank?: string;
  target_price?: number;
  alert_on_drop?: boolean;
  alerts_paused?: boolean;
  interval_minutes?: number;
  status?: string;
  pause_reason?: string;
  last_error?: string;
  found_on?: string[];
  [key: string]: unknown;
};

const headers = { Authorization: `Bearer ${process.env.WATCHLOG_API_KEY!}`, "Content-Type": "application/json" };

const response = await fetch("https://www.watchlog.dev/api/v1/products/8f0b3c7e-2a4d-4e51-9c1a-6d2f1b9e7a30", {
  method: "PATCH",
  headers,
  body: JSON.stringify({
  "target_price": 13000,
  "alert_on_drop": true
}),
});
if (!response.ok) throw new Error(`HTTP ${response.status}: ${await response.text()}`);

const data = (await response.json()) as ChangeAlerts;
console.log(data);
```

### Output example

Example response from the API reference, abridged.

```json
{
  "product_id": "8f0b3c7e-2a4d-4e51-9c1a-6d2f1b9e7a30",
  "watch_id": "126610LN",
  "marketplace": "com",
  "url": "https://www.watchlog.dev/go/126610LN",
  "title": "Rolex Submariner Date 126610LN",
  "image": "https://www.watchlog.dev/api/images/0123456789abcdef0123456789abcdef.jpg",
  "brand": "Rolex",
  "currency": "USD",
  "price": 14100,
  "first_price": 14950,
  "lowest_price": 13900,
  "highest_price": 14950,
  "in_stock": true,
  "stock": "42 listings",
  "coupon": null,
  "seller": "example",
  "best_sellers_rank": null,
  "target_price": 13500,
  "alert_on_drop": true,
  "alerts_paused": false,
  "interval_minutes": 1440,
  "status": "active",
  "pause_reason": null,
  "last_error": null,
  "found_on": []
}
```

### Response fields

| Field | Type | Description |
|---|---|---|
| `product_id` | string | Id of this watchlist entry |
| `watch_id` | string | A watch model's reference number (126610LN), optionally followed by a condition (:new, :used) and where its sellers are (:europe, :north-america, :asia-pacific, |
| `marketplace` | string | Currency: com (USD), eu (EUR), co.uk (GBP) |
| `url` | string | Link to the watch's listings (a model) or to the listing |
| `title` | string | null until the first check |
| `image` | string | Main product image |
| `brand` | string | Watch brand |
| `currency` | string | ISO code, e.g. USD, EUR, GBP. A listing keeps its seller's currency |
| `price` | number | Latest price: a model's lowest asking price among the listings matching its filters, or the listing's; null when none has a price |
| `first_price` | number | Price at the first check. It starts over, like lowest_price and highest_price, if the price's currency changes. A price the store converted to another currency  |
| `lowest_price` | number | Lowest price seen |
| `highest_price` | number | Highest price seen |
| `in_stock` | boolean | null until the first check |
| `stock` | string | How many listings match a model ("42 listings"), or "For sale" / "Sold" for a listing |
| `coupon` | string | Always null: listings have no coupons |
| `seller` | string | Country code of the seller (US, DE, UK…): of the cheapest matching listing for a model, of the listing's seller for a listing |
| `best_sellers_rank` | string | Always null for watches |
| `target_price` | number | Alert threshold |
| `alert_on_drop` | boolean | Email when the price drops or the product is back on the market (on the free plan, for the first 5 products with an alert) |
| `alerts_paused` | boolean | true when the product has an alert set (alert_on_drop or target_price) but no email goes: past the free plan's 5 products with an alert. A plan or a credit pack |
| `interval_minutes` | integer | Minutes between two checks |
| `status` | string | Paused products aren't checked |
| `pause_reason` | string | Who paused it: user (you, resumed with paused: false) or team (our team: only we resume it, write to us; paused: false answers paused_by_team). null while activ |
| `last_error` | string | Why the last check didn't go through, if it didn't |
| `found_on` | string[] | Always empty: there is no other marketplace to find it on |

## Code examples in other languages

Ready-to-run examples live in [`examples/`](examples); each reads your key from `WATCHLOG_API_KEY`.

| Language | `create-alert` | `update-alert` |
|---|---|---|
| cURL (Bash) | [create_alert.sh](examples/curl/create_alert.sh) | [update_alert.sh](examples/curl/update_alert.sh) |
| PHP | [create_alert.php](examples/php/create_alert.php) | [update_alert.php](examples/php/update_alert.php) |
| C# | [CreateAlert.cs](examples/csharp/CreateAlert.cs) | [UpdateAlert.cs](examples/csharp/UpdateAlert.cs) |
| Go | [create_alert.go](examples/go/create_alert.go) | [update_alert.go](examples/go/update_alert.go) |
| Java | [CreateAlertExample.java](examples/java/CreateAlertExample.java) | [UpdateAlertExample.java](examples/java/UpdateAlertExample.java) |
| Ruby | [create_alert.rb](examples/ruby/create_alert.rb) | [update_alert.rb](examples/ruby/update_alert.rb) |
| Node.js | [create_alert.mjs](examples/nodejs/create_alert.mjs) | [update_alert.mjs](examples/nodejs/update_alert.mjs) |

## Use cases

- **Target prices** — Get an email once a reference reaches the price you want to pay.
- **Drop alerts** — Hear about every price drop with `alert_on_drop`.
- **Back on the market** — Know when a reference has listings again.

## Why Watchlog?

- **Track a model or a single listing** — a reference number is priced at the lowest asking price across the market; a listing at its own asking price until it's sold.
- **Compare like with like** — narrow a reference to new or pre-owned watches and to the sellers' region or country (`126610LN:used:europe`), each with its own price history.
- **Price history for any reference** — read every price Watchlog has seen, free and without tracking the watch.
- **Alerts by email** — price drops, target prices and watches back on the market.
- **Pay for what you check** — each price check costs 1 credit (about 30 credits a month for a watch checked daily) and failed checks are refunded. Free for 50 products.
- **Use it your way** — the same API key works with the REST API, the MCP server and the Chrome extension.
- **Copy-paste examples** — Python and TypeScript in each README, 7 more languages in `examples/`.

## FAQ

### How do I authenticate?

[Create a Watchlog account](https://www.watchlog.dev/signup), copy your API key from [your account](https://www.watchlog.dev/app#api) and send it as `Authorization: Bearer YOUR_API_KEY` with every request to `https://www.watchlog.dev/api/v1`. Keys start with `wlg_`.

### How much does it cost?

`POST /products`: 1 credit per price check, `PATCH /products/{id}`: No credit. Watchlog is free for 50 products; a product checked daily uses about 30 credits a month and failed checks are refunded. See [Watchlog pricing](https://www.watchlog.dev/pricing).

### Who receives the alerts?

The owner of the account, by email. Each alert email costs 60 credits on the free plan, 20 with credit packs, 10 on Starter, 3 on Pro, 1 on Business; without enough credits, the alert isn't sent. On the free plan, alerts email for the first 5 products with an alert set; a plan or a credit pack alerts on every product.

### How do I remove a target price?

Send `"target_price": null` with `PATCH /products/{id}`.

### Which currencies are supported?

`marketplace` picks the currency of the prices: `com` (USD), `eu` (EUR) or `co.uk` (GBP).

### What can I track?

A watch model by its reference number (`126610LN`, `5711/1A-010`), optionally narrowed to a condition and the sellers' region (`126610LN:used:europe`), or one listing by its id (`id49860660`) or its link. Find both with `GET /search`.

### Which languages are supported?

Any language that can make an HTTP request. This README shows Python and TypeScript; the [`examples/`](examples) folder contains cURL, PHP, C#, Go, Java, Ruby and Node.js.

## Official SDKs

Use Watchlog from your own language with a typed client:

| SDK | Package | Install |
| --- | --- | --- |
| Node.js | [`@watchlogdev/sdk`](https://www.npmjs.com/package/@watchlogdev/sdk) | `npm install @watchlogdev/sdk` |
| Python | [`watchlogdev`](https://pypi.org/project/watchlogdev/) | `pip install watchlogdev` |
| Go | [`watchlog-go`](https://pkg.go.dev/github.com/watchlogdev/watchlog-go) | `go get github.com/watchlogdev/watchlog-go` |
| .NET | [`Watchlog`](https://www.nuget.org/packages/Watchlog) | `dotnet add package Watchlog` |
| Ruby | [`watchlogdev`](https://rubygems.org/gems/watchlogdev) | `gem install watchlogdev` |
| PHP | [`watchlogdev/sdk`](https://packagist.org/packages/watchlogdev/sdk) | `composer require watchlogdev/sdk` |
| Java | [`watchlog-java`](https://github.com/watchlogdev/watchlog-java) | build from source, see its README |
| CLI | [`@watchlogdev/cli`](https://www.npmjs.com/package/@watchlogdev/cli) | `npm install -g @watchlogdev/cli` |
| MCP server | [`@watchlogdev/mcp`](https://www.npmjs.com/package/@watchlogdev/mcp) | `npx -y @watchlogdev/mcp` |

## Related repositories

- [Watch Price Tracker API](https://github.com/watchlogdev/watch-price-tracker-api)
- [Watch Price History API](https://github.com/watchlogdev/watch-price-history-api)
- [Watch Search API](https://github.com/watchlogdev/watch-search-api)
- [All Watchlog repositories](https://github.com/watchlogdev)

## Support

- 📚 Read the [API reference](https://www.watchlog.dev/docs).
- ✉️ Write to [contact@watchlog.dev](mailto:contact@watchlog.dev).
- 🔑 [Get your API key](https://www.watchlog.dev/signup).

---

<p align="center">
  <a href="https://www.watchlog.dev">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="images/logo-dark.svg">
      <img src="images/logo.svg" alt="Watchlog" height="28">
    </picture>
  </a>
  <br>
  <sub>Built by <a href="https://www.watchlog.dev">Watchlog</a>. Examples are released under the MIT license.</sub>
</p>
