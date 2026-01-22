class Token {
  final String accessToken;
  final String tokenType;

  Token({required this.accessToken, required this.tokenType});

  factory Token.fromJson(Map<String, dynamic> json) {
    return Token(
      accessToken: json['access_token'],
      tokenType: json['token_type'],
    );
  }
}

class User {
  final String email;
  final String? fullName;
  final String? mobile;
  final int id;

  User({required this.email, this.fullName, this.mobile, required this.id});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      email: json['email'],
      fullName: json['full_name'],
      mobile: json['mobile'],
      id: json['id'],
    );
  }
}

class UserCreate {
  final String email;
  final String? fullName;
  final String? mobile;
  final String password;

  UserCreate({required this.email, this.fullName, this.mobile, required this.password});

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'full_name': fullName,
      'mobile': mobile,
      'password': password,
    };
  }
}

class UserBase {
  final String email;
  final String? fullName;
  final String? mobile;

  UserBase({required this.email, this.fullName, this.mobile});

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'full_name': fullName,
      'mobile': mobile,
    };
  }
}
