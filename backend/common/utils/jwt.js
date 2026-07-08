const jwt = require('jsonwebtoken');

const verifyToken = (token) => {
  if (!token) {
    throw new Error('Token is required');
  }

  return jwt.verify(token, process.env.JWT_SECRET);
};

module.exports = { verifyToken };
