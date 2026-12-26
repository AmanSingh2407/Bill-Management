const jwt = require('jsonwebtoken');
const env = require('../config/env');
const { UnauthorizedError } = require('../shared/errors');

function authJwt(req, _res, next) {
  const header = req.headers.authorization || '';
  if (!header.startsWith('Bearer ')) {
    return next(new UnauthorizedError('Missing or invalid Authorization header'));
  }

  const token = header.slice(7).trim();
  try {
    const payload = jwt.verify(token, env.jwt.accessSecret);
    if (payload.type !== 'access') {
      return next(new UnauthorizedError('Invalid token type'));
    }
    req.user = {
      id: payload.sub,
      sessionId: payload.sid,
      email: payload.email || null,
      phone: payload.phone || null,
    };
    return next();
  } catch (err) {
    return next(new UnauthorizedError('Access token expired or invalid', 'TOKEN_INVALID'));
  }
}

module.exports = authJwt;
