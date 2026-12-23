#!/usr/bin/env node
// Posts an app's release announcement in its thread on the Home Assistant forum.
//
//   node announcements/announce.mjs --dry-run            every app: show what would be posted
//   node announcements/announce.mjs --dry-run VoltViz    one app
//   node announcements/announce.mjs VoltViz              post it
//
// The text is announcements/<app directory>/<version>.md, with the version from the app's
// config.json. Without that file there is nothing to announce. A version that is already in the
// thread is never posted again, so a rerun is safe.
//
// DISCOURSE_USER_API_KEY is needed to post. A dry run works without it, and checks it when it is set.
import { appendFile, readFile } from 'node:fs/promises';

const FORUM = process.env.DISCOURSE_URL || 'https://community.home-assistant.io';
const KEY = process.env.DISCOURSE_USER_API_KEY;
const USERNAME = 'sanderdw';

// The names are those of the apps' workflows: announce.yml passes the workflow that finished.
const APPS = {
  VoltViz: { directory: 'voltviz', topic: 1005450 },
  'DSMR Reader': { directory: 'dsmr_reader', topic: 279087 },
  Metabase: { directory: 'metabase', topic: 286413 },
  'DSMR Datalogger': { directory: 'dsmr_datalogger', topic: 181123 },
};

const root = new URL('..', import.meta.url);

async function api(path, { method = 'GET', body } = {}) {
  const response = await fetch(FORUM + path, {
    method,
    headers: {
      Accept: 'application/json',
      'User-Agent': 'release-announcements',
      ...(body && { 'Content-Type': 'application/json' }),
      ...(KEY && { 'User-Api-Key': KEY }),
    },
    body: body && JSON.stringify(body),
    signal: AbortSignal.timeout(30_000),
  });
  const text = await response.text();
  if (!response.ok) throw new Error(`${method} ${path}: HTTP ${response.status} ${text.slice(0, 300)}`);
  return JSON.parse(text);
}

// A title is the first line, such as "**2026-12-23: DSMR Reader App v2.3.2, DSMR-reader v6.2.3**".
// The app's own version comes first.
const versionInTitle = (text) => text.trimStart().split('\n', 1)[0].match(/\d+\.\d+\.\d+/)?.[0];

async function readAnnouncement({ directory }) {
  const { version } = JSON.parse(await readFile(new URL(`${directory}/config.json`, root), 'utf8'));
  const file = `announcements/${directory}/${version}.md`;
  let text;
  try {
    text = await readFile(new URL(file, root), 'utf8');
  } catch (error) {
    if (error.code === 'ENOENT') return { version, file };
    throw error;
  }
  // en-CA writes a date as 2026-12-23.
  const today = new Intl.DateTimeFormat('en-CA', { timeZone: 'Europe/Amsterdam' }).format(new Date());
  text = text.trim().replace('{date}', today);
  if (versionInTitle(text) !== version) {
    throw new Error(`${file}: the first version in the first line must be ${version}, the version in config.json`);
  }
  return { version, file, text };
}

async function findPost(topic, version) {
  const { post_stream: { stream } } = await api(`/t/${topic}.json?username_filters=${USERNAME}`);
  const ids = stream.slice(-20).map((id) => `post_ids[]=${id}`).join('&');
  const { post_stream: { posts } } = await api(`/t/${topic}/posts.json?include_raw=true&${ids}`);
  // Without the text a duplicate would go unnoticed.
  if (!posts.length || posts.some((post) => typeof post.raw !== 'string')) {
    throw new Error(`Topic ${topic}: the forum did not return the text of the latest posts`);
  }
  return posts.find((post) => post.username === USERNAME && versionInTitle(post.raw) === version);
}

const postUrl = (topic, number) => `${FORUM}/t/${topic}/${number}`;

async function report(...lines) {
  console.log(lines.join('\n'));
  if (process.env.GITHUB_STEP_SUMMARY) {
    await appendFile(process.env.GITHUB_STEP_SUMMARY, `${lines.join('\n')}\n\n`);
  }
}

async function announce(name, dryRun) {
  const app = APPS[name];
  const { version, file, text } = await readAnnouncement(app);
  if (!text) return report(`${name} ${version}: nothing to announce, there is no ${file}`);

  const existing = await findPost(app.topic, version);
  if (existing) {
    return report(`${name} ${version}: already announced in ${postUrl(app.topic, existing.post_number)}`);
  }
  if (dryRun) {
    return report(`${name} ${version}: would be posted in ${FORUM}/t/${app.topic}`, '', '---', '', text, '', '---');
  }

  const post = await api('/posts.json', { method: 'POST', body: { topic_id: app.topic, raw: text } });
  if (!post.post_number) {
    return report(`${name} ${version}: the forum accepted the post but does not show it yet: ${JSON.stringify(post).slice(0, 300)}`);
  }
  return report(`${name} ${version}: posted in ${postUrl(app.topic, post.post_number)}`);
}

const args = process.argv.slice(2);
const dryRun = args.includes('--dry-run');
const names = args.filter((arg) => arg !== '--dry-run');
const unknown = names.filter((name) => !Object.hasOwn(APPS, name));
if (unknown.length || (!dryRun && names.length !== 1)) {
  console.error(`Usage: announce.mjs [--dry-run] <app>, one of: ${Object.keys(APPS).join(', ')}. Only a dry run can do all.`);
  process.exit(2);
}
if (!dryRun && !KEY) throw new Error('DISCOURSE_USER_API_KEY is not set');
if (KEY) {
  const { current_user: user } = await api('/session/current.json');
  if (user.username !== USERNAME) throw new Error(`The API key belongs to ${user.username}, not ${USERNAME}`);
  console.log(`The API key works, as ${user.username}`);
}
for (const name of names.length ? names : Object.keys(APPS)) await announce(name, dryRun);
