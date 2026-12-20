abstract final class EndPoints {
  static const String baseUrl = 'https://4fpch8wl.uks1.devtunnels.ms:5000';
  static const String register = '/api/Auth/register';
  static const String login = '/api/Auth/login';
  static const String forgotPassword = '/api/Auth/forgot-password';
  static const String verifyCode = '/api/Auth/verify-code';
  static const String resetPassword = '/api/Auth/reset-password';
  static const String children = '/api/Children';
  static const String doctors = '/api/Doctors';
  static const String specialties = '/api/Specialties';
  static const String governorates = '/api/Governorates';
  static const String consultations = '/api/Consultations';
  static const String bookConsultation = '/api/Consultations/book';
  static const String materials = '/api/materials';

  static String materialFile(int id) => '$materials/$id/file';

  static String doctorReviews(int doctorId) => '$doctors/$doctorId/reviews';
  static String doctorWorkingHours(int doctorId) =>
      '$doctors/$doctorId/working-hours';
  static String doctorAvailableSlots(int doctorId) =>
      '$doctors/$doctorId/available-slots';
}
