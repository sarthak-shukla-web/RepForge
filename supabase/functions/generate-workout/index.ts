import "https://deno.land/x/xhr@0.1.0/mod.ts";
import { serve } from "https://deno.land/std@0.168.0/http/server.ts";

const OPENAI_API_KEY = Deno.env.get('OPENAI_API_KEY');

serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: { 
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
    } });
  }

  try {
    const { goal, experience, time, last_workouts } = await req.json();

    const verifiedGoal = goal || 'Muscle Gain';
    const verifiedExperience = experience || 'Intermediate';
    const verifiedTime = time || 45;

    const prompt = `
      Create a single gym workout for a user with:
      - Goal: ${verifiedGoal}
      - Experience: ${verifiedExperience}
      - Duration: ${verifiedTime} mins
      - Last Workouts: ${JSON.stringify(last_workouts || [])}
      
      Return ONLY strictly valid JSON in this format:
      {
        "workoutName": "String",
        "estimatedCalories": Number,
        "durationMinutes": Number,
        "exercises": [
          {"name": "String", "sets": Number, "reps": Number, "restSeconds": Number}
        ]
      }
    `;

    const response = await fetch('https://api.openai.com/v1/chat/completions', {
      method: 'POST',
      headers: {
        'Authorization': `Bearer ${OPENAI_API_KEY}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        model: 'gpt-3.5-turbo',
        messages: [{ role: 'system', content: 'You are an expert fitness coach.' }, { role: 'user', content: prompt }],
      }),
    });

    const data = await response.json();
    const workout = JSON.parse(data.choices[0].message.content);

    return new Response(JSON.stringify(workout), {
      headers: { 'Content-Type': 'application/json', 'Access-Control-Allow-Origin': '*' },
    });
  } catch (error) {
    return new Response(JSON.stringify({ error: error.message }), {
      status: 500,
      headers: { 'Content-Type': 'application/json', 'Access-Control-Allow-Origin': '*' },
    });
  }
});
