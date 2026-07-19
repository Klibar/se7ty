import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:se7ty/core/appcolors.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  final List<Map<String, dynamic>> items = const [
    {"icon": Icons.person_outline, "label": "إعدادات الحساب"},
    {"icon": Icons.lock_outline, "label": "كلمة السر"},
    {"icon": Icons.notifications_none, "label": "إعدادات الاشعارات"},
    {"icon": Icons.shield_outlined, "label": "الخصوصية"},
    {"icon": Icons.help_outline, "label": "المساعدة والدعم"},
    {"icon": Icons.person_add_alt, "label": "دعوة صديق"},
  ];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          centerTitle: true,
          title: const Text(
            "الاعدادات",
            style: TextStyle(color: Colors.white, fontFamily: "Cairo"),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ...items.map(
              (item) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                child: ListTile(
                  leading: Icon(item["icon"], color: AppColors.primary),
                  title: Text(item["label"], style: const TextStyle(fontFamily: "Cairo")),
                  trailing: const Icon(Icons.chevron_left),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("قريبًا")),
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.danger,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () async {
                  await FirebaseAuth.instance.signOut();
                },
                child: const Text(
                  "تسجيل خروج",
                  style: TextStyle(fontSize: 18, color: Colors.white, fontFamily: "Cairo"),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
