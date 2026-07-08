const jwt = require('jsonwebtoken');
const { createUser, findUserByPhone, upsertUserByPhone } = require('../../users/services/userService');

const otpStore = {};

const login = async (req, res) => {
  const { phone } = req.body;
  if (!phone) return res.status(400).json({ message: 'Phone number required' });

  try {
    const user = await findUserByPhone(phone);
    if (!user) {
      return res.status(404).json({ message: 'User not found. Please sign up first.' });
    }

    const token = jwt.sign(
      { id: user.id, role: user.role },
      process.env.JWT_SECRET || 'fallback-secret',
      {
        expiresIn: '24h',
      },
    );

    res.json({
      message: 'Logged in successfully',
      token,
      user,
    });
  } catch (error) {
    res.status(500).json({ message: 'Error logging in', error: error.message });
  }
};

const signup = async (req, res) => {
  const { phone, name, email, role = 'client' } = req.body;
  if (!phone || !name) {
    return res.status(400).json({ message: 'Name and phone number are required' });
  }

  try {
    const existingUser = await findUserByPhone(phone);
    if (existingUser) {
      return res.status(400).json({ message: 'A user with this phone already exists. Please sign in.' });
    }

    const user = await createUser({ phone, role, name, email });
    const token = jwt.sign(
      { id: user.id, role: user.role },
      process.env.JWT_SECRET || 'fallback-secret',
      {
        expiresIn: '24h',
      },
    );

    res.json({
      message: 'Account created successfully',
      token,
      user,
    });
  } catch (error) {
    res.status(500).json({ message: 'Error creating user', error: error.message });
  }
};

const sendOTP = (req, res) => {
  const { phone } = req.body;
  if (!phone) return res.status(400).json({ message: 'Phone number required' });

  const otp = '123456'; // Mock OTP
  otpStore[phone] = otp;
  // In production, send SMS via Twilio or similar
  console.log(`OTP for ${phone}: ${otp}`);
  res.json({ message: 'OTP sent successfully' });
};

const verifyOTP = async (req, res) => {
  const { phone, otp, role = 'client', name, email } = req.body;
  if (otpStore[phone] === otp) {
    try {
      const user = await upsertUserByPhone({ phone, role, name, email });
      const token = jwt.sign(
        { id: user.id, role: user.role },
        process.env.JWT_SECRET || 'fallback-secret',
        { expiresIn: '24h' },
      );
      delete otpStore[phone];
      res.json({ token, user });
    } catch (error) {
      res.status(500).json({ message: 'Error creating user', error: error.message });
    }
  } else {
    res.status(400).json({ message: 'Invalid OTP' });
  }
};

module.exports = { login, signup, sendOTP, verifyOTP };