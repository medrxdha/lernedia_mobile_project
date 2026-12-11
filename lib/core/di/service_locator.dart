import '../database/db_helper.dart';

Future<void> initMyApp() async {
  await DBHelper.instance.getDatabase();
}