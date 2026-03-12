const express = require('express');
const router  = express.Router();
const { supabase } = require('../middleware/auth');

// POST /habit-logs  (log completion + update streaks)
router.post('/', async (req, res) => {
  const { habit_id } = req.body;
  const today     = new Date().toISOString().split('T')[0];
  const yesterday = new Date(Date.now() - 86400000).toISOString().split('T')[0];

  // Insert log (ignore if duplicate UNIQUE constraint)
  const { error: logError } = await supabase
    .from('habit_logs')
    .upsert({ habit_id, user_id: req.user.id, completed_date: today },
             { onConflict: 'habit_id,completed_date' });

  if (logError) return res.status(500).json({ error: logError.message });

  // Handle streak calculations...
  const { data: prevLog } = await supabase
    .from('habit_logs')
    .select('id')
    .eq('habit_id', habit_id)
    .eq('completed_date', yesterday)
    .single();

  const { data: habit } = await supabase
    .from('habits')
    .select('current_streak, longest_streak')
    .eq('id', habit_id)
    .single();

  const newStreak = prevLog ? (habit.current_streak ?? 0) + 1 : 1;
  const newLongest = Math.max(newStreak, habit.longest_streak ?? 0);

  await supabase
    .from('habits')
    .update({ current_streak: newStreak, longest_streak: newLongest })
    .eq('id', habit_id);

  res.status(201).json({ current_streak: newStreak });
});

// DELETE /habit-logs/:habit_id (un-mark for today)
router.delete('/:habit_id', async (req, res) => {
  const { habit_id } = req.params;
  const today = new Date().toISOString().split('T')[0];

  const { error } = await supabase
    .from('habit_logs')
    .delete()
    .eq('habit_id', habit_id)
    .eq('completed_date', today)
    .eq('user_id', req.user.id);

  if (error) return res.status(500).json({ error: error.message });

  // Optional: We could recalculate streak here, but usually, we just decrement if it was set today
  // For simplicity, let's just delete the log. The next "refresh" will fetch the correct state.
  res.status(204).send();
});

module.exports = router;
