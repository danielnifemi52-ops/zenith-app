const express = require('express');
const router  = express.Router();
const { supabase } = require('../middleware/auth');

// POST /block-logs
router.post('/', async (req, res) => {
  const { data, error } = await supabase
    .from('block_logs')
    .insert({ ...req.body, user_id: req.user.id })
    .select()
    .single();

  if (error) return res.status(500).json({ error: error.message });
  res.status(201).json(data);
});

module.exports = router;
