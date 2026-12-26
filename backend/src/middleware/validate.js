const { BadRequestError } = require('../shared/errors');

function validate(schema, target = 'body') {
  return (req, _res, next) => {
    const parsed = schema.safeParse(req[target]);
    if (!parsed.success) {
      const issues = parsed.error.issues.map((issue) => ({
        path: issue.path.join('.'),
        message: issue.message,
      }));
      return next(new BadRequestError('Validation failed', issues, 'VALIDATION_ERROR'));
    }
    req[target] = parsed.data;
    return next();
  };
}

module.exports = validate;
