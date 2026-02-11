import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2.0.0'
import * as crypto from "https://deno.land/std@0.177.0/node/crypto.ts";

const RAZORPAY_WEBHOOK_SECRET = Deno.env.get('RAZORPAY_WEBHOOK_SECRET');
const SUPABASE_URL = Deno.env.get('SUPABASE_URL');
const SUPABASE_SERVICE_ROLE_KEY = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');

const supabase = createClient(SUPABASE_URL!, SUPABASE_SERVICE_ROLE_KEY!);

serve(async (req) => {
    if (req.method !== 'POST') {
        return new Response('Method Not Allowed', { status: 405 });
    }

    const signature = req.headers.get('x-razorpay-signature');
    const body = await req.text();

    // Verify Signature (Simplified for Deno)
    const expectedSignature = crypto
        .createHmac("sha256", RAZORPAY_WEBHOOK_SECRET!)
        .update(body)
        .digest("hex");

    if (signature !== expectedSignature) {
        return new Response('Invalid Signature', { status: 400 });
    }

    const event = JSON.parse(body);
    const payload = event.payload;

    if (event.event === 'payment.captured' || event.event === 'subscription.charged') {
        const email = payload.payment.entity.email; // Assuming email is passed
        // In real world, use metadata to link to user_id
        const userId = payload.payment.entity.notes.user_id;

        if (userId) {
            await supabase.from('profiles').update({ subscription_status: 'pro' }).eq('user_id', userId);
            await supabase.from('subscriptions').upsert({
                user_id: userId,
                subscription_status: 'pro',
                start_date: new Date().toISOString(),
                subscription_plan: 'monthly'
            });
        }
    }

    return new Response(JSON.stringify({ received: true }), {
        headers: { 'Content-Type': 'application/json' },
    });
});
