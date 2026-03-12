const express = require('express');
const router  = express.Router();
const { supabase } = require('../middleware/auth');

// GET /notes
router.get('/', async (req, res) => {
  const { data, error } = await supabase
    .from('notes')
    .select('*')
    .eq('user_id', req.user.id)
    .order('updated_at', { ascending: false });

  if (error) return res.status(500).json({ error: error.message });
  res.json(data);
});

// POST /notes
router.post('/', async (req, res) => {
  const { data, error } = await supabase
    .from('notes')
    .insert({ ...req.body, user_id: req.user.id })
    .select()
    .single();

  if (error) return res.status(500).json({ error: error.message });
  res.status(201).json(data);
});

// PATCH /notes/:id
router.patch('/:id', async (req, res) => {
  const { data, error } = await supabase
    .from('notes')
    .update({ ...req.body, updated_at: new Date().toISOString() })
    .eq('id', req.params.id)
    .eq('user_id', req.user.id)
    .select()
    .single();

  if (error) return res.status(500).json({ error: error.message });
  res.json(data);
});

module.exports = router;
