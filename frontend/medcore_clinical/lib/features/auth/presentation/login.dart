import 'package:medcore_clinical/core/widgets/labeled_field.dart';

// GetX 4 uses the Flutter SDK Material types.
import '../../../branding.dart';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../config.dart';
import '../../registry/presentation/controller.dart';

class Login extends StatefulWidget {
  final String destination;
  const Login({super.key, this.destination = '/patients'});
  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final email = TextEditingController(), password = TextEditingController();
  int get passwordMinimum => kReleaseMode ? 12 : 6;
  bool hidden = true;
  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = Get.find<RegistryController>();
    final panel = Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Card(
          color: Colors.white,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Obx(() => HospitalLogo(c.brand.value.logo, size: 64)),
                  const SizedBox(height: 14),
                  Obx(
                    () => Text(
                      'Sign in to ${c.brand.value.name}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Sign in with your hospital credentials',
                    style: TextStyle(color: Color(0xff526662)),
                  ),
                  const SizedBox(height: 28),
                  LabeledField(
                    'Username *',
                    TextField(
                      controller: email,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  LabeledField(
                    'Password *',
                    TextField(
                      controller: password,
                      obscureText: hidden,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          onPressed: () => setState(() => hidden = !hidden),
                          icon: Icon(
                            hidden ? Icons.visibility : Icons.visibility_off,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Obx(
                    () => Text(
                      c.error.value,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: Obx(
                      () => FilledButton(
                        onPressed: c.busy.value
                            ? null
                            : () async {
                                if (email.text.trim().isEmpty ||
                                    password.text.isEmpty) {
                                  c.error.value =
                                      'Enter your username and password.';
                                  return;
                                }
                                if (password.text.length < passwordMinimum) {
                                  c.error.value =
                                      'Password must be at least $passwordMinimum characters.';
                                  return;
                                }
                                if (await c.execute(() async {
                                  await c.signIn(email.text, password.text);
                                }, login: true)) {
                                  Get.offAllNamed(widget.destination);
                                }
                              },
                        child: Text(c.busy.value ? 'Signing in…' : 'Login →'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return Scaffold(
      body: Row(
        children: [
          if (MediaQuery.sizeOf(context).width >= 900)
            Expanded(
              flex: 5,
              child: Container(
                color: teal,
                padding: const EdgeInsets.all(52),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LoginBrand(),
                    Spacer(),
                    Text(
                      'Doctor Patient Management Software',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 24),
                    Text(
                      'Unified patient registration, finalized laboratory reports and discharge summaries',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                    SizedBox(height: 22),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.biotech, color: Colors.white),
                      title: Text(
                        'Laboratory reports',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        'Review finalized findings by OP.No.',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.description_outlined,
                        color: Colors.white,
                      ),
                      title: Text(
                        'A4 discharge summaries',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        'Combine clinical notes and selected investigations.',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                    Spacer(),
                    LoginFooter(),
                  ],
                ),
              ),
            ),
          Expanded(flex: 7, child: panel),
        ],
      ),
    );
  }
}

class LoginBrand extends GetView<RegistryController> {
  const LoginBrand({super.key});
  @override
  Widget build(BuildContext context) => Obx(() {
    final brand = controller.brand.value;
    return Row(
      children: [
        HospitalLogo(brand.logo),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            brand.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  });
}

class LoginFooter extends GetView<RegistryController> {
  const LoginFooter({super.key});
  @override
  Widget build(BuildContext context) => Obx(
    () => Text(
      '${controller.brand.value.name} • Clinical workstation',
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(fontSize: 12, color: Colors.white70),
    ),
  );
}
