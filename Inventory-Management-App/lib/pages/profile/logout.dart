part of 'profile.dart';

logout(BuildContext context, WidgetRef ref) async {
  const storage = FlutterSecureStorage();
  RestartWidget.restartApp(context);
  await storage.deleteAll();
  if (context.mounted) {
    Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (ctx) => const LoginScreen()));
  }
}
