const express = require('express');
const router  = express.Router();
const { supabase } = require('../middleware/auth');

// GET /habits - fetch habits + today's logs
router.get('/', async (req, res) => {
  const today = new Date().toISOString().split('T')[0];
  
  // We fetch habits and their logs for today
  const { data, error } = await supabase
    .from('habits')
    .select(`
      *,
      habit_logs (
        id,
        completed_date
      )
    `)
    .eq('user_id', req.user.id)
    .eq('habit_logs.completed_date', today)
    .order('created_at');

  if (error) return res.status(500).json({ error: error.message });
  res.json(data);
});

// POST /habits
router.post('/', async (req, res) => {
  const { data, error } = await supabase
    .from('habits')
    .insert({ ...req.body, user_id: req.user.id })
    .select()
    .single();

  if (error) return res.status(500).json({ error: error.message });
  res.status(201).json(data);
});

module.exports = router;
