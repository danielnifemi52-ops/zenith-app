const express = require('express');
const router  = express.Router();
const { supabase } = require('../middleware/auth');

// POST /auth/verify  — verify JWT and return user
router.post('/verify', async (req, res) => {
  const authHeader = req.headers.authorization;
  if (!authHeader?.startsWith('Bearer ')) {
    return res.status(401).json({ error: 'Missing token' });
  }

  const token = authHeader.slice(7);
  const { data, error } = await supabase.auth.getUser(token);
  if (error) return res.status(401).json({ error: error.message });

  res.json({ user: data.user });
});

module.exports = router;
