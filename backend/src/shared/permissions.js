const PERMISSIONS = Object.freeze({
  BUSINESS_READ: 'business:read',
  BUSINESS_WRITE: 'business:write',
  MEMBERS_MANAGE: 'members:manage',
  SETTINGS_WRITE: 'settings:write',
  CUSTOMERS_READ: 'customers:read',
  CUSTOMERS_WRITE: 'customers:write',
  PRODUCTS_READ: 'products:read',
  PRODUCTS_WRITE: 'products:write',
  INVOICES_READ: 'invoices:read',
  INVOICES_CREATE: 'invoices:create',
  INVOICES_FINALIZE: 'invoices:finalize',
  INVOICES_CANCEL: 'invoices:cancel',
  PAYMENTS_READ: 'payments:read',
  PAYMENTS_WRITE: 'payments:write',
  EXPENSES_READ: 'expenses:read',
  EXPENSES_WRITE: 'expenses:write',
  TEMPLATES_READ: 'templates:read',
  TEMPLATES_WRITE: 'templates:write',
  REPORTS_FINANCIAL: 'reports:financial',
  AUDIT_READ: 'audit:read',
});

const ROLE_DEFAULT_PERMISSIONS = Object.freeze({
  OWNER: Object.values(PERMISSIONS),
  ADMIN: Object.values(PERMISSIONS).filter((p) => p !== PERMISSIONS.MEMBERS_MANAGE).concat([PERMISSIONS.MEMBERS_MANAGE]),
  ACCOUNTANT: [
    PERMISSIONS.BUSINESS_READ,
    PERMISSIONS.CUSTOMERS_READ,
    PERMISSIONS.CUSTOMERS_WRITE,
    PERMISSIONS.PRODUCTS_READ,
    PERMISSIONS.INVOICES_READ,
    PERMISSIONS.INVOICES_CREATE,
    PERMISSIONS.INVOICES_FINALIZE,
    PERMISSIONS.INVOICES_CANCEL,
    PERMISSIONS.PAYMENTS_READ,
    PERMISSIONS.PAYMENTS_WRITE,
    PERMISSIONS.EXPENSES_READ,
    PERMISSIONS.EXPENSES_WRITE,
    PERMISSIONS.TEMPLATES_READ,
    PERMISSIONS.REPORTS_FINANCIAL,
    PERMISSIONS.AUDIT_READ,
  ],
  SALESPERSON: [
    PERMISSIONS.BUSINESS_READ,
    PERMISSIONS.CUSTOMERS_READ,
    PERMISSIONS.CUSTOMERS_WRITE,
    PERMISSIONS.PRODUCTS_READ,
    PERMISSIONS.INVOICES_READ,
    PERMISSIONS.INVOICES_CREATE,
    PERMISSIONS.INVOICES_FINALIZE,
    PERMISSIONS.PAYMENTS_READ,
    PERMISSIONS.PAYMENTS_WRITE,
    PERMISSIONS.TEMPLATES_READ,
  ],
  VIEWER: [
    PERMISSIONS.BUSINESS_READ,
    PERMISSIONS.CUSTOMERS_READ,
    PERMISSIONS.PRODUCTS_READ,
    PERMISSIONS.INVOICES_READ,
    PERMISSIONS.PAYMENTS_READ,
    PERMISSIONS.EXPENSES_READ,
    PERMISSIONS.TEMPLATES_READ,
  ],
});

function getDefaultPermissionsForRole(role) {
  return [...(ROLE_DEFAULT_PERMISSIONS[role] || ROLE_DEFAULT_PERMISSIONS.VIEWER)];
}

function resolveEffectivePermissions(role, customPermissionsJson) {
  if (role === 'OWNER') {
    return getDefaultPermissionsForRole('OWNER');
  }
  if (Array.isArray(customPermissionsJson) && customPermissionsJson.length > 0) {
    return customPermissionsJson;
  }
  if (typeof customPermissionsJson === 'string') {
    try {
      const parsed = JSON.parse(customPermissionsJson);
      if (Array.isArray(parsed) && parsed.length > 0) {
        return parsed;
      }
    } catch (_) {
      // Fallback to role defaults if stored JSON is malformed.
    }
  }
  return getDefaultPermissionsForRole(role);
}

module.exports = {
  PERMISSIONS,
  ROLE_DEFAULT_PERMISSIONS,
  getDefaultPermissionsForRole,
  resolveEffectivePermissions,
};
