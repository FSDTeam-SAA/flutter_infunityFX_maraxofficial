// ignore_for_file: unused_element, unused_field

import 'package:flutter/foundation.dart';

base class ApiEndpoints {
  static const String socketUrl = _LocalHostWifi.socketUrl;

  static const String baseUrl = _LocalHostWifi.baseUrl;

  /// ### post
  static const String login = _Auth.login;

  static const String signup = _Auth.signup;

  static const String logout = _Auth.logout;

  static const String me = _Auth.me;

  static const String verifyEmail = _Auth.verifyEmail;

  //static const String registerVerify = _Auth.registerVerify;

  //static const String resetPassword = _Auth.resetPassword;

  static const String forgetPassword = _Auth.forgetPassword;

  static const String changePassword = _Auth.changePassword;

  static const String resetPassword = _Auth.resetPassword;

  /// ### post
  static const String refreshToken = _Auth.refreshToken;

  //------------interest----------------
  /// ### get
  static const String getInterests = _Interest.getallInterests;

  //----------------verification----------------
  /// ### post
  static const String verification = _Verification.verification;

  //-----------------badges----------------
  static const String getMyBadges = _Badges.getMyBadges;
  static const String allBadges = _Badges.allBadges;
  static const String giveBadges = _Badges.giveBadges;

  //---------------report----------------

  /// ### post
  static const String sendReport = _Report.sendReport;

  //------------notification----------------
  /// ### get
  static const String getAllNotifications = _Notification.getAllNotifications;

  /// ### post
  static const String readAllNotifications = _Notification.readAllNotifications;

  /// ### patch
  static String markNotificationAsRead({required String notificationId}) =>
      _Notification.markNotificationAsRead(notificationId);

  /// ### patch
  static const String markAllAsRead = _Notification.markAllAsRead;

  // ---------------------- USER -----------------------------

  /// ### get
  static String getuserbyId(String id) => _User.getuserbyId(id);

  /// ### get
  static const String getCurrentProfile = _User.getCurrentProfile;

  /// ### put
  static const String editProfile = _User.editProfile;

  /// ### put
  static const String uploadProfileAvatar = _User.uploadProfileAvatar;

  /// ### put
  static const String updateUserPassword = _User.updatePassword;

  /// ### get
  static const String history = _User.history;

  /// ### get
  static const String allUser = _User.allUser;

  static const String setVisibility = _User.setVisibility;

  static const String status = _User.status;

  // ---------------------- MT4/MT5 -----------------------------
  /// ### post
  static const String mtConnect = _Mt.connect;

  /// ### get
  static const String mtList = _Mt.list;

  /// ### get
  static String mtSummary(String accountId) => _Mt.summary(accountId);

  // ---------------------- MARKET / HOME -----------------------------
  /// ### get
  static const String marketInsights = _Market.insights;

  /// ### get
  static const String marketConnectedAccount = _Market.connectedAccount;

  /// ### get
  static const String marketCommunityPerformance = _Market.communityPerformance;

  /// ### get
  static const String marketRobots = _Market.robots;

  /// ### get
  static const String marketChannels = _Market.channels;

  // ---------------------- ACADEMY -----------------------------
  /// ### get
  static const String academyCourses = _Academy.courses;

  /// ### get
  static String academyCourseById(String id) => _Academy.courseById(id);

  /// ### post
  static String buyAcademyCourse(String id) => _Academy.buyCourse(id);

  /// ### patch
  static String updateAcademyCourseProgress(String id) =>
      _Academy.updateProgress(id);

  /// ### get
  static const String academyMyCourses = _Academy.myCourses;

  /// ### get
  static const String academyLeaderboard = _Academy.leaderboard;

  /// ### get
  static const String academyBadges = _Academy.badges;

  // ---------------------- MARKET ANALYSIS -----------------------------
  /// ### get
  static const String analysisNewsFeed = _Analysis.newsFeed;

  /// ### get
  static const String analysisEconomicCalendar = _Analysis.economicCalendar;

  /// ### get
  static const String analysisWeeklySummary = _Analysis.weeklySummary;

  // ---------------------- AI CHAT -----------------------------
  /// ### get
  static const String listAiChats = _AiChat.chat;

  /// ### get
  static String getAiChat(String chatId) => _AiChat.chatById(chatId);

  /// ### post
  static const String sendAiMessage = _AiChat.chat;

  // ---------------------- AI CHART ANALYZER -----------------------------
  /// ### post
  static const String analyzeChart = _Chart.analyze;

  /// ### get
  static const String chartHistory = _Chart.history;

  /// ### delete
  static String deleteChartAnalysis(String id) => _Chart.deleteAnalysis(id);

  // ---------------------- SUBSCRIPTION / PAYMENT -----------------------------
  /// ### get
  static const String subscriptionPlans = _Payment.subscriptionPlans;

  /// ### post
  static const String createPayment = _Payment.createPayment;

  /// ### post
  static const String confirmPayment = _Payment.confirmPayment;

  // ---------------------- LICENSE -----------------------------
  /// ### post
  static const String createLicense = _License.create;

  // ---------------------- RIDE -----------------------------
  /// ### post
  static const String createRide = _Ride.createRide;
  static String updateRide(String id) => _Ride.updateRide(id);
  static String leaveRide(String id) => _Ride.leaveRide(id);
  static String finishRide(String id) => _Ride.finishRide(id);
  static String getRideById(String id) => _Ride.getRideById(id);
  static String joinRide(String id) => _Ride.joinRide(id);
  static String voteForKick(String id) => _Ride.voteForKick(id);
  static String deleteRide(String id) => _Ride.deleteRide(id);
  static const String filterRide = _Ride.filterRide;

  // ---------------------- Booking -----------------------------
  static String getAllBookingsForARide(String rideId) =>
      _Booking.getAllBookingsForARide(rideId);
  static const String getMyBookings = _Booking.getMyBookings;

  // ---------------------- Message -----------------------------
  /// ### Get
  static const String getAllChat = _Message.getAllChat;

  /// ### Get
  static String getMessages(String chatId) => _Message.getMessages(chatId);

  static String getSingleChat(String chatId) => _Message.getSingleChat(chatId);

  /// ### Post
  static String sendMessage(String chatId) => _Message.sendMessage(chatId);

  /// ### Put
  static String messageRead(String messageId) =>
      _Message.messageRead(messageId);

  /// ### Put
  static String editMessage(String messageId) =>
      _Message.editMessage(messageId);

  /// ### Delete
  static String deleteMessage(String messageId) =>
      _Message.deleteMessage(messageId);

  ////////////
  ///
  static String getUselAllChat(String chatId) =>
      _Message.getUselallChat(chatId);

  ///////////
  ///
  static String timeExtend(String chatId) => _Message.timeExtend(chatId);

  // ---------------------- LICENSE -----------------------------
  /// ### get
  static String getLicense = _License._licenseRoute;
}

//arrow360degree@gmail.com

class _RemoteServer {
  static const String socketUrl = 'https://ursffiver-backend.onrender.com';

  static const String baseUrl =
      'https://backend-maraxofficiel-fk4m.onrender.com/api/v1';
}

class _LocalHostWifi {
  static const String socketUrl = 'http://localhost:5000';
  static const String baseUrl = 'http://10.10.26.112:5000/api/v1';
}

class _Auth {
  @protected
  static const String _authRoute = '${ApiEndpoints.baseUrl}/auth';
  static const String login = '$_authRoute/login';
  static const String signup = '$_authRoute/register';
  static const String logout = '$_authRoute/logout';
  static const String me = '$_authRoute/me';
  static const String forgetPassword = '$_authRoute/forget';
  static const String refreshToken = '$_authRoute/refresh-token';
  static const String verifyEmail = '$_authRoute/verify';
  //static const String registerVerify = '$_authRoute/verify-otp';
  static const String changePassword = '$_authRoute/change-password';
  static const String resetPassword = '$_authRoute/reset-password';
}

// ---------------------- AI Chart Analyzer -----------------------------
class _Chart {
  static const String _chartRoute = '${ApiEndpoints.baseUrl}/chart';
  static const String analyze = '$_chartRoute/analyze';
  static const String history = '$_chartRoute/history';
  static String deleteAnalysis(String id) => '$_chartRoute/history/$id';
}

// ---------------------- SUBSCRIPTION / PAYMENT -----------------------------
class _Payment {
  static const String _paymentRoute = '${ApiEndpoints.baseUrl}/payment';
  static const String subscriptionPlans = '$_paymentRoute/subscription-plans';
  static const String createPayment = '$_paymentRoute/create-payment';
  static const String confirmPayment = '$_paymentRoute/confirm-payment';
}

//------------------------------ Interest -----------------------------
class _Interest {
  static const String _interestRoute = '${ApiEndpoints.baseUrl}/interest';
  static const String getallInterests = '$_interestRoute/';
}

// ---------------------- Verification -----------------------------
class _Verification {
  static const String _verificationRoute =
      '${ApiEndpoints.baseUrl}/verification';
  static const String verification = '$_verificationRoute/create';
}

// ---------------------- Badges -----------------------------
class _Badges {
  static const String _badgesRoute = '${ApiEndpoints.baseUrl}/badges';
  static const String getMyBadges = '$_badgesRoute/all-badges';
  static const String allBadges = '$_badgesRoute/';
  static const String giveBadges = '$_badgesRoute/give';
}

// ---------------------- Report -----------------------------
class _Report {
  static const String _reportRoute = '${ApiEndpoints.baseUrl}/reports';
  static const String sendReport = '$_reportRoute/';
}

// ---------------------- Notification -----------------------------
class _Notification {
  static const String _notificationRoute =
      '${ApiEndpoints.baseUrl}/notification';
  static String markNotificationAsRead(String notificationId) =>
      '$_notificationRoute/mark-as-read/$notificationId';
  static const String readAllNotifications =
      '$_notificationRoute/mark-all-as-read';
  static const String markAllAsRead = '$_notificationRoute/mark-all-as-read';
  static const String getAllNotifications = '$_notificationRoute/';
}

// ---------------------- USER -----------------------------
class _User {
  static const String _userRoute = '${ApiEndpoints.baseUrl}/user';
  static String getuserbyId(String id) => '$_userRoute/single-user/$id';
  static const String getCurrentProfile = '$_userRoute/profile';

  static const String editProfile = '$_userRoute/profile';
  static const String uploadProfileAvatar = '$_userRoute/profile';
  static const String updatePassword = '$_userRoute/password';
  static const String history = '$_userRoute/history';
  static const String allUser = '$_userRoute/all-user';
  static const String setVisibility = '$_userRoute/visibility';
  static const String status = '$_userRoute/status';
}

// ---------------------- MT4/MT5 -----------------------------
class _Mt {
  static const String _mtRoute = '${ApiEndpoints.baseUrl}/mt';
  static const String connect = '$_mtRoute/connect';
  static const String list = '$_mtRoute/list';
  static String summary(String accountId) => '$_mtRoute/summary/$accountId';
}

// ---------------------- MARKET / HOME -----------------------------
class _Market {
  static const String _marketRoute = '${ApiEndpoints.baseUrl}/market';
  static const String insights = '$_marketRoute/insights';
  static const String connectedAccount = '$_marketRoute/connected-account';
  static const String communityPerformance =
      '$_marketRoute/community-performance';
  static const String robots = '$_marketRoute/robots';
  static const String channels = '$_marketRoute/channels';
}

// ---------------------- ACADEMY -----------------------------
class _Academy {
  static const String _academyRoute = '${ApiEndpoints.baseUrl}/academy';
  static const String courses = '$_academyRoute/courses';
  static String courseById(String id) => '$courses/$id';
  static String buyCourse(String id) => '$courses/$id/buy';
  static String updateProgress(String id) => '$courses/$id/progress';
  static const String myCourses = '$_academyRoute/my-courses';
  static const String leaderboard = '$_academyRoute/leaderboard';
  static const String badges = '$_academyRoute/badges';
}

// ---------------------- MARKET ANALYSIS -----------------------------
class _Analysis {
  static const String _analysisRoute = '${ApiEndpoints.baseUrl}/analysis';
  static const String newsFeed = '$_analysisRoute/news-feed';
  static const String economicCalendar = '$_analysisRoute/economic-calendar';
  static const String weeklySummary = '$_analysisRoute/weekly-summary';
}

// ---------------------- AI CHAT -----------------------------
class _AiChat {
  static const String _aiRoute = '${ApiEndpoints.baseUrl}/ai';
  static const String chat = '$_aiRoute/chat';
  static String chatById(String chatId) => '$chat/$chatId';
}

// ---------------------- LICENSE -----------------------------
class _License {
  static const String _licenseRoute = '${ApiEndpoints.baseUrl}/license';
  static const String create = '$_licenseRoute/create';
}

// ---------------------- RIDE -----------------------------
class _Ride {
  static const String _rideRoute = '${ApiEndpoints.baseUrl}/ride';
  static const String createRide = _rideRoute;
  static String updateRide(String id) => "$_rideRoute/$id";
  static String leaveRide(String id) => "$_rideRoute/$id/leave";
  static String finishRide(String id) => "$_rideRoute/$id/filter";
  static const String filterRide = _rideRoute;
  static String getRideById(String id) => "$_rideRoute/$id";
  static String joinRide(String id) => "$_rideRoute/$id/join";
  static String voteForKick(String id) => "$_rideRoute/$id/kick";
  static String deleteRide(String id) => "$_rideRoute/$id";
}

class _Booking {
  static const String _bookingRoute = '${ApiEndpoints.baseUrl}/booking';
  static const String getMyBookings = "$_bookingRoute/my";
  static String getAllBookingsForARide(String rideId) =>
      "$_bookingRoute/ride/$rideId";
}

// ---------------------- MESSAGE -----------------------------
class _Message {
  static const String _messageRoute = '${ApiEndpoints.baseUrl}/chat';

  static const String getAllChat = "$_messageRoute/get-chat";

  static String getSingleChat(String chatId) =>
      "$_messageRoute/get-single-chat/$chatId";

  /// Get
  static String getMessages(String chatId) => "$_messageRoute/messages/$chatId";

  /// Post
  static String sendMessage(String chatId) => "$_messageRoute/send-message";

  /// Put
  static String messageRead(String messageId) =>
      "$_messageRoute/read/$messageId";

  /// Put
  static String editMessage(String messageId) => "$_messageRoute/$messageId";

  /// Delete
  static String deleteMessage(String messageId) => "$_messageRoute/$messageId";

  static String getUselallChat(String chatId) => "$_messageRoute/get-chat";

  static String timeExtend(String chatId) =>
      "$_messageRoute/extend-time/$chatId";
}

// ---------------------- LICENSE -----------------------------
// class _License {
//   static const String _licenseRoute = '${ApiEndpoints.baseUrl}/license';
//   static const String getLicense = _licenseRoute;
// }
