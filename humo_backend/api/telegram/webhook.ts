import { Bot, InlineKeyboard, webhookCallback } from 'grammy';
import { ADMIN_FUNCTIONS, isWhitelistedAdmin } from '../../src/admin_panel.js';
import { LARGE_AUDIO_INSTRUCTIONS } from '../../src/content_publisher.js';

const token = process.env.TELEGRAM_BOT_TOKEN ?? 'TEST_TOKEN';
export const bot = new Bot(token);

bot.command('start', async (ctx) => {
  const payload = ctx.match?.trim();
  if (payload) {
    await ctx.reply(
      `Humo English account linked! Return to the app to continue your IELTS Band 9 journey. (Token: ${payload.slice(0, 6)}...)`,
    );
  } else {
    await ctx.reply(
      'Welcome to Humo English!\nCommands: /profile /progress /language /devices /feedback /template /deletemydata /help',
    );
  }
});

bot.command('help', async (ctx) => {
  await ctx.reply(
    'Available commands:\n/start - Link app\n/profile - Your profile\n/progress - Band progress\n/language - Switch UZ/EN\n/devices - Active devices\n/feedback - Send feedback\n/logout - Sign out\n/deletemydata - Delete your data',
  );
});

bot.command('template', async (ctx) => {
  await ctx.reply(
    'Content JSON template:\n{"id":"reading-pack-01","skill":"reading","method":1,"title":"Skimming Basics","version":"1.0.0","items":[...]}',
  );
});

bot.command('admin', async (ctx) => {
  const uid = ctx.from?.id;
  if (!uid || !isWhitelistedAdmin(uid, process.env.ADMIN_TELEGRAM_IDS)) {
    await ctx.reply('Unauthorized.');
    return;
  }
  const kb = new InlineKeyboard();
  for (let i = 0; i < ADMIN_FUNCTIONS.length; i++) {
    const fn = ADMIN_FUNCTIONS[i];
    kb.text(`${fn.id}. ${fn.label}`, `admin:${fn.key}`);
    if (i % 2 === 1) kb.row();
  }
  await ctx.reply('Humo English Admin Panel (30 Functions):', { reply_markup: kb });
});

bot.callbackQuery(/^admin:add_listening$/, async (ctx) => {
  await ctx.answerCallbackQuery();
  await ctx.reply(LARGE_AUDIO_INSTRUCTIONS);
});

export default webhookCallback(bot, 'http');
