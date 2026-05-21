class AuthRepository {
  Future<String> login(String email, String password) async {
   await Future.delayed(const Duration(seconds: 2));
   if (email.contains("@urfu.ru")) {
     return "jwt.payload.sign";
   }
   else {
     throw Exception("Неверные предоставленные данные");
   }
  }

  Future<String?> getSavedToken() async {
    return null;
  }

}