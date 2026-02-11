import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2.0.0'

const SUPABASE_URL = Deno.env.get('SUPABASE_URL');
const SUPABASE_SERVICE_ROLE_KEY = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');

const supabase = createClient(SUPABASE_URL!, SUPABASE_SERVICE_ROLE_KEY!);

serve(async (req) => {
    // Logic: 
    // 1. Fetch all profiles.
    // 2. Sort by total_workouts, then total_calories.
    // 3. Clear leaderboard table.
    // 4. Insert new rankings.

    const { data: profiles, error } = await supabase
        .from('profiles')
        .select('user_id, total_workouts, total_calories')
        .order('total_workouts', { ascending: false })
        .order('total_calories', { ascending: false })
        .limit(100);

    if (error) return new Response(JSON.stringify(error), { status: 500 });

    const leaderboardData = profiles.map((p, index) => ({
        user_id: p.user_id,
        rank: index + 1,
        score: (p.total_workouts * 100) + (p.total_calories / 10), // Simple score formula
        updated_at: new Date().toISOString()
    }));

    // Clear old
    await supabase.from('leaderboard').delete().neq('rank', 0); // Delete all

    // Insert new
    const { error: insertError } = await supabase.from('leaderboard').insert(leaderboardData);

    if (insertError) return new Response(JSON.stringify(insertError), { status: 500 });

    return new Response(JSON.stringify({ success: true, count: profiles.length }), {
        headers: { 'Content-Type': 'application/json' },
    });
});
