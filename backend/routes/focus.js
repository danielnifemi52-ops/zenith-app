const express = require('express');
const router  = express.Router();
const { supabase } = require('../middleware/auth');

// POST /focus-sessions
router.post('/', async (req, res) => {
  const { data, error } = await supabase
    .from('focus_sessions')
    .insert({ ...req.body, user_id: req.user.id })
    .select()
    .single();

  if (error) return res.status(500).json({ error: error.message });
  res.status(201).json(data);
});

// GET /focus-sessions  (today's sessions)
router.get('/', async (req, res) => {
  const today = new Date().toISOString().split('T')[0];
  const { data, error } = await supabase
    .from('focus_sessions')
    .select('*')
    .eq('user_id', req.user.id)
    .gte('started_at', today)
    .order('started_at', { ascending: false });

  if (error) return res.status(500).json({ error: error.message });
  res.json(data);
});

module.exports = router;
