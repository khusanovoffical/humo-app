# Humo English — Telegram Bot & Vercel Backend

Serverless backend built with **TypeScript + grammY (Webhook) + Vercel Functions + Neon Postgres**.

## 1. Create Telegram Bot (BotFather)
1. Open `@BotFather` on Telegram and send `/newbot`.
2. Copy the bot token into Vercel Environment Variables as `TELEGRAM_BOT_TOKEN`.
3. Add your Telegram numeric user ID to `ADMIN_TELEGRAM_IDS`.

## 2. Create Neon Postgres Database
1. Create a free-tier project at Neon (`neon.tech`).
2. Run `migrations/001_init.sql` in the Neon SQL Editor.
3. Copy the connection string to Vercel as `DATABASE_URL`.

## 3. Fine-Grained GitHub Token (Content Repo)
Create a fine-grained PAT on GitHub scoped **only** to your public `humo-content` repo with `Contents: Read & Write` permission, and set it as `GITHUB_CONTENT_TOKEN` in Vercel.

## 4. Set Telegram Webhook

### Windows (PowerShell)
```powershell
$Token = "<TELEGRAM_BOT_TOKEN>"
$Url = "https://<YOUR_VERCEL_DOMAIN>/telegram/webhook"
Invoke-RestMethod -Uri "https://api.telegram.org/bot$Token/setWebhook?url=$Url"
```

### Linux (bash)
```bash
curl -sS "https://api.telegram.org/bot<TELEGRAM_BOT_TOKEN>/setWebhook?url=https://<YOUR_VERCEL_DOMAIN>/telegram/webhook"
```

## 5. Run Tests Locally
```bash
cd humo_backend
npm test
```
