const express = require('express');
const router  = express.Router();
const { supabase } = require('../middleware/auth');

// GET /block-rules
router.get('/', async (req, res) => {
  const { data, error } = await supabase
    .from('block_rules')
    .select('*')
    .eq('user_id', req.user.id)
    .order('created_at', { ascending: false });

  if (error) return res.status(500).json({ error: error.message });
  res.json(data);
});

// POST /block-rules
router.post('/', async (req, res) => {
  const { data, error } = await supabase
    .from('block_rules')
    .insert({ ...req.body, user_id: req.user.id })
    .select()
    .single();

  if (error) return res.status(500).json({ error: error.message });
  res.status(201).json(data);
});

// PATCH /block-rules/:id
router.patch('/:id', async (req, res) => {
  const { data, error } = await supabase
    .from('block_rules')
    .update(req.body)
    .eq('id', req.params.id)
    .eq('user_id', req.user.id)
    .select()
    .single();

  if (error) return res.status(500).json({ error: error.message });
  res.json(data);
});

// DELETE /block-rules/:id
router.delete('/:id', async (req, res) => {
  const { error } = await supabase
    .from('block_rules')
    .delete()
    .eq('id', req.params.id)
    .eq('user_id', req.user.id);

  if (error) return res.status(500).json({ error: error.message });
  res.status(204).send();
});

module.exports = router;
