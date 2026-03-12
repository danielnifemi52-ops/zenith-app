require('dotenv').config();
const express = require('express');
const cors    = require('cors');

const authRoutes    = require('./routes/auth');
const taskRoutes    = require('./routes/tasks');
const habitRoutes   = require('./routes/habits');
const habitLogRoutes = require('./routes/habit-logs');
const noteRoutes    = require('./routes/notes');
const focusRoutes   = require('./routes/focus');
const blockRoutes   = require('./routes/blocking');
const blockLogRoutes = require('./routes/block-logs');

const { verifyJwt } = require('./middleware/auth');

const app  = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());

// Public
app.use('/auth', authRoutes);

// Protected — JWT required for everything below
app.use(verifyJwt);
app.use('/tasks',          taskRoutes);
app.use('/habits',         habitRoutes);
app.use('/habit-logs',     habitLogRoutes);
app.use('/notes',          noteRoutes);
app.use('/focus-sessions', focusRoutes);
app.use('/block-rules',    blockRoutes);
app.use('/block-logs',     blockLogRoutes);

app.get('/health', (_, res) => res.json({ status: 'ok' }));

app.listen(PORT, () => console.log(`Zenith backend running on :${PORT}`));
