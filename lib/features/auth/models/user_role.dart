enum UserRole {
  customer,
  seller,
  admin,
}

/// Helper function to convert a string to UserRole
UserRole roleFromString(String role) {
  switch (role.toLowerCase()) {
    case 'admin':
      return UserRole.admin;
    case 'seller':
      return UserRole.seller;
    default:
      return UserRole.customer;
  }
}

/// Helper function to convert UserRole to string (if needed)
String roleToString(UserRole role) {
  return role.name;
}
