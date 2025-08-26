import fetch from 'node-fetch';
import { createClient } from '@supabase/supabase-js';

const FACEIT_API_KEY = process.env.FACEIT_API_KEY;
const SUPABASE_URL = process.env.SUPABASE_URL;
const SUPABASE_SERVICE_ROLE_KEY = process.env.SUPABASE_SERVICE_ROLE_KEY;

if (!FACEIT_API_KEY || !SUPABASE_URL || !SUPABASE_SERVICE_ROLE_KEY) {
  console.error('Missing required env vars FACEIT_API_KEY, SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY');
  process.exit(1);
}

const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY);

async function fetchFriends(nickname) {
  const headers = { Authorization: `Bearer ${FACEIT_API_KEY}` };
  const playerRes = await fetch(`https://open.faceit.com/data/v4/players?nickname=${encodeURIComponent(nickname)}`, { headers });
  if (!playerRes.ok) throw new Error(`Failed to fetch player: ${await playerRes.text()}`);
  const player = await playerRes.json();
  const playerId = player.player_id;
  const friendsRes = await fetch(`https://open.faceit.com/data/v4/players/${playerId}/friends`, { headers });
  if (!friendsRes.ok) throw new Error(`Failed to fetch friends: ${await friendsRes.text()}`);
  const friends = await friendsRes.json();
  return { player, friends };
}

async function upsertPlayers(rows) {
  if (!rows.length) return;
  const { error } = await supabase.from('players').upsert(rows, { onConflict: 'player_id' });
  if (error) throw error;
}

async function main() {
  // TODO: replace with your seed nickname(s) or store in Supabase config table
  const seedNicknames = ['your_nickname_here'];

  for (const nick of seedNicknames) {
    const { player, friends } = await fetchFriends(nick);
    const rows = [];
    rows.push({ player_id: player.player_id, nickname: player.nickname, country: player.country });
    for (const f of friends.items ?? []) {
      rows.push({ player_id: f.player_id, nickname: f.nickname, country: f.country });
    }
    await upsertPlayers(rows);
    console.log(`Upserted ${rows.length} players for ${nick}`);
  }
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});


