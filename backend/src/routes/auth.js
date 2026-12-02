import { Router } from 'express';

const router = Router();

const demoUser = {
  id: 'u1',
  name: 'Demo User',
  email: 'demo@mall.com',
  phone: '+251911234567',
  address: 'Bole, Addis Ababa'
};

router.post('/login', (req, res) => {
  const { email, password } = req.body || {};
  if (!email || !password) {
    return res.status(400).json({ message: 'Email and password are required' });
  }
  if (String(password).length < 4) {
    return res.status(401).json({ message: 'Invalid email or password' });
  }
  res.json({
    token: 'demo-token-' + Date.now(),
    user: { ...demoUser, email }
  });
});

export default router;